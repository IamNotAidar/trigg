
--here will code all the functions for each command type, in a dictionary

if ( SERVER ) then 


    --To update the third party active of a trigger ( due to Interactables Update )
    util.AddNetworkString("D_DTriggers_UpdateTriggerThirdPartyActive_CL")

    D_DTrigs_Commands_Actions = {}

    local function continue_co(co, delay)

        if ( !co ) then return end

        D_Timer_DTrigs( delay, 1, function()
        
            coroutine.resume(co)

        end)

    end

    --function to remove values of simple tbls

    local function tbl_remove_simple( tbl, val )

        for _, v in ipairs( tbl ) do

            if ( v == val ) then
                table.remove(tbl,_)
                return
            end

        end

    end


    --The should_repeat will make the loop repeat from the beggining, that means from the index 1 of the branch, changing the current_branch_name will change the branch
    --stop_loop stops the main loop going through all the commands of the current branch, set it to true after setting should_repeat to true

    --Make an Explosion

    D_DTrigs_Commands_Actions["Create An Explosion"] =  { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !co ) then return end

        local exp = ents.Create( "env_explosion" )
        exp:SetPos( cmd_tbl.Pos )
        exp:Spawn()
        exp:Activate()

        exp:SetKeyValue( "iMagnitude", cmd_tbl.Magnitude )
        exp:Fire( "Explode", 0, 0 )

        coroutine.yield( continue_co(co, 0.015) )

    end}

    --////Trigger COmmands////---

    --Yields the coroutine for a time
    D_DTrigs_Commands_Actions["Yield"] =  { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !co ) then return end

        local dur = CurTime() + cmd_tbl.Duration

        --Done this way to guarantee that the loop will be broken by the command 'Stop Trigger Command Execution'
        while( dur > CurTime() && IsValid(trigger_ent) && trigger_ent.CancelMyCoroutinesCurtime < CurTime() ) do

            coroutine.yield( continue_co(co, 0.05 ) )

        end

    end}

    D_DTrigs_Commands_Actions["Yield Until Activator Leaves"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        while( IsValid(activator) && IsValid(trigger_ent) && activator:GetPos():WithinAABox( trigger_ent:GetPos(), trigger_ent:GetTriggerPosition() ) && trigger_ent.CancelMyCoroutinesCurtime < CurTime()  ) do
            coroutine.yield(continue_co(co, 0.05))
        end

    end}

    D_DTrigs_Commands_Actions["Third Party Toggle Trigger"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )
        if (!IsValid(cmd_tbl.Entity_Data.ent)) then
            return
        end

        cmd_tbl.Entity_Data.ent.D_DynamicTrigger_ThirdPartyActive = cmd_tbl.activate

        net.Start("D_DTriggers_UpdateTriggerThirdPartyActive_CL")
        net.WriteEntity(cmd_tbl.Entity_Data.ent)
        net.WriteBool(cmd_tbl.Entity_Data.ent.D_DynamicTrigger_ThirdPartyActive)
        net.Send(player.GetAll())
    

    end}

    D_DTrigs_Commands_Actions["Toggle Trigger"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )
        if (!IsValid(cmd_tbl.Entity_Data.ent)) then
            return
        end

        cmd_tbl.Entity_Data.ent.D_DynamicTrigger_ThirdPartyActive = cmd_tbl.activate

        net.Start("D_DTriggers_UpdateTriggerThirdPartyActive_CL")
        net.WriteEntity(cmd_tbl.Entity_Data.ent)
        net.WriteBool(cmd_tbl.Entity_Data.ent.D_DynamicTrigger_ThirdPartyActive)
        net.Send(player.GetAll())

        cmd_tbl.Entity_Data.ent.D_DynamicTrigger_TriggerActive = cmd_tbl.activate

        local new_trigger_block = cmd_tbl.Entity_Data.ent

        local sets = {
            starting_branch = new_trigger_block.D_DynamicTrigger_StartingBranch,
            players_that_can_trigger = new_trigger_block.D_DynamicTrigger_PlayersWhoCanTrigger,
            players_can_with_noclip = new_trigger_block.D_DynamicTrigger_PlayerTriggerOnNoclip,
            trigger_type = new_trigger_block.D_DynamicTrigger_TriggerType,
            trigger_active = new_trigger_block.D_DynamicTrigger_TriggerActive
        }

        net.Start("D_DTriggers_UpdateTriggerCubeSettings_CL")
        net.WriteEntity(new_trigger_block)
        net.WriteTable(new_trigger_block.D_DynamicTrigger_BranchesTable)
        net.WriteTable(sets)
        net.Send(player.GetAll())

    end}

    
    D_DTrigs_Commands_Actions["Third Party Set Trigger Branch"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )
        if (!IsValid(cmd_tbl.Entity_Data.ent)) then
            return
        end

        cmd_tbl.Entity_Data.ent.D_DynamicTrigger_ThirdPartyBranchName = cmd_tbl.new_starting_branch

    end}

    D_DTrigs_Commands_Actions["Set Trigger Branch"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )
        if (!IsValid(cmd_tbl.Entity_Data.ent)) then
            return
        end

        cmd_tbl.Entity_Data.ent.D_DynamicTrigger_ThirdPartyBranchName = cmd_tbl.new_starting_branch

        cmd_tbl.Entity_Data.ent.D_DynamicTrigger_StartingBranch = cmd_tbl.new_starting_branch

        local new_trigger_block = cmd_tbl.Entity_Data.ent

        local sets = {
            starting_branch = new_trigger_block.D_DynamicTrigger_StartingBranch,
            players_that_can_trigger = new_trigger_block.D_DynamicTrigger_PlayersWhoCanTrigger,
            players_can_with_noclip = new_trigger_block.D_DynamicTrigger_PlayerTriggerOnNoclip,
            trigger_type = new_trigger_block.D_DynamicTrigger_TriggerType,
            trigger_active = new_trigger_block.D_DynamicTrigger_TriggerActive
        }

        net.Start("D_DTriggers_UpdateTriggerCubeSettings_CL")
        net.WriteEntity(new_trigger_block)
        net.WriteTable(new_trigger_block.D_DynamicTrigger_BranchesTable)
        net.WriteTable(sets)
        net.Send(player.GetAll())

    end}

    D_DTrigs_Commands_Actions["Go To Branch"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        loop_tbl.b_name = cmd_tbl.new_branch

        loop_tbl.stop_loop = true
        loop_tbl.should_repeat = true

    end}


    --Fades the D_DTrigs_ScreenFade value of a player ( drawn by d_dynamictriggers_cmd_hooks.lua ) to 'target' in 'seconds' seconds
    --Has to be called from inside the coroutine 'fade_co'
    local function d_fade_screen( p, fade_co, target, seconds )

        if ( !IsValid(p) ) then return end

        local from = p:GetNWInt( "D_DTrigs_ScreenFade" )

        --Commands saved before the duration settings existed don't have it, 1.3 is how long the old fixed fade took
        seconds = tonumber(seconds) or 1.3

        if ( seconds > 0 && from != target ) then

            local started = CurTime()

            while( IsValid(p) ) do

                local frac = math.Clamp( ( CurTime() - started ) / seconds, 0, 1 )

                p:SetNWInt( "D_DTrigs_ScreenFade", math.Round( Lerp( frac, from, target ) ) )

                if ( frac >= 1 ) then
                    break
                end

                coroutine.yield(continue_co(fade_co, 0.01))

            end

        end

        if ( IsValid(p) ) then
            p:SetNWInt( "D_DTrigs_ScreenFade", target )
        end

    end

    --Both Teleport commands, get_destination returns the position and the yaw at the moment the teleport happens ( nil if there is nowhere to go anymore )
    local function d_teleport_players( co, cmd_tbl, trigger_ent, activator, get_destination )

        local plys_to_teleport = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        local plys_teleporting = {}

        for _, ply in ipairs( plys_to_teleport ) do

            if ( !IsValid(ply) ) then
                continue
            end

            local tp_co = coroutine.create( function(p, tp_co)

                if ( cmd_tbl.FadeOutScreen == true ) then
                    d_fade_screen( p, tp_co, 255, cmd_tbl.FadeOutTime )
                end

                if ( IsValid(p) && cmd_tbl.Kill_Velocity == true ) then
                    --from cmd_hooks
                    p:SetNWFloat("D_DTRIG_KILLMOVEMENT", CurTime() + 0.2 )
                    coroutine.yield(continue_co(tp_co, 0.05))
                end

                local pos, yaw = get_destination()

                if ( IsValid(p) && pos != nil ) then

                    p:SetPos( pos )
                    p:SetEyeAngles( Angle(0, yaw, 0 ) )

                    --Prevents players from getting stuck inside each other
                    D_DTrig_SpawnTPProtectionSync(p)

                end

                --Also when the player left the server in the middle of it, otherwise the yield below would wait forever
                tbl_remove_simple(plys_teleporting, p)

                if ( cmd_tbl.FadeOutScreen == true && IsValid(p) ) then

                    coroutine.yield(continue_co(tp_co, 0.25))

                    d_fade_screen( p, tp_co, 0, cmd_tbl.FadeInTime )

                end

            end)

            plys_teleporting[#plys_teleporting + 1] = ply

            coroutine.resume( tp_co, ply, tp_co )

        end

        if ( cmd_tbl.ShouldYield == true ) then

            while( #plys_teleporting >= 1 && IsValid(trigger_ent) && trigger_ent.CancelMyCoroutinesCurtime < CurTime() ) do
                coroutine.yield( continue_co(co, 0.05) )
            end

        end

    end

    --Fades the screen of the player and teleports them
    D_DTrigs_Commands_Actions["Teleport Players"] =  { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !co ) then return end

        d_teleport_players( co, cmd_tbl, trigger_ent, activator, function()
            return cmd_tbl.Pos, cmd_tbl.Ang.y
        end)

    end}


    D_DTrigs_Commands_Actions["Teleport To Entity"] =  { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !co ) then return end

        if (!IsValid(cmd_tbl.Entity_Data.ent)) then
            return
        end

        d_teleport_players( co, cmd_tbl, trigger_ent, activator, function()

            local destination = cmd_tbl.Entity_Data.ent

            --The entity got removed while the screen was fading
            if ( !IsValid(destination) ) then
                return nil
            end

            return destination:GetPos(), destination:GetAngles().y

        end)

    end}



    D_DTrigs_Commands_Actions["Approach To Position By Velocity"] =  { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl)

        local ent = cmd_tbl.Entity_Data.ent

        --Entity not found so just proceed to next command
        if ( !IsValid(ent) ) then
            coroutine.yield( continue_co(co, 0.02) )
            return
        end
        --same if we have no physics object
        if ( !IsValid(ent:GetPhysicsObject()) ) then
            coroutine.yield( continue_co(co, 0.02) )
            return
        end

        local has_reached_or_failed = false

        local move_co = coroutine.create( function(move_co)

            local phy = ent:GetPhysicsObject()
        
            local max_duration = 0

            if ( cmd_tbl.FailSafeDuration > 0 ) then
                max_duration = CurTime() + cmd_tbl.FailSafeDuration
            end

            local start_ang = ent:GetAngles()
            local start_grav = phy:IsGravityEnabled()

            phy:EnableMotion(true)
            phy:EnableGravity(false)

            local divider = math.Clamp( math.Round(cmd_tbl.Vel_Value / 15), 5, 9999 )

            while ( IsValid(ent) && IsValid(phy) ) do

                local dir = ( cmd_tbl.Pos - phy:GetPos() ):GetNormalized()

                local vel = cmd_tbl.Vel_Value

                if ( ent:GetPos():DistToSqr(cmd_tbl.Pos) <= ( 50 * 50) && cmd_tbl.Vel_Value > 100 ) then
                    vel = vel - 50
                end

                phy:ApplyForceCenter( phy:GetMass() * (dir * cmd_tbl.Vel_Value) )

                --Constantly set to the original angle
                phy:SetAngles(start_ang)

                if ( ent:GetPos():DistToSqr(cmd_tbl.Pos) <= ( divider * divider) ) then
                    if ( cmd_tbl.Freeze_On_Arrival == true ) then
                        phy:EnableMotion(false)
                    end
                    break
                end
                
                --In case we are using FailSafe
                if ( max_duration > 0 && max_duration < CurTime() ) then
                    if ( cmd_tbl.Freeze_On_Arrival == true ) then
                        phy:EnableMotion(false)
                    end
                    break
                end

                coroutine.yield( continue_co(move_co, 0.01) )

            end

            phy:EnableGravity(start_grav)

            has_reached_or_failed = true
        
        end)

        coroutine.resume( move_co, move_co )

        if ( cmd_tbl.ShouldYield == true ) then

            while( has_reached_or_failed == false && IsValid(trigger_ent) && trigger_ent.CancelMyCoroutinesCurtime < CurTime() ) do
                coroutine.yield( continue_co(co, 0.04) )
            end

        end


    end}

    --Global static variable used for the hook of dialogues

    D_Dtrig_Global_TextBoxesOpened = D_Dtrig_Global_TextBoxesOpened or 1

    D_DTrigs_Commands_Actions["Show Text Box"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( activator:IsPlayer() == false ) then
            coroutine.yield( continue_co(co, 0.05) )
            return
        end

        local players_in_textboxes = 0

        local plys = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        local last_global_txtopeneds = D_Dtrig_Global_TextBoxesOpened

        for _, p in ipairs( plys ) do

            net.Start("D_DTrig_OpenDialogueBox_SV")
            net.WriteTable(cmd_tbl.TxtInfo )
            net.WriteEntity(trigger_ent)
            net.WriteInt(last_global_txtopeneds,32)
            net.Send(p)

            players_in_textboxes = players_in_textboxes + 1

        end

        D_Dtrig_Global_TextBoxesOpened = D_Dtrig_Global_TextBoxesOpened + 1

        if ( cmd_tbl.ShouldYield == true ) then

            hook.Add( "Dragon_TextBoxClosed_Sv", "DRAGON_TXTBOXCLOSEDHOOK_PROCESS"..last_global_txtopeneds, function(cmd_index)
        
                if ( cmd_index == last_global_txtopeneds ) then
                    players_in_textboxes = players_in_textboxes - 1
                end
    
                if ( players_in_textboxes <= 0 ) then
                    hook.Remove( "Dragon_TextBoxClosed_Sv", "DRAGON_TXTBOXCLOSEDHOOK_PROCESS"..last_global_txtopeneds)
                end
            
            end)


            while( players_in_textboxes > 0 && IsValid(trigger_ent) && trigger_ent.CancelMyCoroutinesCurtime < CurTime()  ) do
                coroutine.yield( continue_co(co, 0.03) )
            end

        end

        hook.Remove( "Dragon_TextBoxClosed_Sv", "DRAGON_TXTBOXCLOSEDHOOK_PROCESS"..last_global_txtopeneds)
        


    end}

    D_Dtrig_Global_ChoicesOpened = D_Dtrig_Global_ChoicesOpened or 1

    D_DTrigs_Commands_Actions["Text Box with Options"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( activator:IsPlayer() == false ) then
            coroutine.yield( continue_co(co, 0.05) )
            return
        end

        --Make sure to do this process so we don't overlap with the show text box yielding behaviour
        local last_global_txtopeneds = D_Dtrig_Global_TextBoxesOpened

        D_Dtrig_Global_TextBoxesOpened = D_Dtrig_Global_TextBoxesOpened + 1

        local choice_made = ""

        local last_global_choicesopened = D_Dtrig_Global_TextBoxesOpened

        D_Dtrig_Global_TextBoxesOpened = D_Dtrig_Global_TextBoxesOpened + 1

        hook.Add("Dragon_TextBoxChoiceMade_SV", "DRAGON_CHOICEMAKINGHOOK"..last_global_txtopeneds, function( choice_name, cmd_index)
        
            if ( cmd_index == last_global_txtopeneds ) then
                choice_made = choice_name
                --print("choice made: "..choice_name)
                hook.Remove("Dragon_TextBoxChoiceMade_SV","DRAGON_CHOICEMAKINGHOOK"..last_global_txtopeneds )
            end
        
        end)

        net.Start("D_DTrig_OpenDialogueBox_SV")
        net.WriteTable(cmd_tbl.TxtInfo )
        net.WriteEntity(trigger_ent)
        net.WriteInt(last_global_txtopeneds,32)
        net.Send(activator)

        --Yield until choice is made ( remember dragon, you coded for if the textbox is closed or the choice is nil, the result will be 'None')

        while ( choice_made == "" ) do
           --print("waiting choice")
            coroutine.yield( continue_co(co, 0.05) )
        end

        if ( choice_made == loop_tbl.b_name ) then
            --print("branch was already this one")
            return
        end

        local validate_brnch = D_ReturnBranchByName_UniversalSv( brnch_tbl, choice_made ) 

        --Branch table does not have any branch of the name choosen so, continue as normal without changing the branch
        if ( validate_brnch == nil ) then
            coroutine.yield( continue_co(co, 0.05) )
            return
        end

        loop_tbl.b_name = choice_made

        loop_tbl.stop_loop = true
        loop_tbl.should_repeat = true

        --print("finished")

    end}



    --Set/change variable methods

    D_DTrigs_Commands_Actions["Set/Change Match Variable"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        --From d_dynamictriggers_important_methods.lua
        D_DTrig_SetMatchVariable( cmd_tbl.Entity_Data.ent, cmd_tbl.Variable_Name, cmd_tbl.Variable_Value, cmd_tbl.Add_Method )

    end}

    D_DTrigs_Commands_Actions["Set/Change Save Variable"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        --From d_dynamictriggers_important_methods.lua
        D_DTrig_SetSaveVariable( cmd_tbl.Entity_Data.ent, cmd_tbl.Variable_Name, cmd_tbl.Variable_Value, cmd_tbl.Add_Method )

    end}

    --Conditional branch
    D_DTrigs_Commands_Actions["Conditional Branch"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        if ( cmd_tbl.BranchResult == loop_tbl.b_name ) then
            --print("branch was already this one")
            return
        end

        local val_returned = D_DTrig_GetCustomVariable(cmd_tbl.Entity_Data.ent, cmd_tbl.Variable_Name)

        if ( D_DTrigs_ComparingMethods[cmd_tbl.Variable_Compare_Method].execute(val_returned, cmd_tbl.Value_To_Compare) == true ) then
            loop_tbl.b_name = cmd_tbl.BranchResult

            loop_tbl.stop_loop = true
            loop_tbl.should_repeat = true

            return
        end

    end}


    --Repeat Branch

    D_DTrigs_Commands_Actions["Repeat Branch"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        loop_tbl.stop_loop = true
        loop_tbl.should_repeat = true

        return

    end}

    --Stop Executing Branch

    D_DTrigs_Commands_Actions["Stop Trigger Commands Execution"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        cmd_tbl.Entity_Data.ent.CancelMyCoroutinesCurtime = CurTime() + 0.25

    end}


    D_DTrigs_Commands_Actions["Fade Entity's Alpha"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        local completed_ = false

        local fade_co = coroutine.create( function(ent, fade_co)
        
            local alpha = ent:GetColor().a

            ent:SetRenderMode( RENDERMODE_TRANSALPHA )

            while( alpha != cmd_tbl.Fade_Desired && IsValid(ent) ) do

                local col = ent:GetColor()

                alpha = math.Approach( alpha, cmd_tbl.Fade_Desired, cmd_tbl.Speed )
                ent:SetColor( Color(col.r, col.g, col.b, alpha ) )
                coroutine.yield( continue_co(fade_co, 0.05) )

            end

            completed_ = true

            return
        
        end)

        coroutine.resume( fade_co, cmd_tbl.Entity_Data.ent, fade_co)

        if( cmd_tbl.ShouldYield ) then

            while( completed_ == false && IsValid(trigger_ent) && trigger_ent.CancelMyCoroutinesCurtime < CurTime()  ) do
                coroutine.yield( continue_co(co, 0.05) )
            end

        end

    end}

    D_DTrigs_Commands_Actions["Remove Entity"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        cmd_tbl.Entity_Data.ent:Remove()

    end}

    D_DTrigs_Commands_Actions["Give Players Weapon"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )


        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:Give( cmd_tbl.real_name, !cmd_tbl.With_Ammo )

            if ( cmd_tbl.Equip_on_Give == true ) then

                p:SelectWeapon(cmd_tbl.real_name )

            end

        end

    end}

    D_DTrigs_Commands_Actions["Give Players Ammo"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:GiveAmmo( cmd_tbl.Amount, cmd_tbl.ammo_id, cmd_tbl.Hide_Ammo_Popup )

        end

    end}

    D_DTrigs_Commands_Actions["Strip Players Weapon"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:StripWeapon( cmd_tbl.real_name )

        end

    end}

    D_DTrigs_Commands_Actions["Strip Players Ammo"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:RemoveAmmo( cmd_tbl.Amount, cmd_tbl.ammo_id )

        end

    end}


    
    D_DTrigs_Commands_Actions["Strip Players All Ammo/Weapons"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            if ( cmd_tbl.should_removeammo == true ) then
                p:RemoveAllAmmo()
            end

            if ( cmd_tbl.should_removeweapons == true ) then
                p:StripWeapons()
            end

        end

    end}



    D_DTrigs_Commands_Actions["Deal Damage"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            local dmg = DamageInfo()
            dmg:SetDamage( cmd_tbl.Amount )
            dmg:SetAttacker( p )
            dmg:SetDamageType( cmd_tbl.dmg_type_id ) 
        
            p:TakeDamageInfo( dmg )

        end

    end}


    D_DTrigs_Commands_Actions["Deal Damage To Entity"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        local p = cmd_tbl.Entity_Data.ent

        local dmg = DamageInfo()
        dmg:SetDamage( cmd_tbl.Amount )
        dmg:SetAttacker( p )
        dmg:SetDamageType( cmd_tbl.dmg_type_id ) 
    
        p:TakeDamageInfo( dmg )
        

    end}

    D_DTrigs_Commands_Actions["Kill Players"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:Kill()

        end

    end}

    D_DTrigs_Commands_Actions["Players Emit Sound"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:EmitSound( cmd_tbl.Sound_File, cmd_tbl.Snd_Lvl, cmd_tbl.Snd_Pitch, cmd_tbl.Snd_Vol, CHAN_AUTO )

        end

    end}

    D_DTrigs_Commands_Actions["Entity Emit Sound"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )


        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        local p = cmd_tbl.Entity_Data.ent
        p:EmitSound( cmd_tbl.Sound_File, cmd_tbl.Snd_Lvl, cmd_tbl.Snd_Pitch, cmd_tbl.Snd_Vol, CHAN_AUTO )


    end}

    D_DTrigs_Commands_Actions["Players Stop Sound"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:StopSound( cmd_tbl.Sound_File )

        end

    end}

    D_DTrigs_Commands_Actions["Entity Stop Sound"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end
        local p = cmd_tbl.Entity_Data.ent


        p:StopSound( cmd_tbl.Sound_File )


    end}

    --url play at pos

    D_DTrigs_Commands_Actions["Play URL Sound At Position"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        --From s_ambiencesound.lua
        --Sound_ID and Range are nil on commands saved before they existed: no ID, default game falloff
        D_DTrigs_URLSound3D_Play( cmd_tbl.Sound_ID, cmd_tbl.Sound_Link, cmd_tbl.Vol, cmd_tbl.Range, cmd_tbl.Pos, nil )

    end}
    

    D_DTrigs_Commands_Actions["Play Ambience Sound"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            net.Start("D_DTRIG_AmbienceSoundPlayFromSv")
            net.WriteString( cmd_tbl.Sound_File )
            net.WriteInt( cmd_tbl.Snd_Pitch, 16 )
            net.WriteFloat( cmd_tbl.Snd_Vol )
            net.Send(p)

        end


    end}

    D_DTrigs_Commands_Actions["Fade-Out Ambience Sound"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do
            if ( !IsValid(p) ) then
                continue
            end

            net.Start("D_DTRIG_AmbienceSound_fade_fromsv")
            net.WriteFloat( cmd_tbl.in_secs )
            net.Send(p)

        end


    end}

    D_DTrigs_Commands_Actions["Stop Ambience Sound"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do
            if ( !IsValid(p) ) then
                continue
            end

            net.Start("D_DTRIG_AmbienceSound_stop_fromsv")
            net.Send(p)

        end


    end}

    --URL Ambience

    D_DTrigs_Commands_Actions["Play URL Ambience"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            --From s_ambiencesound.lua
            net.Start("D_DTRIG_URLAmbiencePlay_FromSv")
            net.WriteString( cmd_tbl.Sound_Link )
            net.WriteFloat( cmd_tbl.Vol )
            net.Send( p )

        end

    end}

    D_DTrigs_Commands_Actions["Stop URL Ambience"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            --From s_ambiencesound.lua
            net.Start("D_DTRIG_URLAmbience_Stop_FromSv")
            net.Send( p )

        end

    end}

    D_DTrigs_Commands_Actions["Fade-Out URL Ambience"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            --From s_ambiencesound.lua
            net.Start("D_DTRIG_URLAmbience_Fade_FromSv")
            net.WriteFloat( cmd_tbl.decrease_amount_pertick * 0.01 )
            net.Send( p )

        end

    end}

    D_DTrigs_Commands_Actions["Add Objective Marker"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do
            if ( !IsValid(p) ) then
                continue
            end

            net.Start("D_DTRIG_AddMarker_FromSv")
            net.WriteTable(cmd_tbl)
            net.Send(p)

        end


    end}

    D_DTrigs_Commands_Actions["Remove Objective Marker by Name"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do
            if ( !IsValid(p) ) then
                continue
            end

            net.Start("D_DTRIG_RemoveMarkerName_FromSv")
            net.WriteString(cmd_tbl.Marker_Name)
            net.Send(p)

        end


    end}

    D_DTrigs_Commands_Actions["Remove All Objective Markers"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do
            if ( !IsValid(p) ) then
                continue
            end

            net.Start("D_DTRIG_ClearMarkers_FromSv")
            net.Send(p)

        end


    end}

    D_DTRIG_GLOBALNPCSSPAWNKILLHOOKS = 0

    local function D_HateAllPlys( npc )

        if ( !IsValid(npc) ) then
            return
        end

        if ( npc:IsNPC() == false ) then
            return
        end

    
        for _, ply in ipairs( player.GetAll() ) do
            if ( !IsValid(ply) ) then
                continue
            end
            npc:AddEntityRelationship( ply, 1, 90 )
        end

        local ht_co = coroutine.create( function(n, ht_co)
        
            while( IsValid(n) ) do

                for _, ply in ipairs( player.GetAll() ) do
                    if ( !IsValid(ply) ) then
                        continue
                    end
                    n:AddEntityRelationship( ply, 1, 90 )
                end

                coroutine.yield(continue_co(ht_co, 0.2))
            end
        
        end)

        coroutine.resume(ht_co,npc,ht_co)

    end

    --///Models of the spawned NPCs///--

    --An NPC can only walk around with a model that has the NPC movement animations.
    --Player models ( and most other models ) don't have them, an NPC that gets one of those stands frozen in a T-Pose.

    local function d_has_move_anims( ent )

        return ( ent:SelectWeightedSequence( ACT_WALK ) or -1 ) >= 0 or ( ent:SelectWeightedSequence( ACT_RUN ) or -1 ) >= 0

    end

    local function d_model_has_move_anims( mdl )

        local tester = ents.Create( "prop_dynamic" )

        if ( !IsValid(tester) ) then
            return true
        end

        tester:SetModel( mdl )

        local has = d_has_move_anims( tester )

        tester:Remove()

        return has

    end

    --SetModel resizes the collision box to the box of the new model, an NPC that suddenly has the wrong
    --box gets stuck or stops finding paths, so the box it spawned with is put back
    local function d_npc_setmodel( npc, mdl )

        local mins, maxs = npc:GetCollisionBounds()

        npc:SetModel( mdl )

        npc:SetCollisionBounds( mins, maxs )

        --The animation it was playing belonged to the old model, make it pick again from the new one
        if ( npc:IsNPC() && npc.ResetIdealActivity != nil ) then
            npc:ResetIdealActivity( ACT_IDLE )
        end

    end

    --The NPC keeps its own model, animations and AI but is invisible, the custom model is merged on its bones and is what the players see
    local function d_npc_bonemerge_model( npc, mdl )

        --From entities/d_dynamictriggers_bonemerge.lua
        local visual = ents.Create( "d_dynamictriggers_bonemerge" )

        if ( !IsValid(visual) ) then
            return false
        end

        visual:SetModel( mdl )
        visual:SetPos( npc:GetPos() )
        visual:SetAngles( npc:GetAngles() )
        visual:SetParent( npc )
        visual:Spawn()

        npc:DeleteOnRemove( visual )

        npc.D_DTrigs_BonemergeEnt = visual

        npc:SetRenderMode( RENDERMODE_TRANSALPHA )
        npc:SetColor( Color( 255, 255, 255, 0 ) )
        npc:DrawShadow( false )

        return true

    end

    --custom_model_mode: "Auto" ( default ), "Bonemerge" or "Replace", chosen on the NPC Settings panel
    local function d_apply_custom_model( npc, npc_data )

        local mdl = string.Trim( npc_data.custom_model or "" )

        if ( mdl == "" or !npc:IsNPC() ) then
            return
        end

        util.PrecacheModel( mdl )

        local mode = npc_data.custom_model_mode or "Auto"

        if ( mode != "Bonemerge" && mode != "Replace" ) then

            --Only merge when the NPC walks and the custom model can't
            if ( d_has_move_anims( npc ) && !d_model_has_move_anims( mdl ) ) then
                mode = "Bonemerge"
            else
                mode = "Replace"
            end

        end

        if ( mode == "Bonemerge" && d_npc_bonemerge_model( npc, mdl ) ) then
            return
        end

        d_npc_setmodel( npc, mdl )

    end

    --A merged NPC is invisible and so is the ragdoll the game makes of it, leave a body with the custom model instead
    hook.Add( "OnNPCKilled", "DRAGON_DTRIGS_BonemergedNPCRagdoll", function( npc )

        local visual = npc.D_DTrigs_BonemergeEnt

        if ( !IsValid(visual) ) then
            return
        end

        local mdl = visual:GetModel()

        if ( !isstring(mdl) or !util.IsValidRagdoll( mdl ) ) then
            return
        end

        local ragdoll = ents.Create( "prop_ragdoll" )

        if ( !IsValid(ragdoll) ) then
            return
        end

        ragdoll:SetModel( mdl )
        ragdoll:SetPos( npc:GetPos() )
        ragdoll:SetAngles( npc:GetAngles() )
        ragdoll:SetSkin( visual:GetSkin() )
        ragdoll:Spawn()
        ragdoll:Activate()

        --Never blocks players or bullets
        ragdoll:SetCollisionGroup( COLLISION_GROUP_DEBRIS )

        local npc_pos = npc:GetPos()
        local npc_vel = npc:GetVelocity()

        --Put every part of the ragdoll in the pose the NPC died in
        for i = 0, ragdoll:GetPhysicsObjectCount() - 1 do

            local phys = ragdoll:GetPhysicsObjectNum( i )

            if ( !IsValid(phys) ) then
                continue
            end

            local bone_name = ragdoll:GetBoneName( ragdoll:TranslatePhysBoneToBone( i ) )
            local npc_bone = bone_name && npc:LookupBone( bone_name )

            if ( npc_bone ) then

                local pos, ang = npc:GetBonePosition( npc_bone )

                --Means the bone was not ready, the matrix has the real place
                if ( pos == npc_pos ) then

                    local matrix = npc:GetBoneMatrix( npc_bone )

                    if ( matrix ) then
                        pos, ang = matrix:GetTranslation(), matrix:GetAngles()
                    end

                end

                if ( pos && ang ) then
                    phys:SetPos( pos )
                    phys:SetAngles( ang )
                end

            end

            phys:SetVelocity( npc_vel )
            phys:Wake()

        end

        visual:Remove()

        SafeRemoveEntityDelayed( ragdoll, 30 )

    end)

    --Used by Spawn NPCS, Spawn Enemies and Create Bosses, returns the NPC or nil if its class doesn't exist on the server
    local function d_spawn_npc( npc_data, hostile )

        local new_npc = ents.Create( npc_data.real_name )

        if ( !IsValid(new_npc) ) then
            return nil
        end

        new_npc:SetPos( npc_data.Pos )
        new_npc:SetAngles( Angle(0,npc_data.Ang.y, 0) )

        new_npc:Spawn()
        new_npc:Activate()

        if ( hostile ) then
            D_HateAllPlys(new_npc)
        end

        --The model that comes with the NPC from the server's NPC list
        if ( npc_data.Model != nil && npc_data.Model != "" ) then
            d_npc_setmodel( new_npc, npc_data.Model )
        end

        if ( new_npc:IsNPC() ) then

            local weapon = npc_data.weapon

            if ( weapon == "Default Weapons" ) then

                if ( npc_data.default_weapons != nil && #npc_data.default_weapons > 0 ) then
                    new_npc:Give( npc_data.default_weapons[math.random(#npc_data.default_weapons )] )
                end

            elseif ( isstring(weapon) && weapon != "" && weapon != "No Weapon" ) then

                new_npc:Give( weapon )

            end

        end

        if ( ( npc_data.custom_health or 0 ) > 0 ) then
            new_npc:SetMaxHealth(npc_data.custom_health)
            new_npc:SetHealth(npc_data.custom_health)
        end

        d_apply_custom_model( new_npc, npc_data )

        return new_npc

    end

    --Yields until only 'amount_left' of the NPCs are still alive
    local function d_yield_until_npcs_left( co, trigger_ent, npcs_spawned, amount_left )

        while( #npcs_spawned > ( amount_left or 0 ) && IsValid(trigger_ent) && trigger_ent.CancelMyCoroutinesCurtime < CurTime() ) do

            local i = 1

            while( i <= #npcs_spawned ) do

                if ( !IsValid(npcs_spawned[i]) ) then
                    table.remove(npcs_spawned, i)
                    continue
                end
                i = i + 1
            end

            coroutine.yield(continue_co(co, 0.03))

        end

    end

    D_DTrigs_Commands_Actions["Spawn NPCS"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( cmd_tbl.NPCS_Table == nil or #cmd_tbl.NPCS_Table <= 0 ) then
            return
        end

        for _, npc_data in ipairs( cmd_tbl.NPCS_Table ) do

            d_spawn_npc( npc_data, false )

        end


    end}

    D_DTrigs_Commands_Actions["Spawn Enemies"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( cmd_tbl.NPCS_Table == nil or #cmd_tbl.NPCS_Table <= 0 ) then
            return
        end

        local npcs_spawned = {}

        for _, npc_data in ipairs( cmd_tbl.NPCS_Table ) do

            local new_npc = d_spawn_npc( npc_data, true )

            if ( !IsValid(new_npc) ) then
                continue
            end

            npcs_spawned[#npcs_spawned + 1] = new_npc

        end

        if ( cmd_tbl.ShouldYield == true ) then

            d_yield_until_npcs_left( co, trigger_ent, npcs_spawned, cmd_tbl.YieldUntilAliveAmount )

        end


    end}

    D_DTrigs_Commands_Actions["Create Bosses"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( cmd_tbl.NPCS_Table == nil or #cmd_tbl.NPCS_Table <= 0 ) then
            return
        end

        local npcs_spawned = {}

        for _, npc_data in ipairs( cmd_tbl.NPCS_Table ) do

            local new_npc = d_spawn_npc( npc_data, true )

            if ( !IsValid(new_npc) ) then
                continue
            end

            local boss_name = npc_data.NPC_PrettyName

            if ( npc_data.custom_bossname != nil && string.Trim(npc_data.custom_bossname) != "" ) then
                boss_name = npc_data.custom_bossname
            end

            D_Timer_DTrigs( 0.15, 1, function() 
                net.Start("DRAGON_DTRIG_BOSSBARHEALTHAdd")
                net.WriteEntity(new_npc)
                net.WriteString(boss_name)
                net.Send(player.GetAll())
            end)

            npcs_spawned[#npcs_spawned + 1] = new_npc

        end

        if ( cmd_tbl.ShouldYield == true ) then

            d_yield_until_npcs_left( co, trigger_ent, npcs_spawned, cmd_tbl.YieldUntilAliveAmount )

        end


    end}

    --light funcs

    D_DTrigs_Commands_Actions["Create Light"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local light_data = {

            unique_id = ( 10000 + cmd_tbl.unique_id ),
            LightPosition = cmd_tbl.Pos,
            LightBrightness = cmd_tbl.LightBrightness,
            LightColor = cmd_tbl.LightColor,
            FadeOutSpeed = ( 1000 * cmd_tbl.FadeOutSpeed ),
            LightSize = cmd_tbl.LightSize

        }


        net.Start("DRAGON_DTRIG_CREATETRIGLIGHT")
        net.WriteEntity(trigger_ent)
        net.WriteTable(light_data)
        net.Send( player.GetAll() )

    end}

    D_DTrigs_Commands_Actions["Create Light On Entity"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        local light_data = {

            unique_id = ( 10000 + cmd_tbl.unique_id ),
            Ent = cmd_tbl.Entity_Data.ent,
            LightBrightness = cmd_tbl.LightBrightness,
            LightColor = cmd_tbl.LightColor,
            FadeOutSpeed = ( 1000 * cmd_tbl.FadeOutSpeed ),
            LightSize = cmd_tbl.LightSize

        }


        net.Start("DRAGON_DTRIG_CREATETRIGLIGHT")
        net.WriteEntity(trigger_ent)
        net.WriteTable(light_data)
        net.Send( player.GetAll() )

    end}


    D_DTrigs_Commands_Actions["Remove Light"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        net.Start("DRAGON_DTRIG_REMOVETRIGLIGHT")
        net.WriteInt( ( 10000 + cmd_tbl.unique_id), 32 )
        net.Send( player.GetAll() )

    end}

    D_DTrigs_Commands_Actions["Remove All Lights"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        net.Start("DRAGON_DTRIG_REMOVETRIGLIGHT_All")
        net.Send( player.GetAll() )

    end}

    D_DTrigs_Commands_Actions["Set Entity Position"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end

        local p = cmd_tbl.Entity_Data.ent

        p:SetPos( cmd_tbl.Pos )

    end}

    D_DTrigs_Commands_Actions["Set Entity Angle"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end
        local p = cmd_tbl.Entity_Data.ent

        p:SetAngles( cmd_tbl.Ang )
    end}

    D_DTrigs_Commands_Actions["Set Entity Color"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end
        local p = cmd_tbl.Entity_Data.ent

        p:SetColor( cmd_tbl.col )
    end}

    D_DTrigs_Commands_Actions["Set Entity Material"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end
        local p = cmd_tbl.Entity_Data.ent

        p:SetMaterial( cmd_tbl.material )
    end}

    D_DTrigs_Commands_Actions["Throw Players By Velocity"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            local ang = Angle( 0, p:EyeAngles().y, 0 )

            if ( cmd_tbl.use_anglezero == true ) then
                ang = Angle(0,0,0)
            end

            p:SetVelocity( ang:Forward() * cmd_tbl.vel_for + ang:Up() * cmd_tbl.vel_up + ang:Right() * cmd_tbl.vel_right)

        end

    end}

    D_DTrigs_Commands_Actions["Throw Entity By Velocity"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end
        local p = cmd_tbl.Entity_Data.ent


        local ang = p:GetAngles()

        if ( cmd_tbl.use_anglezero == true ) then
            ang = Angle(0,0,0)
        end

        p:GetPhysicsObject():SetVelocity( ang:Forward() * cmd_tbl.vel_for + ang:Up() * cmd_tbl.vel_up + ang:Right() * cmd_tbl.vel_right)



    end}

    D_DTrigs_Commands_Actions["Toggle Entity Collision"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end
        local p = cmd_tbl.Entity_Data.ent

        if ( cmd_tbl.collide == true ) then
            p:SetCollisionGroup(0)
            return
        end

        p:SetCollisionGroup(20)

    end}

    D_DTrigs_Commands_Actions["Toggle Entity Motion"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( !IsValid(cmd_tbl.Entity_Data.ent) ) then
            return
        end
        local p = cmd_tbl.Entity_Data.ent:GetPhysicsObject()

        if ( !IsValid(p) ) then
            return
        end

        p:EnableMotion(cmd_tbl.motion)

    end}

    D_DTrigs_Commands_Actions["Give Players Health"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            local val = math.Clamp( p:Health() + cmd_tbl.amount, -99999, p:GetMaxHealth() )

            if ( cmd_tbl.goabove_maxhealth == true ) then
                val = p:Health() + cmd_tbl.amount 
            end

            p:SetHealth( val )

        end

    end}

    D_DTrigs_Commands_Actions["Give Players Armor"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            local val = math.Clamp( p:Armor() + cmd_tbl.amount, -99999, p:GetMaxArmor() )

            if ( cmd_tbl.goabove_maxarmor == true ) then
                val = p:Armor() + cmd_tbl.amount
            end

            p:SetArmor( val )

        end

    end}

    D_DTrigs_Commands_Actions["Set Players Health"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:SetHealth( cmd_tbl.amount )

        end

    end}

    D_DTrigs_Commands_Actions["Set Players Armor"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:SetArmor( cmd_tbl.amount )

        end

    end}

    D_DTrigs_Commands_Actions["Set Players Max-Health"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:SetMaxHealth( cmd_tbl.amount )

        end

    end}

    D_DTrigs_Commands_Actions["Set Players Max-Armor"] = {execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) ) then
                continue
            end

            p:SetMaxArmor( cmd_tbl.amount )

        end

    end}



end

if CLIENT then
    
    net.Receive( "D_DTriggers_UpdateTriggerThirdPartyActive_CL", function()
    
        local ent = net.ReadEntity()
        local val = net.ReadBool()

        ent.D_DynamicTrigger_ThirdPartyActive = val
    
    end)
    
end



--Important extra commands below

function D_Dtrigs_CommandHasAction( cmd_name ) 

    if ( D_DTrigs_Commands_Actions[cmd_name] == nil ) then
        return false
    end

    return true
end


D_DTrigs_PlyRanksForCmd = {}
D_DTrigs_PlyRanksForCmd[1] = "Activator"
D_DTrigs_PlyRanksForCmd[2] = "Everyone"
D_DTrigs_PlyRanksForCmd[3] = "Admins and Clients"
D_DTrigs_PlyRanksForCmd[4] = "Only Clients"

D_DTrigs_PlyRanksForCmd_ToolTips = {}
D_DTrigs_PlyRanksForCmd_ToolTips["Activator"] = D_DTrigs_T("Игрок, который активировал триггер")
D_DTrigs_PlyRanksForCmd_ToolTips["Everyone"] = D_DTrigs_T("Все игроки, включая админов и хоста")
D_DTrigs_PlyRanksForCmd_ToolTips["Admins and Clients"] = D_DTrigs_T("Все админы и обычные игроки, кроме хоста сервера")
D_DTrigs_PlyRanksForCmd_ToolTips["Only Clients"] = D_DTrigs_T("Все, кто не админ и не хост")

--Gets the correct table of players for the command, for example if the command is set to 'Activator' it only gets the activator, 'Clients' gets clients excluding admins and host.
function D_Dtrigs_GetPlayersTableByCommandName( activator, plys_name )

    if ( plys_name == "Activator" ) then
        return { activator }
    end

    local dict_names = {}
    dict_names["Everyone"] = 1
    dict_names["Admins and Clients"] = 2
    dict_names["Only Clients"] = 3

    local plys_result = {}

    for _, ply in ipairs( player.GetHumans() ) do

        if ( ply:IsListenServerHost() && dict_names[plys_name] > 1 ) then
            continue
        end

        if ( (ply:IsAdmin() or ply:IsSuperAdmin()) && dict_names[plys_name] > 2 ) then
            continue
        end

        plys_result[#plys_result + 1] = ply

    end

    return plys_result

end