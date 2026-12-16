
if SERVER then

    --Updates the current editing trigger
    util.AddNetworkString("D_DTrigs_UpdateCurrentEditingTrigger")
    --Nulifies
    util.AddNetworkString("D_Dtrigs_NulifyCurrentEditingTrigger")

    --For the toolgun
    util.AddNetworkString("D_DTrigs_UpdateCurrentlyEditingPos")
    util.AddNetworkString("D_DTrigs_NulifyCEP")

    --This will take care of the Press[G] to edit trigger
    hook.Add("PlayerButtonDown", "D_DTrigs_PressGToEditHook", function( ply, button)
    
        if ( !IsValid(ply.D_DTrigs_EditingEntity) ) then
            return
        end

        if ( button == KEY_G ) then

            local trig_to_edit = ply.D_DTrigs_EditingEntity

            if ( !IsValid(trig_to_edit) ) then
                return
            end

            net.Start("D_DTriggers_OpenEditor_Sv")
            net.WriteEntity( trig_to_edit )
            net.WriteTable( trig_to_edit.D_DynamicTrigger_BranchesTable )
            --From d_dynamictriggers_extras.lua
            net.WriteTable( D_DTrigs_GetSettingsTable( trig_to_edit ) )
            net.Send( ply )

            return
        end
    
    end)


    --Sets up the player variables

    util.AddNetworkString("D_DTrigs_SetupVarsSV")

    net.Receive("D_DTrigs_SetupVarsSV", function()
    
        local ply = net.ReadEntity()
    
        ply.D_DTrigs_EditingEntity = nil

        --This will store the choices made by the player for triggers once the option box pops up
        --it will work like this = ply.D_DTrigs_ChoicesMadeForTriggersDictionary["dragon_dynamic_execution"..ent:Index()] = ""
        --the execution on the coroutine will be a while loop holding until this dictionary of the index of the entity trigger wont be = "" anymore for the player executing
        --once it detects a value, changes to the execution to the following branch the option has stored
        --The answer will send a network message to the server to update the dictionary to the name of the branch stored of the option since the coroutine only executes sv side
        ply.D_DTrigs_ChoicesMadeForTriggersDictionary = {}

    end)

end

if CLIENT then

    hook.Add("InitPostEntity", "D_DTrigs_SetupVarsCL", function()
    
        LocalPlayer().D_DTrigs_EditingEntity = nil

        net.Start("D_DTrigs_SetupVarsSV")
        net.WriteEntity(LocalPlayer())
        net.SendToServer()
    
    end)

    net.Receive("D_DTrigs_UpdateCurrentEditingTrigger", function()
    
        local ent = net.ReadEntity()

        if ( IsValid(ent) ) then
            LocalPlayer().D_DTrigs_EditingEntity = ent
        end
    
    end)

    net.Receive("D_Dtrigs_NulifyCurrentEditingTrigger", function()
        LocalPlayer().D_DTrigs_EditingEntity = nil

    end)

end

--For the tool gun stuff and rendering debug mode
if CLIENT then

    net.Receive("D_DTrigs_UpdateCurrentlyEditingPos", function()
    
        local ent = net.ReadEntity()

        if ( IsValid(ent) ) then
            D_DTrigs_CurrentlyEditingTriggerPos = ent
            --print(ent)
        end
    
    end)

    net.Receive("D_DTrigs_NulifyCEP", function()
    
        D_DTrigs_CurrentlyEditingTriggerPos = nil
    
    end)

    D_DTrigs_CurrentlyEditingTriggerPos = nil


    local debug_entities_classes = {
        ["d_dynamictriggers_interactable"] = true,
        ["d_dynamictriggers_mainblock"] = true
    }

    local debug_entities = {}

    hook.Add( "OnEntityCreated", "Dragon_DTRIGS_DebugOnlyEntitiesHook", function( ent )
        if ( !IsValid(ent) or !debug_entities_classes[ent:GetClass()] ) then return end
    
        debug_entities[#debug_entities + 1] = ent
    end )


    local debug_drawmethods = {

        ["d_dynamictriggers_interactable"] = { draw = function(trig)


        
        end},

        
        ["d_dynamictriggers_mainblock"] = { draw = function(trigs)

            local vec = trigs:GetDebugColor()

            local start_pos,end_pos = trigs:GetPos(), trigs:GetTriggerPosition()

            if ( trigs == D_DTrigs_CurrentlyEditingTriggerPos ) then

                end_pos = LocalPlayer():GetEyeTrace().HitPos

                if ( LocalPlayer():GetNWBool("DRAGON_DTRIG_USINGSELFPOSDEFINE") == true ) then
                    end_pos = LocalPlayer():GetPos()
                end

            end

            local min = Vector( end_pos.x - start_pos.x, end_pos.y - start_pos.y, end_pos.z - start_pos.z )
            local p = trigs:GetPos():ToScreen()

            render.DrawWireframeBox( trigs:GetPos(), Angle(0,0,0), min, Vector(0,0,0), Color(vec.x,vec.y,vec.z), false )
        
        end}

    }

    hook.Add( "PostDrawOpaqueRenderables", "D_DynamicTrigger_DebugDrawingHook", function( is_depth, skybox)

        if ( skybox ) then return end

        if ( LocalPlayer():GetNWBool("D_DynamicTriggers_DrawDebug") == true ) then

            for tris, trigs in ipairs( debug_entities ) do

                if ( !IsValid(trigs) ) then
                    table.remove(debug_entities,tris)
                    break
                end

                debug_drawmethods[trigs:GetClass()].draw(trigs)

            end

        end

    end)

    --Make a separate one for the 2D parts


    local draw_methods_hudpaint = {
        ["d_dynamictriggers_mainblock"] = { draw = function(x,y)   
            draw.DrawText( D_DTrigs_T("Я триггер-куб!"), "TargetID", x, y -20, Color( 220, 120, 155, 255 ), TEXT_ALIGN_CENTER )
        end},

        ["d_dynamictriggers_interactable"] = { draw = function(x,y)   
            draw.DrawText( D_DTrigs_T("Я интерактивный объект!"), "TargetID", x, y -20, Color( 20, 230, 195, 255 ), TEXT_ALIGN_CENTER )
        end}
    }

    hook.Add( "HUDPaint", "D_DynamicTrigger_DebugDrawing2D", function()
    
        if ( IsValid(LocalPlayer().D_DTrigs_EditingEntity) && !IsValid(D_DTriggers_MainEditor) ) then

            draw.DrawText( D_DTrigs_T("У вас выбран триггер для настройки! Нажмите [G], чтобы настроить его.\nИли нажмите правую кнопку мыши инструментом триггеров, чтобы снять выбор."), "TargetID", ScrW() / 2, ScrH() / 1.9, Color( 240, 240, 240, 255 * ( 1 - 0.75 * math.sin( 4 * CurTime() ) )), TEXT_ALIGN_CENTER )
    
            local pos = LocalPlayer().D_DTrigs_EditingEntity:GetPos():ToScreen()
    
            draw.DrawText( D_DTrigs_T("Вы редактируете меня!"), "TargetID", pos.x, pos.y, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )
    
        end

        if ( LocalPlayer():GetNWBool("D_DynamicTriggers_DrawDebug") == false ) then return end
    
        for tris, trigs in ipairs( debug_entities ) do
    
            if ( !IsValid(trigs) ) then
                continue
            end

            local p = trigs:GetPos():ToScreen()
    
            draw_methods_hudpaint[trigs:GetClass()].draw(p.x,p.y)
    
        end    

    end)

end