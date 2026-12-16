
--Extensions for Dragonred: Dynamic Triggers
--Shared helpers ( permissions, UTF-8, settings table ) and the extra commands:
--  Create An Explosion On Entity, Play URL Sound On Entity, Stop URL Sound By ID,
--  Set Players Model, Control Emitter
--This file loads after the command dictionaries ( commandtypesdatas / cmds_execution / commandseditpanel ), so it can add to them.


--///Shared helpers///--

--Same rule the tool guns use: who is allowed to create/edit triggers
function D_DTrigs_CanUseTools( ply )

    if ( !IsValid(ply) or !ply:IsPlayer() ) then
        return false
    end

    if ( GetConVar("dragon_dynamictriggers_onlyadminscanusetriggertools"):GetInt() >= 1 && ply:IsAdmin() == false ) then
        return false
    end

    return true

end

--Returns the whole UTF-8 character that starts at the byte 'index' and how many bytes it uses.
--Cyrillic letters are 2 bytes each, so everything that walks a text "letter by letter" has to use this.
function D_DTrigs_UTF8CharAt( str, index )

    local lead = string.byte( str, index )

    if ( lead == nil ) then
        return "", 1
    end

    local len = 1

    if ( lead >= 240 ) then
        len = 4
    elseif ( lead >= 224 ) then
        len = 3
    elseif ( lead >= 192 ) then
        len = 2
    end

    local last = index

    for i = index + 1, math.min( index + len - 1, #str ) do

        local b = string.byte( str, i )

        --not a continuation byte, the text is cut or broken, stop here
        if ( b < 128 or b > 191 ) then
            break
        end

        last = i

    end

    return string.sub( str, index, last ), ( last - index + 1 )

end

--string.lower only knows A-Z, this one also lowers the Cyrillic alphabet ( for the search bars )
function D_DTrigs_UTF8Lower( str )

    str = string.lower( tostring(str or "") )

    str = string.gsub( str, "\208([\129\144-\175])", function( c )

        local b = string.byte( c )

        --Ё
        if ( b == 129 ) then
            return "\209\145"
        end

        --А-П
        if ( b <= 159 ) then
            return "\208"..string.char( b + 32 )
        end

        --Р-Я
        return "\209"..string.char( b - 32 )

    end)

    return str

end

--Every setting of a trigger/interactable that both the server and the editor need to know about
function D_DTrigs_GetSettingsTable( ent )

    return {
        starting_branch = ent.D_DynamicTrigger_StartingBranch,
        players_that_can_trigger = ent.D_DynamicTrigger_PlayersWhoCanTrigger,
        players_can_with_noclip = ent.D_DynamicTrigger_PlayerTriggerOnNoclip,
        trigger_type = ent.D_DynamicTrigger_TriggerType,
        trigger_active = ent.D_DynamicTrigger_TriggerActive,
        whitelist = ent.D_DynamicTrigger_Whitelist,
        third_party_active = ent.D_DynamicTrigger_ThirdPartyActive
    }

end

--Only touches the values that are present, so the older messages that don't carry every setting don't wipe anything
function D_DTrigs_ApplySettingsTable( ent, sets )

    if ( !IsValid(ent) or !istable(sets) ) then
        return
    end

    if ( sets.starting_branch != nil ) then ent.D_DynamicTrigger_StartingBranch = sets.starting_branch end
    if ( sets.players_that_can_trigger != nil ) then ent.D_DynamicTrigger_PlayersWhoCanTrigger = sets.players_that_can_trigger end
    if ( sets.players_can_with_noclip != nil ) then ent.D_DynamicTrigger_PlayerTriggerOnNoclip = sets.players_can_with_noclip end
    if ( sets.trigger_type != nil ) then ent.D_DynamicTrigger_TriggerType = sets.trigger_type end
    if ( sets.trigger_active != nil ) then ent.D_DynamicTrigger_TriggerActive = sets.trigger_active end
    if ( sets.whitelist != nil ) then ent.D_DynamicTrigger_Whitelist = sets.whitelist end

    --Never sent by the editor, only by the server
    if ( CLIENT && sets.third_party_active != nil ) then ent.D_DynamicTrigger_ThirdPartyActive = sets.third_party_active end

end


--///Command type data///--

local function d_new_entity_data()
    return { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false }
end

--Adds a command to the list right after another command, so related commands stay together in the 'Add Command' grid
local function d_insert_command_type( after_name, new_tbl_func )

    local dict = D_DTrigs_CommandsTypes_TableCreationDictionary

    local new_name = new_tbl_func( nil, "Main" ).Name

    local insert_at = #dict + 1

    for index, cmds in ipairs( dict ) do

        local name = cmds.new_tbl( nil, "Main" ).Name

        --Already registered ( lua refresh )
        if ( name == new_name ) then
            return
        end

        if ( name == after_name ) then
            insert_at = index + 1
        end

    end

    table.insert( dict, insert_at, { new_tbl = new_tbl_func } )

end

d_insert_command_type( "Create An Explosion", function( trigger_ent, branch_name )

    local tbl = { Name = "Create An Explosion On Entity", Magnitude = 100, Entity_Data = d_new_entity_data() }

    return tbl

end)

--Sound_ID is what the 'Stop URL Sound By ID' command uses, Range is the hearing distance in units ( 0 = default game falloff )
d_insert_command_type( "Play URL Sound At Position", function( trigger_ent, branch_name )

    local tbl = { Name = "Play URL Sound On Entity", Sound_Link = "", Vol = 1, Sound_ID = "", Range = 1500, Entity_Data = d_new_entity_data() }

    return tbl

end)

d_insert_command_type( "Play URL Sound On Entity", function( trigger_ent, branch_name )

    local tbl = { Name = "Stop URL Sound By ID", Sound_ID = "", Stop_All = false }

    return tbl

end)

d_insert_command_type( "Set Players Max-Armor", function( trigger_ent, branch_name )

    local tbl = { Name = "Set Players Model", PlayersRanks = "Activator", Model = "models/player/kleiner.mdl", Restore = false }

    return tbl

end)

--DarkRP: Jobs = { { command = "the job's command", name = "the job's name" } }, with more than one job every player gets a random one of them.
--Teleport = after the job change ( which normally respawns the player on the job's spawn ) put them on Entity_Data.ent
d_insert_command_type( "Set Players Model", function( trigger_ent, branch_name )

    local tbl = { Name = "Set Players Job", PlayersRanks = "Activator", Jobs = {}, Force = true, Silent = false, Teleport = false, Entity_Data = d_new_entity_data() }

    return tbl

end)

--DarkRP: the job name that is shown on the player ( what the /job chat command changes ), Restore = back to the real name of their job
d_insert_command_type( "Set Players Job", function( trigger_ent, branch_name )

    local tbl = { Name = "Set Players Job Title", PlayersRanks = "Activator", Job_Title = "", Restore = false }

    return tbl

end)

--Effect = "" / Delay = 0 / Scale = 0 mean 'leave it how the emitter already is'
d_insert_command_type( "Toggle Entity Motion", function( trigger_ent, branch_name )

    local tbl = { Name = "Control Emitter", Action = "Turn On", Effect = "", Effect_Name = "Don't Change", Delay = 0, Scale = 0, Entity_Data = d_new_entity_data() }

    return tbl

end)


--///Tool tips for the 'Add Command' grid///--

D_Dtrigs_CommandsToolTip["Create An Explosion On Entity"] = D_DTrigs_T("Как «Создать взрыв», но на энтити ( например, на пропе ), там, где он сейчас находится.")

D_Dtrigs_CommandsToolTip["Play URL Sound On Entity"] = D_DTrigs_T("Проигрывает 3D URL-звук, привязанный к энтити ( например, к пропу ) и следующий за ним. Свои ID, громкость и дальность слышимости.")

D_Dtrigs_CommandsToolTip["Stop URL Sound By ID"] = D_DTrigs_T("Останавливает URL-звук, запущенный командами «URL-звук в точке» или «URL-звук на энтити», по заданному ему ID.")

D_Dtrigs_CommandsToolTip["Set Players Model"] = D_DTrigs_T("Мгновенно меняет модель игроков без респавна. Может вернуть прежнюю модель.")

D_Dtrigs_CommandsToolTip["Set Players Job"] = D_DTrigs_T("DarkRP: выдаёт игрокам профессию из выбранного вами списка. После смены может телепортировать игрока к энтити.")

D_Dtrigs_CommandsToolTip["Set Players Job Title"] = D_DTrigs_T("DarkRP: меняет название профессии, которое показывается у игрока ( как команда /job ), сама профессия остаётся прежней.")

D_Dtrigs_CommandsToolTip["Control Emitter"] = D_DTrigs_T("Заставляет любой энтити ( например проп ) испускать эффект: искры, дым и т.д. Также включает, выключает и настраивает излучатель из инструмента Emitter.")


if SERVER then

    --///Sound Emitter limit///--

    --The Sound Emitter tool is not part of this addon, tools count their entities through the sandbox limit system,
    --so the limit is lifted there: any limit whose name has both 'sound' and 'emit' in it ( soundemitters, wire_soundemitters... )
    local unlimited_sound_emitters = CreateConVar( "dragon_dynamictriggers_unlimited_soundemitters", "1", { FCVAR_ARCHIVE, FCVAR_NOTIFY }, D_DTrigs_T("1 - снять лимит количества энтити Sound Emitter ( лимит sbox_max ), 0 - вернуть обычный лимит.") )

    hook.Add( "PlayerCheckLimit", "DRAGON_DTRIGS_UnlimitedSoundEmitters", function( ply, limit_name, current, default_max )

        if ( unlimited_sound_emitters:GetInt() <= 0 ) then
            return
        end

        local name = string.lower( tostring(limit_name) )

        if ( string.find( name, "sound", 1, true ) && string.find( name, "emit", 1, true ) ) then
            return true
        end

    end)


    --///Players Model///--

    function D_DTrigs_SetPlayerModel( ply, mdl )

        if ( !IsValid(ply) or !ply:IsPlayer() ) then
            return false
        end

        --Changing the model of a dead player makes some gamemodes rebuild their corpse
        if ( ply:Alive() == false ) then
            return false
        end

        mdl = string.Trim( tostring(mdl or "") )

        if ( mdl == "" ) then
            return false
        end

        --Remember the model they had before our first change, for the restore option
        if ( ply.D_DTrigs_OriginalModel == nil ) then
            ply.D_DTrigs_OriginalModel = ply:GetModel()
        end

        util.PrecacheModel( mdl )

        ply:SetModel( mdl )
        ply:SetupHands()

        return true

    end

    function D_DTrigs_RestorePlayerModel( ply )

        if ( !IsValid(ply) or !ply:IsPlayer() ) then
            return false
        end

        if ( ply.D_DTrigs_OriginalModel == nil or ply:Alive() == false ) then
            return false
        end

        ply:SetModel( ply.D_DTrigs_OriginalModel )
        ply:SetupHands()

        ply.D_DTrigs_OriginalModel = nil

        return true

    end

    --The gamemode gives the player their normal model again on spawn, so there is nothing left to restore
    hook.Add( "PlayerSpawn", "DRAGON_DTRIGS_ForgetOriginalModel", function( ply )
        ply.D_DTrigs_OriginalModel = nil
    end)

    D_DTrigs_Commands_Actions["Set Players Model"] = { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( cmd_tbl.Restore == true ) then
                D_DTrigs_RestorePlayerModel( p )
                continue
            end

            D_DTrigs_SetPlayerModel( p, cmd_tbl.Model )

        end

    end}

    --The 'Apply Right Now' button of the Set Players Model editor
    util.AddNetworkString( "D_DTrigs_SetPlayerModelNow" )

    net.Receive( "D_DTrigs_SetPlayerModelNow", function( len, sender )

        local target = net.ReadEntity()
        local mdl = net.ReadString()
        local restore = net.ReadBool()

        --Directly changing somebody else's model is an admin action, no matter how the tools convar is set
        if ( !D_DTrigs_CanUseTools( sender ) or sender:IsAdmin() == false ) then
            return
        end

        if ( !IsValid(target) or !target:IsPlayer() ) then
            return
        end

        local done = false

        if ( restore == true ) then
            done = D_DTrigs_RestorePlayerModel( target )
        else
            done = D_DTrigs_SetPlayerModel( target, mdl )
        end

        if ( done ) then
            sender:PrintMessage( HUD_PRINTTALK, D_DTrigs_T("Модель выдана игроку ")..target:Nick().."." )
        else
            sender:PrintMessage( HUD_PRINTTALK, D_DTrigs_T("Не удалось выдать модель игроку ")..target:Nick()..D_DTrigs_T(" ( он мёртв, путь к модели пуст или нечего восстанавливать ).") )
        end

    end)


    --///Explosion on Entity///--

    D_DTrigs_Commands_Actions["Create An Explosion On Entity"] = { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local target = cmd_tbl.Entity_Data.ent

        if ( !IsValid(target) ) then
            return
        end

        local exp = ents.Create( "env_explosion" )

        if ( !IsValid(exp) ) then
            return
        end

        --The origin of a prop is often at its feet or on a corner, the center looks right for every model
        exp:SetPos( target:WorldSpaceCenter() )
        exp:Spawn()
        exp:Activate()

        exp:SetKeyValue( "iMagnitude", cmd_tbl.Magnitude )
        exp:Fire( "Explode", 0, 0 )

    end}


    --///URL Sounds///--

    D_DTrigs_Commands_Actions["Play URL Sound On Entity"] = { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local target = cmd_tbl.Entity_Data.ent

        if ( !IsValid(target) ) then
            return
        end

        --From s_ambiencesound.lua
        D_DTrigs_URLSound3D_Play( cmd_tbl.Sound_ID, cmd_tbl.Sound_Link, cmd_tbl.Vol, cmd_tbl.Range, target:WorldSpaceCenter(), target )

    end}

    D_DTrigs_Commands_Actions["Stop URL Sound By ID"] = { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        --From s_ambiencesound.lua
        if ( cmd_tbl.Stop_All == true ) then
            D_DTrigs_URLSound3D_StopAll()
            return
        end

        D_DTrigs_URLSound3D_Stop( cmd_tbl.Sound_ID )

    end}


    --///Emitters///--

    --The effects of the sandbox Emitter tool ( sparks, smoke... ): [name] = { print, material, func( ent, pos, angle, scale ) }
    local function d_emitter_effect( name )

        if ( !isstring(name) or name == "" ) then
            return nil
        end

        --GetForEdit does not copy the whole list every time
        return ( list.GetForEdit or list.Get )( "EffectType" )[name]

    end

    --A command that does nothing without saying why is impossible to set up.
    --The admin that is testing the trigger gets the reason in the chat, normal players never see these.
    local function d_tell_editor( activator, msg )

        if ( !IsValid(activator) or !activator:IsPlayer() or !activator:IsAdmin() or !D_DTrigs_CanUseTools( activator ) ) then
            return
        end

        --A looping branch would fill the chat
        if ( ( activator.D_DTrigs_NextEditorTell or 0 ) > CurTime() ) then
            return
        end

        activator.D_DTrigs_NextEditorTell = CurTime() + 3

        activator:ChatPrint( D_DTrigs_T("[Триггеры] ")..msg )

    end

    --Any entity that is not an Emitter of the tool ( a prop for example ) can emit too, the command makes it an emitter of its own:
    --[entity] = { effect, delay, scale, next }, only the ones that are turned on are in here
    local own_emitters = {}

    hook.Add( "Think", "DRAGON_DTRIGS_OwnEmitters", function()

        if ( next( own_emitters ) == nil ) then
            return
        end

        local now = CurTime()

        for ent, state in pairs( own_emitters ) do

            if ( !IsValid(ent) ) then
                own_emitters[ent] = nil
                continue
            end

            if ( state.next > now ) then
                continue
            end

            state.next = now + state.delay

            local effect = d_emitter_effect( state.effect )

            if ( effect == nil ) then
                continue
            end

            --The same call the Emitter of the tool makes, from the middle of the entity towards where it is facing
            local worked = pcall( effect.func, ent, ent:WorldSpaceCenter(), ent:GetAngles(), state.scale )

            --An effect that errors would do it on every emission
            if ( !worked ) then
                own_emitters[ent] = nil
            end

        end

    end)

    D_DTrigs_Commands_Actions["Control Emitter"] = { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local emitter = cmd_tbl.Entity_Data.ent

        if ( !IsValid(emitter) ) then
            d_tell_editor( activator, D_DTrigs_T("Управление излучателем: энтити не выбран или уже удалён, команда пропущена.") )
            return
        end

        local new_effect = nil

        if ( isstring(cmd_tbl.Effect) && cmd_tbl.Effect != "" ) then

            if ( d_emitter_effect( cmd_tbl.Effect ) != nil ) then
                new_effect = cmd_tbl.Effect
            else
                d_tell_editor( activator, D_DTrigs_T("Управление излучателем: эффекта «")..cmd_tbl.Effect..D_DTrigs_T("» нет на сервере, эффект не изменён.") )
            end

        end

        local new_delay = tonumber(cmd_tbl.Delay) or 0
        local new_scale = tonumber(cmd_tbl.Scale) or 0

        --The Emitter of the Emitter tool: it emits by itself, we only change its settings
        if ( emitter:GetClass() == "gmod_emitter" ) then

            if ( new_effect != nil ) then
                emitter:SetEffect( new_effect )
            end

            if ( new_delay > 0 ) then
                emitter:SetDelay( math.Clamp( new_delay, 0.05, 20 ) )
            end

            if ( new_scale > 0 ) then
                emitter:SetScale( math.Clamp( new_scale, 0.01, 6 ) )
            end

            --An Emitter that lost its settings ( brought back by a save or permanent props system ) would be on and emit nothing
            if ( d_emitter_effect( emitter:GetEffect() ) == nil ) then

                emitter:SetEffect( "sparks" )

                if ( emitter:GetDelay() <= 0 ) then emitter:SetDelay( 1 ) end
                if ( emitter:GetScale() <= 0 ) then emitter:SetScale( 1 ) end

            end

            if ( cmd_tbl.Action == "Turn On" ) then
                emitter:SetOn( true )
            elseif ( cmd_tbl.Action == "Turn Off" ) then
                emitter:SetOn( false )
            elseif ( cmd_tbl.Action == "Toggle" ) then
                emitter:SetOn( !emitter:GetOn() )
            end

            return
        end

        --Any other entity: we do the emitting ourselves

        local state = emitter.D_DTrigs_OwnEmitter

        if ( state == nil ) then
            state = { effect = "sparks", delay = 1, scale = 1, next = 0 }
            emitter.D_DTrigs_OwnEmitter = state
        end

        if ( new_effect != nil ) then
            state.effect = new_effect
        end

        if ( new_delay > 0 ) then
            state.delay = math.Clamp( new_delay, 0.05, 20 )
        end

        if ( new_scale > 0 ) then
            state.scale = math.Clamp( new_scale, 0.01, 6 )
        end

        if ( d_emitter_effect( state.effect ) == nil ) then
            d_tell_editor( activator, D_DTrigs_T("Управление излучателем: на сервере нет списка эффектов инструмента Emitter, излучать нечего.") )
            return
        end

        if ( cmd_tbl.Action == "Turn On" ) then
            own_emitters[emitter] = state
        elseif ( cmd_tbl.Action == "Turn Off" ) then
            own_emitters[emitter] = nil
        elseif ( cmd_tbl.Action == "Toggle" ) then

            if ( own_emitters[emitter] != nil ) then
                own_emitters[emitter] = nil
            else
                own_emitters[emitter] = state
            end

        end

    end}


    --///DarkRP jobs///--

    --A job is saved by its command ( the unique id DarkRP gives every job ) and by its name, returns the team index of the job or nil
    local function d_find_job( job )

        if ( !istable(job) or RPExtraTeams == nil ) then
            return nil
        end

        if ( isstring(job.command) && job.command != "" ) then

            for index, data in pairs( RPExtraTeams ) do

                if ( data.command == job.command ) then
                    return index
                end

            end

        end

        --The command of the job was changed in the jobs file, the name is the next best thing
        for index, data in pairs( RPExtraTeams ) do

            if ( data.name == job.name ) then
                return index
            end

        end

        return nil

    end

    --Changing job normally kills the player and spawns them on the spawn point of the new job,
    --so the teleport of 'Set Players Job' can only happen after they are alive again
    local function d_job_teleport( ply )

        local pending = ply.D_DTrigs_JobTeleport

        if ( pending == nil ) then
            return
        end

        ply.D_DTrigs_JobTeleport = nil

        if ( pending.expire < CurTime() or !IsValid(pending.ent) or !ply:Alive() ) then
            return
        end

        ply:SetPos( pending.ent:GetPos() )
        ply:SetEyeAngles( Angle( 0, pending.ent:GetAngles().y, 0 ) )

        --Prevents players from getting stuck inside each other, from d_dynamictriggers_important_methods.lua
        D_DTrig_SpawnTPProtectionSync( ply )

    end

    hook.Add( "PlayerSpawn", "DRAGON_DTRIGS_TeleportAfterJobChange", function( ply )

        if ( ply.D_DTrigs_JobTeleport == nil ) then
            return
        end

        --One tick later, after the gamemode has put the player on the spawn point
        timer.Simple( 0, function()

            if ( IsValid(ply) ) then
                d_job_teleport( ply )
            end

        end)

    end)

    D_DTrigs_Commands_Actions["Set Players Job"] = { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        if ( RPExtraTeams == nil ) then
            d_tell_editor( activator, D_DTrigs_T("Задать профессию: на сервере не запущен DarkRP, команда пропущена.") )
            return
        end

        local jobs = {}

        for _, job in ipairs( cmd_tbl.Jobs or {} ) do

            local index = d_find_job( job )

            if ( index != nil ) then
                jobs[#jobs + 1] = index
            end

        end

        if ( #jobs <= 0 ) then
            d_tell_editor( activator, D_DTrigs_T("Задать профессию: в команде не выбрано ни одной профессии, которая есть на сервере.") )
            return
        end

        local destination = cmd_tbl.Entity_Data.ent

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) or !p:IsPlayer() or p.changeTeam == nil ) then
                continue
            end

            --With several jobs in the list everybody gets a random one of them, but never the job they already have
            local choices = {}

            for _, index in ipairs( jobs ) do

                if ( index != p:Team() ) then
                    choices[#choices + 1] = index
                end

            end

            if ( #choices <= 0 ) then
                continue
            end

            --Force skips the limits of the job ( max players, votes, customCheck, cooldown ), Silent hides the DarkRP notifications
            local changed = p:changeTeam( choices[math.random( #choices )], cmd_tbl.Force == true, cmd_tbl.Silent == true )

            if ( changed == false ) then
                d_tell_editor( activator, D_DTrigs_T("Задать профессию: DarkRP не дал сменить профессию игроку ")..p:Nick()..D_DTrigs_T(" ( ограничения профессии ). Включите «Игнорировать ограничения».") )
                continue
            end

            if ( cmd_tbl.Teleport == true && IsValid(destination) ) then

                p.D_DTrigs_JobTeleport = { ent = destination, expire = CurTime() + 30 }

                --When DarkRP is set to not respawn on job change ( or already respawned them ) there is no spawn to wait for
                timer.Simple( 0.1, function()

                    if ( IsValid(p) && p:Alive() ) then
                        d_job_teleport( p )
                    end

                end)

            end

        end

    end}

    D_DTrigs_Commands_Actions["Set Players Job Title"] = { execute = function( co, cmd_tbl, trigger_ent, activator, loop_tbl, brnch_tbl )

        local title = string.Trim( tostring( cmd_tbl.Job_Title or "" ) )

        local plys_tbl = D_Dtrigs_GetPlayersTableByCommandName( activator, cmd_tbl.PlayersRanks )

        for _, p in ipairs( plys_tbl ) do

            if ( !IsValid(p) or !p:IsPlayer() ) then
                continue
            end

            if ( p.updateJob == nil ) then
                d_tell_editor( activator, D_DTrigs_T("Задать название профессии: на сервере не запущен DarkRP, команда пропущена.") )
                return
            end

            --Back to the real name of the job they are on
            if ( cmd_tbl.Restore == true or title == "" ) then
                p:updateJob( team.GetName( p:Team() ) )
                continue
            end

            p:updateJob( title )

        end

    end}

end


if !CLIENT then return end

--///Editor panels///--

local function d_explanation( scroll, explain_txt, height )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, height, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

end

--A label + a single line text entry, same looks as the other text entries of the editor
local function d_text_entry( scroll, lbl_txt, start_value, tip_title, tip_desc, on_change )

    local lbl = D_DTrigs_CentralizedLbl( scroll, lbl_txt, 10, 10, 100, 35, Color( 240, 240, 240 ) )

    lbl:DockMargin(5,5,5,5)
    lbl:Dock(TOP)

    function lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, tip_title, tip_desc, Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end

    end

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    local entry = vgui.Create( "DTextEntry", background_txt )
    entry:DockMargin(5,5,5,5)
    entry:Dock( FILL )
    entry:SetMultiline(false)
    entry:SetUpdateOnType(true)

    entry:SetFont( "TargetID")
    entry:SetValue( start_value or "" )

    entry:SetTextColor(Color(20, 240, 200) )

    entry:SetCursorColor(Color(205,0,0,255))

    entry:SetPaintBackground(false)

    function entry:OnValueChange(txt)
        on_change(txt)
    end

    return entry

end

--A label + my numeric raiser for a seconds/amount value that can have decimals
local function d_decimal_raiser( scroll, lbl_txt, cmd_tbl, key, min, max, step, tip_title, tip_desc )

    local lbl = D_DTrigs_CentralizedLbl( scroll, lbl_txt, 10, 10, 100, 35, Color( 250, 230, 20 ) )

    lbl:DockMargin(5,5,5,5)
    lbl:Dock(TOP)

    function lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, tip_title, tip_desc, Color( 150, 20, 230 ), Color( 160, 120, 240 ), true, 20 )
        end

    end

    local raiser = D_Dtrig_NumericRaiser( scroll, cmd_tbl[key], 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local raiser_txt = raiser:D_GetTextEntry()

    function raiser:D_OnValChanged(val)
        val = val or 0
        cmd_tbl[key] = math.Clamp( val, min, max )
    end

    function raiser:D_PlusClick()
        cmd_tbl[key] = math.Clamp( math.Round( cmd_tbl[key] + step, 2 ), min, max )
        raiser_txt:SetValue(cmd_tbl[key])
    end

    function raiser:D_MinusClick()
        cmd_tbl[key] = math.Clamp( math.Round( cmd_tbl[key] - step, 2 ), min, max )
        raiser_txt:SetValue(cmd_tbl[key])
    end

    raiser:DockMargin(5,5,5,5)
    raiser:Dock(TOP)

    return raiser

end

--How long the screen takes to fade out and back in, for both Teleport commands
function D_Dtrig_RenderFadeTimes( panel, scroll, cmd_tbl )

    --Commands saved before these settings existed
    if ( cmd_tbl.FadeOutTime == nil ) then cmd_tbl.FadeOutTime = 1.3 end
    if ( cmd_tbl.FadeInTime == nil ) then cmd_tbl.FadeInTime = 1.3 end

    d_decimal_raiser( scroll, D_DTrigs_T("Затемнение, секунд: "), cmd_tbl, "FadeOutTime", 0, 600, 0.1, D_DTrigs_T("Длительность затемнения"), D_DTrigs_T("За сколько секунд экран полностью потемнеет перед телепортом. Работает, только если включено «Затемнять экран». 0 - мгновенно.") )

    d_decimal_raiser( scroll, D_DTrigs_T("Возврат экрана, секунд: "), cmd_tbl, "FadeInTime", 0, 600, 0.1, D_DTrigs_T("Длительность возврата экрана"), D_DTrigs_T("За сколько секунд экран вернётся из чёрного после телепорта. Работает, только если включено «Затемнять экран».") )

end

--ID and hearing distance of the 3D URL Sounds, the volume is on the URL Sound tester above it
function D_Dtrig_RenderURLSound3DSettings( panel, scroll, cmd_tbl )

    --Commands saved before these settings existed
    if ( cmd_tbl.Sound_ID == nil ) then cmd_tbl.Sound_ID = "" end
    if ( cmd_tbl.Range == nil ) then cmd_tbl.Range = 0 end

    d_text_entry( scroll, D_DTrigs_T("ID звука ( нажмите ниже для ввода ): "), cmd_tbl.Sound_ID, D_DTrigs_T("ID звука"), D_DTrigs_T("Любое имя или число. По нему команда «Остановить URL-звук по ID» останавливает именно этот звук. Новый звук с тем же ID заменяет играющий. Можно не заполнять, если останавливать звук не нужно."), function(txt)
        cmd_tbl.Sound_ID = string.Trim(txt)
    end)

    local range_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Дальность слышимости: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    range_lbl:DockMargin(5,5,5,5)
    range_lbl:Dock(TOP)

    function range_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Дальность слышимости"), D_DTrigs_T("Как далеко слышен звук, в юнитах ( рост игрока - около 72 ). Рядом с источником громкость полная, к этой дистанции звук затихает до нуля. Ползунок громкости больше не влияет на дальность. 0 - стандартное затухание игры, как раньше."), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end

    end

    local range_s = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Дистанция: "), cmd_tbl.Range, 0, 10000, 0, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local range_slider = range_s:D_GetNumSlider()

    function range_slider:OnValueChanged(val)
        cmd_tbl.Range = math.Clamp( math.Round( val or 0 ), 0, 10000 )
    end

    range_s:DockMargin(5,5,5,5)
    range_s:Dock(TOP)

end


D_DTriggers_Command_EditPanel["Create An Explosion On Entity"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    d_explanation( scroll, D_DTrigs_T("Создаёт взрыв на выбранном энтити ( например, на пропе ), там, где он находится в момент выполнения, с силой, выбранной ползунком ниже."), 90 )

    local mag_num = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Сила: "), cmd_tbl.Magnitude, 1, 300, 0, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local mag_num_slider = mag_num:D_GetNumSlider()

    function mag_num_slider:OnValueChanged(val)
        cmd_tbl.Magnitude = math.Round(val)
    end

    mag_num:DockMargin(5,5,5,5)
    mag_num:Dock(TOP)

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Play URL Sound On Entity"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    d_explanation( scroll, D_DTrigs_T("Проигрывает 3D-звук по URL-ссылке на энтити ( например, на пропе ). Звук следует за энтити и сам прекращается, если энтити удалён. Задайте ID, чтобы останавливать его командой «Остановить URL-звук по ID»."), 120 )

    D_Dtrig_RenderURLSoundTester( panel, scroll, cmd_tbl )

    D_Dtrig_RenderURLSound3DSettings( panel, scroll, cmd_tbl )

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Stop URL Sound By ID"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    d_explanation( scroll, D_DTrigs_T("Останавливает URL-звук для всех по его ID. Работает для звуков и «URL-звук в точке», и «URL-звук на энтити»: ID у них общие."), 100 )

    d_text_entry( scroll, D_DTrigs_T("ID звука для остановки ( нажмите ниже ): "), cmd_tbl.Sound_ID, D_DTrigs_T("ID звука"), D_DTrigs_T("Тот же ID, что вы указали в команде запуска звука."), function(txt)
        cmd_tbl.Sound_ID = string.Trim(txt)
    end)

    local stop_all = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Stop_All, D_DTrigs_T("Остановить все URL-звуки: "), 1, 1, 550, 50, Color(230, 120, 10) )

    function stop_all:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Остановить все"), D_DTrigs_T("ID игнорируется: останавливаются все играющие URL-звуки в точках и на энтити, включая запущенные без ID. Фоновый URL-звук не затрагивается."), Color( 230, 120, 10 ), Color( 160, 120, 240 ), true, 20 )
        end

    end

    function stop_all:D_OnValChanged(val)
        cmd_tbl.Stop_All = val
    end

    stop_all:DockMargin(5,5,5,5)
    stop_all:Dock(TOP)

end}

D_DTriggers_Command_EditPanel["Set Players Model"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    d_explanation( scroll, D_DTrigs_T("Мгновенно меняет модель выбранных игроков, респавн не нужен. Модель держится до респавна или пока эта команда не выполнится снова с включённым восстановлением."), 100 )

    --Preview

    local preview_back = vgui.Create( "DPanel", scroll )
    preview_back:SetHeight( ScrH() * 260/1080 )

    function preview_back:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 15, 15, 15, 255) )
    end

    preview_back:DockMargin(5,5,5,5)
    preview_back:Dock(TOP)

    local preview = vgui.Create( "DModelPanel", preview_back )
    preview:Dock(FILL)
    preview:SetFOV(45)
    preview:SetCamPos( Vector( 75, 0, 50 ) )
    preview:SetLookAt( Vector( 0, 0, 36 ) )

    local previewing = ""

    local function update_preview()

        local mdl = string.Trim( cmd_tbl.Model or "" )

        if ( mdl == previewing ) then
            return
        end

        --Don't try to draw half written paths
        if ( string.EndsWith( string.lower(mdl), ".mdl" ) == false or file.Exists( mdl, "GAME" ) == false ) then
            return
        end

        previewing = mdl

        preview:SetModel( mdl )

    end

    update_preview()

    --Model path

    local mdl_entry = d_text_entry( scroll, D_DTrigs_T("Путь к модели ( нажмите ниже для ввода ): "), cmd_tbl.Model, D_DTrigs_T("Путь к модели"), D_DTrigs_T("Путь к выдаваемой модели, например: models/player/kleiner.mdl . Подойдёт любая модель, которая есть на сервере; список ниже впишет путь за вас."), function(txt)
        cmd_tbl.Model = string.Trim(txt)
        update_preview()
    end)

    local mdl_picker = D_DTrigs_CustomComboBox( scroll, D_DTrigs_T("Выбрать из моделей игроков сервера"), "", 1, 1, 200, 40, Color( 10, 240, 200 ), 400, true )

    local names = {}

    for name, mdl in pairs( player_manager.AllValidModels() ) do
        names[#names + 1] = name
    end

    table.sort( names )

    for _, name in ipairs( names ) do
        mdl_picker:D_AddChoice( name, player_manager.AllValidModels()[name] )
    end

    function mdl_picker:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Model = choice_value
        mdl_entry:SetText( choice_value )
        update_preview()
    end

    function mdl_picker:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Список моделей игроков"), D_DTrigs_T("Все модели игроков, зарегистрированные на сервере, с поиском. Выбранная модель вписывается в поле выше."), Color( 120, 20, 190 ), Color( 200, 10, 240 ) , true, 20)
        end

    end

    mdl_picker:DockMargin(5,5,5,5)
    mdl_picker:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

    local restore = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Restore, D_DTrigs_T("Вернуть прежнюю модель: "), 1, 1, 550, 50, Color(10, 210, 160) )

    function restore:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Восстановление модели"), D_DTrigs_T("Вместо выдачи модели возвращает игрокам ту, что была у них до изменения этой командой. Не действует на игроков, чью модель не меняли."), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20 )
        end

    end

    function restore:D_OnValChanged(val)
        cmd_tbl.Restore = val
    end

    restore:DockMargin(5,5,5,5)
    restore:Dock(TOP)

    --Apply right now, without any trigger

    local now_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выдать прямо сейчас ( без триггера ): "), 10, 10, 100, 35, Color( 255, 191, 30 ) )

    now_lbl:DockMargin(5,15,5,5)
    now_lbl:Dock(TOP)

    local target_ply = nil

    local ply_picker = D_DTrigs_CustomComboBox( scroll, D_DTrigs_T("Выберите игрока"), "", 1, 1, 200, 40, Color( 255, 191, 30 ), 400, true )

    for _, ply in ipairs( player.GetAll() ) do
        ply_picker:D_AddChoice( ply:Nick(), ply )
    end

    function ply_picker:D_OnChoiceSelected( choice_name, choice_value )
        target_ply = choice_value
    end

    ply_picker:DockMargin(5,5,5,5)
    ply_picker:Dock(TOP)

    local apply_now = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выдать выбранному игроку сейчас"), 100, 190, 400, 40, function()

        if ( !IsValid(target_ply) ) then
            chat.AddText( Color( 230, 20, 10 ), D_DTrigs_T("Сначала выберите игрока.") )
            return
        end

        net.Start("D_DTrigs_SetPlayerModelNow")
        net.WriteEntity( target_ply )
        net.WriteString( cmd_tbl.Model or "" )
        net.WriteBool( cmd_tbl.Restore == true )
        net.SendToServer()

    end, Color( 20, 20, 20, 255), Color( 255, 191, 30 ))

    apply_now:DockMargin(5,5,5,5)
    apply_now:Dock(TOP)

    function apply_now:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выдать прямо сейчас"), D_DTrigs_T("Сразу выдаёт модель выбранному игроку ( или возвращает прежнюю, если включено восстановление ), никому не нужно входить в триггер. Только для админов."), Color( 225, 240, 20 ), Color( 255, 191, 30 ) , true, 20)
        end

    end

end}

D_DTriggers_Command_EditPanel["Control Emitter"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    d_explanation( scroll, D_DTrigs_T("Заставляет выбранный энтити испускать эффект ( искры, дым и другие эффекты инструмента Emitter ). Можно выбрать любой энтити, например проп: эффект пойдёт из его центра в ту сторону, куда он повёрнут. Можно выбрать и излучатель, поставленный инструментом Emitter, тогда команда включает, выключает и настраивает его. Если эффект не выбран, а своего у энтити нет, будут искры раз в секунду."), 120 )

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

    --On / Off / Toggle

    local action_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Что сделать с излучателем: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    action_lbl:DockMargin(5,5,5,5)
    action_lbl:Dock(TOP)

    local action = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Action, cmd_tbl.Action, 1, 1, 200, 40, Color( 10, 240, 10 ), 200 )

    action:D_AddChoice( "Turn On", "Turn On", D_DTrigs_T("Энтити начинает испускать эффект.") )
    action:D_AddChoice( "Turn Off", "Turn Off", D_DTrigs_T("Энтити перестаёт испускать эффект.") )
    action:D_AddChoice( "Toggle", "Toggle", D_DTrigs_T("Включает, если выключен, и выключает, если включён.") )
    action:D_AddChoice( "Leave As It Is", "Leave As It Is", D_DTrigs_T("Не переключает, только применяет изменения эффекта/задержки/размера ниже.") )

    function action:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Action = choice_value
    end

    action:DockMargin(5,5,5,5)
    action:Dock(TOP)

    --Effect

    local effect_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Сменить эффект на: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    effect_lbl:DockMargin(5,5,5,5)
    effect_lbl:Dock(TOP)

    local effect = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Effect_Name or "Don't Change", cmd_tbl.Effect, 1, 1, 200, 40, Color( 200, 20, 140 ), 400, true )

    effect:D_AddChoice( "Don't Change", "", D_DTrigs_T("Оставляет эффект, который уже задан. Если ещё никакой не задан, будут искры.") )

    --The same list the Emitter tool shows
    for effect_id, effect_data in SortedPairs( list.Get("EffectType") ) do

        local pretty = effect_id

        if ( isstring(effect_data.print) ) then
            pretty = language.GetPhrase( effect_data.print )
        end

        effect:D_AddChoice( pretty, effect_id )

    end

    function effect:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Effect_Name = choice_name
        cmd_tbl.Effect = choice_value
    end

    effect:DockMargin(5,5,5,5)
    effect:Dock(TOP)

    --Delay and Scale

    if ( cmd_tbl.Delay == nil ) then cmd_tbl.Delay = 0 end
    if ( cmd_tbl.Scale == nil ) then cmd_tbl.Scale = 0 end

    d_decimal_raiser( scroll, D_DTrigs_T("Новая задержка ( 0 = не менять ): "), cmd_tbl, "Delay", 0, 20, 0.05, D_DTrigs_T("Задержка излучателя"), D_DTrigs_T("Секунды между выбросами эффекта, от 0.05 до 20, та же настройка, что в инструменте Emitter. 0 - оставить как есть ( если ещё не задавалась, 1 секунда ).") )

    d_decimal_raiser( scroll, D_DTrigs_T("Новый размер эффекта ( 0 = не менять ): "), cmd_tbl, "Scale", 0, 6, 0.1, D_DTrigs_T("Размер эффекта"), D_DTrigs_T("Размер эффекта, до 6, та же настройка, что в инструменте Emitter. 0 - оставить как есть ( если ещё не задавался, 1 ).") )

end}


--///DarkRP jobs///--

D_DTriggers_Command_EditPanel["Set Players Job"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    d_explanation( scroll, D_DTrigs_T("Только для DarkRP. Выдаёт выбранным игрокам профессию из списка ниже. Если в списке несколько профессий, каждый игрок получает случайную из них ( но не ту, что у него уже есть ). Смена профессии обычно переносит игрока на спавн новой профессии, поэтому здесь же можно включить телепорт к энтити после смены."), 120 )

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

    cmd_tbl.Jobs = cmd_tbl.Jobs or {}

    --The jobs that were already added, every row removes itself when clicked

    local jobs_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Профессии для выдачи: "), 10, 10, 100, 35, Color( 255, 191, 30 ) )

    jobs_lbl:DockMargin(5,5,5,5)
    jobs_lbl:Dock(TOP)

    local holder = vgui.Create( "DPanel", scroll )

    holder:DockMargin(5,0,5,5)
    holder:Dock(TOP)

    function holder:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 15, 15, 15, 255) )
    end

    local row_tall = math.ceil( ScrH() * 32/1080 )

    function holder:D_Rebuild()

        self:Clear()

        if ( #cmd_tbl.Jobs <= 0 ) then

            local empty = vgui.Create( "DLabel", self )
            empty:SetText( D_DTrigs_T("Пока не выбрано ни одной профессии.") )
            empty:SetFont( "TargetIDSmall" )
            empty:SetTextColor( Color( 120, 120, 120 ) )
            empty:SetContentAlignment(5)
            empty:SetTall( row_tall )
            empty:DockMargin(3,3,3,3)
            empty:Dock(TOP)

        end

        for index, job in ipairs( cmd_tbl.Jobs ) do

            local row = D_DTrigs_CustomButton( self, tostring(job.name), 1, 1, 100, 30, function()

                table.remove( cmd_tbl.Jobs, index )

                self:D_Rebuild()

            end, Color( 5, 5, 5, 255 ), Color( 230, 230, 230 ), "TargetIDSmall" )

            row:SetTall( row_tall )
            row:DockMargin(3,3,3,0)
            row:Dock(TOP)

            function row:Think()

                if ( self:IsHovered() ) then
                    D_DTrigs_ToolTip( self, "", D_DTrigs_T("Нажмите, чтобы убрать профессию из списка."), Color( 240, 20, 20 ), nil, false, nil, 220 )
                end

            end

        end

        self:SetTall( math.max( #cmd_tbl.Jobs, 1 ) * ( row_tall + 3 ) + 6 )

        --The window has to make room for the new height
        self:InvalidateParent()
        scroll:InvalidateLayout()

    end

    holder:D_Rebuild()

    --Every job of the server, RPExtraTeams is the jobs table of DarkRP

    if ( RPExtraTeams == nil ) then

        local no_darkrp = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("На этом сервере не найден DarkRP, поэтому список профессий пуст и команда ничего не сделает."), 10, 10, 100, 55, Color( 240, 60, 20 ), Color( 10, 10, 10 ), "ChatFont" )

        no_darkrp:DockMargin(5,5,5,5)
        no_darkrp:Dock(TOP)

    else

        local all_jobs = {}

        for index, data in pairs( RPExtraTeams ) do

            if ( !isstring(data.name) ) then
                continue
            end

            local pretty = data.name

            if ( isstring(data.category) && data.category != "" ) then
                pretty = pretty.." ( "..data.category.." )"
            end

            all_jobs[#all_jobs + 1] = { pretty = pretty, name = data.name, command = data.command }

        end

        table.sort( all_jobs, function( a, b ) return a.pretty < b.pretty end )

        local job_picker = D_DTrigs_CustomComboBox( scroll, D_DTrigs_T("Выберите профессию"), nil, 1, 1, 200, 40, Color( 255, 191, 30 ), 400, true )

        for index, job in ipairs( all_jobs ) do
            job_picker:D_AddChoice( job.pretty, index )
        end

        job_picker:DockMargin(5,5,5,5)
        job_picker:Dock(TOP)

        local add_job = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Добавить выбранную профессию"), 100, 190, 400, 40, function()

            local job = all_jobs[job_picker:D_GetRealValue()]

            if ( job == nil ) then
                return
            end

            for _, added in ipairs( cmd_tbl.Jobs ) do

                if ( added.command == job.command && added.name == job.name ) then
                    return
                end

            end

            cmd_tbl.Jobs[#cmd_tbl.Jobs + 1] = { command = job.command, name = job.name }

            holder:D_Rebuild()

        end, Color( 20, 20, 20, 255), Color( 255, 191, 30 ) )

        add_job:DockMargin(5,0,5,5)
        add_job:Dock(TOP)

    end

    --Options

    local force = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Force, D_DTrigs_T("Игнорировать ограничения: "), 1, 1, 550, 50, Color(230, 120, 10) )

    function force:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Игнорировать ограничения"), D_DTrigs_T("Включено: профессия выдаётся всегда, даже если она заполнена, требует голосования, доступна не всем или игрок недавно менял профессию. Выключено: действуют обычные правила DarkRP, и кому-то профессия может не достаться."), Color( 230, 120, 10 ), Color( 160, 120, 240 ), true, 20 )
        end

    end

    function force:D_OnValChanged(val)
        cmd_tbl.Force = val
    end

    force:DockMargin(5,5,5,5)
    force:Dock(TOP)

    local silent = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Silent, D_DTrigs_T("Без уведомлений DarkRP: "), 1, 1, 550, 50, Color(10, 210, 160) )

    function silent:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Без уведомлений"), D_DTrigs_T("Скрывает сообщения DarkRP о смене профессии ( те, что обычно видят все игроки )."), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20 )
        end

    end

    function silent:D_OnValChanged(val)
        cmd_tbl.Silent = val
    end

    silent:DockMargin(5,5,5,5)
    silent:Dock(TOP)

    local teleport = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Teleport, D_DTrigs_T("Телепорт к энтити после смены: "), 1, 1, 550, 50, Color(63, 127, 80) )

    function teleport:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Телепорт после смены профессии"), D_DTrigs_T("После смены профессии игрок переносится к энтити, выбранному ниже ( на его позицию, с его поворотом ). Телепорт происходит уже после того, как DarkRP переспавнил игрока на точке новой профессии. Тем, кому профессия не сменилась, телепорта не будет."), Color( 20, 200, 40 ), Color( 20, 160, 200 ), true, 20 )
        end

    end

    function teleport:D_OnValChanged(val)
        cmd_tbl.Teleport = val
    end

    teleport:DockMargin(5,5,5,5)
    teleport:Dock(TOP)

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Set Players Job Title"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    d_explanation( scroll, D_DTrigs_T("Только для DarkRP. Меняет название профессии, которое показывается у игрока ( то же, что делает команда /job ). Сама профессия, её оружие и зарплата остаются прежними. Название держится, пока игрок не сменит профессию."), 110 )

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

    d_text_entry( scroll, D_DTrigs_T("Название профессии ( нажмите ниже для ввода ): "), cmd_tbl.Job_Title, D_DTrigs_T("Название профессии"), D_DTrigs_T("Текст, который будет показан как профессия игрока. Если оставить пустым, игроку вернётся обычное название его профессии."), function(txt)
        cmd_tbl.Job_Title = txt
    end)

    local restore = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Restore, D_DTrigs_T("Вернуть обычное название: "), 1, 1, 550, 50, Color(10, 210, 160) )

    function restore:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Вернуть обычное название"), D_DTrigs_T("Вместо текста выше возвращает игрокам настоящее название профессии, на которой они сейчас находятся."), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20 )
        end

    end

    function restore:D_OnValChanged(val)
        cmd_tbl.Restore = val
    end

    restore:DockMargin(5,5,5,5)
    restore:Dock(TOP)

end}
