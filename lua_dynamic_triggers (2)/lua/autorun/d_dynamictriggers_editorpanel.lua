
if SERVER then

    util.AddNetworkString( "D_DTriggers_OpenEditor_Sv")

    util.AddNetworkString( "D_DTriggers_UpdateTriggerCubeSettings")

    util.AddNetworkString( "D_DTriggers_UpdateTriggerCubeSettings_CL")

    net.Receive( "D_DTriggers_UpdateTriggerCubeSettings", function( len, sender )
    
        local ent = net.ReadEntity()

        local branches_tbl = net.ReadTable()

        local settings_tbl = net.ReadTable()

        if ( !IsValid(ent) ) then return end

        --This message replaces every command of the trigger, so it only counts when it comes from somebody that is allowed
        --to use the trigger tools ( function from d_dynamictriggers_extras.lua ), and only for our own entities
        if ( !D_DTrigs_CanUseTools( sender ) or ent.D_DynamicTrigger_BranchesTable == nil ) then return end

        ent.D_DynamicTrigger_BranchesTable = branches_tbl

        --Rank, noclip, type, active, starting branch and whitelist, from d_dynamictriggers_extras.lua
        D_DTrigs_ApplySettingsTable( ent, settings_tbl )

        --PrintTable(settings_tbl)

        --print( ent.D_DynamicTrigger_StartingBranch)

        --Empty the table of players who already triggered ( will use this on a separate button)

        --ent.D_DynamicTrigger_EntitiesWhoTriggered = {}

        net.Start("D_DTriggers_UpdateTriggerCubeSettings_CL")
        net.WriteEntity(ent)
        net.WriteTable(branches_tbl)
        net.WriteTable(settings_tbl)
        net.Send(player.GetAll())
    
    end)

    util.AddNetworkString( "D_DTriggers_ClearEntsWhoTriggered")

    net.Receive("D_DTriggers_ClearEntsWhoTriggered", function( len, sender )
    
        local trigger = net.ReadEntity()

        if ( !IsValid(trigger) ) then return end

        if ( !D_DTrigs_CanUseTools( sender ) or trigger.D_DynamicTrigger_BranchesTable == nil ) then return end

        trigger.D_DynamicTrigger_EntitiesWhoTriggered = {}
    
    end)

end

if CLIENT then

    --Command to get the current Presets of the localplayer

    local function return_name_withoutdot( name )

        local name_made = ""

        for i = 1, #name do

            if ( name[i] == "." ) then
                break
            end

            name_made = name_made..""..name[i]

        end

        return name_made

    end

    Dragonred_DTrigs_KeysHoldin = {}

    function dragon_keypressed( key_Num )

        if ( input.IsKeyDown( key_Num ) == false ) then
            return false
        end

        if ( Dragonred_DTrigs_KeysHoldin[key_Num] != nil && Dragonred_DTrigs_KeysHoldin[key_Num] >= CurTime() ) then
            Dragonred_DTrigs_KeysHoldin[key_Num] = CurTime() + 0.1
            return false
        end

        Dragonred_DTrigs_KeysHoldin[key_Num] = CurTime() + 0.1

        return true

    end

    function D_DTrigs_GetPresetList()

        if ( file.Exists( "dragonred_dynamictriggers/presets", "DATA") == false ) then
            return {}
        end

        local files, dirs = file.Find( "dragonred_dynamictriggers/presets/*.json", "DATA" )

        local tbl = files

        return tbl

    end

    --Preset names can be written in any language, but file names are only safe with the basic english characters.
    --So every other byte ( and the characters Windows does not allow ) is saved as _xHH in the file name and turned back for the list.

    local function preset_encode_name( name )

        local encoded = string.gsub( name, "[^%w%-%(%)%[%], ]", function( c )
            return string.format( "_x%02x", string.byte(c) )
        end)

        return encoded

    end

    local function preset_decode_name( name )

        local decoded = string.gsub( name, "_x(%x%x)", function( hex )
            return string.char( tonumber( hex, 16 ) )
        end)

        --Not a name this encoding would have produced ( an old preset with _x in its name ), show it how it is
        if ( preset_encode_name(decoded) != name ) then
            return name
        end

        return decoded

    end

    --The file of a preset, presets saved before the encoding existed are still found by their plain name
    local function preset_file( name )

        local plain = "dragonred_dynamictriggers/presets/"..name..".json"

        if ( file.Exists( plain, "DATA" ) ) then
            return plain
        end

        return "dragonred_dynamictriggers/presets/"..preset_encode_name(name)..".json"

    end

    function D_DTrigs_PresetExists(name)
        return file.Exists( preset_file(name), "DATA" )
    end

    function D_DTrigs_DeletePreset(name)

        if ( file.Exists( "dragonred_dynamictriggers/presets", "DATA") == false ) then
            return
        end

        file.Delete( preset_file(name), "DATA" )

    end

    function D_DTrigs_LoadPreset( to_apply, name_preset)

        if ( file.Exists( "dragonred_dynamictriggers/presets", "DATA") == false ) then
            return nil
        end


        local json_string = file.Read( preset_file(name_preset), "DATA" )

        if ( json_string == nil ) then
            return nil
        end

        local tbl_loaded = util.JSONToTable( json_string )

        if ( tbl_loaded == nil ) then
            return nil
        end

        --Works
        while( #to_apply > 0 ) do

            table.remove(to_apply,1)

        end

        --Must clear table/list like above before doing this succesfuly
        for i = 1, #tbl_loaded do
            to_apply[#to_apply + 1] = tbl_loaded[i]
        end

        return tbl_loaded

    end

    function D_DTrigs_SavePreset(tbl, name_preset)

        if ( tbl == nil ) then 
            return
        end

        local ta = util.TableToJSON(tbl)

        file.CreateDir( "dragonred_dynamictriggers/presets")

        file.Write("dragonred_dynamictriggers/presets/"..preset_encode_name(name_preset)..".json", ta)

    end

    net.Receive( "D_DTriggers_OpenEditor_Sv", function()
    
        local ent = net.ReadEntity()
        local tbl = net.ReadTable()
        local sets = net.ReadTable()

        if ( !IsValid(ent) or tbl == nil ) then 
            return
        end

        ent.D_DynamicTrigger_BranchesTable = tbl

        --The settings the trigger has on the server right now, so an admin that joined after it was set up
        --edits the real ones and doesn't overwrite them with the defaults when closing the editor
        D_DTrigs_ApplySettingsTable( ent, sets )

        D_DTrigs_OpenMainEditor(ent)
    
    end)

    net.Receive("D_DTriggers_UpdateTriggerCubeSettings_CL", function()
    
        local ent = net.ReadEntity()

        local branches_tbl = net.ReadTable()

        local settings_tbl = net.ReadTable()

        if ( !IsValid(ent) ) then return end

        ent.D_DynamicTrigger_BranchesTable = branches_tbl

        --Rank, noclip, type, active, starting branch and whitelist, from d_dynamictriggers_extras.lua
        D_DTrigs_ApplySettingsTable( ent, settings_tbl )

    
    end)

    function D_DTrigs_UpdateSettingsOfEnt( ent, brnch_tbl, settings_tbl)

        net.Start("D_DTriggers_UpdateTriggerCubeSettings")
        net.WriteEntity(ent)
        net.WriteTable(brnch_tbl)
        net.WriteTable(settings_tbl)
        net.SendToServer()

    end

    D_DTriggers_DelayToOpenEditor = 0
    D_DTriggers_MainEditor = nil

    D_DTriggers_BranchesPanel = nil
    D_DTriggers_BranchesPanel_Scroll = nil

    D_DTriggers_CurrentEditingBranchesTbl = {}
    D_DTriggers_CurrentEditingEntity = nil

    --Disable pause Menu if MainEditor is valid

    hook.Add( "OnPauseMenuShow", "Dragon_dtrig_InvalidadePauseMenu", function()

        if ( IsValid(D_DTriggers_MainEditor)) then
            return false
        end
        
    end )

    function D_DTrigs_OpenMainEditor(ent)

        if ( D_DTriggers_DelayToOpenEditor >= CurTime() ) then
            return
        end

        --Dont open if we have a text box popped up
        if ( IsValid( D_DTrigTXTBox_Frame.Main) ) then
            return
        end

        if ( IsValid(D_DTriggers_MainEditor) ) then
            return
        end
        
        D_DTriggers_CurrentEditingBranchesTbl = ent.D_DynamicTrigger_BranchesTable
        D_DTriggers_CurrentEditingEntity = ent

        D_DTriggers_MainEditor = vgui.Create( "DFrame" )
        D_DTriggers_MainEditor:SetSize( ScrW() * 1400/1920, ScrH() * 1000/1080 )
        D_DTriggers_MainEditor:Center()
        D_DTriggers_MainEditor:MakePopup()
        D_DTriggers_MainEditor:SetTitle( D_DTrigs_T("Редактирование настроек триггера"))
        D_DTriggers_MainEditor:SetDraggable(false)


        function D_DTriggers_MainEditor:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 35, 35, 35, 255) )
            draw.RoundedBox( 4, 0, 0, w, 25, Color( 150, 10, 10, 255) )

            if ( dragon_keypressed( 70 ) ) then
                self:Close()
            end

        end

        local frame = D_DTriggers_MainEditor

        local brnchs_lbl = vgui.Create("DLabel", frame )
        brnchs_lbl:SetPos( ScrW() * 630/1920, ScrH() * 50/1080 )
        brnchs_lbl:SetText(D_DTrigs_T("Ветки"))
        brnchs_lbl:SetFont("CloseCaption_Bold")
        brnchs_lbl:SetTextColor(Color(20,240,20,255))
        brnchs_lbl:SizeToContents()


        D_DTriggers_BranchesPanel = vgui.Create("DPanel", frame)
        D_DTriggers_BranchesPanel:SetPos( ScrW() * 100/1920, ScrH() * 100/1080 )
        D_DTriggers_BranchesPanel:SetSize( ScrW() * 1200/1920, ScrH() * 600/1080 )

        function D_DTriggers_BranchesPanel:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, Color( 5, 5, 5, 255) )
        end

        --Scroll
        D_DTriggers_BranchesPanel_Scroll = vgui.Create("DScrollPanel", D_DTriggers_BranchesPanel )
        D_DTriggers_BranchesPanel_Scroll:Dock(FILL)

        --Scroll modifications
        local branches_slider = D_DTriggers_BranchesPanel_Scroll:GetVBar()
        function branches_slider:Paint(w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 10))
        end
        function branches_slider.btnUp:Paint(w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(20, 20, 230))
        end
        function branches_slider.btnDown:Paint(w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(20, 20, 230))
        end
        function branches_slider.btnGrip:Paint(w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(235, 10, 10))
        end


        --Add new branch button
        D_DTrigs_CustomButton( frame, D_DTrigs_T("Добавить ветку"), 100, 700, 1200, 40, function() 
        
            D_DTriggers_AddBranchPanel()

        end, Color( 20, 20, 20, 255))


        --Load/Save preset buttons

        
        local load_preset = D_DTrigs_CustomButton( frame, D_DTrigs_T("Загрузить пресет веток"), 100, 750, 600, 40, function()
        
            D_DTrigs_LoadPresetPanel(D_DTriggers_CurrentEditingBranchesTbl, ent)

        
        end, Color( 20, 40, 240, 255 ), Color( 20, 250, 240, 255 ) )

        function load_preset:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Загрузка пресетов"), D_DTrigs_T("Загружает сохранённый ранее пресет веток: так готовые наборы веток можно использовать на любом триггере. Команды с энтити привязываются автоматически по сохранённым в пресете модели, классу и позиции. Если подходящего энтити нет, такие команды получат недействительный энтити, кроме команд, использовавших свой триггер: они возьмут триггер, который вы редактируете. Пресет хранит только ветки, настройки триггера в него НЕ сохраняются."), Color( 200, 20, 160 ), Color( 20, 100, 150 ) )
            end

        end 

        local save_reset = D_DTrigs_CustomButton( frame, D_DTrigs_T("Сохранить пресет веток"), 700, 750, 600, 40, function()
        
            D_DTrigs_SavePresetPanel(D_DTriggers_CurrentEditingBranchesTbl)

        
        end, Color( 240, 40, 40, 255 ), Color( 250, 250, 20, 255 ) )

        
        function save_reset:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Сохранение пресетов"), D_DTrigs_T("Сохраняет текущие ветки триггера как пресет с вашим именем. Если пресет с таким именем уже есть, будет предложено его перезаписать. Сохраняются только ветки и команды, настройки триггера - НЕТ."), Color( 200, 150, 10 ), Color( 20, 100, 150 ) )
            end

        end 


        --Button to show other settings of the trigger ( trigger type, if players with noclip should trigger, start active etc)

        local trigger_settings = D_DTrigs_CustomButton( frame, D_DTrigs_T("Настройки триггера"), 200, 840, 400, 50, function()
        
            D_DTrigs_OpenSettings(ent)

        
        end)

        function trigger_settings:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Настройки триггера"), D_DTrigs_T("Открывает окно с важными настройками триггера"), Color( 20, 20, 230 ), Color( 20, 100, 150 ) )
            end

        end

        --Reset Players Who Triggered

        local clear_triggeredents = D_DTrigs_CustomButton( frame, D_DTrigs_T("Сбросить список активировавших"), 800, 840, 400, 50, function()
    
            if ( !IsValid(ent) ) then
                chat.AddText( Color( 230, 20, 10 ), D_DTrigs_T("Триггер недействителен!"))
                D_DTrigTXTBox_Frame.Main:Remove()
                return
            end

            net.Start("D_DTriggers_ClearEntsWhoTriggered")
            net.WriteEntity(ent)
            net.SendToServer()

            chat.AddText( Color( 230, 200, 10 ), D_DTrigs_T("Список активировавших этот триггер очищен."))
        
        end, Color( 5, 5, 5, 255), Color( 230, 200, 10, 255) )

        function clear_triggeredents:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Сброс списка активировавших"), D_DTrigs_T("Очищает список тех, кто уже активировал этот триггер, чтобы они могли активировать его снова. При этом они НЕ должны сейчас выполнять ветку этого триггера ( в том числе в цикле ), иначе придётся ждать окончания её команд. Нужна только для типов «Один раз» и «Только один»."), Color( 230, 120, 230 ), Color( 220, 200, 10 ) )
            end

        end

        --Patreons Button

        local patreons_button = D_DTrigs_CustomButton( frame, D_DTrigs_T("Патроны автора"), 400, 930, 600, 50, function()
        
            D_DTrig_OpenPatreonsPanel()

            if ( IsValid(D_DTriggers_AddingCommandPanel) ) then
                D_DTriggers_AddingCommandPanel:Remove()
            end

            frame:SetVisible(false)
        
        end)

        --Language of the whole addon. The server decides it, see d_dynamictriggers__lang_ru.lua
        local language_button = D_DTrigs_CustomButton( frame, D_DTrigs_T("Язык: Русский"), 1010, 930, 290, 50, function()

            net.Start("D_DTrigs_SetLanguage")
            net.WriteString( D_DTrigs_IsEnglish() && "ru" or "en" )
            net.SendToServer()

        end, Color( 5, 5, 5, 255), Color( 240, 240, 240, 255) )

        function language_button:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Язык интерфейса"), D_DTrigs_T("Переключает язык аддона между русским и английским для всего сервера. Менять может только суперадмин. После смены закройте и откройте редактор; названия инструментов в меню обновятся после перезахода."), Color( 230, 230, 230 ), Color( 30, 150, 240 ) )
            end

        end

        local star_silkicon = Material("icon16/star.png")


        function patreons_button:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, Color( 5, 5, 5, 255) )
            draw.DrawText( D_DTrigs_T("Патроны автора"), "TargetID", w * 0.5, h * 0.25, Color( 10, 250, 230 ), TEXT_ALIGN_CENTER )

            surface.SetMaterial( star_silkicon )
            surface.SetDrawColor( color_white )
            surface.DrawTexturedRect( w * 0.05, 15, 15, 15 )

            surface.SetMaterial( star_silkicon )
            surface.SetDrawColor( color_white )
            surface.DrawTexturedRect( w * 0.9, 15, 15, 15 )

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Патроны автора"), D_DTrigs_T("Все, кто поддержал автора подпиской на Patreon. Если этот и другие моды получают обновления, то это благодаря людям из этого списка."), Color( 200, 180, 20 ), Color( 10, 230, 220 ) )
            end

        end

        function D_DTriggers_MainEditor:OnClose()
            D_DTrigs_UpdateSettingsOfEnt( ent, D_DTriggers_CurrentEditingBranchesTbl, {
                players_that_can_trigger = ent.D_DynamicTrigger_PlayersWhoCanTrigger,
                players_can_with_noclip = ent.D_DynamicTrigger_PlayerTriggerOnNoclip,
                trigger_type = ent.D_DynamicTrigger_TriggerType,
                trigger_active = ent.D_DynamicTrigger_TriggerActive,
                starting_branch = ent.D_DynamicTrigger_StartingBranch,
                whitelist = ent.D_DynamicTrigger_Whitelist
            } )
            D_DTriggers_DelayToOpenEditor = CurTime() + 0.15
        end

        D_DTrigs_DrawBranches()

    end

    --Settings of the trigger panel

    local settings_draw = {

        ["d_dynamictriggers_interactable"] = { draw = function(ent, panel)

            local activation_types = {
                [1] = { name = "Single Press", tooltip = D_DTrigs_T("Срабатывает сразу, как только активатор нажмёт клавишу использования. Интерактивные объекты после использования становятся неактивными; чтобы пользоваться ими снова, включите их командой в любом месте ветки.")},

                [2] = { name = "Hold", tooltip = D_DTrigs_T("Несколько игроков ( число задаётся в настройках инструмента ) удерживают взаимодействие, пока не пройдёт нужное время. Чем больше игроков, тем быстрее. Активатором считается последний, кто удерживал. Если все отпустят, прогресс сбросится в 0.")},

                [3] = { name = "Hold No-Reset", tooltip = D_DTrigs_T("Как «Удержание», но прогресс не сбрасывается в 0, когда все отпускают, и его можно продолжить позже.")}
            }

            for _, activis in ipairs( activation_types ) do
    
                panel:D_AddChoice(activis.name, activis.name, activis.tooltip )
    
            end
        
        end},

        ["d_dynamictriggers_mainblock"] = { draw = function(ent, panel)

            local activation_types = {}
            activation_types[1] = { name = "Single", tooltip = D_DTrigs_T("Срабатывает 1 раз при каждом входе игрока в зону, после того как закончились его команды и он вышел.")}
    
            activation_types[2] = { name = "Once", tooltip = D_DTrigs_T("Срабатывает только 1 раз для каждого энтити: прошедший через триггер БОЛЬШЕ НЕ МОЖЕТ активировать его, только другие. Снова он сможет лишь после сброса списка активировавших.")}
    
            activation_types[3] = { name = "Once Per Exit", tooltip = D_DTrigs_T("Срабатывает для 1 энтити и остаётся неактивным для остальных, ПОКА активировавший не выйдет из зоны И не закончатся его команды.")}
    
            activation_types[4] = { name = "Multiple", tooltip = D_DTrigs_T("Срабатывает многократно, пока энтити находится внутри и не выполняет список команд.")}
    
            activation_types[5] = { name = "Only One", tooltip = D_DTrigs_T("Срабатывает ТОЛЬКО ДЛЯ ОДНОГО энтити: после этого триггер больше не срабатывает ни для кого, пока не будет сброшен список активировавших.")}
    
            for _, activis in ipairs( activation_types ) do
    
                panel:D_AddChoice(activis.name, activis.name, activis.tooltip )
    
            end
        
        end},

    }

    D_Dtrigs_SetsPanel = nil

    function D_DTrigs_OpenSettings(ent)

        if ( !IsValid(ent) ) then return end

        if ( !IsValid(D_DTriggers_MainEditor)) then return end

        if ( IsValid(D_Dtrigs_SetsPanel) ) then
            return
        end

        D_Dtrigs_SetsPanel = vgui.Create("DFrame")

        local f = D_Dtrigs_SetsPanel

        f:SetSize( ScrW() * 600/1920, ScrH() * 540/1080 )
        f:SetTitle( D_DTrigs_T("Настройки триггера") )
        f:SetDraggable(false)

        f:SetParent(D_DTriggers_MainEditor)

        f:Center()

        function f:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
            draw.RoundedBox( 4, 0, 0, w, 25, Color( 250, 100, 10, 255) )
        end

        local scroll = vgui.Create( "DScrollPanel", f )

        scroll:Dock(FILL)
        scroll:DockMargin( 5, 5, 5, 5 )

        --All setting options of the trigger settings

        --players allowed ranks lbl

        local ply_allow_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Кто может активировать ( по рангу )"), 1, 1, 1, 30 )

        ply_allow_lbl:Dock(TOP)
        ply_allow_lbl:DockMargin( 0, 10, 0, 5 )


        --My custom combo box to define which players should trigger the trigger

        local st = ent.D_DynamicTrigger_PlayersWhoCanTrigger

        local choices = {}
            choices[1] = { name = "Everyone", tooltip = D_DTrigs_T("Активировать триггер смогут все") }
            choices[2] = { name = "Admins and Clients", tooltip = D_DTrigs_T("Только админы и обычные игроки, хост сервера - нет") }
            choices[3] = { name = D_DTrigs_T("Только игроки"), tooltip = D_DTrigs_T("Только обычные игроки: админы и хост - нет.") }

        local players_allowed_combobox = D_DTrigs_CustomComboBox( scroll, choices[st].name, st, 1, 1, 1, 40 )

        function players_allowed_combobox:Think()
            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Кто может активировать"), D_DTrigs_T("Какие игроки активируют этот триггер, в зависимости от их ранга на сервере."), Color( 30, 230, 30 ), Color( 30, 150, 240 ), true, 20, 255  )
            end
        end

        for i = 1, #choices do
            players_allowed_combobox:D_AddChoice( choices[i].name, i, choices[i].tooltip )
        end

        function players_allowed_combobox:D_OnChoiceSelected(name, val)
            ent.D_DynamicTrigger_PlayersWhoCanTrigger = val
        end

        players_allowed_combobox:Dock(TOP)
        players_allowed_combobox:DockMargin( 0, 10, 0, 5 )

        --Whitelist, the window is in d_dynamictriggers_whitelist.lua

        local whitelist_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Белый список"), 1, 1, 1, 40, function()

            f:Remove()

            D_DTrigs_OpenWhitelistEditor(ent)

        end, Color( 5, 5, 5, 255 ), Color( 20, 230, 90 ) )

        function whitelist_button:Think()

            local wl = ent.D_DynamicTrigger_Whitelist

            if ( istable(wl) && wl.enabled == true ) then
                self:D_SetText( D_DTrigs_T("Белый список ( включён )") )
            else
                self:D_SetText( D_DTrigs_T("Белый список ( выключен )") )
            end

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Белый список"), D_DTrigs_T("Точный список тех, кто может активировать триггер: конкретные игроки ( по SteamID ), команды/профессии/фракции, группы прав и классы Helix. Включённый белый список заменяет настройку рангов выше."), Color( 30, 230, 30 ), Color( 30, 150, 240 ), true, 20, 255  )
            end

        end

        whitelist_button:Dock(TOP)
        whitelist_button:DockMargin( 0, 5, 0, 5 )

        --My custom checkbox to activate or deactivate noclip players from triggering

        local start_should_with_noclip = ent.D_DynamicTrigger_PlayerTriggerOnNoclip 

        local player_can_with_noclip = D_Dtrigs_CustomCheckBox( scroll, start_should_with_noclip, D_DTrigs_T("Активировать в ноклипе"), 1, 1, 500, 50 )

        player_can_with_noclip:Dock(TOP)
        player_can_with_noclip:DockMargin( 20, 10, 20, 5 )

        function player_can_with_noclip:D_OnValChanged(val)
            ent.D_DynamicTrigger_PlayerTriggerOnNoclip = val
        end

        function player_can_with_noclip:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Активация триггера в ноклипе"), D_DTrigs_T("Если включено, игроки активируют триггер, даже находясь в ноклипе."), Color(20, 240, 20), Color( 20, 155, 240 ), true, 20, 255  )
            end

        end

        --Activation type lbl

        local act_type_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Тип триггера"), 1, 1, 1, 30 )

        act_type_lbl:Dock(TOP)
        act_type_lbl:DockMargin( 0, 10, 0, 5 )

        --activation type combobox

        local activation_type_combobox = D_DTrigs_CustomComboBox( scroll, ent.D_DynamicTrigger_TriggerType, 1, 1, 1, 1, 50, Color( 20, 245, 20, 255), 270 )

        settings_draw[ent:GetClass()].draw( ent, activation_type_combobox )

        function activation_type_combobox:D_OnChoiceSelected(name, val)
            ent.D_DynamicTrigger_TriggerType = name
        end

        function activation_type_combobox:Think()
            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Тип триггера"), D_DTrigs_T("Определяет поведение триггера: например, срабатывать один раз при каждом входе, только один раз и больше никогда и т.д."), Color( 30, 230, 30 ), Color( 30, 150, 240 ), true, 20, 255  )
            end
        end

        activation_type_combobox:Dock(TOP)
        activation_type_combobox:DockMargin( 0, 10, 0, 5 )


        --if this trigger should be active checkbox

        local trigger_should_be_active = D_Dtrigs_CustomCheckBox( scroll, ent.D_DynamicTrigger_TriggerActive, D_DTrigs_T("Триггер активен?"), 1, 1, 500, 50 )

        trigger_should_be_active:Dock(TOP)
        trigger_should_be_active:DockMargin( 20, 10, 20, 5 )

        function trigger_should_be_active:D_OnValChanged(val)
            ent.D_DynamicTrigger_TriggerActive = val
        end

        function trigger_should_be_active:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Активен ли триггер"), D_DTrigs_T("Если выключено, триггер ничего не делает. Некоторые команды ( этого или других триггеров ) могут принудительно включать и выключать триггер."), Color(20, 240, 20), Color( 20, 155, 240 ), true, 20, 255 )
            end

        end

        --starting branch lbl
        local start_brnch_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Начальная ветка"), 1, 1, 1, 30 )

        start_brnch_lbl:Dock(TOP)
        start_brnch_lbl:DockMargin( 0, 10, 0, 5 )

        --Starting branch combo box

        local starting_branch_combobox = D_DTrigs_CustomComboBox( scroll, ent.D_DynamicTrigger_StartingBranch, 1, 1, 1, 1, 50 )

        for _, branch in ipairs( D_DTriggers_CurrentEditingBranchesTbl ) do

            starting_branch_combobox:D_AddChoice(branch.Name, 1, D_DTrigs_T("Сделать начальной веткой триггера: ")..branch.Name )

        end

        function starting_branch_combobox:D_OnChoiceSelected(name, val)
            ent.D_DynamicTrigger_StartingBranch = name
        end

        function starting_branch_combobox:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Начальная ветка команд"), D_DTrigs_T("Ветка, которая выполняется, когда игрок входит в триггер. Эта настройка сохраняется в сохранениях карты и дубликатах. Временная команда смены ветки её не меняет: она действует только до конца матча."), Color(20, 240, 20), Color( 20, 155, 240 ), true, 20, 255  )
            end

        end

        starting_branch_combobox:Dock(TOP)
        starting_branch_combobox:DockMargin( 0, 10, 0, 5 )


    end

    

    --Save Preset Panel

    D_Dtrigs_SVPresetPanel = nil

    function D_DTrigs_SavePresetPanel(tbl_to_save)

        if ( !IsValid(D_DTriggers_MainEditor) ) then return end

        if ( IsValid(D_Dtrigs_SVPresetPanel) ) then
            D_Dtrigs_SVPresetPanel:Remove()
        end

        D_Dtrigs_SVPresetPanel = vgui.Create( "DFrame" )

        D_Dtrigs_SVPresetPanel:SetSize( ScrW() * 600/1920, ScrH() * 300/1080 )
        D_Dtrigs_SVPresetPanel:SetTitle( D_DTrigs_T("Сохранение пресета") )
        D_Dtrigs_SVPresetPanel:SetParent(D_DTriggers_MainEditor)
        D_Dtrigs_SVPresetPanel:SetDraggable(false)
        D_Dtrigs_SVPresetPanel:Center()

        D_Dtrigs_SVPresetPanel.FailTxt = ""
        D_Dtrigs_SVPresetPanel.FailDur = 0
        D_Dtrigs_SVPresetPanel.FailFade = 0

        function D_Dtrigs_SVPresetPanel:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
            draw.RoundedBox( 4, 0, 0, w, 25, Color( 250, 150, 30, 255) )
            
            --70 = escape
            if ( self.FailDur < CurTime() && self.FailFade > 0 ) then
                self.FailFade = math.Approach( self.FailFade, 0, 2 )
            end 

            draw.DrawText( self.FailTxt, "TargetID", w * 0.5, h * 0.25, Color(230, 20, 20, self.FailFade), TEXT_ALIGN_CENTER )
            
        end

        function D_Dtrigs_SVPresetPanel:SetFailText( duration, txt )
            self.FailDur = CurTime() + duration
            self.FailTxt = txt
            self.FailFade = 255
        end


        local brnch_name_txt = D_Dtrigs_CustomTxtBox( D_Dtrigs_SVPresetPanel, "", 100, 100, 400, 50, D_DTrigs_T("Введите имя") )

        local apply_but = D_DTrigs_CustomButton( D_Dtrigs_SVPresetPanel, D_DTrigs_T("Сохранить пресет"), 100, 190, 400, 40, function() 
        
            local name = string.Trim( brnch_name_txt:D_GetText() ) 

            if ( name == "" ) then
                D_Dtrigs_SVPresetPanel:SetFailText( 2, D_DTrigs_T("Введите корректное имя.") )
                return
            end

            if ( D_DTrigs_PresetExists(name) ) then
                D_DTrigs_ConfirmationPanel(D_DTrigs_T("Пресет уже существует. Перезаписать?") , name, function()
                    D_DTrigs_DeletePreset(name)
                    D_DTrigs_SavePreset(tbl_to_save, name)
                    D_Dtrigs_SVPresetPanel:Remove()
                end, function() end)
                return
            end

            D_DTrigs_SavePreset(tbl_to_save,name)

            D_Dtrigs_SVPresetPanel:Remove()
        
        end, Color( 20, 20, 20, 255))

        function apply_but:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Сохранение пресета"), D_DTrigs_T("Введите имя и нажмите сюда. Если пресет с таким именем уже есть, можно будет его перезаписать."), Color( 30, 230, 30 ), Color( 30, 150, 240 ), false, nil, 200 )
            end

        end


    end


    --Load Preset PANEL

    D_Dtrigs_LDPresetPanel = nil

    function D_DTrigs_LoadPresetPanel(tbl_to_apply, ent)

        if ( !IsValid(D_DTriggers_MainEditor) ) then return end

        if ( IsValid(D_Dtrigs_LDPresetPanel) ) then
            D_Dtrigs_LDPresetPanel:Remove()
        end

        D_Dtrigs_LDPresetPanel = vgui.Create( "DFrame" )

        D_Dtrigs_LDPresetPanel:SetSize( ScrW() * 800/1920, ScrH() * 900/1080 )
        D_Dtrigs_LDPresetPanel:SetTitle( D_DTrigs_T("Загрузка пресета") )
        D_Dtrigs_LDPresetPanel:SetParent(D_DTriggers_MainEditor)
        D_Dtrigs_LDPresetPanel:SetDraggable(false)

        D_Dtrigs_LDPresetPanel:Center()

        function D_Dtrigs_LDPresetPanel:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
            draw.RoundedBox( 4, 0, 0, w, 25, Color( 10, 120, 100, 255) )

        end

        local scroll = vgui.Create( "DScrollPanel", D_Dtrigs_LDPresetPanel)
        scroll:Dock(FILL)

        D_Dtrigs_LDPresetPanel.LoadedPresetsPans = {}

        function D_Dtrigs_LDPresetPanel:DrawPresets()

            for k, v in ipairs( self.LoadedPresetsPans ) do

                if ( IsValid(v) ) then
                    v:Remove()
                end

            end

            self.LoadedPresetsPans = {}

            for _, saves in ipairs( D_DTrigs_GetPresetList() ) do

                local real_name = preset_decode_name( return_name_withoutdot(saves) )
                
                local preset_button = D_DTrigs_CustomButton( scroll, real_name, 40, 90, 100, 50, function()
                
                    local new_tbl = D_DTrigs_LoadPreset(tbl_to_apply, real_name)
                    --if ( new_tbl != nil ) then
                        --D_DTriggers_CurrentEditingBranchesTbl = new_tbl
                    --end

                    --Function from d_dynamictriggers_important_methods.lua
                    D_Dtrig_LoadCommandEntities(tbl_to_apply, ent)
                    D_Dtrigs_LDPresetPanel:Remove()
                    
                    D_DTrigs_DrawBranches()
                
                end)

                function preset_button:DoRightClick()
                    D_DTrigs_ConfirmationPanel(D_DTrigs_T("Точно удалить пресет:") , real_name, function()
                        D_DTrigs_DeletePreset(real_name)
                        D_Dtrigs_LDPresetPanel:DrawPresets()
                    end, function() end)
                end

                function preset_button:Think()

                    if ( self:IsHovered() ) then
                        D_DTrigs_ToolTip( self, D_DTrigs_T("Пресет"), D_DTrigs_T("Левый клик - загрузить, правый - удалить ( с подтверждением )"), Color( 200, 150, 10 ), Color( 20, 100, 150 ), true, 20 )
                    end
        
                end 

                preset_button:DockMargin(5,5,5,5)
                preset_button:Dock(TOP)

                self.LoadedPresetsPans[#self.LoadedPresetsPans + 1] = preset_button

            end

        end

        D_Dtrigs_LDPresetPanel:DrawPresets()

    end



    --Branches drawing parts

    D_DTrigs_BranchesPanelDrawn = {}

    D_Dtrigs_BrnchsPanMain = nil

    function D_DTrigs_DrawBranches()

        for _, v in ipairs(D_DTrigs_BranchesPanelDrawn) do
            if ( IsValid(v) ) then
                v:Remove()
            end
        end

        D_DTrigs_BranchesPanelDrawn = {}

        if ( #D_DTriggers_CurrentEditingBranchesTbl <= 0 ) then return end

        if ( !IsValid(D_DTriggers_BranchesPanel_Scroll) ) then return end

        local scroll = D_DTriggers_BranchesPanel_Scroll

        if ( IsValid(D_Dtrigs_BrnchsPanMain) ) then
            D_Dtrigs_BrnchsPanMain:Remove()
        end

        D_Dtrigs_BrnchsPanMain = vgui.Create("DPanel", scroll )

        local x,y = 0,0

        local x_size = 380
        local y_size = 400

        local x_origin,y_origin = 20, 20

        local cellsize_x = 390
        local cellsize_y = 410

        local divider = math.Clamp( math.ceil(#D_DTriggers_CurrentEditingBranchesTbl / 3), 1, 999999 )

        D_Dtrigs_BrnchsPanMain:Dock(TOP)
        -- cellsize_y + y_origin = 430, then we make 310 * divider, but decrease 20 * divider - 1, 20 because y_origin is 20
        D_Dtrigs_BrnchsPanMain:SetTall( ScrH() * (( 430 * divider) - ( 20 * (divider - 1 )) )/1080 )


        function D_Dtrigs_BrnchsPanMain:Paint(w,h)
        end

        for _, branch in ipairs( D_DTriggers_CurrentEditingBranchesTbl ) do

            if ( x >= 3 ) then
                y = y + 1
                x = 0
            end


            local pan = vgui.Create( "DPanel", D_Dtrigs_BrnchsPanMain )

            pan:SetPos( ScrW() * ( x * cellsize_x + x_origin )/1920, ScrH() * ( y * cellsize_y + y_origin )/1080 )
            pan:SetSize( ScrW() * ( x_size )/1920, ScrH() * ( y_size)/1080 )

            function pan:Paint(w,h)
                draw.RoundedBox( 4, 0, 0, w, h, Color( 25, 25, 25, 255) )

                surface.SetDrawColor(20,20,20,255)
                surface.DrawRect(0, 0, w, h * 0.15)

                draw.DrawText( branch.Name, "TargetID", w * 0.5, 15, Color(20,240,20,255), TEXT_ALIGN_CENTER )
            end

            --Scroll of commands
            local scroll_commnads = vgui.Create("DScrollPanel", pan )
            scroll_commnads:SetPos( 0, ScrH() * 45/1080 )
            scroll_commnads:SetSize( ScrW() * x_size/1920, ScrH() * 320/1080 )
            function scroll_commnads:Paint(w,h)
                draw.RoundedBox( 4, 0, 0, w, h, Color( 34, 34, 34, 255) )
            end

            scroll_commnads:Receiver( "DRAGON_ScrollReceiveCOmmandsdnp", function( self, panels, dp, ind, x, y )
        
                if ( dp == false ) then return end

                if ( panels[1] == self ) then
                    return
                end

                if ( panels[1].branch == nil ) then
                    return
                end

                if ( panels[1].branch == branch.Name ) then
                    return
                end

                local sv_t = panels[1].t[panels[1].index]

                table.remove( panels[1].t, panels[1].index )
            
                table.insert( D_DTriggers_CurrentEditingBranchesTbl[_].Commands, sv_t)

                D_DTrigs_DrawBranches()
        
            end)

            --Customization of scroll of commands
            local commands_edit = scroll_commnads:GetVBar()
            function commands_edit:Paint(w, h)
                surface.SetDrawColor(0, 0, 0, 30)
                surface.DrawRect(0, 0, w, h)
            end
            function commands_edit.btnUp:Paint(w, h)
                surface.SetDrawColor(20, 20, 50)
                surface.DrawRect(0, 0, w, h)
            end
            function commands_edit.btnDown:Paint(w, h)
                surface.SetDrawColor(20, 20, 50)
                surface.DrawRect(0, 0, w, h)
            end
            function commands_edit.btnGrip:Paint(w, h)
                draw.RoundedBox(8, 0, 0, w, h, Color(100, 10, 10))
            end

            --Add Command Button

            local add_command = vgui.Create("DButton", pan )
            add_command:SetSize( ScrW() * 190/1920, ScrH() * 40/1080 )
            add_command:SetPos( 0, ScrH() * 365/1080 )
            add_command:SetText("")

            function add_command:Paint(w,h)
                surface.SetDrawColor(15,55,15,255)
                surface.DrawRect(0, 0, w, h)
                D_DTrigs_DrawFit( D_DTrigs_T("Добавить команду"), "TargetID", w * 0.5, h * 0.25, Color(20,240,20,255), TEXT_ALIGN_CENTER, w - 8 )


            end

            function add_command:DoClick()
                D_DTriggers_AddCommandPanel( branch.Name, branch.Commands )
            end


            --Remove branch Button
            local Remove_branch = vgui.Create("DButton", pan )
            Remove_branch:SetSize( ScrW() * 190/1920, ScrH() * 40/1080 )
            Remove_branch:SetPos( ScrW() * 190/1920, ScrH() * 365/1080 )
            Remove_branch:SetText("")

            function Remove_branch:Paint(w,h)            

                surface.SetDrawColor(55,15,15,255)
                surface.DrawRect(0, 0, w, h)
                D_DTrigs_DrawFit( D_DTrigs_T("Удалить ветку"), "TargetID", w * 0.5, h * 0.25, Color(240,20,20,255), TEXT_ALIGN_CENTER, w - 8 )
            end

            function Remove_branch:DoClick()
                D_DTrigs_ConfirmationPanel(D_DTrigs_T("Точно удалить ветку:") , branch.Name, function()
                    D_DTrigs_CL_RemoveBranchByName(D_DTriggers_CurrentEditingBranchesTbl, branch.Name)
                    D_DTrigs_DrawBranches()
                end, function() end)
            end

            --Here we'll take care of rendering each button for each command

            for k, v in ipairs( branch.Commands ) do

                local but = D_DTrigs_CustomButton( scroll_commnads, k..": "..v.Name, 10, ( 45 * ( k - 1) + 5 ), x_size - 20, 40, function() end, Color( 10, 10, 10), Color( 20, 240, 210), "TargetIDSmall")

                but.branch = branch.Name
                but.index = k

                but.t = branch.Commands 

                function but:Think()

                    local tip = (D_DTrigs_T("[ЛКМ] - настройки, [ПКМ] - порядок и ветка, [L-CTRL + ПКМ] - быстро удалить, [зажать ЛКМ] - перетащить ( так меняется порядок команд и их ветка )"))

                    if ( self:IsHovered() && !input.IsMouseDown(107) ) then
                        D_DTrigs_ToolTip( self, "", tip, Color(20, 240, 20), Color( 20, 155, 240 ), false, nil , 200 )
                    end

                end

                function but:DoClick()
                    D_DTrigs_OpenCommandEditor( v.Name, v, branch.Name )
                end

                function but:DoRightClick()

                    if ( input.IsKeyDown(83) ) then

                        table.remove( branch.Commands, k)
                        D_DTrigs_DrawBranches()

                        return
                    end

                    D_DTrigs_IndexationSettings( branch.Commands, branch.Name, k, v )
                end

                but:Receiver( "Dragonred_cmddragndrop_index", function( self, panels, dp, ind, x, y )
                
                    if ( dp == false ) then return end

                    if ( panels[1] == self ) then
                        return
                    end

                    if ( panels[1].branch == nil ) then
                        return
                    end

                    local sv_t = panels[1].t[panels[1].index]

                    table.remove( panels[1].t, panels[1].index )

                    table.insert( self.t, self.index, sv_t )

                    D_DTrigs_DrawBranches()
                
                end)

                but:Droppable( "Dragonred_cmddragndrop_index" )
                but:Droppable("DRAGON_ScrollReceiveCOmmandsdnp")

            end

            D_DTrigs_BranchesPanelDrawn[#D_DTrigs_BranchesPanelDrawn + 1] = pan

            x = x + 1

        end


    end


    --The Editor of a command that will have it's layout customized based on the command

    D_DTriggers_CommandEditorPanel = nil

    function D_DTrigs_OpenCommandEditor( cmd_name, cmd_tbl, branch_name )

        if ( !IsValid(D_DTriggers_MainEditor) ) then return end

        if ( D_DTriggers_Command_EditPanel[cmd_name] == nil ) then
            return
        end

        if ( cmd_tbl == nil ) then return end

        if ( IsValid(D_DTriggers_CommandEditorPanel) ) then
            D_DTriggers_CommandEditorPanel:Remove()
        end
        

        D_DTriggers_CommandEditorPanel = vgui.Create( "DFrame" )

        D_DTriggers_CommandEditorPanel:SetSize( ScrW() * 600/1920, ScrH() * 750/1080 )
        D_DTriggers_CommandEditorPanel:Center()
        D_DTriggers_CommandEditorPanel:MakePopup()
        D_DTriggers_CommandEditorPanel:SetTitle( D_DTrigs_T("Редактирование команды: ")..D_DTrigs_L(cmd_name))
        D_DTriggers_CommandEditorPanel:SetDraggable(false)

        D_DTriggers_MainEditor:SetVisible(false)

        function D_DTriggers_CommandEditorPanel:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
            draw.RoundedBox( 4, 0, 0, w, 25, Color( 10, 10, 70, 255) )

            if ( !IsValid(D_DTriggers_MainEditor) ) then
                self:Remove()
                return
            end

            if ( dragon_keypressed( 70 ) ) then
                self:Close()
            end


        end

        function D_DTriggers_CommandEditorPanel:OnClose()
            D_DTriggers_MainEditor:SetVisible(true)

            --Url Testing sound to stop on closing panel, variable from s_ambiencesound.lua
            if ( IsValid(D_DYNAMICTRIG_TestingURLSound) && D_DYNAMICTRIG_TestingURLSound != nil ) then
                D_DYNAMICTRIG_TestingURLSound:Stop()
            end

        end

        local my_scroll = vgui.Create("DScrollPanel", D_DTriggers_CommandEditorPanel )
        my_scroll:Dock(FILL)
        
        local commands_scroll = my_scroll:GetVBar()
        function commands_scroll:Paint(w, h)
            surface.SetDrawColor(0, 0, 0, 30)
            surface.DrawRect(0, 0, w, h)
        end
        function commands_scroll.btnUp:Paint(w, h)
            surface.SetDrawColor(20, 20, 50)
            surface.DrawRect(0, 0, w, h)
        end
        function commands_scroll.btnDown:Paint(w, h)
            surface.SetDrawColor(20, 20, 50)
            surface.DrawRect(0, 0, w, h)
        end
        function commands_scroll.btnGrip:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(100, 10, 10))
        end

        D_DTriggers_Command_EditPanel[cmd_name].showlayout( D_DTriggers_CommandEditorPanel, my_scroll, cmd_tbl, D_DTriggers_CurrentEditingBranchesTbl, branch_name )

    end

    D_DTrigs_IndexationSetsPanel = nil

    --Shows the Settings of indexation for the right clicked command, will include my combo box to edit position and a Remove command button
    function D_DTrigs_IndexationSettings( brnch_commands_tbl, branch_name, cmd_index, command_tbl )

        if ( !IsValid(D_DTriggers_MainEditor) ) then
            return
        end

        if ( IsValid(D_DTrigs_IndexationSetsPanel) ) then
            D_DTrigs_IndexationSetsPanel:Remove()
        end

        D_DTrigs_IndexationSetsPanel = vgui.Create("DFrame")

        local f = D_DTrigs_IndexationSetsPanel

        f:SetSize( ScrW() * 600/1920, ScrH() * 550/1080 )
        f:SetTitle( D_DTrigs_T("Порядок и ветка команды") )
        f:SetDraggable(false)

        f:SetParent(D_DTriggers_MainEditor)

        f:Center()

        function f:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
            draw.RoundedBox( 4, 0, 0, w, 25, Color( 140, 10, 140, 255) )
        end

        local t_x = D_DTrigs_T("Ветка: ")..branch_name..D_DTrigs_T(" | Команда: ")..cmd_index..": "..D_DTrigs_L(command_tbl.Name)

        local brnc_cmd_lbl = D_DTrigs_CentralizedLbl( f, t_x, 50, 50, 500, 40 )


        --Change command index order

        local brnch_index_lbl = D_DTrigs_CentralizedLbl( f, D_DTrigs_T("Номер команды по порядку: "), 100, 100, 400, 40, Color( 20, 235, 20) )

        local index_combobox_select = D_DTrigs_CustomComboBox( f, cmd_index, cmd_index, 100, 150, 400, 50, Color( 20, 20, 230), 350 )

        for i = 1, #brnch_commands_tbl do
            index_combobox_select:D_AddChoice( i, i)
        end

        local apply_index = D_DTrigs_CustomButton( f, D_DTrigs_T("Применить новый номер"), 100, 210, 400, 40, function() 
            
            if ( index_combobox_select:D_GetRealValue() == cmd_index ) then
                return
            end

            local sv_t = brnch_commands_tbl[cmd_index]

            table.remove( brnch_commands_tbl, index_combobox_select:D_GetRealValue() )

            table.insert( brnch_commands_tbl, index_combobox_select:D_GetRealValue(), sv_t )

            f:Remove()

            D_DTrigs_DrawBranches()

        end, Color( 20, 110, 20, 255), Color( 20, 220, 20, 255))


        function apply_index:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Смена порядка"), D_DTrigs_T("Ставит команду на номер, выбранный в списке. Если это уже её номер, ничего не произойдёт."), Color( 30, 230, 30 ), Color( 30, 150, 240 ), nil, nil, 240 )
            end

        end

        --Change Branch Combobox

        local branch_name_lbl = D_DTrigs_CentralizedLbl( f, D_DTrigs_T("Перенести команду в ветку: "), 100, 260, 400, 40, Color( 240, 235, 20) )

        local branches_combobox = D_DTrigs_CustomComboBox( f, branch_name, branch_name, 100, 310, 400, 50, Color( 20, 20, 230), 300 )


        for _, branch in ipairs( D_DTriggers_CurrentEditingBranchesTbl ) do
            branches_combobox:D_AddChoice( branch.Name, branch.Name)
        end

        local apply_new_branc = D_DTrigs_CustomButton( f, D_DTrigs_T("Перенести в ветку"), 100, 370, 400, 40, function() 

            if ( branches_combobox:D_GetNameValue() == branch_name ) then return end
            
            local sv_t = brnch_commands_tbl[cmd_index]

            table.remove( brnch_commands_tbl, cmd_index )

            for _, branch in ipairs( D_DTriggers_CurrentEditingBranchesTbl ) do

                if ( branch.Name == branches_combobox:D_GetNameValue() ) then

                    branch.Commands[#branch.Commands + 1] = sv_t
                    break
                end

            end

            f:Remove()

            D_DTrigs_DrawBranches()

        end, Color( 230, 200, 10, 85), Color( 230, 220, 20, 255))


        function apply_new_branc:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Перенос в другую ветку"), D_DTrigs_T("Убирает команду из текущей ветки и добавляет её с теми же настройками в другую. Если выбрана её же ветка, ничего не произойдёт."), Color( 230, 200, 30 ), Color( 230, 150, 20 ), nil, nil, 240 )
            end

        end



        --Create Copy and Remove buttons below

        local create_copy = D_DTrigs_CustomButton( f, D_DTrigs_T("Создать копию команды"), 100, 440, 400, 40, function() 

            --A full copy: every setting of the command comes along, also the ones of the newer commands,
            --and the entities it uses are still the same entities ( table.Copy does not clone entities )
            local tbl = table.Copy( command_tbl )

            brnch_commands_tbl[#brnch_commands_tbl + 1] = tbl
            f:Remove()
            D_DTrigs_DrawBranches()
        end, Color( 110, 20, 180, 150 ), Color( 250, 20, 180 ) )

        function create_copy:Think()
            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Создание копии"), D_DTrigs_T("Создаёт копию этой команды: новую команду со всеми теми же настройками."), Color( 220, 10, 200 ), Color( 200, 10, 250 ), nil, nil, 230 )
            end
        end

        local remove_command_button = D_DTrigs_CustomButton( f, D_DTrigs_T("Удалить команду"), 100, 490, 400, 40, function() 
            table.remove( brnch_commands_tbl, cmd_index)
            f:Remove()
            D_DTrigs_DrawBranches()
        end, Color( 50, 20, 20 ), Color( 250, 20, 20 ) )

        function remove_command_button:Think()
            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Удаление команды"), D_DTrigs_T("Удаляет команду из ветки."), Color( 150, 10, 10 ), Color( 230, 10, 10 ), nil, nil, 220 )
            end
        end

    end

    D_DTriggers_AddingCommandPanel = nil

    --This is what we have to do next dragon, then the Remove branch confirmation panel, then setup the pre-cached table of command type creation data in d_dynamictriggers_commandtypesdatas.lua
    -- and also setup the pre-cached table of the execution of commands for the coroutine in d_dynamictriggers_commandsexecutiondata.lua
    -- The Creation of the panel and it's elements to costumize the data of the tbl will be stored in d_dynamictriggers_commandspanels.lua

    function D_DTriggers_AddCommandPanel( branch_name, commands_tbl )

        if ( !IsValid(D_DTriggers_MainEditor) ) then return end
        if ( commands_tbl == nil ) then return end

        if ( IsValid(D_DTriggers_AddingCommandPanel) ) then
            D_DTriggers_AddingCommandPanel:Remove()
        end

        D_DTriggers_AddingCommandPanel = vgui.Create( "DFrame" )

        D_DTriggers_AddingCommandPanel:SetSize( ScrW() * 600/1920, ScrH() * 300/1080 )
        D_DTriggers_AddingCommandPanel:SetTitle( D_DTrigs_T("Добавление команды в ветку: ")..branch_name)
        D_DTriggers_AddingCommandPanel:SetParent(D_DTriggers_MainEditor)
        D_DTriggers_AddingCommandPanel:SetDraggable(false)

        D_DTriggers_AddingCommandPanel:Center()

        D_DTriggers_AddingCommandPanel.FailTxt = ""
        D_DTriggers_AddingCommandPanel.FailDur = 0
        D_DTriggers_AddingCommandPanel.FailFade = 0

        function D_DTriggers_AddingCommandPanel:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
            draw.RoundedBox( 4, 0, 0, w, h * 0.1, Color( 10, 70, 10, 255) )

            if ( self.FailDur < CurTime() && self.FailFade > 0 ) then
                self.FailFade = math.Approach( self.FailFade, 0, 2 )
            end 
            draw.DrawText( self.FailTxt, "TargetID", w * 0.5, h * 0.25, Color(230, 20, 20, self.FailFade), TEXT_ALIGN_CENTER )
            
        end

        function D_DTriggers_AddingCommandPanel:SetFailText( duration, txt )
            self.FailDur = CurTime() + duration
            self.FailTxt = txt
            self.FailFade = 255
        end


        
        local command_choosing_combobox = D_DTrigs_CustomGridBox( D_DTriggers_AddingCommandPanel, D_DTrigs_T("Выберите команду"), 1, 100, 120, 400, 40, 3, {
            x_size = ScrW() * 0.65,
            left_pos = ScrW() * 0.2,
            y_size = 410,
            use_Searchbar = true,
        },
        Color( 10, 230, 10 ) )

        function command_choosing_combobox:Think()
            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор команды"), D_DTrigs_T("Выберите команду и нажмите «Применить», чтобы добавить её в ветку"), Color( 30, 230, 30 ), Color( 30, 150, 240 ) )
            end
        end

        for command_id, c_tbl in ipairs( D_DTrigs_GetCommandCreationTbl() ) do

            local t = c_tbl.new_tbl(D_DTriggers_CurrentEditingEntity, branch_name)

            local tip = ( D_DTrigs_GetCommandToolTip(t.Name) or "")
            command_choosing_combobox:D_AddChoice( t.Name, 1, tip )
        end

        local av_commands = D_DTrigs_GetCommandCreationTbl()

        D_DTrigs_CustomButton( D_DTriggers_AddingCommandPanel, D_DTrigs_T("Применить"), 100, 190, 400, 40, function() 
        
            if ( D_DTrig_GetCommandTypeData(command_choosing_combobox:D_GetNameValue(), D_DTriggers_CurrentEditingEntity, branch_name ) == nil ) then
                D_DTriggers_AddingCommandPanel:SetFailText( 2, D_DTrigs_T("Выберите команду из списка.") )
                return
            end

            local cmd = D_DTrig_GetCommandTypeData( command_choosing_combobox:D_GetNameValue(), D_DTriggers_CurrentEditingEntity, branch_name ) 

            if ( cmd == nil ) then return end

            commands_tbl[#commands_tbl + 1] = cmd

            D_DTriggers_AddingCommandPanel:Remove()

            D_DTrigs_DrawBranches()
        
        end, Color( 20, 20, 20, 255))

    end


    --This will handle the Add new branch panel


    D_DTrigs_AddNewBranchPanel = nil

    function D_DTriggers_AddBranchPanel()

        if ( !IsValid(D_DTriggers_MainEditor) ) then return end

        if ( IsValid(D_DTrigs_AddNewBranchPanel) ) then
            D_DTrigs_AddNewBranchPanel:Remove()
        end

        D_DTrigs_AddNewBranchPanel = vgui.Create( "DFrame" )

        D_DTrigs_AddNewBranchPanel:SetSize( ScrW() * 600/1920, ScrH() * 300/1080 )
        D_DTrigs_AddNewBranchPanel:SetTitle( D_DTrigs_T("Добавление ветки") )
        D_DTrigs_AddNewBranchPanel:SetParent(D_DTriggers_MainEditor)
        D_DTrigs_AddNewBranchPanel:SetDraggable(false)

        D_DTrigs_AddNewBranchPanel:Center()

        D_DTrigs_AddNewBranchPanel.FailTxt = ""
        D_DTrigs_AddNewBranchPanel.FailDur = 0
        D_DTrigs_AddNewBranchPanel.FailFade = 0

        function D_DTrigs_AddNewBranchPanel:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
            draw.RoundedBox( 4, 0, 0, w, 25, Color( 10, 70, 80, 255) )

            if ( self.FailDur < CurTime() && self.FailFade > 0 ) then
                self.FailFade = math.Approach( self.FailFade, 0, 2 )
            end 

            draw.DrawText( self.FailTxt, "TargetID", w * 0.5, h * 0.25, Color(230, 20, 20, self.FailFade), TEXT_ALIGN_CENTER )
            
        end

        function D_DTrigs_AddNewBranchPanel:SetFailText( duration, txt )
            self.FailDur = CurTime() + duration
            self.FailTxt = txt
            self.FailFade = 255
        end


        local brnch_name_txt = D_Dtrigs_CustomTxtBox( D_DTrigs_AddNewBranchPanel, "", 100, 100, 400, 50, D_DTrigs_T("Введите имя") )

        local apply_but = D_DTrigs_CustomButton( D_DTrigs_AddNewBranchPanel, D_DTrigs_T("Добавить ветку"), 100, 190, 400, 40, function() 
        
            local name = string.Trim( brnch_name_txt:D_GetText() ) 

            if ( name == "" ) then
                D_DTrigs_AddNewBranchPanel:SetFailText( 2, D_DTrigs_T("Введите корректное имя.") )
                return
            end

            if ( D_DTrigs_BranchExistsByNameCl(D_DTriggers_CurrentEditingBranchesTbl, name ) ) then
                D_DTrigs_AddNewBranchPanel:SetFailText( 2, D_DTrigs_T("Ветка с таким именем уже есть!") )
                return
            end

            D_DTriggers_CurrentEditingBranchesTbl[#D_DTriggers_CurrentEditingBranchesTbl + 1] = { Name = name, Commands = {} }

            D_DTrigs_AddNewBranchPanel:Remove()

            D_DTrigs_DrawBranches()
        
        end, Color( 20, 20, 20, 255))

        function apply_but:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Добавление ветки"), D_DTrigs_T("Введите имя и нажмите сюда, чтобы добавить ветку с этим именем"), Color( 30, 230, 30 ), Color( 30, 150, 240 ) )
            end

        end

    end

    --Checks if branch name exists in the branches tbl

    function D_DTrigs_BranchExistsByNameCl( brnch_tbl, brnch_name ) 

        if ( brnch_tbl == nil ) then
            return false
        end

        for _, branches in ipairs( brnch_tbl ) do

            if ( branches.Name == brnch_name ) then
                return true
            end

        end

        return false

    end

    --Confirm Removing Branch panel

    D_Dtrigs_RemoveBranchPanel = nil

    function D_DTrigs_ConfirmationPanel(sure_text, head_title, confirm_action, cancel_action)

        if ( !IsValid(D_DTriggers_MainEditor) ) then return end

        if ( IsValid(D_Dtrigs_RemoveBranchPanel) ) then
            D_Dtrigs_RemoveBranchPanel:Remove()
        end

        D_Dtrigs_RemoveBranchPanel = vgui.Create( "DFrame" )

        D_Dtrigs_RemoveBranchPanel:SetSize( ScrW() * 600/1920, ScrH() * 300/1080 )
        D_Dtrigs_RemoveBranchPanel:SetTitle( D_DTrigs_T("Подтверждение") )
        D_Dtrigs_RemoveBranchPanel:SetParent(D_DTriggers_MainEditor)
        D_Dtrigs_RemoveBranchPanel:SetDraggable(false)

        D_Dtrigs_RemoveBranchPanel:Center()

        function D_Dtrigs_RemoveBranchPanel:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
            draw.RoundedBox( 4, 0, 0, w, 25, Color( 210, 20, 20, 255) )
        end

        local are_sure_lbl = D_DTrigs_CentralizedLbl( D_Dtrigs_RemoveBranchPanel, sure_text, 50, 50, 500, 50, Color( 200, 10, 200), "CreditsText" )

        local brnch_n_lbl = D_DTrigs_CentralizedLbl( D_Dtrigs_RemoveBranchPanel, head_title, 50, 110, 500, 50, Color( 20, 210, 20), "CreditsText", 0.25, Color( 10, 10, 10 ) )

        local confirm_button = D_DTrigs_CustomButton( D_Dtrigs_RemoveBranchPanel, D_DTrigs_T("Да"), 100, 190, 150, 40, function() 
            D_Dtrigs_RemoveBranchPanel:Remove()
            confirm_action()
        end, Color( 20, 20, 20, 255), Color( 20, 120, 20 ))

        function confirm_button:Think()

            if ( self:IsHovered() ) then
                self:D_SetTextCol( Color( 20, 230, 20 ) )
                return
            end

            self:D_SetTextCol( Color( 20, 120, 20 ) )

        end 

        local disagree_button = D_DTrigs_CustomButton( D_Dtrigs_RemoveBranchPanel, D_DTrigs_T("Нет"), 350, 190, 150, 40, function() 
            D_Dtrigs_RemoveBranchPanel:Remove()
            cancel_action()
        end, Color( 20, 20, 20, 255), Color( 120, 20, 20 ))


        --To make the text glow brighter when hovered
        function disagree_button:Think()

            if ( self:IsHovered() ) then
                self:D_SetTextCol( Color( 230, 20, 20 ) )
                return
            end

            self:D_SetTextCol( Color( 120, 20, 20 ) )

        end 

    end

    function D_DTrigs_CL_RemoveBranchByName( brnch_tbl, name )

        if ( brnch_tbl == nil ) then return end

        for _, branches in ipairs( brnch_tbl ) do

            if ( branches.Name == name ) then
                table.remove( brnch_tbl, _ )
                return
            end

        end

    end

end