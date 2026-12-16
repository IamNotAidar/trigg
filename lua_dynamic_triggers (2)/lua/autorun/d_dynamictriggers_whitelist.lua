
--Whitelist of who can activate a Trigger / use an Interactable.
--Stored on the entity as D_DynamicTrigger_Whitelist, edited from the 'Trigger Settings' window, saved with dupes and map saves like the other settings.

--Format ( only arrays and normal words as keys, so it survives the JSON of save files ):
--{
--    enabled = false,
--    players = { { id = "STEAM_0:1:123", name = "Nick" } },
--    teams = { "Team/Job/Faction name" },
--    groups = { "superadmin" },
--    classes = { { id = "helix class uniqueID", name = "Class name" } }      ( Helix only )
--}

function D_DTrigs_GetWhitelistTable( ent )

    if ( !istable(ent.D_DynamicTrigger_Whitelist) ) then
        ent.D_DynamicTrigger_Whitelist = { enabled = false }
    end

    local wl = ent.D_DynamicTrigger_Whitelist

    wl.players = wl.players or {}
    wl.teams = wl.teams or {}
    wl.groups = wl.groups or {}
    wl.classes = wl.classes or {}

    return wl

end

--The Helix class of the character the player is on, nil when the server is not running Helix
local function d_helix_class( ply )

    if ( ix == nil or ix.class == nil or ix.class.list == nil or ply.GetCharacter == nil ) then
        return nil
    end

    local char = ply:GetCharacter()

    if ( char == nil ) then
        return nil
    end

    return ix.class.list[char:GetClass()]

end

--nil = this entity doesn't use a whitelist ( the 'Player Ranks Allowed' setting decides ), true/false = the whitelist decides
function D_DTrigs_WhitelistAllows( ent, ply )

    local wl = ent.D_DynamicTrigger_Whitelist

    if ( !istable(wl) or wl.enabled != true ) then
        return nil
    end

    if ( !IsValid(ply) or !ply:IsPlayer() ) then
        return false
    end

    local steam_id = ply:SteamID()

    for _, entry in ipairs( wl.players or {} ) do

        if ( entry.id == steam_id ) then
            return true
        end

    end

    local team_name = team.GetName( ply:Team() )

    for _, name in ipairs( wl.teams or {} ) do

        if ( name == team_name ) then
            return true
        end

    end

    local group = ply:GetUserGroup()

    for _, name in ipairs( wl.groups or {} ) do

        if ( name == group ) then
            return true
        end

    end

    local class = d_helix_class( ply )

    if ( class != nil ) then

        for _, entry in ipairs( wl.classes or {} ) do

            if ( entry.id == class.uniqueID ) then
                return true
            end

        end

    end

    return false

end


--///Keeping the clients up to date///--

--The settings are only sent when somebody edits them, so a player that joins later ( or sees the entity for the first time )
--would otherwise think every Interactable has the default settings and see the 'Press Use' text on ones they can't use.

if SERVER then

    util.AddNetworkString( "D_DTriggers_RequestSettings" )
    util.AddNetworkString( "D_DTriggers_SettingsOnly_CL" )

    function D_DTrigs_SendSettingsOnly( ent, plys )

        if ( !IsValid(ent) or ent.D_DynamicTrigger_BranchesTable == nil ) then
            return
        end

        net.Start( "D_DTriggers_SettingsOnly_CL" )
        net.WriteEntity( ent )
        net.WriteTable( D_DTrigs_GetSettingsTable( ent ) )
        net.Send( plys )

    end

    net.Receive( "D_DTriggers_RequestSettings", function( len, sender )

        local ent = net.ReadEntity()

        --A handful per second is all a real client ever asks for
        local now = CurTime()

        if ( ( sender.D_DTrigs_SettingsReqReset or 0 ) < now ) then
            sender.D_DTrigs_SettingsReqReset = now + 1
            sender.D_DTrigs_SettingsReqCount = 0
        end

        sender.D_DTrigs_SettingsReqCount = sender.D_DTrigs_SettingsReqCount + 1

        if ( sender.D_DTrigs_SettingsReqCount > 100 ) then
            return
        end

        D_DTrigs_SendSettingsOnly( ent, sender )

    end)

end

if !CLIENT then return end

net.Receive( "D_DTriggers_SettingsOnly_CL", function()

    local ent = net.ReadEntity()
    local sets = net.ReadTable()

    --From d_dynamictriggers_extras.lua
    D_DTrigs_ApplySettingsTable( ent, sets )

end)

local settings_classes = {
    ["d_dynamictriggers_interactable"] = true,
    ["d_dynamictriggers_mainblock"] = true
}

--On join every trigger of the map shows up at once, so they are asked for a few at a time
--and the server's limit of requests per second is never reached
local settings_queue = {}

hook.Add( "NetworkEntityCreated", "DRAGON_DTRIGS_RequestSettingsOfNewEntity", function( ent )

    if ( !IsValid(ent) or !settings_classes[ent:GetClass()] ) then
        return
    end

    settings_queue[#settings_queue + 1] = ent

end)

timer.Create( "DRAGON_DTRIGS_RequestSettingsQueue", 0.25, 0, function()

    for i = 1, math.min( 10, #settings_queue ) do

        local ent = table.remove( settings_queue, 1 )

        if ( IsValid(ent) ) then
            net.Start( "D_DTriggers_RequestSettings" )
            net.WriteEntity( ent )
            net.SendToServer()
        end

    end

end)


--///Whitelist editor///--

D_DTrigs_WhitelistPanel = nil

local function d_scrollbar_paint( scroll )

    local bar = scroll:GetVBar()

    function bar:Paint(w, h)
        surface.SetDrawColor(0, 0, 0, 30)
        surface.DrawRect(0, 0, w, h)
    end
    function bar.btnUp:Paint(w, h)
        surface.SetDrawColor(20, 20, 50)
        surface.DrawRect(0, 0, w, h)
    end
    function bar.btnDown:Paint(w, h)
        surface.SetDrawColor(20, 20, 50)
        surface.DrawRect(0, 0, w, h)
    end
    function bar.btnGrip:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(100, 10, 10))
    end

end

--Title + the list of what is already whitelisted, every row is a button that removes itself from the list
local function d_whitelist_section( scroll, title, tooltip, title_col, items, label_func )

    local lbl = D_DTrigs_CentralizedLbl( scroll, title, 10, 10, 100, 35, title_col )

    lbl:DockMargin(5,15,5,5)
    lbl:Dock(TOP)

    function lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, title, tooltip, Color( 30, 230, 30 ), title_col, true, 20 )
        end

    end

    local holder = vgui.Create( "DPanel", scroll )

    holder:DockMargin(5,0,5,5)
    holder:Dock(TOP)

    function holder:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 15, 15, 15, 255) )
    end

    local row_tall = math.ceil( ScrH() * 32/1080 )

    function holder:D_Rebuild()

        self:Clear()

        if ( #items <= 0 ) then

            local empty = vgui.Create( "DLabel", self )
            empty:SetText( D_DTrigs_T("Пока пусто.") )
            empty:SetFont( "TargetIDSmall" )
            empty:SetTextColor( Color( 120, 120, 120 ) )
            empty:SetContentAlignment(5)
            empty:SetTall( row_tall )
            empty:DockMargin(3,3,3,3)
            empty:Dock(TOP)

            self:SetTall( row_tall + 6 )

            self:InvalidateParent()
            scroll:InvalidateLayout()

            return
        end

        for index, item in ipairs( items ) do

            local row = D_DTrigs_CustomButton( self, label_func(item), 1, 1, 100, 30, function()

                table.remove( items, index )

                self:D_Rebuild()

            end, Color( 5, 5, 5, 255 ), Color( 230, 230, 230 ), "TargetIDSmall" )

            row:SetTall( row_tall )
            row:DockMargin(3,3,3,0)
            row:Dock(TOP)

            function row:Think()

                if ( self:IsHovered() ) then
                    D_DTrigs_ToolTip( self, "", D_DTrigs_T("Нажмите, чтобы убрать из белого списка."), Color( 240, 20, 20 ), nil, false, nil, 220 )
                end

            end

        end

        self:SetTall( #items * ( row_tall + 3 ) + 6 )

        --The window has to make room for the new height
        self:InvalidateParent()
        scroll:InvalidateLayout()

    end

    holder:D_Rebuild()

    return holder

end

--A combo box with choices + a button that adds the selected choice
local function d_whitelist_adder( scroll, combo_title, button_title, choices, col, on_add )

    local combo = D_DTrigs_CustomComboBox( scroll, combo_title, nil, 1, 1, 200, 40, col, 350, true )

    for _, choice in ipairs( choices ) do
        combo:D_AddChoice( choice.name, choice.value )
    end

    combo:DockMargin(5,5,5,5)
    combo:Dock(TOP)

    local add = D_DTrigs_CustomButton( scroll, button_title, 100, 190, 400, 40, function()

        if ( combo:D_GetRealValue() == nil ) then
            return
        end

        on_add( combo:D_GetNameValue(), combo:D_GetRealValue() )

    end, Color( 20, 20, 20, 255), col )

    add:DockMargin(5,0,5,5)
    add:Dock(TOP)

end

--A text entry + a button that adds whatever was written
local function d_whitelist_writer( scroll, place_holder, button_title, col, on_add )

    local entry = D_Dtrigs_CustomTxtBox( scroll, "", 1, 1, 400, 40, place_holder, "TargetIDSmall", Color( 20, 240, 200 ), Color( 20, 20, 20, 255 ) )

    entry:DockMargin(5,5,5,5)
    entry:Dock(TOP)

    local add = D_DTrigs_CustomButton( scroll, button_title, 100, 190, 400, 40, function()

        local txt = string.Trim( entry:D_GetText() )

        if ( txt == "" ) then
            return
        end

        if ( on_add( txt ) != false ) then
            entry:D_GetTxtBox():SetText("")
        end

    end, Color( 20, 20, 20, 255), col )

    add:DockMargin(5,0,5,5)
    add:Dock(TOP)

end

--Accepts STEAM_0:1:123 and the 17 digits SteamID64, returns the STEAM_ format or nil
local function d_read_steamid( txt )

    txt = string.upper( string.Trim(txt) )

    if ( string.match( txt, "^STEAM_%d:%d:%d+$" ) ) then
        return txt
    end

    if ( string.match( txt, "^7656119%d%d%d%d%d%d%d%d%d%d$" ) ) then
        return util.SteamIDFrom64( txt )
    end

    return nil

end

function D_DTrigs_OpenWhitelistEditor( ent )

    if ( !IsValid(ent) ) then return end

    if ( !IsValid(D_DTriggers_MainEditor) ) then return end

    if ( IsValid(D_DTrigs_WhitelistPanel) ) then
        D_DTrigs_WhitelistPanel:Remove()
    end

    local wl = D_DTrigs_GetWhitelistTable( ent )

    D_DTrigs_WhitelistPanel = vgui.Create("DFrame")

    local f = D_DTrigs_WhitelistPanel

    f:SetSize( ScrW() * 700/1920, ScrH() * 900/1080 )
    f:SetTitle( D_DTrigs_T("Белый список триггера") )
    f:SetDraggable(false)

    f:SetParent(D_DTriggers_MainEditor)

    f:Center()

    function f:Paint(w,h)
        draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
        draw.RoundedBox( 4, 0, 0, w, 25, Color( 20, 130, 60, 255) )
    end

    local scroll = vgui.Create( "DScrollPanel", f )

    scroll:Dock(FILL)
    scroll:DockMargin( 5, 5, 5, 5 )

    d_scrollbar_paint( scroll )

    local explain = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Пока белый список включён, активировать этот триггер или интерактивный объект могут ТОЛЬКО перечисленные здесь игроки, команды ( профессии/фракции ), группы прав и классы, а настройка рангов игнорируется. Игроку достаточно совпасть с одним из списков. Всё сохраняется при закрытии редактора триггера."), 10, 10, 100, 110, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local enabled = D_Dtrigs_CustomCheckBox( scroll, wl.enabled == true, D_DTrigs_T("Использовать белый список: "), 1, 1, 550, 50, Color( 20, 230, 90 ) )

    enabled:DockMargin(20,10,20,5)
    enabled:Dock(TOP)

    function enabled:D_OnValChanged(val)
        wl.enabled = val
    end

    function enabled:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Использовать белый список"), D_DTrigs_T("Выключен - белый список игнорируется, триггер работает как раньше. Включён - активировать могут только те, кто в списках ниже. При выключении списки сохраняются, их можно включить позже."), Color( 20, 240, 20 ), Color( 20, 155, 240 ), true, 20 )
        end

    end


    --Players

    local players_list = d_whitelist_section( scroll, D_DTrigs_T("Игроки в белом списке"), D_DTrigs_T("Игроки сохраняются по SteamID, поэтому остаются в списке после перезахода и смены ника."), Color( 10, 200, 240 ), wl.players, function( entry )
        return tostring(entry.name).."  -  "..tostring(entry.id)
    end)

    local function add_player( steam_id, name )

        for _, entry in ipairs( wl.players ) do

            if ( entry.id == steam_id ) then
                return
            end

        end

        wl.players[#wl.players + 1] = { id = steam_id, name = name }

        players_list:D_Rebuild()

    end

    local online = {}

    for _, ply in ipairs( player.GetHumans() ) do
        online[#online + 1] = { name = ply:Nick(), value = ply:SteamID() }
    end

    table.sort( online, function( a, b ) return a.name < b.name end )

    d_whitelist_adder( scroll, D_DTrigs_T("Выберите игрока онлайн"), D_DTrigs_T("Добавить выбранного игрока"), online, Color( 10, 200, 240 ), function( name, steam_id )
        add_player( steam_id, name )
    end)

    d_whitelist_writer( scroll, D_DTrigs_T("Или SteamID: STEAM_0:1:123456 / 7656119xxxxxxxxxx"), D_DTrigs_T("Добавить этот SteamID"), Color( 10, 200, 240 ), function( txt )

        local steam_id = d_read_steamid( txt )

        if ( steam_id == nil ) then
            chat.AddText( Color( 230, 20, 10 ), D_DTrigs_T("Это не SteamID. Используйте STEAM_0:1:123456 или 17-значный SteamID64.") )
            return false
        end

        local name = D_DTrigs_T("Игрок не в сети")

        for _, ply in ipairs( player.GetHumans() ) do

            if ( ply:SteamID() == steam_id ) then
                name = ply:Nick()
            end

        end

        add_player( steam_id, name )

    end)


    --Teams ( DarkRP jobs, Helix factions, any gamemode team )

    local teams_list = d_whitelist_section( scroll, D_DTrigs_T("Команды ( профессии / фракции )"), D_DTrigs_T("Активировать триггер может любой игрок, состоящий сейчас в одной из этих команд. В DarkRP команды - это профессии, в Helix - фракции."), Color( 240, 200, 20 ), wl.teams, function( name )
        return name
    end)

    local all_teams = {}

    for index, data in pairs( team.GetAllTeams() ) do

        --Skip Unassigned / Spectator / Joining
        if ( index == TEAM_CONNECTING or index == TEAM_UNASSIGNED or index == TEAM_SPECTATOR ) then
            continue
        end

        if ( isstring(data.Name) && data.Name != "" ) then
            all_teams[#all_teams + 1] = { name = data.Name, value = data.Name }
        end

    end

    table.sort( all_teams, function( a, b ) return a.name < b.name end )

    d_whitelist_adder( scroll, D_DTrigs_T("Выберите команду"), D_DTrigs_T("Добавить выбранную команду"), all_teams, Color( 240, 200, 20 ), function( name, value )

        if ( table.HasValue( wl.teams, value ) ) then
            return
        end

        wl.teams[#wl.teams + 1] = value

        teams_list:D_Rebuild()

    end)


    --Helix classes, only shown when the server runs Helix

    if ( ix != nil && ix.class != nil && istable(ix.class.list) ) then

        local classes_list = d_whitelist_section( scroll, D_DTrigs_T("Классы ( Helix )"), D_DTrigs_T("Активировать триггер может любой игрок, чей персонаж сейчас в одном из этих классов."), Color( 240, 110, 200 ), wl.classes, function( entry )
            return tostring(entry.name)
        end)

        local all_classes = {}

        for _, class in pairs( ix.class.list ) do

            if ( !isstring(class.uniqueID) ) then
                continue
            end

            local pretty = tostring( class.name or class.uniqueID )

            local faction = ix.faction != nil && ix.faction.indices != nil && ix.faction.indices[class.faction]

            if ( faction && isstring(faction.name) ) then
                pretty = pretty.." ( "..faction.name.." )"
            end

            all_classes[#all_classes + 1] = { name = pretty, value = class.uniqueID }

        end

        table.sort( all_classes, function( a, b ) return a.name < b.name end )

        d_whitelist_adder( scroll, D_DTrigs_T("Выберите класс"), D_DTrigs_T("Добавить выбранный класс"), all_classes, Color( 240, 110, 200 ), function( name, unique_id )

            for _, entry in ipairs( wl.classes ) do

                if ( entry.id == unique_id ) then
                    return
                end

            end

            wl.classes[#wl.classes + 1] = { id = unique_id, name = name }

            classes_list:D_Rebuild()

        end)

    end


    --User groups ( superadmin, admin, the ranks of the admin mod )

    local groups_list = d_whitelist_section( scroll, D_DTrigs_T("Группы прав ( ранги )"), D_DTrigs_T("Активировать триггер может любой игрок с одной из этих групп прав: superadmin, admin, user или любой ранг вашей админ-системы."), Color( 240, 90, 40 ), wl.groups, function( name )
        return name
    end)

    local function add_group( name )

        if ( table.HasValue( wl.groups, name ) ) then
            return
        end

        wl.groups[#wl.groups + 1] = name

        groups_list:D_Rebuild()

    end

    local known_groups = { ["superadmin"] = true, ["admin"] = true, ["user"] = true }

    --Admin mods ( SAM, ULX, ServerGuard... ) register their ranks here
    if ( CAMI != nil && CAMI.GetUsergroups != nil ) then

        for name, _ in pairs( CAMI.GetUsergroups() ) do
            known_groups[tostring(name)] = true
        end

    end

    for _, ply in ipairs( player.GetHumans() ) do
        known_groups[ply:GetUserGroup()] = true
    end

    local all_groups = {}

    for name, _ in SortedPairs( known_groups ) do
        all_groups[#all_groups + 1] = { name = name, value = name }
    end

    d_whitelist_adder( scroll, D_DTrigs_T("Выберите группу прав"), D_DTrigs_T("Добавить выбранную группу"), all_groups, Color( 240, 90, 40 ), function( name, value )
        add_group( value )
    end)

    d_whitelist_writer( scroll, D_DTrigs_T("Или впишите название группы прав"), D_DTrigs_T("Добавить эту группу"), Color( 240, 90, 40 ), function( txt )
        add_group( txt )
    end)

end
