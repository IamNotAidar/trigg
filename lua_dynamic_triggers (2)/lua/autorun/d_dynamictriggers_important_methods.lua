

if SERVER then

    local function continue_co(co, delay)

        if ( !co ) then return end

        timer.Simple( delay, function()
        
            coroutine.resume(co)

        end)

    end

    --Command to unstuck the player

    concommand.Add( "dragonred_dynamictriggers_stopexecutions", function( ply, cmd, args)
    
        if ( ply:IsAdmin() == false ) then
            return
        end

        for _, ents in ents.Iterator() do

            if ( ents.D_DynamicTrigger_BranchesTable == nil ) then
                continue
            end

            ents.CancelMyCoroutinesCurtime = CurTime() + 1

        end
    
    end)

    --Clears third party deactivate

    concommand.Add( "dragonred_dynamictriggers_clearthirdparty_deactivates", function( ply, cmd, args)
    
        if ( ply:IsAdmin() == false ) then
            return
        end

        for _, ents in ents.Iterator() do

            if ( ents.D_DynamicTrigger_BranchesTable == nil ) then
                continue
            end

            ents.D_DynamicTrigger_ThirdPartyActive = true

        end
    
    end)

    --Clears debug view
    concommand.Add( "dragonred_dynamictriggers_cleardebugview", function( ply, cmd, args)
    
        ply:SetNWBool("D_DynamicTriggers_DrawDebug", false)

        ply.D_DTrigs_EditingEntity = nil

        net.Start("D_DTrigs_NulifyCEP")
        net.Send(ply)

        net.Start("D_Dtrigs_NulifyCurrentEditingTrigger")
        net.Send(ply)
    
    end)


    --This will be the MAIN function that will handle the execution of the commands branches on each entity 

    function D_Dtrigs_DragonExecuteDynamicCoroutine( ent, trigger_ent, branch_start_name, branches_tbl )

        local co = coroutine.create( function(co)

            local executing = true

            --print(ent)

            local loop_tbl = {
                b_name = branch_start_name,
                stop_loop = false,
                should_repeat = false,
                i = 1,
                skip_i_add = false
            }

            while( IsValid(trigger_ent) && executing == true && trigger_ent.CancelMyCoroutinesCurtime < CurTime() ) do

                --Has to be a table, like a class in C# to change the variables of it through the method parameter

                loop_tbl.stop_loop = false
                loop_tbl.should_repeat = false

                local brnch_tbl = D_ReturnBranchByName_UniversalSv( branches_tbl, loop_tbl.b_name )

                loop_tbl.i = 1

                while( IsValid(trigger_ent) && loop_tbl.i <= #brnch_tbl.Commands && trigger_ent.CancelMyCoroutinesCurtime < CurTime() ) do

                    local i = loop_tbl.i

                    loop_tbl.skip_i_add = false

                    local cmd_name = brnch_tbl.Commands[i].Name
                    local cmd_tbl = brnch_tbl.Commands[i]

                    if ( D_Dtrigs_CommandHasAction(cmd_name) == false ) then
                        loop_tbl.i = i + 1
                        --print( "command was non existant: "..cmd_name )
                        continue
                    end

                    --Executes the command and awaits for it to finish, would be the same of using an await on front of method in C#
                    D_DTrigs_Commands_Actions[cmd_name].execute( co, cmd_tbl, trigger_ent, ent, loop_tbl, branches_tbl )

                    --Breaks this loop, also for when changing to another branhc
                    if ( loop_tbl.stop_loop == true ) then
                        --print("loop broken")
                        break
                    end

                    if ( loop_tbl.skip_i_add == true ) then
                        continue
                    end

                    loop_tbl.i = i + 1

                    coroutine.yield(continue_co(co, 0.015))
                end

                --Repeat the loop, this is for when we change the branch to another through the commands
                if ( loop_tbl.should_repeat == true ) then
                    coroutine.yield(continue_co(co, 0.015))
                    --print("repeating")
                    loop_tbl.should_repeat = false
                    continue
                end

                --We got to the end of the branch and none of the commands made us change to a different branch, so end the execution of the loop.
                executing = false
                break

            end

            if ( IsValid(trigger_ent) && IsValid(ent) ) then
                trigger_ent:D_RemoveFromExecutingList(ent)
                --print("cleared executing")
            end

            --finishes here
        
        end)

        coroutine.resume(co,co)

    end

    --Extra methods


    --Players teleported to the same place must not end up inside each other.
    --
    --This used to turn on a no-collision rule for the teleported player ( SetCustomCollisionCheck + the ShouldCollide hook ) until nobody
    --was standing near them. That rule is ALSO checked by the bullet traces of firearms, so while it was on the player could not be hit
    --by guns and their own bullets went through other players ( melee worked, it does not use that check ), and where players stand close
    --together ( a spawn, a waiting room ) it never turned off.
    --Now nothing about collisions is changed at all: the player is moved to the nearest free spot instead.

    --The rule of older versions: it has to be gone, also when this file is loaded again while the server is running
    hook.Remove( "ShouldCollide", "Dragon_DTrig_SpawnProtectionShouldCollide" )

    D_Dtrigs_SpawnProtectionList = {}

    function D_DTRIG_IsInProtectionSpawnList(ply)
        return false
    end

    function D_DTrig_RemoveFromSpawnProtect(ply)
    end

    --Is there room for the player on 'pos': not inside the world/props and not on top of another player
    local function d_spot_is_free( ply, pos )

        local mins, maxs = ply:GetHull()

        local tr = util.TraceHull( { start = pos, endpos = pos, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID, filter = ply } )

        if ( tr.StartSolid or tr.Hit ) then
            return false
        end

        local min_dist = ( maxs.x - mins.x ) + 2

        for _, p in ipairs( player.GetAll() ) do

            if ( p == ply or !p:Alive() or p:GetObserverMode() != OBS_MODE_NONE ) then
                continue
            end

            local diff = p:GetPos() - pos

            if ( math.abs( diff.z ) < ( maxs.z - mins.z ) && ( diff.x * diff.x + diff.y * diff.y ) < ( min_dist * min_dist ) ) then
                return false
            end

        end

        return true

    end

    --Same name as before, the Teleport commands call it right after moving the player.
    --If another player is standing where the player was just put, the player is moved to the closest free spot around it.
    function D_DTrig_SpawnTPProtectionSync( ply )

        if ( !IsValid(ply) or !ply:IsPlayer() or !ply:Alive() ) then
            return
        end

        local origin = ply:GetPos()

        if ( d_spot_is_free( ply, origin ) ) then
            return
        end

        --Rings around the spot, one player wide each
        for ring = 1, 6 do

            local radius = 36 * ring
            local steps = 6 + ring * 4

            --Start every ring at a different angle so many players don't all pick the same candidate first
            local start_angle = math.random( 0, 359 )

            for step = 0, steps - 1 do

                local angle = math.rad( start_angle + step * ( 360 / steps ) )

                local candidate = origin + Vector( math.cos(angle) * radius, math.sin(angle) * radius, 0 )

                --Not hanging in the air over an edge
                local floor = util.TraceLine( { start = candidate + Vector( 0, 0, 8 ), endpos = candidate - Vector( 0, 0, 40 ), mask = MASK_PLAYERSOLID_BRUSHONLY } )

                if ( floor.Hit && d_spot_is_free( ply, candidate ) ) then
                    ply:SetPos( candidate )
                    return
                end

            end

        end

        --No free spot around: stays where it was put

    end


    --Setting match variables will have a different method from Save Variables
    function D_DTrig_SetMatchVariable( ent, variable_name, variable_value, add_method )

        if ( !IsValid(ent) ) then
            return
        end

        if ( ent.D_DTrig_MatchVariables == nil ) then
            ent.D_DTrig_MatchVariables = {}
        end

        if ( ent.D_DTrig_MatchVariables[variable_name] == nil ) then
            ent.D_DTrig_MatchVariables[variable_name] = 0
        end

        D_DTrigs_CustomVarAddMethods[(add_method or "Add")].execute(ent, variable_name, variable_value, ent.D_DTrig_MatchVariables)

    end


    --Save variable duplicator modifier
    duplicator.RegisterEntityModifier( "DRAGONRED_DTRIGS_SAVEVARIABLEDUPEMOD", function( ply, ent, data)
    
        ent.D_DTrig_SaveVariables = data.D_DTrig_SaveVariables
    
    end)


    --Save vars method

    function D_DTrig_SetSaveVariable( ent, variable_name, variable_value, add_method )
    
        if ( !IsValid(ent) ) then
            return
        end

        if ( ent.D_DTrig_SaveVariables == nil ) then
            ent.D_DTrig_SaveVariables = {}
        end

        if ( ent.D_DTrig_SaveVariables[variable_name] == nil ) then
            ent.D_DTrig_SaveVariables[variable_name] = 0
        end

        D_DTrigs_CustomVarAddMethods[(add_method or "Add")].execute(ent, variable_name, variable_value, ent.D_DTrig_SaveVariables)


        duplicator.StoreEntityModifier( ent, "DRAGONRED_DTRIGS_SAVEVARIABLEDUPEMOD", ent.D_DTrig_SaveVariables )

    end



    function D_DTrig_GetCustomVariable( ent, var_name )

        if ( !IsValid(ent) ) then
            return 0
        end

        if ( ent.D_DTrig_SaveVariables != nil  ) then

            if ( ent.D_DTrig_SaveVariables[var_name] != nil ) then

                return ent.D_DTrig_SaveVariables[var_name] 
            end

        end

        if ( ent.D_DTrig_MatchVariables == nil ) then
            return 0
        end

        if ( ent.D_DTrig_MatchVariables[var_name] == nil ) then
            return 0
        end

        return ent.D_DTrig_MatchVariables[var_name]

    end

    

end

--Shared Stuff down here

--Returns the correct branch tbl by name for command execution
function D_ReturnBranchByName_UniversalSv(brnch_tbl, name)

    for _, brnchs in ipairs( brnch_tbl ) do

        if ( brnchs.Name == name ) then
            return brnchs
        end

    end

    return nil

end

--Custom Variables methods, for Set Match Variable and Set Save Variable

D_DTrigs_CustomVarAddMethods = {}

D_DTrigs_CustomVarAddMethods["Add"] = { execute = function( ent, var_name, var_val, tbl )

    tbl[var_name] = tbl[var_name] + var_val

end}

D_DTrigs_CustomVarAddMethods["Set"] = { execute = function( ent, var_name, var_val, tbl )

    tbl[var_name] = var_val

end}

D_DTrigs_CustomVarAddMethods["Subtract"] = { execute = function( ent, var_name, var_val, tbl )

    tbl[var_name] = tbl[var_name] - var_val

end}

--That donation saved me so much 
D_DTrigs_CustomVarAddMethods["Random"] = { execute = function( ent, var_name, var_val, tbl )

    tbl[var_name] = math.random(0, var_val)
end}

--Conditional Branch methods, Comparing Methods.

D_DTrigs_ComparingMethods = {}

D_DTrigs_ComparingMethods["Equal To"] = { execute = function( variable, value)

    if ( variable == value ) then
        return true
    end

    return false

end}

D_DTrigs_ComparingMethods["Lower Than or Equal to"] = { execute = function( variable, value)

    if ( variable <= value ) then
        return true
    end

    return false

end}

D_DTrigs_ComparingMethods["Lower Than"] = { execute = function( variable, value)

    if ( variable < value ) then
        return true
    end

    return false

end}

D_DTrigs_ComparingMethods["Higher Than or Equal To"] = { execute = function( variable, value)

    if ( variable >= value ) then
        return true
    end

    return false

end}

D_DTrigs_ComparingMethods["Higher Than"] = { execute = function( variable, value)

    if ( variable > value ) then
        return true
    end

    return false

end}


---Main function to load all entities of Commands that uses entities of a list

function D_Dtrig_LoadCommandEntities( branches_tbl, ent )

    if ( branches_tbl == nil ) then return end

    if ( #branches_tbl <= 0 ) then
        return
    end

    for i = 1, #branches_tbl do

        if ( branches_tbl[i].Commands == nil or #branches_tbl[i].Commands <= 0 ) then
            continue
        end

        local cmd = branches_tbl[i].Commands

        for j = 1, #cmd do

            local var_item = cmd[j]

            if ( cmd[j].Entity_Data == nil ) then
                continue
            end

            local ent_data = cmd[j].Entity_Data

            if ( ent_data.is_self == true ) then

                cmd[j].Entity_Data.ent = ent
                cmd[j].Entity_Data.ent_class = ent:GetClass()
                cmd[j].Entity_Data.ent_model = ent:GetModel()
                cmd[j].Entity_Data.ent_pos = ent:GetPos()

                continue
            end

            for _, all in ents.Iterator() do

                if ( !IsValid(all) ) then
                    continue
                end

                if ( all == ent ) then
                    continue
                end

                if ( all:GetClass() != ent_data.ent_class ) then
                    continue
                end

                if ( all:GetModel() == ent_data.ent_model && all:GetPos():DistToSqr(ent_data.ent_pos) <= ( 25 * 25 ) ) then
                    cmd[j].Entity_Data.ent = all
                    cmd[j].Entity_Data.ent_class = all:GetClass()
                    cmd[j].Entity_Data.ent_model = all:GetModel()
                    cmd[j].Entity_Data.ent_pos = all:GetPos()
                    break
                end

                continue

            end


        end

    end

end