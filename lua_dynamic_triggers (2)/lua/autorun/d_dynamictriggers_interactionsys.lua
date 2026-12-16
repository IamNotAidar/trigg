
local function continue_co( co, delay )

    if ( !co ) then
        return
    end

    D_Timer_DTrigs( delay, 1, function()
    
        coroutine.resume(co)
    
    end)

end

function D_DTRIG_InteractablesTracer(ply)

    if ( !IsValid(ply) ) then
        return nil
    end

    if ( ply:Alive() == false ) then
        return nil
    end

    local tr = util.TraceHull( {
        start = ply:EyePos(),
        endpos = ply:EyePos() + ply:GetAimVector() * 90,
        filter = ply,
        mins = Vector( -1, -1, -1 ),
        maxs = Vector( 1, 1, 1 ),
        mask = MASK_SHOT_HULL
    } )

    if ( IsValid(tr.Entity) && tr.Entity:GetClass() == "d_dynamictriggers_interactable" ) then

        local ent = tr.Entity

        if ( ent:CanBeInteracted(ply) == false ) then
            return nil
        end

        return tr.Entity
    end

    return nil
end

hook.Add( "SetupMove", "DRAGON_DTRIGS_InteractionMoveHook", function( ply, mv, cmd )
    if ( ply:GetNWFloat( "D_DTRIG_INTERACTFREEZE") >= CurTime() ) then
        mv:SetMaxClientSpeed(1)
    end
end )

if SERVER then

    util.AddNetworkString("Dragon_DynamicTrigs_UpdateInteractable")
    util.AddNetworkString("Dragon_DynamicTrigs_NulifyInteractable")

    util.AddNetworkString("Dragon_DynamicTrigs_SetupInteractVarsSV")

    net.Receive("Dragon_DynamicTrigs_SetupInteractVarsSV", function()
    
        local ply = net.ReadEntity()

        ply.D_DTrigs_InteractableCurrent = nil
    
    end)

    hook.Add("KeyPress", "DRAGON_DTrig_InteractableUsageHook", function( ply, button )
    
        if ( IsValid(ply.D_DTrigs_InteractableCurrent) ) then
            return
        end

        if ( button == IN_USE ) then

            local interactable = D_DTRIG_InteractablesTracer(ply)

            if ( IsValid(interactable) ) then

                if ( interactable.D_DynamicTrigger_TriggerType == "Single Press" ) then

                    interactable:RunInteraction(ply)
                    return
                end

                DRAGON_DTrig_HoldInteractableASync(interactable,ply)

            end

        end
    
    
    end)

    local function staring_interactable( interactable, ply )

        if ( !IsValid(interactable) or !IsValid(ply) ) then
            return false
        end

        if (ply:Alive() == false ) then
            return false
        end

        local tr = util.TraceHull( {
            start = ply:EyePos(),
            endpos = ply:EyePos() + ply:GetAimVector() * 95,
            filter = function(ent) if ( ent:IsPlayer() ) then return false end return true end,
            mins = Vector( -1, -1, -1 ),
            maxs = Vector( 1, 1, 1 ),
            mask = MASK_SHOT_HULL
        } )

        if ( IsValid(tr.Entity) && tr.Entity == interactable ) then
            return true
        end

        return false

    end


    function DRAGON_DTrig_HoldInteractableASync(interactable, ply )

        if ( IsValid(ply.D_DTrigs_InteractableCurrent) ) then
            return
        end

        local co = coroutine.create( function(co)

            ply.D_DTrigs_InteractableCurrent = interactable
            
            net.Start("Dragon_DynamicTrigs_UpdateInteractable")
            net.WriteEntity(interactable)
            net.Send(ply)

            interactable.D_DynamicTrigger_Plys_HoldingE[#interactable.D_DynamicTrigger_Plys_HoldingE + 1] = ply

            local ent = ply.D_DTrigs_InteractableCurrent

            local delay = 0

            local failed_interaction = false

            local hit_point = ply:GetEyeTrace().HitPos

            local extra_dist = hit_point:Distance( ent:GetPos() ) * 0.3

            local max_dist = 90 + ( extra_dist )

            while( IsValid(ent) && ply:KeyDown(IN_USE) && ply:Alive() && failed_interaction == false && ent:GetInteractionValue() < ent:GetInteractionRequired() ) do

                if ( delay < CurTime() ) then
                    ent:SetInteractionValue( math.Clamp( ent:GetInteractionValue() + 0.02, 0, ent:GetInteractionRequired() ) )
                    delay = CurTime() + 0.02
                end

                local dir_check = ( hit_point - ply:GetShootPos() )
                local dir_result = ply:EyePos() + dir_check:GetNormalized() * 90

                local diff = hit_point - ply:GetShootPos()

                if ( dir_result:DistToSqr(ent:GetPos()) > (max_dist*max_dist) or ply:GetAimVector():Dot(diff) / diff:Length() < 0.65 ) then
                    failed_interaction = true
                    continue
                end

                ply:SetNWFloat("D_DTRIG_INTERACTFREEZE", CurTime() + 0.25 ) 
                
                coroutine.yield(continue_co(co, 0.02) )
            end

            if ( !IsValid(ent) ) then
                return
            end

            if ( ent:GetInteractionValue() >= ent:GetInteractionRequired() ) then
                
                ent:RunInteraction(ent.D_DynamicTrigger_Plys_HoldingE[1])

            end

            ent:D_RemoveHoldingEPlayer(ply)

            if ( ent:GetInteractionValue() < ent:GetInteractionRequired() && #ent.D_DynamicTrigger_Plys_HoldingE <= 0 && ent.D_DynamicTrigger_TriggerType == "Hold" ) then
                
                ent:CancelInteraction()

            end


            ply.D_DTrigs_InteractableCurrent = nil
            net.Start("Dragon_DynamicTrigs_NulifyInteractable")
            net.Send(ply)

        end )

        coroutine.resume(co,co)

    end

end


if CLIENT then

    net.Receive("Dragon_DynamicTrigs_NulifyInteractable", function()
    
        LocalPlayer().D_DTrigs_InteractableCurrent = nil
    
    end)

    net.Receive("Dragon_DynamicTrigs_UpdateInteractable", function()
    
        local ent = net.ReadEntity()

        LocalPlayer().D_DTrigs_InteractableCurrent = ent
    
    end)

    hook.Add("InitPostEntity", "DRAGON_DTRIGS_SetupInteractableVars", function()
    
        local ply = LocalPlayer()

        ply.D_DTrigs_InteractableCurrent = nil

        net.Start("Dragon_DynamicTrigs_SetupInteractVarsSV")
        net.WriteEntity(LocalPlayer())
        net.SendToServer()
    
    end)

    local lerped_val = 0

    hook.Add("HUDPaint", "DRAGON_DTrig_InteractableDisplayHUD", function()
    
        local ply = LocalPlayer()

        if ( ply.D_DTrigs_InteractableCurrent == nil or !IsValid(ply.D_DTrigs_InteractableCurrent) ) then

            local interactable = D_DTRIG_InteractablesTracer(ply)

            lerped_val = 0

            if ( IsValid(interactable) ) then

                draw.DrawText( D_DTrigs_L( interactable:GetBeforeInteractText() ), "DermaLarge", ScrW() / 2, ScrH() * 0.6, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )

            end

            return
        end

        local ent = ply.D_DTrigs_InteractableCurrent

        surface.SetDrawColor(25,25,25,255)
        surface.DrawRect(ScrW() * 770/1920, ScrH() * 515/1080, ScrW() * 380/1920, ScrH() * 45/1080 )

        local val = ent:GetInteractionValue()
        local max = ent:GetInteractionRequired()

        --lerped_val = Lerp( 9 * FrameTime(), lerped_val, val )

        local col = Color( 510*(1- val/max ), 255, 0, 255 )

        if ( val < max/2 ) then
            col = Color( 255, 510 * val/max * 2, 0, 255 )
        end

        if ( val > max * 2 ) then
            col = Color( 255, 0, 0, 255 )
        end

        surface.SetDrawColor(col)
        surface.DrawRect(ScrW() * 775/1920, ScrH() * 520/1080, ScrW() * (( val / max ) * 370)/1920, ScrH() * 35/1080 )

        draw.DrawText( D_DTrigs_L( ent:GetInteractingText() ), "DermaLarge", ScrW() / 2, ScrH() * 0.55, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )

        local progress_value = math.Round( ( max - val ) * 10 )/10

        draw.DrawText( progress_value, "Trebuchet24", ScrW() * 0.5, ScrH() * 485/1080, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )
        
    end)

    hook.Add( "PreDrawHalos", "DRAGON_DTRIG_INTERACTABLESOUTLINE", function()

        local interactable = D_DTRIG_InteractablesTracer(LocalPlayer())

        if ( !IsValid(interactable) ) then
            return
        end

        if ( IsValid(interactable) && interactable:GetShowOutline() == true ) then

            local v = interactable:GetOutlineColor()

            local col = Color( v.x, v.y, v.z )

            halo.Add( {interactable}, col, 5, 5, 2 )

        end
    end )

end