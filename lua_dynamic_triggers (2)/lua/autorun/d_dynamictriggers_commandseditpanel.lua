
--Here we'll keep all the methods to execute to how the design of the command-editing panel should look like and what elements it should have
if !CLIENT then return end

D_DTriggers_Command_EditPanel = {}

--Use this for every command that uses entities
local warning_about_using_entities = D_DTrigs_T("Информация, по которой энтити заново привязывается к команде после дубликата триггера или загрузки сохранения, записывается ТОЛЬКО в момент выбора энтити. Если после выбора изменить его позицию, модель или класс, привязка сломается и команда получит недействительный ( Null ) энтити. Тогда выберите энтити для команды заново. Чтобы триггеры постоянно обновляли эти данные сами, включите серверный конвар dragon_dynamictriggers_constantlyupdateentitydata 1, но это может повлиять на производительность. Предупреждение не касается команд, которые используют собственный триггер ( когда в поле выбранного энтити написано «этот триггер» ). И для всех команд: если энтити недействителен, команда пропускается.")

--To Save Lines and memory, we will leave these methods here for prepared editing stuff

function D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

    local plys_rank_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("На каких игроков действует"), 10, 10, 100, 35, Color( 240, 240, 240 ) )
    plys_rank_lbl:DockMargin(5,5,5,5)
    plys_rank_lbl:Dock(TOP)

    local plys_rank = D_DTrigs_CustomComboBox( scroll, cmd_tbl.PlayersRanks, cmd_tbl.PlayersRanks, 1, 1, 200, 40, Color( 10, 240, 10 ) )

    --Tables from d_dynamictriggers_cmds_execution.lua
    for _, rank in ipairs( D_DTrigs_PlyRanksForCmd ) do
        plys_rank:D_AddChoice( rank, rank, D_DTrigs_PlyRanksForCmd_ToolTips[rank])
    end

    function plys_rank:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.PlayersRanks = choice_name
    end

    function plys_rank:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("На кого подействует команда"), D_DTrigs_T("Выбор игроков, на которых подействует команда. Например, «Активатор» - только на активировавшего, «Только игроки» - на всех, кто не админ и не хост."), Color( 210, 230, 20 ), Color( 20, 210, 240 ), true, 20  )
        end

    end

    plys_rank:DockMargin(5,5,5,5)
    plys_rank:Dock(TOP)

end

function D_Dtrig_RenderTextEditPanel( panel, scroll, cmd_tbl )

    local text_to_apply_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Текст для показа:"), 10, 10, 100, 35, Color( 220, 230, 220 ) )

    text_to_apply_lbl:DockMargin(5,5,5,5)
    text_to_apply_lbl:Dock(TOP)

    --Text entry background workaround

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 200/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 15, 15, 15, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --the text to apply
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(true)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "TargetID")
    TextInfo_Text:SetValue(cmd_tbl.TxtInfo.Txt)

    TextInfo_Text:SetTextColor(cmd_tbl.TxtInfo.Starter_Color)

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))

    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        cmd_tbl.TxtInfo.Txt = txt
    end



    --Text commands list button

    local check_text_commands_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Список текстовых команд"), 100, 190, 400, 40, function() 
        
        --Method from this script, down below all dictionary values
        D_Dtrigs_Txt_ShowCommandsPanel()

        panel:SetVisible(false)

    end, Color( 20, 20, 60, 255), Color( 10, 230, 250 ))

    check_text_commands_button:DockMargin(5,5,5,5)
    check_text_commands_button:Dock(TOP)

    function check_text_commands_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Текстовые команды окна"), D_DTrigs_T("В текстовом окне можно использовать особые команды: символ / и буква команды. С ними текст получается живее. Нажмите кнопку, чтобы посмотреть список команд и как ими пользоваться."), Color( 30, 240, 230 ), Color( 150, 190, 20 ), true, 20 )
        end

    end


    --Type speed slider

    local type_speed_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость печати:"), 10, 10, 100, 35, Color( 220, 230, 220 ) )

    type_speed_lbl:DockMargin(5,5,5,5)
    type_speed_lbl:Dock(TOP)

    function type_speed_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость эффекта печати"), D_DTrigs_T("Текст появляется по одной букве, как на печатной машинке. Здесь задаётся задержка между буквами."), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end

    end 

    local type_speed = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Скорость печати: "), cmd_tbl.TxtInfo.Starter_Type_Speed, 0.03, 1, 2, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local type_speed_slider = type_speed:D_GetNumSlider()

    function type_speed_slider:OnValueChanged(val)
        cmd_tbl.TxtInfo.Type_Speed = val
        cmd_tbl.TxtInfo.Starter_Type_Speed = val
    end

    type_speed:DockMargin(5,5,5,5)
    type_speed:Dock(TOP)

    --Fonts part

    local type_font_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Шрифт текста:"), 10, 10, 100, 35, Color( 220, 230, 220 ) )

    type_font_lbl:DockMargin(5,5,5,5)
    type_font_lbl:Dock(TOP)

    function type_font_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Шрифт текста"), D_DTrigs_T("Шрифт, которым текст будет показан в окне."), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end

    end 

    local available_fonts = {
        "TargetID",
        "CloseCaption_Bold",
        "CloseCaption_BoldItalic",
        "CloseCaption_Italic",
        "ChatFont",
        "Default",
        "DefaultFixed",
        "HudDefault",
        "Trebuchet18",
        "Trebuchet24",
        --Created in d_dynamictriggers_textbox.lua with the extended character set ( Cyrillic and the other non-English alphabets )
        "DTrigs_Roboto_24",
        "DTrigs_Roboto_Bold_26",
        "DTrigs_Roboto_34"
    }

    local fonts_options = D_DTrigs_CustomComboBox( scroll, cmd_tbl.TxtInfo.Txt_Font, cmd_tbl.TxtInfo.Txt_Font, 1, 1, 200, 40, Color( 10, 240, 10 ), 230 )

    for _, fonts in pairs( available_fonts ) do
        fonts_options:D_AddChoice( fonts, fonts, D_DTrigs_T("Установить шрифт: ")..fonts)
    end

    function fonts_options:D_OnChoiceSelected(choice_name, choice_value)
        cmd_tbl.TxtInfo.Txt_Font = choice_name
        --TextInfo_Text:SetFontInternal(choice_name)
    end

    fonts_options:Dock(TOP)
    fonts_options:DockMargin(5,5,5,5)
    


    --Should play typing sounds?

    local play_typing_sounds = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.TxtInfo.Play_Typing_Sounds, D_DTrigs_T("Звуки печати: "), 1, 1, 550, 50, Color(10, 120, 140) )

    function play_typing_sounds:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Звуки печати"), D_DTrigs_T("Проигрывать ли звук на каждую напечатанную букву. Пока доступны только звуки клавиатуры из стандартных звуков GMod."), Color( 90, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end


    end

    play_typing_sounds:DockMargin(5,5,5,5)
    play_typing_sounds:Dock(TOP)

    function play_typing_sounds:D_OnValChanged(val)
        cmd_tbl.TxtInfo.Play_Typing_Sounds = val
    end


    --Should player be able to walk?


    
    local player_can_move = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.TxtInfo.Allow_Player_To_Move, D_DTrigs_T("Разрешить игроку двигаться: "), 1, 1, 550, 50, Color(200, 10, 140) )

    function player_can_move:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Движение при открытом тексте"), D_DTrigs_T("Сможет ли игрок ходить и осматриваться, пока показывается текст"), Color( 230, 10, 240 ), Color( 30, 150, 240 ), true, 20 )
        end


    end

    function player_can_move:D_OnValChanged(val)
        cmd_tbl.TxtInfo.Allow_Player_To_Move = val
    end

    player_can_move:DockMargin(5,5,5,5)
    player_can_move:Dock(TOP)


    --Overwrite textboxes

    local overwrite_textboxes = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.TxtInfo.Over_Write_TextBoxes, D_DTrigs_T("Заменять ожидающие окна: "), 1, 1, 550, 50, Color(15, 244, 244) )

    function overwrite_textboxes:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Замена ожидающих текстовых окон"), D_DTrigs_T("Обычно новое текстовое окно ждёт, пока игрок закроет предыдущее. С этой опцией все ожидающие окна убираются и сразу показывается это. Если перед этой командой стоит текстовое окно с ожиданием, команда выполнится только после его закрытия."), Color( 30, 170, 110 ), Color(15, 244, 244), true, 20 )
        end


    end

    function overwrite_textboxes:D_OnValChanged(val)
        cmd_tbl.TxtInfo.Over_Write_TextBoxes = val
    end

    overwrite_textboxes:DockMargin(5,5,5,5)
    overwrite_textboxes:Dock(TOP)


    --Text Color

    local txt_col_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Цвет текста:"), 10, 10, 100, 35, Color( 220, 230, 220 ) )

    txt_col_lbl:DockMargin(5,5,5,5)
    txt_col_lbl:Dock(TOP)

    function txt_col_lbl:Think()

        if (self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Начальный цвет текста"), D_DTrigs_T("Цвет, которым текст начинается. Действует, пока вы не смените его командой /c[r,g,b] внутри текста."), Color( 255, 90, 10 ), Color( 30, 150, 240 ), true, 20 )
        end
        
        self:D_SetTextColor(cmd_tbl.TxtInfo.Starter_Color)

    end 

    local txt_col_mixer = D_Dtrigs_CustomColMixer( scroll, cmd_tbl.TxtInfo.Starter_Color, 1, 1, 200, 200 )

    txt_col_mixer:DockMargin(5,5,5,5)
    txt_col_mixer:Dock(TOP)

    function txt_col_mixer:D_ColorChanged(col)
        cmd_tbl.TxtInfo.Starter_Color = col
        TextInfo_Text:SetTextColor(cmd_tbl.TxtInfo.Starter_Color)
    end



    --Test Text Box button

    
    local test_textbutton = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Проверить это текстовое окно"), 100, 190, 400, 40, function() 
        
        D_DTrig_TXTBOX_OpenTextBox(cmd_tbl.TxtInfo, nil, 0, true)

        panel:SetVisible(false)

    end, Color( 20, 80, 20, 255), Color( 250, 120, 211 ))

    test_textbutton:DockMargin(5,5,5,5)
    test_textbutton:Dock(TOP)

    function test_textbutton:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Проверка текста"), D_DTrigs_T("Показывает, как текстовое окно будет выглядеть для игрока. Сама команда и триггер при этом не выполняются."), Color( 225, 250, 10 ), Color( 127, 159, 250 ), true, 20 )
        end

    end


end

function D_Dtrig_RenderYieldPanel( panel, scroll, cmd_tbl, title, desc )

    local should_yield = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.ShouldYield, (title or D_DTrigs_T("Ждать завершения: ")), 1, 1, 550, 50, Color(10, 230, 10) )

    function should_yield:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, (title or D_DTrigs_T("Ждать завершения команды")), (desc or D_DTrigs_T("Остальные команды ветки не выполняются, пока эта команда полностью не завершится.") ), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20  )
        end

    end

    function should_yield:D_OnValChanged(val)
        cmd_tbl.ShouldYield = val
    end

    should_yield:DockMargin(5,5,5,5)
    should_yield:Dock(TOP)

    return should_yield

end

function D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

    local entity_selected_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбранный энтити: "), 10, 10, 100, 35, Color( 150, 40, 240 ) )

    function entity_selected_lbl:Think()

        if ( IsValid(cmd_tbl.Entity_Data.ent) ) then
            local e = cmd_tbl.Entity_Data.ent:GetClass()
            local ind = cmd_tbl.Entity_Data.ent:EntIndex()

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                self:D_SetText(D_DTrigs_T("Выбранный энтити: (этот триггер)") )
            else
                self:D_SetText(D_DTrigs_T("Выбранный энтити: ")..e.."["..ind.."]" )
            end
            return
        end

        self:D_SetText(D_DTrigs_T("Выбранный энтити: нет или недействителен") )
    end

    entity_selected_lbl:DockMargin(5,5,5,5)
    entity_selected_lbl:Dock(TOP)

    --Button to get entity with physics
    local get_entity_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выбрать энтити"), 100, 190, 400, 40, function() 

        D_DTRIG_DEFINEPANELTOOPEN = panel

        --Only gets physics objects entities ( excludes npcs, players and nextbots)
        D_DTrigs_Define_CL_StartEntityDataDefine( LocalPlayer(), cmd_tbl.Entity_Data, 1 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    get_entity_button:DockMargin(5,5,5,5)
    get_entity_button:Dock(TOP)

    function get_entity_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор энтити"), D_DTrigs_T("Нажмите, чтобы выбрать любой энтити, с которым будет работать эта команда."), Color( 30, 120, 230 ), Color( 30, 190, 240 ) , true, 20)
        end

    end

    local explain_about_entities = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать важное предупреждение о командах с энтити!"), 10, 10, 100, 55, Color(210, 10, 120 ), Color( 10, 10, 10 ), "ChatFont" )

    function explain_about_entities:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ"), warning_about_using_entities, Color( 230, 30, 20 ), Color( 220, 10, 240 ), true, 20 )

        end

    end

    explain_about_entities:DockMargin(5,5,5,5)
    explain_about_entities:Dock(TOP)

end

function D_DTrig_RenderGetPhysicsEntity(panel, scroll, cmd_tbl )

    local entity_selected_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбранный энтити: "), 10, 10, 100, 35, Color( 150, 40, 240 ) )

    function entity_selected_lbl:Think()

        if ( IsValid(cmd_tbl.Entity_Data.ent) ) then
            local e = cmd_tbl.Entity_Data.ent:GetClass()
            local ind = cmd_tbl.Entity_Data.ent:EntIndex()

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                self:D_SetText(D_DTrigs_T("Выбранный энтити: (этот триггер)") )
            else
                self:D_SetText(D_DTrigs_T("Выбранный энтити: ")..e.."["..ind.."]" )
            end
            return
        end

        self:D_SetText(D_DTrigs_T("Выбранный энтити: нет или недействителен") )
    end

    entity_selected_lbl:DockMargin(5,5,5,5)
    entity_selected_lbl:Dock(TOP)

    --Button to get entity with physics
    local get_entity_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выбрать энтити с физикой"), 100, 190, 400, 40, function() 
        D_DTRIG_DEFINEPANELTOOPEN = panel
        --Only gets physics objects entities ( excludes npcs, players and nextbots)
        D_DTrigs_Define_CL_StartEntityDataDefine( LocalPlayer(), cmd_tbl.Entity_Data, 2 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    get_entity_button:DockMargin(5,5,5,5)
    get_entity_button:Dock(TOP)

    function get_entity_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор энтити"), D_DTrigs_T("Нажмите, чтобы выбрать любой энтити с физикой для этой команды. Здесь это энтити, который будет двигаться за счёт скорости."), Color( 30, 80, 230 ), Color( 30, 150, 240 ), true, 20 )
        end

    end

    local explain_about_entities = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать важное предупреждение о командах с энтити!"), 10, 10, 100, 55, Color(210, 10, 120 ), Color( 10, 10, 10 ), "ChatFont" )

    function explain_about_entities:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ"), warning_about_using_entities, Color( 230, 30, 20 ), Color( 220, 10, 240 ), true, 20 )

        end

    end

    explain_about_entities:DockMargin(5,5,5,5)
    explain_about_entities:Dock(TOP)

end

function D_Dtrig_RenderDefinePosButtons( panel, scroll, cmd_tbl, use_entity, use_crosshair, use_selfpos )

    
    if ( use_entity ) then
        local define_pos_byentity = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Задать позицию/угол по энтити"), 100, 190, 400, 40, function() 
            
            D_DTRIG_DEFINEPANELTOOPEN = panel

            D_DTrigs_Define_CL_StartPosAngDefine( LocalPlayer(), cmd_tbl, 3 )

            panel:SetVisible(false)

        end, Color( 20, 20, 20, 255), Color( 10, 180, 240 ))

        define_pos_byentity:DockMargin(5,5,5,5)
        define_pos_byentity:Dock(TOP)

        function define_pos_byentity:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция/угол по энтити"), D_DTrigs_T("Нажмите и наведитесь на энтити: команда получит его позицию, а если она использует угол - и его угол. Это самый точный способ выбрать позицию."), Color( 30, 230, 20 ), Color( 220, 10, 240 ), true, 20 )
            end

        end
    end

    if ( use_crosshair ) then

        local define_bymypos = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Задать позицию/угол по прицелу"), 100, 190, 400, 40, function() 
            
            D_DTRIG_DEFINEPANELTOOPEN = panel

            D_DTrigs_Define_CL_StartPosAngDefine( LocalPlayer(), cmd_tbl, 2 )

            panel:SetVisible(false)

        end, Color( 20, 20, 20, 255), Color( 255, 191, 30 ))

        define_bymypos:DockMargin(5,5,5,5)
        define_bymypos:Dock(TOP)

        function define_bymypos:Think()

            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция/угол по прицелу"), D_DTrigs_T("Нажмите, чтобы задать позицию точкой, на которую вы смотрите. Если команда использует угол, возьмётся угол вашей камеры."), Color( 225, 240, 20 ), Color( 255, 93, 20 ), true, 20 )
            end

        end
    end

    if ( use_selfpos ) then

        local define_pos_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Задать по моей позиции/углу"), 100, 190, 400, 40, function() 
        
            D_DTRIG_DEFINEPANELTOOPEN = panel
    
            D_DTrigs_Define_CL_StartPosAngDefine( LocalPlayer(), cmd_tbl )
    
            panel:SetVisible(false)
    
        end, Color( 20, 20, 20, 255), Color( 20, 240, 20 ))
    
        define_pos_button:DockMargin(5,5,5,5)
        define_pos_button:Dock(TOP)
    
        function define_pos_button:Think()
            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Задать по моей позиции/углу"), D_DTrigs_T("Нажмите, чтобы задать позицию по месту, где стоит ваш персонаж. Если команда использует угол, возьмётся угол вашей камеры."), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20  )
            end
        end
    

    end

end

function D_Dtrig_RenderURLSoundTester( panel, scroll, cmd_tbl )

    local snd_link_Lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Ссылка на звук: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    snd_link_Lbl:DockMargin(5,5,5,5)
    snd_link_Lbl:Dock(TOP)

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --the text to apply
    local sound_link_entry = vgui.Create( "DTextEntry", background_txt ) 
    sound_link_entry:DockMargin(5,5,5,5)
	sound_link_entry:Dock( FILL )
    sound_link_entry:SetMultiline(false)
    sound_link_entry:SetUpdateOnType(true)

    sound_link_entry:SetFont( "TargetID")
    sound_link_entry:SetValue(cmd_tbl.Sound_Link)

    sound_link_entry:SetTextColor(Color(20, 240, 200) )

    sound_link_entry:SetCursorColor(Color(205,0,0,255))
    
    sound_link_entry:SetPaintBackground(false)

    function sound_link_entry:OnValueChange(txt)
        cmd_tbl.Sound_Link = txt
    end

    sound_link_entry:DockMargin(5,5,5,5)
    sound_link_entry:Dock(TOP)

    local vol_s = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Громкость: "), cmd_tbl.Vol, 0, 1, 2, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local vol_slider = vol_s:D_GetNumSlider()

    function vol_slider:OnValueChanged(val)
        val = val or 1
        cmd_tbl.Vol = math.Clamp( val, 0, 1 )

        if ( IsValid(D_DYNAMICTRIG_TestingURLSound) && D_DYNAMICTRIG_TestingURLSound != nil ) then
            D_DYNAMICTRIG_TestingURLSound:SetVolume(math.Clamp( val, 0, 1 ))
        end
    end

    vol_s:DockMargin(5,5,5,5)
    vol_s:Dock(TOP)

    local test_sound = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Проверить URL-звук"), 1, 1, 20, 40, function()
        
        --Function from d_dynamictriggers_s_ambiencesound.lua
        D_DTRIG_TestURLSound(cmd_tbl.Sound_Link,cmd_tbl.Vol)
        
    end, Color(15,15,15,255), Color( 10, 233, 201 ) )

    test_sound:DockMargin(5,5,5,5)
    test_sound:Dock(TOP)

    local stop_test = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Остановить проверку URL-звука"), 1, 1, 20, 40, function()
        
        --Function from d_dynamictriggers_s_ambiencesound.lua
        D_DTRIG_StopTestURLSound()
        
    end, Color(15,15,15,255), Color( 233, 73, 1 ) )

    stop_test:DockMargin(5,5,5,5)
    stop_test:Dock(TOP)

end

local snd_lvls = {}

snd_lvls[1] =  { tooltip = D_DTrigs_T("Звук слышно везде"), lvl = 0 }
snd_lvls[2] = { tooltip = D_DTrigs_T("Громкость шелеста листьев"), lvl = 20 }
snd_lvls[3] = { tooltip = D_DTrigs_T("Громкость шёпота"), lvl = 25 }
snd_lvls[4] = { tooltip = D_DTrigs_T("Громкость в библиотеке"), lvl = 30 }
snd_lvls[5] = { tooltip = D_DTrigs_T("Громкость холодильника"), lvl = 45 }
snd_lvls[6] = { tooltip = D_DTrigs_T("Громкость обычного разговора"), lvl = 60 }
snd_lvls[7] = { tooltip = D_DTrigs_T("Громкость автомобиля"), lvl = 70 }
snd_lvls[8] = { tooltip = D_DTrigs_T("Громкость оживлённой дороги"), lvl = 75 }
snd_lvls[9] = { tooltip = D_DTrigs_T("Громкость будильника"), lvl = 80 }
snd_lvls[10] = { tooltip = D_DTrigs_T("Громкость завода"), lvl = 85 }
snd_lvls[11] = { tooltip = D_DTrigs_T("Громкость детского крика"), lvl = 90 }
snd_lvls[12] = {tooltip = D_DTrigs_T("Громкость поезда метро"), lvl = 100 }
snd_lvls[13] = {tooltip = D_DTrigs_T("Громкость вертолёта"), lvl = 105 }
snd_lvls[14] = {tooltip = D_DTrigs_T("Громкость снегохода"), lvl = 110 }
snd_lvls[15] = {tooltip = D_DTrigs_T("Громкость автомобильного гудка"), lvl = 120 }
snd_lvls[16] = {tooltip = D_DTrigs_T("Громкость сирены воздушной тревоги"), lvl = 130 }
snd_lvls[17] = {tooltip = D_DTrigs_T("Громкость выстрела"), lvl = 140 }
snd_lvls[18] = {tooltip = D_DTrigs_T("Громкость ракеты"), lvl = 180  }


function D_Dtrig_RenderSndSelectorPanel( panel, scroll, cmd_tbl, no_snd_lvl )

    local cur_snd_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Текущий звук: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    cur_snd_lbl:DockMargin(5,5,5,5)
    cur_snd_lbl:Dock(TOP)

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --the text to apply
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(false)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "TargetID")
    TextInfo_Text:SetValue(cmd_tbl.Sound_File)

    TextInfo_Text:SetTextColor(Color(20, 240, 200) )

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))
    
    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        cmd_tbl.Sound_File = txt
    end

    local snd_file_slc_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбор звукового файла: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    snd_file_slc_lbl:DockMargin(5,5,5,5)
    snd_file_slc_lbl:Dock(TOP)

    local snd_browser = D_DTrigs_SoundFileSelector( scroll, cmd_tbl.Sound_File, cmd_tbl, 11, 11, 200, 250 )

    snd_browser:DockMargin(5,5,5,5)
    snd_browser:Dock(TOP)

    function snd_browser:D_OnSoundSelected(file_name)
        cmd_tbl.Sound_File = file_name
        TextInfo_Text:SetValue(file_name)
    end

    local test_sound = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Проверить звук с настройками"), 100, 190, 400, 40, function() 
        
        snd_browser:D_TestSound( cmd_tbl.Sound_File, cmd_tbl.Snd_Pitch, cmd_tbl.Snd_Vol )

    end, Color( 20, 20, 20, 255), Color( 10, 233, 201 ))

    test_sound:DockMargin(5,5,5,5)
    test_sound:Dock(TOP)

    
    function test_sound:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Проверка текущего звука"), D_DTrigs_T("Проигрывает звук с настройками ниже. Высоту тона и громкость можно менять прямо во время проигрывания. То же самое делает двойной щелчок по звуку в списке файлов."), Color( 10, 230, 210 ), Color( 255, 160, 20 ), true, 20  )

        end

    end


    local Stop_test = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Остановить проверку звука"), 100, 190, 400, 40, function() 
        
        snd_browser:D_StopSound()

    end, Color( 20, 20, 20, 255), Color( 200, 20, 20 ))

    Stop_test:DockMargin(5,5,5,5)
    Stop_test:Dock(TOP)

    function Stop_test:Think()

        
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Остановка проверки звука"), D_DTrigs_T("Останавливает проверяемый звук, если он сейчас играет."), Color( 255, 10, 97 ), Color( 255, 30, 20 ), true, 20  )

        end

    end


    local pitch_num = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Высота тона: "), cmd_tbl.Snd_Pitch, 1, 255, 0, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local pitch_num_slider = pitch_num:D_GetNumSlider()

    function pitch_num_slider:OnValueChanged(val)
        cmd_tbl.Snd_Pitch = math.Round(val)
        snd_browser:D_UpdatePitch(math.Round(val))
    end

    pitch_num:DockMargin(5,5,5,5)
    pitch_num:Dock(TOP)

    local vol_num = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Громкость: "), cmd_tbl.Snd_Vol, 0, 1, 2, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local vol_num_slider = vol_num:D_GetNumSlider()

    function vol_num_slider:OnValueChanged(val)
        cmd_tbl.Snd_Vol = val
        snd_browser:D_UpdateVolume(val)
    end

    vol_num:DockMargin(5,5,5,5)
    vol_num:Dock(TOP)

    --Sound Levels

    if ( no_snd_lvl == true ) then
        return
    end

    local snd_lvl_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Уровень звука: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    snd_lvl_lbl:DockMargin(5,5,5,5)
    snd_lvl_lbl:Dock(TOP)

    local snd_level = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Snd_Lvl, cmd_tbl.Snd_Lvl, 1, 1, 200, 40, Color( 220, 120, 10 ) )


    for id, data in ipairs( snd_lvls ) do
        snd_level:D_AddChoice( data.lvl, data.lvl, data.tooltip)
    end

    function snd_level:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Snd_Lvl = choice_name
    end

    function snd_level:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Уровень звука"), D_DTrigs_T("Уровень звука ( Sound Level ) в движке Source определяет, как далеко слышен звук. Примеры в подсказках - те же, которыми пользуются разработчики."), Color( 150, 230, 20 ), Color( 220, 120, 10 ), true, 20 )
        end

    end

    snd_level:DockMargin(5,5,5,5)
    snd_level:Dock(TOP)

end

--This is for the stop sound commands
function D_Dtrig_RenderSndSelectorOnlySound(panel, scroll, cmd_tbl )

    local cur_snd_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Текущий звук: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    cur_snd_lbl:DockMargin(5,5,5,5)
    cur_snd_lbl:Dock(TOP)

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --the text to apply
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(false)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "TargetID")
    TextInfo_Text:SetValue(cmd_tbl.Sound_File)

    TextInfo_Text:SetTextColor(Color(20, 240, 200) )

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))
    
    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        cmd_tbl.Sound_File = txt
    end

    local snd_file_slc_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбор звукового файла: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    snd_file_slc_lbl:DockMargin(5,5,5,5)
    snd_file_slc_lbl:Dock(TOP)

    local snd_browser = D_DTrigs_SoundFileSelector( scroll, cmd_tbl.Sound_File, cmd_tbl, 11, 11, 200, 250, true )

    snd_browser:DockMargin(5,5,5,5)
    snd_browser:Dock(TOP)

    function snd_browser:D_OnSoundSelected(file_name)
        cmd_tbl.Sound_File = file_name
        TextInfo_Text:SetValue(file_name)
    end

end

local function trigger_get_render(panel, scroll, cmd_tbl, extra_func_button )

    local entity_selected_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбранный триггер: "), 10, 10, 100, 35, Color( 150, 40, 240 ) )

    function entity_selected_lbl:Think()

        if ( IsValid(cmd_tbl.Entity_Data.ent) ) then
            local e = cmd_tbl.Entity_Data.ent:GetClass()
            local ind = cmd_tbl.Entity_Data.ent:EntIndex()

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                self:D_SetText(D_DTrigs_T("Выбранный триггер: (этот триггер)") )
            else
                self:D_SetText(D_DTrigs_T("Выбранный триггер: ")..e.."["..ind.."]" )
            end
            return
        end

        self:D_SetText(D_DTrigs_T("Выбранный триггер: нет или недействителен") )
    end

    entity_selected_lbl:DockMargin(5,5,5,5)
    entity_selected_lbl:Dock(TOP)

    --Button to get entity with physics
    local get_entity_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выбрать триггер"), 100, 190, 400, 40, function() 
        D_DTRIG_DEFINEPANELTOOPEN = panel
        --Only gets triggers
        D_DTrigs_Define_CL_StartEntityDataDefine( LocalPlayer(), cmd_tbl.Entity_Data, 3 )

        panel:SetVisible(false)

        if ( extra_func_button != nil ) then
            extra_func_button()
        end

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    get_entity_button:DockMargin(5,5,5,5)
    get_entity_button:Dock(TOP)

    function get_entity_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор триггера"), D_DTrigs_T("Нажмите, чтобы выбрать триггер. Подходит только триггер этого аддона, остальное игнорируется."), Color( 30, 20, 230 ), Color( 30, 150, 240 ) , true, 20)
        end

    end


    local explain_about_entities = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать важное предупреждение о командах с энтити!"), 10, 10, 100, 55, Color(210, 10, 120 ), Color( 10, 10, 10 ), "ChatFont" )

    function explain_about_entities:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ"), warning_about_using_entities, Color( 230, 30, 20 ), Color( 220, 10, 240 ), true, 20 )

        end

    end
    
    explain_about_entities:DockMargin(5,5,5,5)
    explain_about_entities:Dock(TOP)

end

///---Edit Panels---///

--For the explosion edit panel
D_DTriggers_Command_EditPanel["Create An Explosion"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name  )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Создаёт взрыв в заданной позиции с силой, выбранной ползунком ниже.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 70, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local mag_num = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Сила: "), cmd_tbl.Magnitude, 1, 300, 0, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local mag_num_slider = mag_num:D_GetNumSlider()

    function mag_num_slider:OnValueChanged(val)
        cmd_tbl.Magnitude = math.Round(val)
    end

    mag_num:DockMargin(5,5,5,5)
    mag_num:Dock(TOP)

    local v = cmd_tbl.Pos

    local vec_origin = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Позиция: Vector(")..v.x..", "..v.y..", "..v.z.." )", 10, 10, 100, 35, Color( 240, 240, 240 ) )
    vec_origin:DockMargin(5,5,5,5)
    vec_origin:Dock(TOP)

    --Update constantly for when we change the position
    function vec_origin:Think()
        local v = cmd_tbl.Pos
        self:D_SetText(D_DTrigs_T("Позиция: Vector(")..v.x..", "..v.y..", "..v.z.." )")
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция взрыва"), D_DTrigs_T("Где произойдёт взрыв"), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end
    end 

    D_Dtrig_RenderDefinePosButtons( panel, scroll, cmd_tbl, false, true, true )

end}

--Yield edit panel
D_DTriggers_Command_EditPanel["Yield"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name  )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Приостанавливает выполнение команд на заданное время и затем продолжает с того же места.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 70, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local dur_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Длительность в секундах: "), 10, 10, 100, 35, Color( 250, 230, 20 ) )

    dur_lbl:DockMargin(5,5,5,5)
    dur_lbl:Dock(TOP)

    local duration_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.Duration, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = duration_num:D_GetTextEntry()

    function duration_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.Duration = val
    end

    function duration_num:D_PlusClick()
        cmd_tbl.Duration = cmd_tbl.Duration + 0.1
        d_numeric_txt:SetValue(cmd_tbl.Duration)
    end

    function duration_num:D_MinusClick()
        cmd_tbl.Duration = cmd_tbl.Duration - 0.1
        d_numeric_txt:SetValue(cmd_tbl.Duration)
    end

    duration_num:DockMargin(5,5,5,5)
    duration_num:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Yield Until Activator Leaves"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Приостанавливает выполнение, пока активатор не выйдет из зоны триггера. Удобно, когда ситуацию нужно удерживать, пока игрок внутри, например нажимная плита.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 115, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Third Party Toggle Trigger"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Включает или выключает триггер временно. «Временные» команды НЕ меняют настоящие настройки триггера, поэтому изменение не попадёт в дубликаты и сохранения GMod. Используйте, когда нужно переключить триггер, не трогая его настройки.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 115, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    trigger_get_render(panel, scroll, cmd_tbl )

    local toggle_trig = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.activate, D_DTrigs_T("Новое состояние триггера: "), 1, 1, 550, 50, Color(10, 120, 140) )

    function toggle_trig:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, "Toggle Trigger", D_DTrigs_T("Галочка стоит - выбранный триггер включится, галочки нет - выключится"), Color( 90, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end


    end

    toggle_trig:DockMargin(5,5,5,5)
    toggle_trig:Dock(TOP)

    function toggle_trig:D_OnValChanged(val)
        cmd_tbl.activate = val
    end



end}


D_DTriggers_Command_EditPanel["Toggle Trigger"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Включает или выключает триггер. Команда меняет настоящие настройки триггера, изменение БУДЕТ сохранено в дубликатах и сохранениях GMod. Если сохранять не нужно, используйте «Вкл/выкл триггер (временно)».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 115, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    trigger_get_render(panel, scroll, cmd_tbl )

    local toggle_trig = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.activate, D_DTrigs_T("Новое состояние триггера: "), 1, 1, 550, 50, Color(10, 120, 140) )

    function toggle_trig:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, "Toggle Trigger", D_DTrigs_T("Галочка стоит - выбранный триггер включится, галочки нет - выключится"), Color( 90, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end


    end

    toggle_trig:DockMargin(5,5,5,5)
    toggle_trig:Dock(TOP)

    function toggle_trig:D_OnValChanged(val)
        cmd_tbl.activate = val
    end



end}

D_DTriggers_Command_EditPanel["Third Party Set Trigger Branch"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Временно задаёт триггеру другую начальную ветку. «Временные» команды НЕ меняют настоящие настройки триггера и не влияют на дубликаты и сохранения GMod.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 115, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local combo_box_branches = nil

    trigger_get_render(panel, scroll, cmd_tbl, function()

        hook.Add( "DRAGON_DTRIG_EntSelectedClient", "D_DTRIG_UMTBED", function( ent )

            combo_box_branches:D_ClearChoices()

            local b = ent.D_DynamicTrigger_BranchesTable

            for _, v in ipairs( b ) do
                combo_box_branches:D_AddChoice( v.Name, v.Name )
            end
        
            hook.Remove("DRAGON_DTRIG_EntSelectedClient", "D_DTRIG_UMTBED")
            hook.Remove("DRAGON_DTRIG_EntSelectedCanceledClient", "D_DTRIG_CANUMBTBED")

        end)

        hook.Add("DRAGON_DTRIG_EntSelectedCanceledClient", "D_DTRIG_CANUMBTBED", function()
            hook.Remove("DRAGON_DTRIG_EntSelectedClient", "D_DTRIG_UMTBED")
            hook.Remove("DRAGON_DTRIG_EntSelectedCanceledClient", "D_DTRIG_CANUMBTBED")
        end)
    
    end)

    local trigger_branch_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Имя новой начальной ветки: "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    trigger_branch_lbl:DockMargin(5,5,5,5)
    trigger_branch_lbl:Dock(TOP)

    function trigger_branch_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Новая начальная ветка триггера"), D_DTrigs_T("Выберите ниже новую начальную ветку выбранного триггера. Если такой ветки в триггере нет, ничего не произойдёт и триггер просто не сработает."), Color( 250, 90, 10 ), Color( 10, 240, 240 ), true, 20 )
        end

    end

    combo_box_branches = D_DTrigs_CustomComboBox( scroll, cmd_tbl.new_starting_branch, cmd_tbl.new_starting_branch, 1, 1, 200, 40, Color( 10, 240, 10 ), nil, true )


    local brnchs = brch_tbl

    if ( IsValid( cmd_tbl.Entity_Data.ent ) && cmd_tbl.Entity_Data.ent != D_DTriggers_CurrentEditingEntity ) then
        brnchs = cmd_tbl.Entity_Data.ent.D_DynamicTrigger_BranchesTable
    end

    --Table from d_dynamictriggers_important_methods.lua

    if ( brnchs != nil ) then
        for _, b in ipairs( brnchs ) do
            combo_box_branches:D_AddChoice( b.Name, b.Name )
        end

    end

    function combo_box_branches:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.new_starting_branch = choice_name
    end

    function combo_box_branches:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Новая начальная ветка триггера"), D_DTrigs_T("В списке показаны все ветки, известные вашему клиенту на момент последнего обновления."), Color( 250, 90, 10 ), Color( 10, 240, 240 ), true, 20 )
        end

    end

    combo_box_branches:DockMargin(5,5,5,5)
    combo_box_branches:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Set Trigger Branch"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Задаёт триггеру другую начальную ветку. Это меняет настройки триггера и БУДЕТ сохранено в дубликатах и сохранениях GMod. Если сохранять не нужно, используйте «Сменить ветку триггера (временно)».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 115, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local combo_box_branches = nil

    trigger_get_render(panel, scroll, cmd_tbl, function()


        hook.Add( "DRAGON_DTRIG_EntSelectedClient", "D_DTRIG_UMTBED", function( ent )

            combo_box_branches:D_ClearChoices()

            local b = ent.D_DynamicTrigger_BranchesTable

            for _, v in ipairs( b ) do
                combo_box_branches:D_AddChoice( v.Name, v.Name )
            end
        
            hook.Remove("DRAGON_DTRIG_EntSelectedClient", "D_DTRIG_UMTBED")
            hook.Remove("DRAGON_DTRIG_EntSelectedCanceledClient", "D_DTRIG_CANUMBTBED")

        end)

        hook.Add("DRAGON_DTRIG_EntSelectedCanceledClient", "D_DTRIG_CANUMBTBED", function()
            hook.Remove("DRAGON_DTRIG_EntSelectedClient", "D_DTRIG_UMTBED")
            hook.Remove("DRAGON_DTRIG_EntSelectedCanceledClient", "D_DTRIG_CANUMBTBED")
        end)
    
    end)

    local trigger_branch_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Имя новой начальной ветки: "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    trigger_branch_lbl:DockMargin(5,5,5,5)
    trigger_branch_lbl:Dock(TOP)

    function trigger_branch_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Новая начальная ветка триггера"), D_DTrigs_T("Выберите ниже новую начальную ветку выбранного триггера. Если такой ветки в триггере нет, ничего не произойдёт и триггер просто не сработает."), Color( 250, 90, 10 ), Color( 10, 240, 240 ), true, 20 )
        end

    end

    combo_box_branches = D_DTrigs_CustomComboBox( scroll, cmd_tbl.new_starting_branch, cmd_tbl.new_starting_branch, 1, 1, 200, 40, Color( 10, 240, 10 ), nil, true )

    local brnchs = brch_tbl

    if ( IsValid( cmd_tbl.Entity_Data.ent ) && cmd_tbl.Entity_Data.ent != D_DTriggers_CurrentEditingEntity ) then
        brnchs = cmd_tbl.Entity_Data.ent.D_DynamicTrigger_BranchesTable
    end

    --Table from d_dynamictriggers_important_methods.lua

    if ( brnchs != nil ) then
        for _, b in ipairs( brnchs ) do
            combo_box_branches:D_AddChoice( b.Name, b.Name )
        end

    end

    function combo_box_branches:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.new_starting_branch = choice_name
    end

    function combo_box_branches:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Новая начальная ветка триггера"), D_DTrigs_T("В списке показаны все ветки, известные вашему клиенту на момент последнего обновления."), Color( 250, 90, 10 ), Color( 10, 240, 240 ), true, 20 )
        end

    end

    combo_box_branches:DockMargin(5,5,5,5)
    combo_box_branches:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Go To Branch"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Переводит выполнение на другую ветку этого триггера. Чтобы сменить начальную ветку триггера, смотрите команды «Сменить ветку триггера» и «Сменить ветку триггера (временно)».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 115, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local combo_box_branches = nil


    local trigger_branch_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Перейти к ветке: "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    trigger_branch_lbl:DockMargin(5,5,5,5)
    trigger_branch_lbl:Dock(TOP)


    combo_box_branches = D_DTrigs_CustomComboBox( scroll, cmd_tbl.new_branch, cmd_tbl.new_branch, 1, 1, 200, 40, Color( 10, 240, 10 ) )

    local brnchs = brch_tbl


    for _, b in ipairs( brnchs ) do
        combo_box_branches:D_AddChoice( b.Name, b.Name )
    end

    function combo_box_branches:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.new_branch = choice_name
    end

    function combo_box_branches:Think()

        if ( self:IsHovered() ) then
            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Целевая ветка"), D_DTrigs_T("На какую ветку перейдём при выполнении этой команды"), Color( 250, 90, 10 ), Color( 10, 240, 240 ), true, 20 )
            end
        end

    end

    combo_box_branches:DockMargin(5,5,5,5)
    combo_box_branches:Dock(TOP)


end}

--Teleport Players edit panel
D_DTriggers_Command_EditPanel["Teleport Players"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name  )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Плавно затемняет экран выбранных игроков, незаметно телепортирует их и плавно возвращает экран. Встроенная защита не даёт игрокам застрять друг в друге: после телепорта они не сталкиваются с другими игроками, пока рядом кто-то есть. Поэтому можно телепортировать многих в одну точку.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 155, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local v = cmd_tbl.Pos

    local vec_origin = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Назначение: Vector(")..v.x..", "..v.y..", "..v.z.." )", 10, 10, 100, 35, Color( 240, 240, 240 ) )
    vec_origin:DockMargin(5,5,5,5)
    vec_origin:Dock(TOP)

    function vec_origin:Think()
        local v = cmd_tbl.Pos
        self:D_SetText(D_DTrigs_T("Назначение: Vector(")..v.x..", "..v.y..", "..v.z.." )")
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Точка телепорта"), D_DTrigs_T("Позиция, куда будут телепортированы игроки"), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20  )
        end
    end

    local a = cmd_tbl.Ang

    local ang_origin = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Угол камеры: Angle(")..a.p..", "..a.y..", "..a.r.." )", 10, 10, 100, 35, Color( 240, 240, 240 ) )
    ang_origin:DockMargin(5,5,5,5)
    ang_origin:Dock(TOP)

    function ang_origin:Think()
        local a = cmd_tbl.Ang
        self:D_SetText(D_DTrigs_T("Угол камеры: Angle(")..a.p..", "..a.y..", "..a.r.." )")
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Угол камеры"), D_DTrigs_T("Куда игроки будут смотреть после телепорта. Используется только поворот по горизонтали ( Yaw )."), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20  )
        end
    end


    D_Dtrig_RenderDefinePosButtons( panel, scroll, cmd_tbl, false, false, true )

    --Select Players combobox
    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

    local fade_screen = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.FadeOutScreen, D_DTrigs_T("Затемнять экран: "), 1, 1, 550, 50, Color(200, 120, 10) )

    function fade_screen:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Затемнение экрана"), D_DTrigs_T("Перед телепортом экран игроков уходит в чёрный. Телепорт происходит, когда экран полностью потемнел, поэтому он немного задерживается."), Color( 150, 20, 200 ), Color( 10, 240, 210 ), true, 20  )
        end

    end

    function fade_screen:D_OnValChanged(val)
        cmd_tbl.FadeOutScreen = val
    end

    fade_screen:DockMargin(5,5,5,5)
    fade_screen:Dock(TOP)

    --How many seconds the fade out and the fade back in take, from d_dynamictriggers_extras.lua
    D_Dtrig_RenderFadeTimes( panel, scroll, cmd_tbl )


    local kill_velocity = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Kill_Velocity, D_DTrigs_T("Гасить скорость игроков: "), 1, 1, 550, 50, Color( 63, 127, 80 ) )

    function kill_velocity:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Гашение скорости"), D_DTrigs_T("Останавливает движение игрока, чтобы он не летел по инерции после телепорта и не получил урон от падения."), Color( 63, 127, 80 ), Color( 160, 120, 240 ), true, 20  )
        end

    end

    function kill_velocity:D_OnValChanged(val)
        cmd_tbl.Kill_Velocity = val
    end

    kill_velocity:DockMargin(5,5,5,5)
    kill_velocity:Dock(TOP)

    local should_yield = D_Dtrig_RenderYieldPanel( panel, scroll, cmd_tbl, nil, D_DTrigs_T("Остальные команды ветки не выполняются, пока эта команда полностью не завершится. Если включено затемнение экрана, оно тоже учитывается.") )

    
end}


--Teleport Players to Entity
D_DTriggers_Command_EditPanel["Teleport To Entity"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name  )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Работает как «Телепортировать игроков», но телепортирует к текущему месту и углу выбранного энтити. Пример: невидимый проп, приваренный к движущейся платформе, - игроки попадут туда, где он сейчас. ")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 155, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)


    local entity_selected_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбранный энтити: "), 10, 10, 100, 35, Color( 150, 40, 240 ) )

    function entity_selected_lbl:Think()

        if ( IsValid(cmd_tbl.Entity_Data.ent) ) then
            local e = cmd_tbl.Entity_Data.ent:GetClass()
            local ind = cmd_tbl.Entity_Data.ent:EntIndex()

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                self:D_SetText(D_DTrigs_T("Выбранный энтити: (этот триггер)") )
            else
                self:D_SetText(D_DTrigs_T("Выбранный энтити: ")..e.."["..ind.."]" )
            end
            return
        end

        self:D_SetText(D_DTrigs_T("Выбранный энтити: нет или недействителен") )
    end

    entity_selected_lbl:DockMargin(5,5,5,5)
    entity_selected_lbl:Dock(TOP)

    --Button to get entity with physics
    local get_entity_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выбрать энтити"), 100, 190, 400, 40, function() 

        D_DTRIG_DEFINEPANELTOOPEN = panel
        --Only gets physics objects entities ( excludes npcs, players and nextbots)
        D_DTrigs_Define_CL_StartEntityDataDefine( LocalPlayer(), cmd_tbl.Entity_Data, 1 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    get_entity_button:DockMargin(5,5,5,5)
    get_entity_button:Dock(TOP)

    function get_entity_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор энтити"), D_DTrigs_T("Нажмите, чтобы выбрать любой энтити с физикой для этой команды. Здесь это энтити, который будет двигаться за счёт скорости."), Color( 30, 20, 230 ), Color( 30, 150, 240 ) , true, 20)
        end

    end


    local explain_about_entities = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать важное предупреждение о командах с энтити!"), 10, 10, 100, 55, Color(210, 10, 120 ), Color( 10, 10, 10 ), "ChatFont" )

    function explain_about_entities:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ"), warning_about_using_entities, Color( 230, 30, 20 ), Color( 220, 10, 240 ), true, 20 )

        end

    end
    
    explain_about_entities:DockMargin(5,5,5,5)
    explain_about_entities:Dock(TOP)

    --Select Players combobox
    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


    local fade_screen = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.FadeOutScreen, D_DTrigs_T("Затемнять экран: "), 1, 1, 550, 50, Color(200, 120, 10) )

    function fade_screen:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Затемнение экрана"), D_DTrigs_T("Перед телепортом экран игроков уходит в чёрный. Телепорт происходит, когда экран полностью потемнел, поэтому он немного задерживается."), Color( 150, 20, 200 ), Color( 10, 240, 210 ), true, 20  )
        end

    end

    function fade_screen:D_OnValChanged(val)
        cmd_tbl.FadeOutScreen = val
    end

    fade_screen:DockMargin(5,5,5,5)
    fade_screen:Dock(TOP)

    --How many seconds the fade out and the fade back in take, from d_dynamictriggers_extras.lua
    D_Dtrig_RenderFadeTimes( panel, scroll, cmd_tbl )

    local kill_velocity = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Kill_Velocity, D_DTrigs_T("Гасить скорость игроков: "), 1, 1, 550, 50, Color( 63, 127, 80 ))

    function kill_velocity:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Гашение скорости"), D_DTrigs_T("Останавливает движение игрока, чтобы он не летел по инерции после телепорта и не получил урон от падения."), Color( 63, 127, 80 ), Color( 160, 120, 240 ), true, 20  )
        end

    end

    function kill_velocity:D_OnValChanged(val)
        cmd_tbl.Kill_Velocity = val
    end

    kill_velocity:DockMargin(5,5,5,5)
    kill_velocity:Dock(TOP)

    local should_yield = D_Dtrig_RenderYieldPanel( panel, scroll, cmd_tbl, nil, D_DTrigs_T("Остальные команды ветки не выполняются, пока эта команда полностью не завершится. Если включено затемнение экрана, оно тоже учитывается.") )


end}


--Approach entity by velocity to pos panel

D_DTriggers_Command_EditPanel["Approach To Position By Velocity"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name  )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Двигает энтити с физикой ( не игрока, не NPC и не некстбота ) к позиции за счёт скорости, сохраняя его исходный угол. Если у энтити нет физики или он удалён, команда пропускается. Энтити при движении сталкивается с объектами, поэтому так можно сделать, например, платформу-лифт, на которой стоят игроки. Если объект может застрять, не включайте «Ждать завершения» или обязательно задайте страховочный таймер.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 215, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local entity_selected_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбранный энтити: "), 10, 10, 100, 35, Color( 150, 40, 240 ) )

    function entity_selected_lbl:Think()

        if ( IsValid(cmd_tbl.Entity_Data.ent) ) then
            local e = cmd_tbl.Entity_Data.ent:GetClass()
            local ind = cmd_tbl.Entity_Data.ent:EntIndex()

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                self:D_SetText(D_DTrigs_T("Выбранный энтити: (этот триггер)") )
            else
                self:D_SetText(D_DTrigs_T("Выбранный энтити: ")..e.."["..ind.."]" )
            end
            return
        end

        self:D_SetText(D_DTrigs_T("Выбранный энтити: нет или недействителен") )
    end

    entity_selected_lbl:DockMargin(5,5,5,5)
    entity_selected_lbl:Dock(TOP)

    --Button to get entity with physics
    local get_entity_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выбрать энтити с физикой"), 100, 190, 400, 40, function() 
        D_DTRIG_DEFINEPANELTOOPEN = panel
        --Only gets physics objects entities ( excludes npcs, players and nextbots)
        D_DTrigs_Define_CL_StartEntityDataDefine( LocalPlayer(), cmd_tbl.Entity_Data, 2 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    get_entity_button:DockMargin(5,5,5,5)
    get_entity_button:Dock(TOP)

    function get_entity_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор энтити"), D_DTrigs_T("Нажмите, чтобы выбрать любой энтити с физикой для этой команды. Здесь это энтити, который будет двигаться за счёт скорости."), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end

    end

    local explain_about_entities = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать важное предупреждение о командах с энтити!"), 10, 10, 100, 55, Color(210, 10, 120 ), Color( 10, 10, 10 ), "ChatFont" )

    function explain_about_entities:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ"), warning_about_using_entities, Color( 230, 30, 20 ), Color( 220, 10, 240 ), true, 20 )

        end

    end

    explain_about_entities:DockMargin(5,5,5,5)
    explain_about_entities:Dock(TOP)

    local vec = cmd_tbl.Pos

    local destiny_position = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Точка назначения: ( ")..vec.x.." ,"..vec.y.." ,"..vec.z.." )", 10, 10, 100, 35, Color( 240, 240, 240 ) )

    function destiny_position:Think()
        vec = cmd_tbl.Pos
        self:D_SetText(D_DTrigs_T("Точка назначения: ( ")..vec.x.." ,"..vec.y.." ,"..vec.z.." )")
    end

    destiny_position:DockMargin(5,5,5,5)
    destiny_position:Dock(TOP)

    local define_pos_bycrosshair = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Задать точку по прицелу"), 100, 190, 400, 40, function() 
        
        D_DTRIG_DEFINEPANELTOOPEN = panel

        D_DTrigs_Define_CL_StartPosAngDefine( LocalPlayer(), cmd_tbl, 2 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 10, 180, 240 ))

    define_pos_bycrosshair:DockMargin(5,5,5,5)
    define_pos_bycrosshair:Dock(TOP)

    function define_pos_bycrosshair:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция/угол по прицелу"), D_DTrigs_T("Нажмите, чтобы задать точку назначения местом, на которое вы смотрите. Если команда использует угол, возьмётся угол вашего взгляда."), Color( 30, 230, 20 ), Color( 220, 10, 240 ), true, 20 )
        end

    end

    local define_pos_byentity = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Задать точку по энтити ( рекомендуется )"), 100, 190, 400, 40, function() 
        
        D_DTRIG_DEFINEPANELTOOPEN = panel

        D_DTrigs_Define_CL_StartPosAngDefine( LocalPlayer(), cmd_tbl, 3 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 10, 180, 240 ))

    define_pos_byentity:DockMargin(5,5,5,5)
    define_pos_byentity:Dock(TOP)

    function define_pos_byentity:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция/угол по энтити"), D_DTrigs_T("Нажмите и наведитесь на энтити: команда получит его позицию, а если она использует угол - и его угол. Это самый точный способ выбрать позицию."), Color( 30, 230, 20 ), Color( 220, 10, 240 ), true, 20 )
        end

    end

    --Define velocity

    local duration_num = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Скорость движения: "), cmd_tbl.Vel_Value, 1, 150, 0, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local duration_num_slider = duration_num:D_GetNumSlider()

    function duration_num_slider:OnValueChanged(val)
        cmd_tbl.Vel_Value = val
    end

    function duration_num:Think()
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость движения"), D_DTrigs_T("С какой скоростью энтити будет двигаться к выбранной позиции."), Color( 30, 230, 20 ), Color( 220, 10, 240 ), true, 20 )
        end
    end

    duration_num:DockMargin(5,5,5,5)
    duration_num:Dock(TOP)

    --Should freeze on arrival?

    local freeze_on_arrival = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Freeze_On_Arrival, D_DTrigs_T("Заморозить по прибытии: "), 1, 1, 550, 50, Color(10, 210, 160) )

    function freeze_on_arrival:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Заморозка по прибытии"), D_DTrigs_T("Отключать ли движение ( заморозить ) объекта, когда он достигнет цели."), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20 )
        end

    end

    function freeze_on_arrival:D_OnValChanged(val)
        cmd_tbl.Freeze_On_Arrival = val
    end
    freeze_on_arrival:DockMargin(5,5,5,5)
    freeze_on_arrival:Dock(TOP)

    --Should Yield?

    local should_yield = D_Dtrig_RenderYieldPanel( panel, scroll, cmd_tbl, nil, D_DTrigs_T("Остальные команды ветки не выполняются, пока эта команда не завершится: пока объект не достигнет цели или не истечёт страховочный таймер, если он задан ниже.") )


    local fail_safe = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Страховочный таймер: "), cmd_tbl.FailSafeDuration, 0, 20, 1, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local fail_safe_slider = fail_safe:D_GetNumSlider()

    function fail_safe_slider:OnValueChanged(val)
        cmd_tbl.FailSafeDuration = val
    end


    fail_safe:DockMargin(5,5,5,5)
    fail_safe:Dock(TOP)

    local explain_about_failsafe = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать про страховочный таймер"), 10, 10, 100, 55, Color(10, 210, 120 ), "ChatFont" )

    explain_about_failsafe:DockMargin(5,5,5,5)
    explain_about_failsafe:Dock(TOP)

    function explain_about_failsafe:Think()
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Страховочный таймер"), D_DTrigs_T("Сколько секунд команда будет пытаться выполниться. Нужен вместе с «Ждать завершения»: если команда не смогла завершиться, по истечении этого времени она отменится и выполнение пойдёт дальше. 0 - не использовать ( не рекомендуется: если команда застрянет, игрок, запустивший триггер, больше не сможет его активировать )."), Color( 30, 130, 190 ), Color( 150, 10, 240 ), true, 20 )
        end
    end

end}

--SHow text box without choices to be made, uses the same script i coded for the undertale textbox addon

D_DTriggers_Command_EditPanel["Show Text Box"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name  )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Показывает текстовое окно с множеством возможностей оформления. Можно ждать, пока все игроки, читающие окно, его закроют. Все возможности смотрите в «Списке текстовых команд».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 215, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderTextEditPanel( panel, scroll, cmd_tbl )

    --Select Players combobox
    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

    local should_yield = D_Dtrig_RenderYieldPanel( panel, scroll, cmd_tbl, D_DTrigs_T("Ждать закрытия: "), D_DTrigs_T("Выполнение останавливается на этой команде, пока КАЖДЫЙ игрок, которому она открыла окно, не закроет его. Если текст показан троим - ждём, пока дочитают и закроют все трое.") )



end}


--Options text box

D_DTriggers_Command_EditPanel["Text Box with Options"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Как «Показать текстовое окно», но с вариантами выбора. У каждого варианта есть ветка-результат: когда игрок выбирает вариант, текущая ветка прекращается и с начала запускается выбранная. Если у варианта указана несуществующая ветка или окно закрыто командой /q, результатом будет ветка «None»: если такая ветка есть в триггере, она выполнится, иначе текущая ветка просто продолжится. Команда действует ТОЛЬКО на активатора, остальные окно не видят. Она ВСЕГДА ждёт выбора или закрытия окна. Без вариантов работает как обычное текстовое окно.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 285, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderTextEditPanel( panel, scroll, cmd_tbl )

    --Choices Panel

    local choces_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Варианты и результат:"), 10, 10, 100, 35, Color( 220, 230, 220 ) )

    choces_lbl:DockMargin(5,5,5,5)
    choces_lbl:Dock(TOP)



    local choices_panel = vgui.Create( "DPanel", scroll )
    choices_panel:SetHeight( ScrH() * 250/1080 )

    choices_panel:DockMargin(5,5,5,5)
    choices_panel:Dock(TOP)

    function choices_panel:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 35, 35, 50, 255) )
    end

    choices_panel.ChoicesDrawn = {}

    local choices_scroll = vgui.Create( "DScrollPanel", choices_panel )
    choices_scroll:Dock(FILL)

    local choices_header = vgui.Create( "DPanel", choices_scroll )
    choices_header:SetHeight( ScrH() * 35/1080 )

    function choices_header:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 55, 5, 5, 255) )

        draw.DrawText( D_DTrigs_T("Вариант"), "TargetID", 80, h * 0.25, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )

        draw.DrawText( D_DTrigs_T("Ветка"), "TargetID", 230, h * 0.25, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )

        draw.DrawText( D_DTrigs_T("Удалить"), "TargetID", 380, h * 0.25, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )
    end
    choices_header:DockMargin(5,5,5,5)
    choices_header:Dock(TOP)

    function choices_panel:d_DrawChoices()

        for _, pans in ipairs( self.ChoicesDrawn) do
            if ( IsValid(pans) ) then
                pans:Remove()
            end
        end

        self.ChoicesDrawn = {}

        for k, choices in ipairs( cmd_tbl.TxtInfo.Choices ) do

            local d_choice_pan = vgui.Create("DPanel", choices_scroll )

            d_choice_pan:SetHeight( ScrH() * 35/1080 )

            function d_choice_pan:Paint(w,h)
                draw.RoundedBox( 4, 0, 0, w, h, Color( 15, 15, 15, 255) )
            end

            d_choice_pan:DockMargin(5,5,5,5)
            d_choice_pan:Dock(TOP)

            --Name entry
            local d_name_txtentry = vgui.Create( "DTextEntry", d_choice_pan )
            d_name_txtentry:SetPos( ScrW() * 15/1920, ScrH() * 5/1080 )
            d_name_txtentry:SetHeight( ScrH() * 25/1080 )
            d_name_txtentry:SetWide( ScrW() * 95/1080 )
            d_name_txtentry:SetValue(choices.Text)
            d_name_txtentry:SetUpdateOnType(true)

            function d_name_txtentry:OnValueChange(txt)
                choices.Text = txt
            end

            --Branch Result Combobox

            local d_branch_result = D_DTrigs_CustomComboBox( d_choice_pan, choices.BranchResult, choices.BranchResult, 190, 5, 180, 25, Color( 10, 240, 10 ), 200 )
            d_branch_result:D_SetPanelColor(Color( 55, 55, 55, 255))

            for _, branches in ipairs( brch_tbl ) do
                d_branch_result:D_AddChoice( branches.Name, branches.Name, D_DTrigs_T("Ветка-результат этого варианта: ")..branches.Name)
            end
        
            function d_branch_result:D_OnChoiceSelected(choice_name, choice_value)
                choices.BranchResult = choice_name
            end


            --Remove choice button

            local remove_choice = D_DTrigs_CustomButton( d_choice_pan, D_DTrigs_T("Удалить вариант"), 380, 5, 160, 25, function() 
        
                table.remove( cmd_tbl.TxtInfo.Choices, k )

                choices_panel:d_DrawChoices()
        
            end, Color( 50, 10, 10, 255), Color( 230, 10, 21 ))

            choices_panel.ChoicesDrawn[#choices_panel.ChoicesDrawn + 1] = d_choice_pan


        end

    end

    choices_panel:d_DrawChoices()


    --Add Choice Button

    local add_choice_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Добавить вариант"), 100, 190, 400, 40, function() 
        
        cmd_tbl.TxtInfo.Choices[#cmd_tbl.TxtInfo.Choices + 1] = { Text = D_DTrigs_T("Название варианта"), BranchResult = current_branch_name  }

        choices_panel:d_DrawChoices()

    end, Color( 20, 120, 100, 255), Color( 150, 80, 151 ))

    add_choice_button:DockMargin(5,5,5,5)
    add_choice_button:Dock(TOP)


    --Test Text Box button

    
    local test_textbutton = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Проверить это текстовое окно"), 100, 190, 400, 40, function() 
        
        D_DTrig_TXTBOX_OpenTextBox(cmd_tbl.TxtInfo, nil, 0, true)

        panel:SetVisible(false)

    end, Color( 20, 80, 20, 255), Color( 250, 120, 211 ))

    test_textbutton:DockMargin(5,5,5,5)
    test_textbutton:Dock(TOP)

    function test_textbutton:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Проверка текста"), D_DTrigs_T("Показывает, как текстовое окно будет выглядеть для игрока. Сама команда и триггер при этом не выполняются."), Color( 225, 250, 10 ), Color( 127, 159, 250 ), true, 20 )
        end

    end

    --Will Always yield

end}


--Down here will be the Variable editing panels ( Match Vars/ Save Vars )

D_DTriggers_Command_EditPanel["Set/Change Match Variable"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Задаёт или изменяет пользовательскую переменную энтити. Эта переменная НЕ сохраняется в дубликатах и сохранениях. Если нужно сохранять, используйте «Сохраняемая переменная: задать». Команда сделана для работы с «Условным переходом».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 130, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    --Currently Selected Entity

    local entity_selected_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбранный энтити: "), 10, 10, 100, 35, Color( 150, 40, 240 ) )

    function entity_selected_lbl:Think()

        if ( IsValid(cmd_tbl.Entity_Data.ent) ) then
            local e = cmd_tbl.Entity_Data.ent:GetClass()
            local ind = cmd_tbl.Entity_Data.ent:EntIndex()

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                self:D_SetText(D_DTrigs_T("Выбранный энтити: (этот триггер)") )
            else
                self:D_SetText(D_DTrigs_T("Выбранный энтити: ")..e.."["..ind.."]" )
            end
            return
        end

        self:D_SetText(D_DTrigs_T("Выбранный энтити: нет или недействителен") )
    end

    entity_selected_lbl:DockMargin(5,5,5,5)
    entity_selected_lbl:Dock(TOP)

    --Button to get entity with physics
    local get_entity_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выбрать энтити"), 100, 190, 400, 40, function() 
        D_DTRIG_DEFINEPANELTOOPEN = panel
        --Only gets physics objects entities ( excludes npcs, players and nextbots)
        D_DTrigs_Define_CL_StartEntityDataDefine( LocalPlayer(), cmd_tbl.Entity_Data, 1 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    get_entity_button:DockMargin(5,5,5,5)
    get_entity_button:Dock(TOP)

    function get_entity_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор энтити"), D_DTrigs_T("Нажмите, чтобы выбрать любой энтити с физикой для этой команды. Здесь это энтити, который будет двигаться за счёт скорости."), Color( 30, 20, 230 ), Color( 30, 150, 240 ) , true, 20)
        end

    end

    local explain_about_entities = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать важное предупреждение о командах с энтити!"), 10, 10, 100, 55, Color(210, 10, 120 ), Color( 10, 10, 10 ), "ChatFont" )

    function explain_about_entities:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ"), warning_about_using_entities, Color( 230, 30, 20 ), Color( 220, 10, 240 ) )

        end

    end

    explain_about_entities:DockMargin(5,5,5,5)
    explain_about_entities:Dock(TOP)


    --Variable name lbl

    local var_name_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Имя переменной ( нажмите для ввода ): "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    var_name_lbl:DockMargin(5,5,5,5)
    var_name_lbl:Dock(TOP)

    function var_name_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Имя пользовательской переменной"), D_DTrigs_T("Переменная, с которой работает команда. Нажмите на поле ниже и введите имя. Используйте обычные символы, необычные могут сломать функцию."), Color( 250, 90, 10 ), Color( 10, 240, 240 ), true, 20 )
        end

    end

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --the text to apply
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(false)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "TargetID")
    TextInfo_Text:SetValue(cmd_tbl.Variable_Name)

    TextInfo_Text:SetTextColor(Color(20, 240, 200) )

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))
    

    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        cmd_tbl.Variable_Name = txt
    end

    --Label value result

    local value_result_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Значение: "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    value_result_lbl:DockMargin(5,5,5,5)
    value_result_lbl:Dock(TOP)

    function value_result_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Значение для операции"), D_DTrigs_T("Значение, которое команда прибавит, задаст или вычтет у переменной выбранного энтити. Введите число в поле ниже или пользуйтесь кнопками - и +."), Color( 80, 200, 5 ), Color( 0, 255, 255  ), true, 20 )
        end

    end

    --Numeric raiser for the variable

    local d_numeric_raiser_variable = D_Dtrig_NumericRaiser( scroll, cmd_tbl.Variable_Value, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = d_numeric_raiser_variable:D_GetTextEntry()

    function d_numeric_raiser_variable:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.Variable_Value = val
    end

    function d_numeric_raiser_variable:D_PlusClick()
        cmd_tbl.Variable_Value = cmd_tbl.Variable_Value + 1
        d_numeric_txt:SetValue(cmd_tbl.Variable_Value)
    end

    function d_numeric_raiser_variable:D_MinusClick()
        cmd_tbl.Variable_Value = cmd_tbl.Variable_Value - 1
        d_numeric_txt:SetValue(cmd_tbl.Variable_Value)
    end

    d_numeric_raiser_variable:DockMargin(5,5,5,5)
    d_numeric_raiser_variable:Dock(TOP)


    --Math Operation

    local math_operation_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Операция: "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    math_operation_lbl:DockMargin(5,5,5,5)
    math_operation_lbl:Dock(TOP)

    local operations_tooltip = {}
    operations_tooltip["Add"] = D_DTrigs_T("Прибавляет указанное значение к переменной")
    operations_tooltip["Set"] = D_DTrigs_T("Делает переменную равной указанному значению, заменяя прежнее.")
    operations_tooltip["Subtract"] = D_DTrigs_T("Вычитает указанное значение из переменной. То же самое, что прибавить отрицательное число, например -1")
    operations_tooltip["Random"] = D_DTrigs_T("Случайное число от 0 до указанного значения. Например, при значении 10 получится случайное число от 0 до 10.")


    local math_operation = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Add_Method, cmd_tbl.Add_Method, 1, 1, 200, 40, Color( 10, 240, 10 ) )

    --Table from d_dynamictriggers_important_methods.lua

    for operation_name, operations in pairs( D_DTrigs_CustomVarAddMethods ) do
        math_operation:D_AddChoice( operation_name, operation_name, operations_tooltip[operation_name])
    end

    function math_operation:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Add_Method = choice_name
    end

    function math_operation:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Операция"), D_DTrigs_T("Что команда сделает с переменной: прибавит значение, задаст его или вычтет."), Color( 210, 230, 20 ), Color( 20, 210, 240 ) , true, 20)
        end

    end

    math_operation:DockMargin(5,5,5,5)
    math_operation:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Set/Change Save Variable"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Задаёт или изменяет сохраняемую переменную энтити. Её значение БУДЕТ сохранено в дубликатах и сохранениях GMod. Нужна, например, для большой кампании, которую игрок может сохранить и продолжить позже. Вариант без сохранения - «Переменная матча: задать». Сделана для «Условного перехода». Сохраняемые переменные имеют приоритет над переменными матча.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 190, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local entity_selected_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбранный энтити: "), 10, 10, 100, 35, Color( 150, 40, 240 ) )

    function entity_selected_lbl:Think()

        if ( IsValid(cmd_tbl.Entity_Data.ent) ) then
            local e = cmd_tbl.Entity_Data.ent:GetClass()
            local ind = cmd_tbl.Entity_Data.ent:EntIndex()

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                self:D_SetText(D_DTrigs_T("Выбранный энтити: (этот триггер)") )
            else
                self:D_SetText(D_DTrigs_T("Выбранный энтити: ")..e.."["..ind.."]" )
            end
            return
        end

        self:D_SetText(D_DTrigs_T("Выбранный энтити: нет или недействителен") )
    end

    entity_selected_lbl:DockMargin(5,5,5,5)
    entity_selected_lbl:Dock(TOP)

    --Button to get entity with physics
    local get_entity_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выбрать энтити"), 100, 190, 400, 40, function() 
        D_DTRIG_DEFINEPANELTOOPEN = panel
        --Only gets physics objects entities ( excludes npcs, players and nextbots)
        D_DTrigs_Define_CL_StartEntityDataDefine( LocalPlayer(), cmd_tbl.Entity_Data, 1 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    get_entity_button:DockMargin(5,5,5,5)
    get_entity_button:Dock(TOP)

    function get_entity_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор энтити"), D_DTrigs_T("Нажмите, чтобы выбрать любой энтити с физикой для этой команды. Здесь это энтити, который будет двигаться за счёт скорости."), Color( 30, 20, 230 ), Color( 30, 150, 240 ) , true, 20)
        end

    end


    local explain_about_entities = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать важное предупреждение о командах с энтити!"), 10, 10, 100, 55, Color(210, 10, 120 ), Color( 10, 10, 10 ), "ChatFont" )

    function explain_about_entities:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ"), warning_about_using_entities, Color( 230, 30, 20 ), Color( 220, 10, 240 ), true, 20 )

        end

    end

    explain_about_entities:DockMargin(5,5,5,5)
    explain_about_entities:Dock(TOP)



    --Variable name lbl

    local var_name_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Имя переменной ( нажмите для ввода ): "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    var_name_lbl:DockMargin(5,5,5,5)
    var_name_lbl:Dock(TOP)

    function var_name_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Имя пользовательской переменной"), D_DTrigs_T("Переменная, с которой работает команда. Нажмите на поле ниже и введите имя. Используйте обычные символы, необычные могут сломать функцию."), Color( 250, 90, 10 ), Color( 10, 240, 240 ) , true, 20)
        end

    end

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --the text to apply
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(false)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "TargetID")
    TextInfo_Text:SetValue(cmd_tbl.Variable_Name)

    TextInfo_Text:SetTextColor(Color(20, 240, 200) )

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))
    

    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        cmd_tbl.Variable_Name = txt
    end

    --Label value result

    local value_result_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Значение: "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    value_result_lbl:DockMargin(5,5,5,5)
    value_result_lbl:Dock(TOP)

    function value_result_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Значение для операции"), D_DTrigs_T("Значение, которое команда прибавит, задаст или вычтет у переменной выбранного энтити. Введите число в поле ниже или пользуйтесь кнопками - и +."), Color( 80, 200, 5 ), Color( 0, 255, 255  ), true, 20 )
        end

    end

    --Numeric raiser for the variable

    local d_numeric_raiser_variable = D_Dtrig_NumericRaiser( scroll, cmd_tbl.Variable_Value, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = d_numeric_raiser_variable:D_GetTextEntry()

    function d_numeric_raiser_variable:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.Variable_Value = val
    end

    function d_numeric_raiser_variable:D_PlusClick()
        cmd_tbl.Variable_Value = cmd_tbl.Variable_Value + 1
        d_numeric_txt:SetValue(cmd_tbl.Variable_Value)
    end

    function d_numeric_raiser_variable:D_MinusClick()
        cmd_tbl.Variable_Value = cmd_tbl.Variable_Value - 1
        d_numeric_txt:SetValue(cmd_tbl.Variable_Value)
    end

    d_numeric_raiser_variable:DockMargin(5,5,5,5)
    d_numeric_raiser_variable:Dock(TOP)


    --Math Operation

    local math_operation_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Операция: "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    math_operation_lbl:DockMargin(5,5,5,5)
    math_operation_lbl:Dock(TOP)

    local operations_tooltip = {}
    operations_tooltip["Add"] = D_DTrigs_T("Прибавляет указанное значение к переменной")
    operations_tooltip["Set"] = D_DTrigs_T("Делает переменную равной указанному значению, заменяя прежнее.")
    operations_tooltip["Subtract"] = D_DTrigs_T("Вычитает указанное значение из переменной. То же самое, что прибавить отрицательное число, например -1")
    operations_tooltip["Random"] = D_DTrigs_T("Случайное число от 0 до указанного значения. Например, при значении 10 получится случайное число от 0 до 10. ")

    local math_operation = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Add_Method, cmd_tbl.Add_Method, 1, 1, 200, 40, Color( 10, 240, 10 ) )

    --Table from d_dynamictriggers_important_methods.lua

    for operation_name, operations in pairs( D_DTrigs_CustomVarAddMethods ) do
        math_operation:D_AddChoice( operation_name, operation_name, operations_tooltip[operation_name])
    end

    function math_operation:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Add_Method = choice_name
    end

    function math_operation:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Операция"), D_DTrigs_T("Что команда сделает с переменной: прибавит значение, задаст его или вычтет."), Color( 210, 230, 20 ), Color( 20, 210, 240 ), true, 20 )
        end

    end

    math_operation:DockMargin(5,5,5,5)
    math_operation:Dock(TOP)


end}

--Conditional Branch

D_DTriggers_Command_EditPanel["Conditional Branch"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Сравнивает пользовательскую переменную энтити со значением выбранным способом ( равно, больше или равно, меньше и т.д. ). Если условие выполнено, текущая ветка прекращается и выполнение переходит на выбранную ветку. Переменные задаются командами «Переменная матча: задать» и «Сохраняемая переменная: задать». Если переменная с таким именем ещё не задавалась, её значение равно 0. Сохраняемая переменная важнее переменной матча: при одинаковых именах берётся сохраняемая.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 260, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    
    local entity_selected_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбранный энтити: "), 10, 10, 100, 35, Color( 150, 40, 240 ) )

    function entity_selected_lbl:Think()

        if ( IsValid(cmd_tbl.Entity_Data.ent) ) then
            local e = cmd_tbl.Entity_Data.ent:GetClass()
            local ind = cmd_tbl.Entity_Data.ent:EntIndex()

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                self:D_SetText(D_DTrigs_T("Выбранный энтити: (этот триггер)") )
            else
                self:D_SetText(D_DTrigs_T("Выбранный энтити: ")..e.."["..ind.."]" )
            end
            return
        end

        self:D_SetText(D_DTrigs_T("Выбранный энтити: нет или недействителен") )
    end

    entity_selected_lbl:DockMargin(5,5,5,5)
    entity_selected_lbl:Dock(TOP)

    --Button to get entity with physics
    local get_entity_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выбрать энтити"), 100, 190, 400, 40, function() 
        D_DTRIG_DEFINEPANELTOOPEN = panel
        --Only gets physics objects entities ( excludes npcs, players and nextbots)
        D_DTrigs_Define_CL_StartEntityDataDefine( LocalPlayer(), cmd_tbl.Entity_Data, 1 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    get_entity_button:DockMargin(5,5,5,5)
    get_entity_button:Dock(TOP)

    function get_entity_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор энтити"), D_DTrigs_T("Нажмите, чтобы выбрать любой энтити с физикой для этой команды. Здесь это энтити, который будет двигаться за счёт скорости."), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end

    end


    local explain_about_entities = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать важное предупреждение о командах с энтити!"), 10, 10, 100, 55, Color(210, 10, 120 ), Color( 10, 10, 10 ), "ChatFont" )

    function explain_about_entities:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ"), warning_about_using_entities, Color( 230, 30, 20 ), Color( 220, 10, 240 ), true, 20 )

        end

    end

    explain_about_entities:DockMargin(5,5,5,5)
    explain_about_entities:Dock(TOP)



    --Variable name lbl

    local var_name_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Переменная для сравнения ( нажмите ): "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    var_name_lbl:DockMargin(5,5,5,5)
    var_name_lbl:Dock(TOP)

    function var_name_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Имя пользовательской переменной"), D_DTrigs_T("Переменная, с которой работает команда. Нажмите на поле ниже и введите имя. Используйте обычные символы, необычные могут сломать функцию."), Color( 250, 90, 10 ), Color( 10, 240, 240 ), true, 20 )
        end

    end

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --the text to apply
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(false)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "TargetID")
    TextInfo_Text:SetValue(cmd_tbl.Variable_Name)

    TextInfo_Text:SetTextColor(Color(20, 240, 200) )

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))
    

    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        cmd_tbl.Variable_Name = txt
    end

    --Label value result

    local value_result_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Значение для сравнения: "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    value_result_lbl:DockMargin(5,5,5,5)
    value_result_lbl:Dock(TOP)

    function value_result_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Значение для сравнения"), D_DTrigs_T("С этим значением сравнивается пользовательская переменная."), Color( 80, 200, 5 ), Color( 0, 255, 255  ), true, 20 )
        end

    end

    --Numeric raiser for the variable

    local d_numeric_raiser_variable = D_Dtrig_NumericRaiser( scroll, cmd_tbl.Value_To_Compare, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = d_numeric_raiser_variable:D_GetTextEntry()

    function d_numeric_raiser_variable:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.Value_To_Compare = val
    end

    function d_numeric_raiser_variable:D_PlusClick()
        cmd_tbl.Value_To_Compare = cmd_tbl.Value_To_Compare + 1
        d_numeric_txt:SetValue(cmd_tbl.Value_To_Compare)
    end

    function d_numeric_raiser_variable:D_MinusClick()
        cmd_tbl.Value_To_Compare = cmd_tbl.Value_To_Compare - 1
        d_numeric_txt:SetValue(cmd_tbl.Value_To_Compare)
    end

    d_numeric_raiser_variable:DockMargin(5,5,5,5)
    d_numeric_raiser_variable:Dock(TOP)


    --Condition Method label

    local condition_method_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Способ сравнения: "), 10, 10, 100, 35, Color( 255, 255, 250 ) )

    condition_method_lbl:DockMargin(5,5,5,5)
    condition_method_lbl:Dock(TOP)

    local conditions_tooltip = {}
    conditions_tooltip["Equal To"] = D_DTrigs_T("Переменная в точности равна указанному значению.")
    conditions_tooltip["Lower Than or Equal to"] = D_DTrigs_T("Переменная меньше указанного значения или равна ему.")
    conditions_tooltip["Lower Than"] = D_DTrigs_T("Переменная меньше указанного значения.")
    conditions_tooltip["Higher Than or Equal To"] = D_DTrigs_T("Переменная больше указанного значения или равна ему.")
    conditions_tooltip["Higher Than"] = D_DTrigs_T("Переменная больше указанного значения.")

    local condition_methods = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Variable_Compare_Method, cmd_tbl.Variable_Compare_Method, 1, 1, 200, 40, Color( 10, 240, 10 ) )

    --Table from d_dynamictriggers_important_methods.lua

    for operation_name, operations in pairs( D_DTrigs_ComparingMethods ) do
        condition_methods:D_AddChoice( operation_name, operation_name, conditions_tooltip[operation_name])
    end

    function condition_methods:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Variable_Compare_Method = choice_name
    end

    function condition_methods:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Способ сравнения"), D_DTrigs_T("Способ, которым переменная сравнивается со значением выше. Если условие выполнено, ветка сменится на выбранную ниже. Если это та же ветка, что и сейчас, ничего не произойдёт."), Color( 210, 230, 20 ), Color( 20, 210, 240 ), true, 20 )
        end

    end

    condition_methods:DockMargin(5,5,5,5)
    condition_methods:Dock(TOP)

    --Branch result, the branch we'll change to if the Condition  is met

    local branch_rslt_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Ветка-результат: "), 10, 10, 100, 35, Color( 225, 5, 250 ) )

    branch_rslt_lbl:DockMargin(5,5,5,5)
    branch_rslt_lbl:Dock(TOP)


    local branch_rslt = D_DTrigs_CustomComboBox( scroll, cmd_tbl.BranchResult, cmd_tbl.BranchResult, 1, 1, 200, 40, Color( 10, 240, 230 ), nil, true )

    --Table from d_dynamictriggers_important_methods.lua

    for k, v in ipairs( brch_tbl ) do
        branch_rslt:D_AddChoice( v.Name, v.Name, D_DTrigs_T("Сделать веткой-результатом: ")..v.Name)
    end

    function branch_rslt:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.BranchResult = choice_name
    end

    function branch_rslt:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Ветка-результат"), D_DTrigs_T("Ветка, на которую перейдём, если условие выполнено."), Color( 210, 230, 20 ), Color( 20, 210, 240 ), true, 20 )
        end

    end

    branch_rslt:DockMargin(5,5,5,5)
    branch_rslt:Dock(TOP)

end}


--Repeat, has nothing just the command explanation

D_DTriggers_Command_EditPanel["Repeat Branch"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Запускает текущую ветку заново с начала. Нужна для циклов. Цикл останавливается командой «Остановить команды триггера» с выбором этого триггера или удалением триггера с карты. Настроек у команды нет. Для циклов НАСТОЯТЕЛЬНО рекомендуются типы триггера «Только один» или «Один раз».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 160, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Stop Trigger Commands Execution"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Останавливает выполнение команд триггера: у всех игроков, выполняющих его команды, выполнение прерывается. Остановка действует ещё 0.25 секунды после команды.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 160, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local entity_selected_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбранный триггер: "), 10, 10, 100, 35, Color( 150, 40, 240 ) )

    function entity_selected_lbl:Think()

        if ( IsValid(cmd_tbl.Entity_Data.ent) ) then
            local e = cmd_tbl.Entity_Data.ent:GetClass()
            local ind = cmd_tbl.Entity_Data.ent:EntIndex()

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                self:D_SetText(D_DTrigs_T("Выбранный энтити: (этот триггер)") )
            else
                self:D_SetText(D_DTrigs_T("Выбранный энтити: ")..e.."["..ind.."]" )
            end
            return
        end

        self:D_SetText(D_DTrigs_T("Выбранный энтити: нет или недействителен") )
    end

    entity_selected_lbl:DockMargin(5,5,5,5)
    entity_selected_lbl:Dock(TOP)

    --Button to get entity with physics
    local get_entity_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Выбрать триггер"), 100, 190, 400, 40, function() 
        D_DTRIG_DEFINEPANELTOOPEN = panel
        --Only gets triggers
        D_DTrigs_Define_CL_StartEntityDataDefine( LocalPlayer(), cmd_tbl.Entity_Data, 3 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    get_entity_button:DockMargin(5,5,5,5)
    get_entity_button:Dock(TOP)

    function get_entity_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выбор энтити"), D_DTrigs_T("Нажмите, чтобы выбрать любой энтити с физикой для этой команды. Здесь это энтити, который будет двигаться за счёт скорости."), Color( 30, 20, 230 ), Color( 30, 150, 240 ) , true, 20)
        end

    end


    local explain_about_entities = D_Dtrigs_ExplanationPanel( scroll, D_DTrigs_T("Наведите сюда мышь, чтобы прочитать важное предупреждение о командах с энтити!"), 10, 10, 100, 55, Color(210, 10, 120 ), Color( 10, 10, 10 ), "ChatFont" )

    function explain_about_entities:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("ВАЖНОЕ ПРЕДУПРЕЖДЕНИЕ"), warning_about_using_entities, Color( 230, 30, 20 ), Color( 220, 10, 240 ), true, 20 )

        end

    end
    
    explain_about_entities:DockMargin(5,5,5,5)
    explain_about_entities:Dock(TOP)

    
end}


--General Events

D_DTriggers_Command_EditPanel["Fade Entity's Alpha"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Плавно меняет прозрачность энтити, например до 0, и он исчезает. Для этого режим отрисовки энтити меняется на RENDERMODE_TRANSALPHA; если что-то мешает его сменить, эффекта не будет видно.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 160, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    --Select ent

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

    --Fade Speed

    local fade_speed_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость: "), 10, 10, 100, 35, Color( 255, 250, 255 ) )

    fade_speed_lbl:DockMargin(5,5,5,5)
    fade_speed_lbl:Dock(TOP)

    function fade_speed_lbl:Think()
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость изменения"), D_DTrigs_T("На сколько меняется прозрачность энтити каждые 0.05 секунды."), Color( 30, 20, 230 ), Color( 30, 150, 240 ) , true, 20)
        end
    end


    local fade_num = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Скорость: "), cmd_tbl.Speed, 1, 50, 0, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local fad_num_slider = fade_num:D_GetNumSlider()

    function fad_num_slider:OnValueChanged(val)
        cmd_tbl.Speed = math.Round(val)
    end

    fade_num:DockMargin(5,5,5,5)
    fade_num:Dock(TOP)


    --Fade Target

    local fade_desired_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Целевая прозрачность: "), 10, 10, 100, 35, Color( 255, 250, 255 ) )

    fade_desired_lbl:DockMargin(5,5,5,5)
    fade_desired_lbl:Dock(TOP)

    function fade_desired_lbl:Think()
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Целевое значение прозрачности"), D_DTrigs_T("Какой должна стать прозрачность объекта: 0 - полностью невидим, 255 - полностью видим."), Color( 232, 188, 20 ), Color( 230, 200, 20 ) , true, 20)

        end
    end

    local fade_value_target = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Целевая прозрачность: "), cmd_tbl.Fade_Desired, 0, 255, 0, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local num_value_target_slider = fade_value_target:D_GetNumSlider()

    function num_value_target_slider:OnValueChanged(val)
        cmd_tbl.Fade_Desired = math.Round(val)
    end

    fade_value_target:DockMargin(5,5,5,5)
    fade_value_target:Dock(TOP)

    --Should Yield

    local should_yield = D_Dtrig_RenderYieldPanel( panel, scroll, cmd_tbl, nil, D_DTrigs_T("Выполнение останавливается на этой команде, пока энтити не достигнет заданной прозрачности.") )

end}

D_DTriggers_Command_EditPanel["Remove Entity"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Удаляет энтити. Выберите энтити, и команда его удалит.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    --Select ent

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )


end}


D_DTriggers_Command_EditPanel["Give Players Weapon"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Выдаёт оружие активатору или сразу нескольким игрокам. Можно указать, будет ли оружие с патронами в магазине.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 160, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    
    local wep_to_give_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Какое оружие выдать: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    wep_to_give_lbl:DockMargin(5,5,5,5)
    wep_to_give_lbl:Dock(TOP)

    local wep_to_give = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Pretty_Name, cmd_tbl.real_name, 1, 1, 200, 40, Color( 10, 240, 10 ), 400, true )

    local weps_tbl = list.Get("Weapon")

    if ( GetConVar("dragon_dynamictriggers_useservertables"):GetInt() >= 1 ) then
        weps_tbl = D_DTrigs_ServerWeapons
    end

    --This Table is Updated by the InitPost hook on d_dynamictriggers_servertoclienttbls.lua
    for name, data in pairs( weps_tbl ) do
        if ( data.Spawnable == nil or data.Spawnable == false) then
            continue
        end
        wep_to_give:D_AddChoice( language.GetPhrase( data.PrintName ), name )
    end

    function wep_to_give:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Pretty_Name = choice_name
        cmd_tbl.real_name = choice_value
    end

    function wep_to_give:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выдаваемое оружие"), D_DTrigs_T("Выбор оружия из имеющегося на сервере."), Color( 210, 230, 20 ), Color( 20, 210, 240 ), true, 20  )
        end

    end

    wep_to_give:DockMargin(5,5,5,5)
    wep_to_give:Dock(TOP)

    --With or without ammo

    local with_ammo_on_mag = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.With_Ammo, D_DTrigs_T("С патронами в магазине: "), 1, 1, 550, 50, Color(10, 210, 160) )

    function with_ammo_on_mag:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("С патронами или без"), D_DTrigs_T("Будут ли в выданном оружии патроны"), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20 )
        end

    end

    function with_ammo_on_mag:D_OnValChanged(val)
        cmd_tbl.With_Ammo = val
    end

    with_ammo_on_mag:DockMargin(5,5,5,5)
    with_ammo_on_mag:Dock(TOP)

    --Equip on giving or not

    local give_on_equip = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Equip_on_Give, D_DTrigs_T("Взять в руки при выдаче: "), 1, 1, 550, 50, Color(230, 210, 10) )

    function give_on_equip:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Взять в руки при выдаче"), D_DTrigs_T("Игрок сразу возьмёт выданное оружие в руки. Если оружие у него уже было, он всё равно его достанет. Некоторые оружия берутся в руки сами при выдаче, независимо от этой настройки."), Color( 255, 95, 10 ), Color( 225, 250, 20 ), true, 20 )
        end

    end

    function give_on_equip:D_OnValChanged(val)
        cmd_tbl.Equip_on_Give = val
    end

    give_on_equip:DockMargin(5,5,5,5)
    give_on_equip:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Give Players Ammo"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Выдаёт игрокам патроны выбранного типа в нужном количестве.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 100, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    
    local ammo_to_give_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Какие патроны выдать: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    ammo_to_give_lbl:DockMargin(5,5,5,5)
    ammo_to_give_lbl:Dock(TOP)

    local ammo_to_give = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Ammo_Name, cmd_tbl.ammo_id, 1, 1, 200, 40, Color( 10, 240, 200 ), 400, true )

    local ams_tbl = game.GetAmmoTypes()

    if ( GetConVar("dragon_dynamictriggers_useservertables"):GetInt() >= 1) then
        ams_tbl = D_DTrigs_ServerAmmos
    end

    --This Table is Updated by the InitPost hook on d_dynamictriggers_servertoclienttbls.lua
    for id, name in pairs( ams_tbl ) do
        ammo_to_give:D_AddChoice( name, id )
    end

    function ammo_to_give:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Ammo_Name = choice_name
        cmd_tbl.ammo_id = choice_value
        --print(choice_value)
    end

    function ammo_to_give:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Выдаваемые патроны"), D_DTrigs_T("Выбор типа патронов для выдачи игрокам"), Color( 10, 230, 210 ), Color( 10, 250, 220 ), true, 20  )
        end

    end

    ammo_to_give:DockMargin(5,5,5,5)
    ammo_to_give:Dock(TOP)

    local ammo_amoun_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Количество: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    ammo_amoun_lbl:DockMargin(5,5,5,5)
    ammo_amoun_lbl:Dock(TOP)

    local d_numeric_raiser_variable = D_Dtrig_NumericRaiser( scroll, cmd_tbl.Amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = d_numeric_raiser_variable:D_GetTextEntry()

    function d_numeric_raiser_variable:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.Amount = math.Clamp( val, 0, 99999 )
    end

    function d_numeric_raiser_variable:D_PlusClick()
        cmd_tbl.Amount = math.Clamp( cmd_tbl.Amount + 5, 0, 99999 )
        d_numeric_txt:SetValue(cmd_tbl.Amount)
    end

    function d_numeric_raiser_variable:D_MinusClick()
        cmd_tbl.Amount = math.Clamp( cmd_tbl.Amount - 5, 0, 99999 )
        d_numeric_txt:SetValue(cmd_tbl.Amount)
    end

    d_numeric_raiser_variable:DockMargin(5,5,5,5)
    d_numeric_raiser_variable:Dock(TOP)

    --Hide given ammo popup

    local hide_popup = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Hide_Ammo_Popup, D_DTrigs_T("Скрыть уведомление о подборе: "), 1, 1, 550, 50, Color(230, 210, 10) )

    function hide_popup:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скрыть уведомление о подборе"), D_DTrigs_T("Скрывает уведомление GMod справа о том, какие патроны и сколько вы подобрали."), Color( 255, 95, 10 ), Color( 225, 250, 20 ), true, 20 )
        end

    end

    function hide_popup:D_OnValChanged(val)
        cmd_tbl.Hide_Ammo_Popup = val
    end

    hide_popup:DockMargin(5,5,5,5)
    hide_popup:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Strip Players Weapon"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Забирает оружие у активатора или сразу у нескольких игроков.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 160, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    
    local wep_to_give_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Какое оружие забрать: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    wep_to_give_lbl:DockMargin(5,5,5,5)
    wep_to_give_lbl:Dock(TOP)

    local wep_to_give = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Pretty_Name, cmd_tbl.real_name, 1, 1, 200, 40, Color( 10, 240, 10 ), 400, true )

    local weps_tbl = list.Get("Weapon")

    if ( GetConVar("dragon_dynamictriggers_useservertables"):GetInt() >= 1 ) then
        weps_tbl = D_DTrigs_ServerWeapons
    end

    --This Table is Updated by the InitPost hook on d_dynamictriggers_servertoclienttbls.lua
    for name, data in pairs( weps_tbl ) do
        if ( data.Spawnable == nil or data.Spawnable == false) then
            continue
        end
        wep_to_give:D_AddChoice( language.GetPhrase( data.PrintName ), name )
    end

    function wep_to_give:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Pretty_Name = choice_name
        cmd_tbl.real_name = choice_value
    end

    function wep_to_give:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Забираемое оружие"), D_DTrigs_T("Выбор оружия, которое нужно забрать у игроков."), Color( 210, 230, 20 ), Color( 20, 210, 240 ), true, 20  )
        end

    end

    wep_to_give:DockMargin(5,5,5,5)
    wep_to_give:Dock(TOP)


    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Strip Players Ammo"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Забирает у выбранных игроков заданное количество патронов выбранного типа")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 100, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    
    local ammo_to_give_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Какие патроны забрать: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    ammo_to_give_lbl:DockMargin(5,5,5,5)
    ammo_to_give_lbl:Dock(TOP)

    local ammo_to_give = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Ammo_Name, cmd_tbl.ammo_id, 1, 1, 200, 40, Color( 10, 240, 200 ), 400, true )

    local ams_tbl = game.GetAmmoTypes()

    if ( GetConVar("dragon_dynamictriggers_useservertables"):GetInt() >= 1) then
        ams_tbl = D_DTrigs_ServerAmmos
    end

    --This Table is Updated by the InitPost hook on d_dynamictriggers_servertoclienttbls.lua
    for id, name in pairs( ams_tbl ) do
        ammo_to_give:D_AddChoice( name, id )
    end

    function ammo_to_give:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Ammo_Name = choice_name
        cmd_tbl.ammo_id = choice_value
        --print(choice_value)
    end

    function ammo_to_give:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Забираемые патроны"), D_DTrigs_T("Выбор типа патронов, которые заберём у игроков"), Color( 10, 230, 210 ), Color( 10, 250, 220 ), true, 20  )
        end

    end

    ammo_to_give:DockMargin(5,5,5,5)
    ammo_to_give:Dock(TOP)

    local ammo_amoun_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Количество: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    ammo_amoun_lbl:DockMargin(5,5,5,5)
    ammo_amoun_lbl:Dock(TOP)

    local d_numeric_raiser_variable = D_Dtrig_NumericRaiser( scroll, cmd_tbl.Amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = d_numeric_raiser_variable:D_GetTextEntry()

    function d_numeric_raiser_variable:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.Amount = math.Clamp( val, 0, 99999 )
    end

    function d_numeric_raiser_variable:D_PlusClick()
        cmd_tbl.Amount = math.Clamp( cmd_tbl.Amount + 5, 0, 99999 )
        d_numeric_txt:SetValue(cmd_tbl.Amount)
    end

    function d_numeric_raiser_variable:D_MinusClick()
        cmd_tbl.Amount = math.Clamp( cmd_tbl.Amount - 5, 0, 99999 )
        d_numeric_txt:SetValue(cmd_tbl.Amount)
    end

    d_numeric_raiser_variable:DockMargin(5,5,5,5)
    d_numeric_raiser_variable:Dock(TOP)


    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Strip Players All Ammo/Weapons"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Забирает у выбранных игроков всё оружие и все патроны")


    local remove_allammo = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.should_removeammo, D_DTrigs_T("Забрать все патроны: "), 1, 1, 550, 50, Color(10, 210, 160) )

    function remove_allammo:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Забрать все патроны"), D_DTrigs_T("Забирать ли у них все патроны"), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20 )
        end

    end

    function remove_allammo:D_OnValChanged(val)
        cmd_tbl.should_removeammo = val
    end

    remove_allammo:DockMargin(5,5,5,5)
    remove_allammo:Dock(TOP)

    local remove_allweapons = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.should_removeweapons, D_DTrigs_T("Забрать всё оружие: "), 1, 1, 550, 50, Color(190, 10, 160) )

    function remove_allweapons:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Забрать всё оружие"), D_DTrigs_T("Забирать ли у них всё оружие"), Color( 130, 10, 230 ), Color( 250, 10, 240 ), true, 20 )
        end

    end

    function remove_allweapons:D_OnValChanged(val)
        cmd_tbl.should_removeweapons = val
    end

    remove_allweapons:DockMargin(5,5,5,5)
    remove_allweapons:Dock(TOP)


    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}



--Deal Damage methods
local dmg_types = {}

dmg_types["Generic"] = { id = 0, tooltip = D_DTrigs_T("Обычный урон") }
dmg_types["Crush"] = { id = 1, tooltip = D_DTrigs_T("Урон от сдавливания: сильные физические столкновения, удары пропами.")}
dmg_types["Bullet"] = { id = 2, tooltip = D_DTrigs_T("Пулевой урон: оружие, стреляющее пулями, и NPC с оружием.")}
dmg_types["Slash"] = { id = 4, tooltip = D_DTrigs_T("Режущий урон: манхаки, зомби и муравьиные львы.")}
dmg_types["Burn"] = { id = 8, tooltip = D_DTrigs_T("Урон от огня: пожары на карте.")}
dmg_types["Fall"] = { id = 32, tooltip = D_DTrigs_T("Урон от падения, игнорирует броню.")}

D_DTriggers_Command_EditPanel["Deal Damage"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Наносит урон выбранным игрокам. Можно задать количество и тип урона")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 100, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    
    local dmg_type_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Тип урона: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    dmg_type_lbl:DockMargin(5,5,5,5)
    dmg_type_lbl:Dock(TOP)

    local damage_type = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Damage_Type_PrettyName, cmd_tbl.dmg_type_id, 1, 1, 200, 40, Color( 10, 240, 200 ), 400 )

    --This Table is Updated by the InitPost hook on d_dynamictriggers_servertoclienttbls.lua
    for dmg_name, dmg_data in pairs( dmg_types ) do
        damage_type:D_AddChoice( dmg_name, dmg_data.id, dmg_data.tooltip )
    end

    function damage_type:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Damage_Type_PrettyName = choice_name
        cmd_tbl.dmg_type_id = choice_value
        --print(choice_value)
    end

    function damage_type:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Тип урона"), D_DTrigs_T("Тип урона, который получат игроки."), Color( 10, 230, 210 ), Color( 255, 30, 20 ), true, 20  )
        end

    end

    damage_type:DockMargin(5,5,5,5)
    damage_type:Dock(TOP)

    --DAMAGE Amount

    local dmg_amount_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Количество урона: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    dmg_amount_lbl:DockMargin(5,5,5,5)
    dmg_amount_lbl:Dock(TOP)

    local d_numeric_raiser_variable = D_Dtrig_NumericRaiser( scroll, cmd_tbl.Amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = d_numeric_raiser_variable:D_GetTextEntry()

    function d_numeric_raiser_variable:D_OnValChanged(val)
        val = val or 0

        cmd_tbl.Amount = math.Clamp( val, 0, 99999 )
    end

    function d_numeric_raiser_variable:D_PlusClick()
        cmd_tbl.Amount = math.Clamp( cmd_tbl.Amount + 5, 0, 99999 )
        d_numeric_txt:SetValue(cmd_tbl.Amount)
    end

    function d_numeric_raiser_variable:D_MinusClick()
        cmd_tbl.Amount = math.Clamp( cmd_tbl.Amount - 5, 0, 99999 )
        d_numeric_txt:SetValue(cmd_tbl.Amount)
    end

    d_numeric_raiser_variable:DockMargin(5,5,5,5)
    d_numeric_raiser_variable:Dock(TOP)


    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Deal Damage To Entity"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Наносит урон выбранному энтити, даже если он не разрушаемый.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 100, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    
    local dmg_type_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Тип урона: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    dmg_type_lbl:DockMargin(5,5,5,5)
    dmg_type_lbl:Dock(TOP)

    local damage_type = D_DTrigs_CustomComboBox( scroll, cmd_tbl.Damage_Type_PrettyName, cmd_tbl.dmg_type_id, 1, 1, 200, 40, Color( 10, 240, 200 ), 400 )

    --This Table is Updated by the InitPost hook on d_dynamictriggers_servertoclienttbls.lua
    for dmg_name, dmg_data in pairs( dmg_types ) do
        damage_type:D_AddChoice( dmg_name, dmg_data.id, dmg_data.tooltip )
    end

    function damage_type:D_OnChoiceSelected( choice_name, choice_value )
        cmd_tbl.Damage_Type_PrettyName = choice_name
        cmd_tbl.dmg_type_id = choice_value
        --print(choice_value)
    end

    function damage_type:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Тип урона"), D_DTrigs_T("Тип урона, который получит энтити."), Color( 10, 230, 210 ), Color( 255, 30, 20 ), true, 20  )
        end

    end

    damage_type:DockMargin(5,5,5,5)
    damage_type:Dock(TOP)

    --DAMAGE Amount

    local dmg_amount_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Количество урона: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    dmg_amount_lbl:DockMargin(5,5,5,5)
    dmg_amount_lbl:Dock(TOP)

    local d_numeric_raiser_variable = D_Dtrig_NumericRaiser( scroll, cmd_tbl.Amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = d_numeric_raiser_variable:D_GetTextEntry()

    function d_numeric_raiser_variable:D_OnValChanged(val)

        val = val or 0

        cmd_tbl.Amount = math.Clamp( val, 0, 99999 )
    end

    function d_numeric_raiser_variable:D_PlusClick()
        cmd_tbl.Amount = math.Clamp( cmd_tbl.Amount + 5, 0, 99999 )
        d_numeric_txt:SetValue(cmd_tbl.Amount)
    end

    function d_numeric_raiser_variable:D_MinusClick()
        cmd_tbl.Amount = math.Clamp( cmd_tbl.Amount - 5, 0, 99999 )
        d_numeric_txt:SetValue(cmd_tbl.Amount)
    end

    d_numeric_raiser_variable:DockMargin(5,5,5,5)
    d_numeric_raiser_variable:Dock(TOP)

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

end}


--Kill plys
D_DTriggers_Command_EditPanel["Kill Players"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Название говорит само за себя: убивает выбранных игроков.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 100, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}


--Emit Sounds

D_DTriggers_Command_EditPanel["Players Emit Sound"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Заставляет игроков издать звук. Можно выбрать высоту тона и уровень звука ( сравнения смотрите в подсказках списка ). Если не знаете, какой звук нужен, пользуйтесь выбором звукового файла. Осторожно с зацикленными звуками.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderSndSelectorPanel( panel, scroll, cmd_tbl )

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Entity Emit Sound"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Заставляет энтити издать звук. Можно выбрать высоту тона и уровень звука ( сравнения смотрите в подсказках списка ). Если не знаете, какой звук нужен, пользуйтесь выбором звукового файла. Осторожно с зацикленными звуками.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

    D_Dtrig_RenderSndSelectorPanel( panel, scroll, cmd_tbl )


end}


D_DTriggers_Command_EditPanel["Players Stop Sound"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Останавливает звук, играющий на игроках. Не путать с «Остановить фоновый звук»: эта команда в основном останавливает звук от команды «Звук от игроков».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 140, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderSndSelectorOnlySound( panel, scroll, cmd_tbl )

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Entity Stop Sound"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Останавливает звук, играющий на выбранном энтити. В основном нужна для звука от команды «Звук от энтити».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 110, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderSndSelectorOnlySound( panel, scroll, cmd_tbl )

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Play URL Sound At Position"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Проигрывает 3D-звук в заданной точке по URL-ссылке, например по ссылке на .mp3 файл. Задайте ID, чтобы звук можно было остановить командой «Остановить URL-звук по ID».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderURLSoundTester( panel, scroll, cmd_tbl )

    --Sound ID and Hearing Distance, from d_dynamictriggers_extras.lua
    D_Dtrig_RenderURLSound3DSettings( panel, scroll, cmd_tbl )

    local v = cmd_tbl.Pos

    local vec_origin = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Позиция: (")..v.x..", "..v.y..", "..v.z.." )", 10, 10, 100, 35, Color( 240, 240, 240 ) )
    vec_origin:DockMargin(5,5,5,5)
    vec_origin:Dock(TOP)

    --Update constantly for when we change the position
    function vec_origin:Think()
        local v = cmd_tbl.Pos
        self:D_SetText(D_DTrigs_T("Позиция: (")..v.x..", "..v.y..", "..v.z.." )")
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция звука"), D_DTrigs_T("Где будет играть 3D-звук"), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end
    end 

    D_Dtrig_RenderDefinePosButtons( panel, scroll, cmd_tbl, true, true, false )

end}

--Ambience sounds

D_DTriggers_Command_EditPanel["Play Ambience Sound"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Включает игрокам фоновый звук. Он играет на стороне клиента, это удобно для фоновой музыки. Одновременно играет только один фоновый звук: новый отменяет предыдущий. Можно задать высоту тона и громкость.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderSndSelectorPanel( panel, scroll, cmd_tbl, true )

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Stop Ambience Sound"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Останавливает фоновый звук, который слышит игрок. Он всегда один, поэтому выбирать файл не нужно.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Fade-Out Ambience Sound"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Вместо резкой остановки фоновый звук плавно затихает. Можно задать, за сколько секунд.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local fade_out_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Затухание, секунд: "), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    fade_out_lbl:DockMargin(5,5,5,5)
    fade_out_lbl:Dock(TOP)

    function fade_out_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("За сколько секунд затухает"), D_DTrigs_T("За сколько секунд фоновый звук полностью затихнет. Чем больше значение, тем медленнее и плавнее."), Color( 150, 230, 20 ), Color( 220, 120, 10 ), true, 20 )

        end

    end

    local fade_slid = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Затухание, секунд: "), cmd_tbl.in_secs, 0.1, 5, 1, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local fade_slid_num = fade_slid:D_GetNumSlider()

    function fade_slid_num:OnValueChanged(val)
        cmd_tbl.in_secs = val
    end

    fade_slid:DockMargin(5,5,5,5)
    fade_slid:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}


--URL Ambience

D_DTriggers_Command_EditPanel["Play URL Ambience"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Включает выбранным игрокам фоновую музыку по URL-ссылке на звуковой файл, с настройкой громкости. Как и обычный фоновый звук, новый заменяет предыдущий. Общий с «Включить фоновый звук»: та команда тоже заменит фоновый URL-звук.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderURLSoundTester( panel, scroll, cmd_tbl )

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Stop URL Ambience"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Останавливает фоновый URL-звук. Обычная «Остановить фоновый звук» останавливает и URL, и обычный фон; эта команда нужна, когда надо остановить только URL.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Fade-Out URL Ambience"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Плавно заглушает фоновый URL-звук. Обычное «Затухание фонового звука» на URL-звук не действует, используйте эту команду.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 120, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local fade_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость затухания:"), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    fade_lbl:DockMargin(5,5,5,5)
    fade_lbl:Dock(TOP)

    function fade_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость затухания за тик"), D_DTrigs_T("На сколько уменьшается громкость каждые 0.05 секунды. Громкость идёт от 0 до 1, а не до 100, поэтому значение умножается на 0.01"), Color( 160, 50, 145 ), Color( 0, 255, 255  ), true, 20 )

        end
    end

    local fade_amount = D_Dtrig_NumericRaiser( scroll, cmd_tbl.decrease_amount_pertick, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = fade_amount:D_GetTextEntry()

    function fade_amount:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.decrease_amount_pertick = math.Clamp( val, 1, 30)
    end

    function fade_amount:D_PlusClick()
        cmd_tbl.decrease_amount_pertick = math.Clamp( cmd_tbl.decrease_amount_pertick + 1, 1, 30 )
        d_numeric_txt:SetValue(cmd_tbl.decrease_amount_pertick)
    end

    function fade_amount:D_MinusClick()
        cmd_tbl.decrease_amount_pertick = math.Clamp( cmd_tbl.decrease_amount_pertick - 1, 1, 30 )
        d_numeric_txt:SetValue(cmd_tbl.decrease_amount_pertick)
    end

    fade_amount:DockMargin(5,5,5,5)
    fade_amount:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

--Objective Markers

--Add marker
D_DTriggers_Command_EditPanel["Add Objective Marker"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Показывает игрокам маркеры целей на экране, чтобы подсказать, куда идти. Давайте каждому маркеру своё уникальное имя: маркер с уже занятым именем заменит старый.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 100, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    --Unique Name

    local unique_name_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Уникальное имя маркера:"), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    unique_name_lbl:DockMargin(5,5,5,5)
    unique_name_lbl:Dock(TOP)

    function unique_name_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Уникальное имя маркера"), D_DTrigs_T("Уникальное имя этого маркера. По нему работает команда «Удалить маркер цели по имени». Новый маркер с таким же именем ЗАМЕНИТ этот, поэтому давайте маркерам разные имена."), Color( 80, 200, 5 ), Color( 0, 255, 255  ), true, 20 )

        end

    end 

    --Objective Unique Name Txt Entry

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    
    
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(false)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "TargetID")
    TextInfo_Text:SetValue(cmd_tbl.Marker_Name)

    TextInfo_Text:SetTextColor(Color(20, 240, 200) )

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))
    
    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        cmd_tbl.Marker_Name = txt
    end

    --Objective Text ( Not Name )

    local objective_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Текст цели:"), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    objective_lbl:DockMargin(5,5,5,5)
    objective_lbl:Dock(TOP)

    function objective_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Текст цели"), D_DTrigs_T("Текст, который игрок увидит рядом с позицией цели"), Color( 210, 250, 5 ), Color( 255, 190, 25  ), true, 20 )

        end

    end 

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --Objective Text Entry

    local objective_text = vgui.Create( "DTextEntry", background_txt ) 
    objective_text:DockMargin(5,5,5,5)
	objective_text:Dock( FILL )
    objective_text:SetMultiline(false)
    objective_text:SetUpdateOnType(true)

    objective_text:SetFont( "TargetID")
    objective_text:SetValue(cmd_tbl.Objective_Text)

    objective_text:SetTextColor(cmd_tbl.Text_Color)

    objective_text:SetCursorColor(Color(250, 10, 10 ))
    
    objective_text:SetPaintBackground(false)

    function objective_text:OnValueChange(txt)
        cmd_tbl.Objective_Text = txt
    end

    --Text color mixer

    local txt_col_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Цвет текста цели:"), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    txt_col_lbl:DockMargin(5,5,5,5)
    txt_col_lbl:Dock(TOP)

    function txt_col_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Цвет текста цели"), D_DTrigs_T("Цвет текста цели и расстояния до неё в метрах, если оно включено."), Color( 210, 20, 155 ), Color( 255, 10, 195  ), true, 20 )

        end

    end 

    local txt_col_mixer = D_Dtrigs_CustomColMixer( scroll, cmd_tbl.Text_Color, 1, 1, 200, 200 )

    txt_col_mixer:DockMargin(5,5,5,5)
    txt_col_mixer:Dock(TOP)

    function txt_col_mixer:D_ColorChanged(col)
        cmd_tbl.Text_Color = col
        objective_text:SetTextColor(cmd_tbl.Text_Color )
    end

    --Objective Position

    local vec = cmd_tbl.Pos

    local destiny_position = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Позиция цели: ( ")..vec.x.." ,"..vec.y.." ,"..vec.z.." )", 10, 10, 100, 35, Color( 240, 240, 240 ) )

    function destiny_position:Think()
        vec = cmd_tbl.Pos
        self:D_SetText(D_DTrigs_T("Позиция цели: ( ")..vec.x.." ,"..vec.y.." ,"..vec.z.." )")
    end

    destiny_position:DockMargin(5,5,5,5)
    destiny_position:Dock(TOP)

    local define_pos_bycrosshair = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Задать позицию по прицелу"), 100, 190, 400, 40, function() 
        
        D_DTRIG_DEFINEPANELTOOPEN = panel

        D_DTrigs_Define_CL_StartPosAngDefine( LocalPlayer(), cmd_tbl, 2 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 10, 180, 240 ))

    define_pos_bycrosshair:DockMargin(5,5,5,5)
    define_pos_bycrosshair:Dock(TOP)

    function define_pos_bycrosshair:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция/угол по прицелу"), D_DTrigs_T("Нажмите, чтобы задать точку назначения местом, на которое вы смотрите. Если команда использует угол, возьмётся угол вашего взгляда."), Color( 30, 230, 20 ), Color( 220, 10, 240 ), true, 20 )
        end

    end

    local define_pos_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Задать позицию по моему месту"), 100, 190, 400, 40, function() 
        
        D_DTRIG_DEFINEPANELTOOPEN = panel

        D_DTrigs_Define_CL_StartPosAngDefine( LocalPlayer(), cmd_tbl )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 20, 240, 20 ))

    function define_pos_button:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция/угол по моему месту"), D_DTrigs_T("Нажмите, чтобы задать позицию местом, где вы стоите. Если команда использует угол, возьмётся угол вашего взгляда."), Color( 150, 230, 20 ), Color( 220, 10, 240 ), true, 20 )
        end

    end

    define_pos_button:DockMargin(5,5,5,5)
    define_pos_button:Dock(TOP)

    --Distance To Remove

    local min_dist_rm_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Дистанция удаления:"), 10, 10, 100, 35, Color( 220, 230, 220 ) )

    min_dist_rm_lbl:DockMargin(5,5,5,5)
    min_dist_rm_lbl:Dock(TOP)

    function min_dist_rm_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Дистанция удаления в метрах"), D_DTrigs_T("На сколько метров игрок должен приблизиться к цели, чтобы маркер исчез. 0 - не использовать"), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end

    end 

    local min_dst_ = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Дистанция удаления: "), cmd_tbl.Dist_To_Remove, 0, 150, 0, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local min_dist_slider = min_dst_:D_GetNumSlider()

    function min_dist_slider:OnValueChanged(val)
        cmd_tbl.Dist_To_Remove = math.Round(val)
    end

    min_dst_:DockMargin(5,5,5,5)
    min_dst_:Dock(TOP)


    --Use Off-Screen Displayer

    local off_screen_indicator = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Use_OffScreenDisplay, D_DTrigs_T("Указатель за экраном: "), 1, 1, 550, 50, Color(10, 230, 190) )

    function off_screen_indicator:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Указатель за экраном"), D_DTrigs_T("Когда цель вне экрана, показывает стрелку в ту сторону, куда нужно повернуться."), Color( 30, 190, 230 ), Color( 150, 230, 190 ), true, 20 )
        end

    end

    function off_screen_indicator:D_OnValChanged(val)
        cmd_tbl.Use_OffScreenDisplay = val
    end

    off_screen_indicator:DockMargin(5,5,5,5)
    off_screen_indicator:Dock(TOP)

    --Show Distance in Meters

    local distance_show = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.Show_Distance_Meters, D_DTrigs_T("Показывать расстояние ( м ): "), 1, 1, 550, 50, Color(240, 100, 190) )

    function distance_show:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Показ расстояния"), D_DTrigs_T("Показывает расстояние между игроком и целью в метрах."), Color( 120, 110, 230 ), Color(240, 100, 190) , true, 20 )
        end

    end

    function distance_show:D_OnValChanged(val)
        cmd_tbl.Show_Distance_Meters = val
    end

    distance_show:DockMargin(5,5,5,5)
    distance_show:Dock(TOP)

    --Marker Color

    local mark_col_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Цвет маркера:"), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    mark_col_lbl:DockMargin(5,5,5,5)
    mark_col_lbl:Dock(TOP)

    mark_col_lbl:D_SetTextColor(cmd_tbl.Marker_Color )

    function mark_col_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Цвет значка маркера"), D_DTrigs_T("В центре маркера рисуется круглый значок. Это его цвет."), Color( 250, 20, 235 ), Color( 100, 190, 45  ), true, 20 )

        end

    end 

    local mark_col_mixer = D_Dtrigs_CustomColMixer( scroll, cmd_tbl.Marker_Color, 1, 1, 200, 200 )

    mark_col_mixer:DockMargin(5,5,5,5)
    mark_col_mixer:Dock(TOP)

    function mark_col_mixer:D_ColorChanged(col)
        cmd_tbl.Marker_Color = col
        mark_col_lbl:D_SetTextColor(cmd_tbl.Marker_Color )
    end

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Remove Objective Marker by Name"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Удаляет у выбранных игроков маркер цели по его уникальному имени")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 80, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    --Unique Name

    local unique_name_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Имя удаляемого маркера:"), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    unique_name_lbl:DockMargin(5,5,5,5)
    unique_name_lbl:Dock(TOP)

    function unique_name_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Имя маркера для удаления"), D_DTrigs_T("У каждого маркера цели есть уникальное имя. Укажите его, чтобы удалить конкретный маркер."), Color( 80, 200, 5 ), Color( 0, 255, 255  ), true, 20 )

        end

    end 

    --Objective Unique Name Txt Entry

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    
    
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(false)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "TargetID")
    TextInfo_Text:SetValue(cmd_tbl.Marker_Name)

    TextInfo_Text:SetTextColor(Color(20, 240, 200) )

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))
    
    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        cmd_tbl.Marker_Name = txt
    end


    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Remove All Objective Markers"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Удаляет все маркеры целей с экранов выбранных игроков.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 80, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )

end}

--Spawn NPCS commands
D_DTRIG_NPCEDITPANEL = nil

function D_DTrig_OpenNPCSEditSetsPanel( list_pnl, main_tbl, index, npc_tbl, is_boss )

    is_boss = is_boss or false

    if ( IsValid(D_DTRIG_NPCEDITPANEL) ) then
        return
    end

    D_DTRIG_NPCEDITPANEL = vgui.Create("DFrame")
    D_DTRIG_NPCEDITPANEL:SetSize( ScrW() * 600/1920, ScrH() * 750/1080 )
    D_DTRIG_NPCEDITPANEL:Center()
    D_DTRIG_NPCEDITPANEL:MakePopup()
    D_DTRIG_NPCEDITPANEL:SetTitle( is_boss && D_DTrigs_T("Настройки босса") or D_DTrigs_T("Настройки NPC") )
    D_DTRIG_NPCEDITPANEL:SetDraggable(false)

    local panel = D_DTRIG_NPCEDITPANEL

    function D_DTRIG_NPCEDITPANEL:Paint(w,h)
        draw.RoundedBox( 8, 0, 0, w, h, Color( 30, 30, 30, 255) )
        draw.RoundedBox( 4, 0, 0, w, 25, Color( 121, 195, 127, 255) )

        if ( dragon_keypressed( 70 ) ) then
            self:Close()
        end


    end
    
    function D_DTRIG_NPCEDITPANEL:OnClose()
        if ( IsValid(D_DTriggers_CommandEditorPanel) ) then
            D_DTriggers_CommandEditorPanel:SetVisible(true)
        end
    end

    local scroll = vgui.Create("DScrollPanel", D_DTRIG_NPCEDITPANEL )
    scroll:Dock(FILL)

    local commands_scroll = scroll:GetVBar()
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

    local titleHead_npc = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Настройки NPC"), 10, 10, 100, 35, Color( 255, 90, 10 ) )

    titleHead_npc:DockMargin(5,5,5,5)
    titleHead_npc:Dock(TOP)


    --NPC Class

    local npc_class_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Класс NPC:"), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    npc_class_lbl:DockMargin(5,5,5,5)
    npc_class_lbl:Dock(TOP)

    local npcs_custom_models = {}

    local npc_class = D_DTrigs_CustomComboBox( scroll, npc_tbl.NPC_PrettyName, npc_tbl.dmg_type_id, 1, 1, 200, 40, Color( 10, 240, 200 ), 400, true )

    --to try the hotfix for the issue some players are having.

    local npcs_tbl = list.Get("NPC")

    if ( GetConVar("dragon_dynamictriggers_useservertables"):GetInt() >= 1 ) then
        npcs_tbl = D_DTrigs_ServerNpcClasses
    end

    local npcs_default_Weapons = {}

    --This Table is Updated by the InitPost hook on d_dynamictriggers_servertoclienttbls.lua
    for NPC_Class, NPC_Data in pairs( npcs_tbl ) do

        if ( NPC_Data.Model != nil ) then
            npcs_custom_models[NPC_Data.Name] = NPC_Data.Model
        end

        if ( NPC_Data.Weapons != nil ) then
            npcs_default_Weapons[NPC_Data.Name] = NPC_Data.Weapons
        end

        npc_class:D_AddChoice( NPC_Data.Name, NPC_Data.Class )
    end

    function npc_class:D_OnChoiceSelected( choice_name, choice_value )

        npc_tbl.Model = ""
        npc_tbl.default_weapons = {}
        npc_tbl.NPC_PrettyName = choice_name
        npc_tbl.real_name = choice_value

        if ( npcs_custom_models[choice_name] != nil ) then
            npc_tbl.Model = npcs_custom_models[choice_name]
        end

        if ( npcs_default_Weapons[choice_name] != nil ) then
            npc_tbl.default_weapons = npcs_default_Weapons[choice_name]
        end

        --print(choice_value)
    end

    function npc_class:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Класс NPC"), D_DTrigs_T("Тип ( класс ) NPC для спавна. Показаны все NPC, доступные на сервере."), Color( 120, 20, 190 ), Color( 200, 10, 240 ) , true, 20)
        end

    end

    npc_class:DockMargin(5,5,5,5)
    npc_class:Dock(TOP)

    --Position and ang lbls

    local pos = npc_tbl.Pos

    local pos_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Точка спавна: ( ")..pos.x..", "..pos.y..", "..pos.z.." )", 10, 10, 100, 35, Color( 255, 255, 255 ) )

    pos_lbl:DockMargin(5,5,5,5)
    pos_lbl:Dock(TOP)

    function pos_lbl:Think()
        pos = npc_tbl.Pos
        self:D_SetText(D_DTrigs_T("Точка спавна: ( ")..pos.x..", "..pos.y..", "..pos.z.." )")
    end

    local ang = npc_tbl.Ang

    local ang_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Поворот ( Yaw ): ")..ang.y, 10, 10, 100, 35, Color( 255, 255, 255 ) )

    ang_lbl:DockMargin(5,5,5,5)
    ang_lbl:Dock(TOP)

    function ang_lbl:Think()
        ang = npc_tbl.Ang
        self:D_SetText(D_DTrigs_T("Поворот ( Yaw ): ")..ang.y)
    end

    --Define buttons

    local define_pos_byentity = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Позиция и угол по энтити ( рекомендуется )"), 100, 190, 400, 40, function() 
        
        D_DTRIG_DEFINEPANELTOOPEN = panel

        D_DTrigs_Define_CL_StartPosAngDefine( LocalPlayer(), npc_tbl, 3 )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 10, 180, 240 ))

    define_pos_byentity:DockMargin(5,5,5,5)
    define_pos_byentity:Dock(TOP)

    function define_pos_byentity:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция/угол по энтити"), D_DTrigs_T("Нажмите и наведитесь на энтити: команда получит его позицию, а если она использует угол - и его угол. Это самый точный способ выбрать позицию."), Color( 30, 230, 20 ), Color( 220, 10, 240 ), true, 20 )
        end

    end

    local define_bymypos = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Задать по моей позиции и углу"), 100, 190, 400, 40, function() 
        
        D_DTRIG_DEFINEPANELTOOPEN = panel

        D_DTrigs_Define_CL_StartPosAngDefine( LocalPlayer(), npc_tbl )

        panel:SetVisible(false)

    end, Color( 20, 20, 20, 255), Color( 255, 191, 30 ))

    define_bymypos:DockMargin(5,5,5,5)
    define_bymypos:Dock(TOP)

    function define_bymypos:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Позиция/угол по моей позиции"), D_DTrigs_T("Нажмите, встаньте в нужное место и поверните камеру: так задаётся точка спавна NPC и его поворот"), Color( 225, 240, 20 ), Color( 255, 93, 20 ), true, 20 )
        end

    end


    --npc weapon lbl

    local npc_wep_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Оружие NPC:"), 10, 10, 100, 35, Color( 255, 255, 255 ) )

    npc_wep_lbl:DockMargin(5,5,5,5)
    npc_wep_lbl:Dock(TOP)

    local weps_npc = D_DTrigs_CustomComboBox( scroll, npc_tbl.P_Weaponname, npc_tbl.weapon, 1, 1, 200, 40, Color( 200, 20, 140 ), 400, true )

    local npcs_weps = list.Get("NPCUsableWeapons") 

    if ( GetConVar("dragon_dynamictriggers_useservertables"):GetInt() >= 1) then
        --This Table is Updated by the InitPost hook on d_dynamictriggers_servertoclienttbls.lua
        npcs_weps = D_DTrigs_ServerNPCWeapons
    end

    weps_npc:D_AddChoice( "No Weapon", "No Weapon" )

    weps_npc:D_AddChoice( "Default Weapons", "Default Weapons" )

    local weps_added = {}

    --First the weapons that were made to be used by NPCS
    for id, wep_data in ipairs( npcs_weps ) do
        weps_added[wep_data.class] = true
        weps_npc:D_AddChoice( wep_data.title, wep_data.class, D_DTrigs_T("Создано для использования NPC.") )
    end

    --Then every other weapon that exists on the server: the spawn menu list, the server's list and every scripted weapon ( spawnable or not )
    local all_weps = {}

    local function add_wep( class, print_name )

        if ( !isstring(class) or class == "" or weps_added[class] ) then
            return
        end

        weps_added[class] = true

        local pretty = class

        if ( isstring(print_name) && print_name != "" ) then
            pretty = language.GetPhrase( print_name )
        end

        if ( pretty != class ) then
            pretty = pretty.." ( "..class.." )"
        end

        all_weps[#all_weps + 1] = { name = pretty, class = class }

    end

    for class, data in pairs( list.Get("Weapon") ) do
        add_wep( class, data.PrintName )
    end

    for class, data in pairs( D_DTrigs_ServerWeapons ) do
        add_wep( class, data.PrintName )
    end

    for _, swep in ipairs( weapons.GetList() ) do
        add_wep( swep.ClassName, swep.PrintName )
    end

    table.sort( all_weps, function( a, b ) return a.name < b.name end )

    for _, wep in ipairs( all_weps ) do
        weps_npc:D_AddChoice( wep.name, wep.class, D_DTrigs_T("Не из списка оружия для NPC: NPC возьмёт его в руки, но нормально стрелять будет, только если база оружия поддерживает NPC.") )
    end

    function weps_npc:D_OnChoiceSelected( choice_name, choice_value )
        npc_tbl.P_Weaponname = choice_name
        npc_tbl.weapon = choice_value
        --print(choice_value)
    end

    function weps_npc:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Оружие NPC"), D_DTrigs_T("Каким оружием будет пользоваться NPC, или без оружия. В списке всё оружие сервера, пользуйтесь поиском. Первыми идут оружия, сделанные для NPC."), Color( 120, 20, 190 ), Color( 200, 10, 20 ) , true, 20)
        end

    end

    weps_npc:DockMargin(5,5,5,5)
    weps_npc:Dock(TOP)

    --Custom Health

    local custom_hp_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Своё здоровье: "), 10, 10, 100, 35, Color( 250, 255, 255 ) )

    custom_hp_lbl:DockMargin(5,5,5,5)
    custom_hp_lbl:Dock(TOP)

    function custom_hp_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Своё здоровье NPC"), D_DTrigs_T("Своё здоровье и максимальное здоровье для этого NPC. 0 - стандартное здоровье NPC."), Color( 73, 122, 77 ), Color( 128, 159, 230 ) , true, 20)
        end

    end


    local custom_hp =  D_Dtrig_NumericRaiser( scroll, npc_tbl.custom_health, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = custom_hp:D_GetTextEntry()

    function custom_hp:D_OnValChanged(val)
        val = val or 0
        npc_tbl.custom_health = math.Clamp( val, 0, 999999)
    end

    function custom_hp:D_PlusClick()
        npc_tbl.custom_health = math.Clamp( npc_tbl.custom_health + 5, 0, 999999 )
        d_numeric_txt:SetValue(npc_tbl.custom_health)
    end

    function custom_hp:D_MinusClick()
        npc_tbl.custom_health = math.Clamp( npc_tbl.custom_health - 5, 0, 999999 )
        d_numeric_txt:SetValue(npc_tbl.custom_health)
    end

    custom_hp:DockMargin(5,5,5,5)
    custom_hp:Dock(TOP)

    --Custom Model

    local custom_mdl_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Своя модель ( нажмите ниже для ввода ): "), 10, 10, 100, 35, Color( 250, 255, 255 ) )

    custom_mdl_lbl:DockMargin(5,5,5,5)
    custom_mdl_lbl:Dock(TOP)

    function custom_mdl_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Своя модель NPC"), D_DTrigs_T("Модель, которая будет надета на NPC после спавна. Оставьте пустым, чтобы не менять модель"), Color( 0, 255, 177 ), Color( 127, 14, 240 ) , true, 20)
        end

    end

    local background_txt = vgui.Create("DPanel", scroll )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --the text to apply
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(false)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "TargetID")
    TextInfo_Text:SetValue(npc_tbl.custom_model)

    TextInfo_Text:SetTextColor(Color(20, 240, 200) )

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))
    

    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        npc_tbl.custom_model = txt
    end

    --How the Custom Model is put on the NPC

    local mdl_mode_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Как применять свою модель: "), 10, 10, 100, 35, Color( 250, 255, 255 ) )

    mdl_mode_lbl:DockMargin(5,5,5,5)
    mdl_mode_lbl:Dock(TOP)

    local mdl_mode = D_DTrigs_CustomComboBox( scroll, npc_tbl.custom_model_mode or "Auto", npc_tbl.custom_model_mode or "Auto", 1, 1, 200, 40, Color( 0, 255, 177 ), 200 )

    mdl_mode:D_AddChoice( "Auto", "Auto", D_DTrigs_T("Рекомендуется. Проверяет, есть ли у модели анимации ходьбы NPC: если есть - заменяет модель NPC, если нет ( например, модели игроков ) - использует наложение.") )
    mdl_mode:D_AddChoice( "Bonemerge", "Bonemerge", D_DTrigs_T("NPC сохраняет свою модель, анимации и ИИ, но становится невидимым, а своя модель показывается поверх и повторяет его кости. Для моделей игроков и любых моделей, с которыми NPC застывает в T-позе. Нужна модель с таким же скелетом, как у NPC ( модель человека на NPC-человеке ).") )
    mdl_mode:D_AddChoice( "Replace", "Replace", D_DTrigs_T("По-настоящему меняет модель NPC. Только для моделей, сделанных для NPC этого типа и имеющих все его анимации, иначе NPC перестанет двигаться.") )

    function mdl_mode:D_OnChoiceSelected( choice_name, choice_value )
        npc_tbl.custom_model_mode = choice_value
    end

    function mdl_mode:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Применение своей модели"), D_DTrigs_T("NPC нужна модель с анимациями NPC. С моделью без них ( модели игроков ) он застывает и его ИИ перестаёт работать. Наложение это решает. Оставьте «Авто», если только оно не ошибается с вашей моделью."), Color( 0, 255, 177 ), Color( 127, 14, 240 ) , true, 20)
        end

    end

    mdl_mode:DockMargin(5,5,5,5)
    mdl_mode:Dock(TOP)

    --Custom Boss Name

    if ( is_boss ) then

        local custom_boss_name = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Имя босса:"), 10, 10, 100, 35, Color( 250, 255, 255 ) )

        custom_boss_name:DockMargin(5,5,5,5)
        custom_boss_name:Dock(TOP)
    
        function custom_boss_name:Think()
    
            if ( self:IsHovered() ) then
                D_DTrigs_ToolTip( self, D_DTrigs_T("Имя босса"), D_DTrigs_T("Если на полоске здоровья босса нужно показывать другое имя, впишите его ниже."), Color( 130, 25, 217 ), Color( 107, 134, 170 ) , true, 20)
            end
    
        end
    
        local bck_txt = vgui.Create("DPanel", scroll )
        bck_txt:SetHeight(ScrH() * 40/1080)
    
        function bck_txt:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
        end
    
        bck_txt:DockMargin(5,5,5,5)
        bck_txt:Dock(TOP)
    
        --the text to apply
        local name_boss_entry = vgui.Create( "DTextEntry", bck_txt ) 
        name_boss_entry:DockMargin(5,5,5,5)
        name_boss_entry:Dock( FILL )
        name_boss_entry:SetMultiline(false)
        name_boss_entry:SetUpdateOnType(true)
    
        name_boss_entry:SetFont( "TargetID")
        name_boss_entry:SetValue(npc_tbl.custom_bossname or "")
    
        name_boss_entry:SetTextColor(Color(20, 240, 200) )
    
        name_boss_entry:SetCursorColor(Color(205,0,0,255))
        
    
        name_boss_entry:SetPaintBackground(false)
    
        function name_boss_entry:OnValueChange(txt)
            npc_tbl.custom_bossname = txt
        end    

    end

    local remove_button = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Убрать NPC из списка"), 100, 190, 400, 40, function() 
        
        table.remove( main_tbl, index )

        panel:Close()

        list_pnl:DrawCommandNpcs()

    end, Color( 20, 20, 20, 255), Color( 255, 20, 10 ))

    remove_button:DockMargin(5,5,5,5)
    remove_button:Dock(TOP)


end

local function draw_npcs_listpanel( panel, scroll, cmd_tbl, is_boss )

    local list_of_npcs = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Список NPC для спавна: "), 10, 10, 100, 35, Color( 240, 255, 240 ) )

    list_of_npcs:DockMargin(5,5,5,5)
    list_of_npcs:Dock(TOP)

    local d_npcs_panel = vgui.Create( "DPanel", scroll )
    
    d_npcs_panel:SetHeight( ScrH() * 200/1080 )
    d_npcs_panel:DockMargin(5,5,5,5)
    d_npcs_panel:Dock(TOP)
    function d_npcs_panel:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
      
    end

    local drawn_npcs = {}

    local npcs_Scroll = vgui.Create( "DScrollPanel", d_npcs_panel )
    npcs_Scroll:Dock(FILL)

    function d_npcs_panel:DrawCommandNpcs()

        for _, npc_panel in ipairs( drawn_npcs ) do

            if ( IsValid(npc_panel) ) then
                npc_panel:Remove()
            end

        end

        drawn_npcs = {}

        for k, v in ipairs( cmd_tbl.NPCS_Table ) do

            local npc_pan = vgui.Create( "DPanel", npcs_Scroll )

            npc_pan:SetHeight(ScrH() * 40/1080)

            npc_pan:DockMargin(5,5,5,5)
            npc_pan:Dock(TOP)
            

            function npc_pan:Paint(w,h)
                draw.RoundedBox( 4, 0, 0, w, h, Color( 5, 5, 5, 255) )
                --Npc Name
                --draw.DrawText( self.NPC_PrettyName, "TargetID", 20, h * 0.25 , Color( 20, 200, 120 ), TEXT_ALIGN_LEFT )
            end

            --Npc Name

            local npc_name_lbl = vgui.Create( "DLabel", npc_pan )

            npc_name_lbl:SetTextColor( Color( 20, 200, 120 ) )
            npc_name_lbl:SetText( v.NPC_PrettyName )

            npc_name_lbl:SetFont("ChatFont")
            npc_name_lbl:SetPos( ScrW() * 30/1920, ScrH() * 10/1080 )
            npc_name_lbl:SetSize( ScrW() * 140/1920, ScrH() * 20/1080 )

            function npc_name_lbl:Think()
                self:SetText( v.NPC_PrettyName )
            end

            --Clone npc table button due to popular demand

            local npc_clone_button = vgui.Create( "DButton", npc_pan )

            npc_clone_button:SetText("")
            npc_clone_button:SetPos( ScrW() * 220/1920, ScrH() * 5/1080 )
            npc_clone_button:SetSize( ScrW() * 150/1920, ScrH() * 30/1080 )

            function npc_clone_button:Paint(w,h)
                draw.RoundedBox( 4, 0, 0, w, h, Color( 25, 25, 25, 255) )

                draw.DrawText( D_DTrigs_T("Клонировать"), "TargetIDSmall", 12, h * 0.25 , Color( 240, 200, 45 ), TEXT_ALIGN_LEFT )

            end

            function npc_clone_button:DoClick()

                cmd_tbl.NPCS_Table[#cmd_tbl.NPCS_Table + 1] = { NPC_PrettyName = v.NPC_PrettyName, real_name = v.real_name, default_weapons = v.default_weapons, Pos = v.Pos, Ang = v.Ang, P_Weaponname = v.P_Weaponname, weapon = v.weapon, custom_health = v.custom_health, Model = v.Model, custom_model = v.custom_model, custom_model_mode = v.custom_model_mode, custom_bossname = v.custom_bossname } 

                d_npcs_panel:DrawCommandNpcs()
            end

            --Edit Settings Button

            local npc_edit_Sets = vgui.Create( "DButton", npc_pan )

            npc_edit_Sets:SetText("")
            npc_edit_Sets:SetPos( ScrW() * 390/1920, ScrH() * 5/1080 )
            npc_edit_Sets:SetSize( ScrW() * 150/1920, ScrH() * 30/1080 )

            function npc_edit_Sets:Paint(w,h)
                draw.RoundedBox( 4, 0, 0, w, h, Color( 25, 25, 25, 255) )

                draw.DrawText( D_DTrigs_T("Настроить"), "TargetIDSmall", 12, h * 0.25 , Color( 240, 10, 195 ), TEXT_ALIGN_LEFT )

            end

            function npc_edit_Sets:DoClick()
                D_DTrig_OpenNPCSEditSetsPanel( d_npcs_panel, cmd_tbl.NPCS_Table, k, v, is_boss )
                panel:SetVisible(false)
            end

            drawn_npcs[#drawn_npcs + 1] = npc_pan

        end

    end

    d_npcs_panel:DrawCommandNpcs()

    local add_npc_tolist = D_DTrigs_CustomButton( scroll, D_DTrigs_T("Добавить NPC"), 100, 190, 400, 40, function() 
        
        cmd_tbl.NPCS_Table[#cmd_tbl.NPCS_Table + 1] = { NPC_PrettyName = "Alyx Vance", real_name = "npc_alyx", default_weapons = { "weapon_alyxgun", "weapon_smg1", "weapon_shotgun" }, Pos = Vector(0,0,0), Ang = Angle(0,0,0), P_Weaponname = "Default Weapons", weapon = "Default Weapons", custom_health = 0, Model = "", custom_model = "", custom_model_mode = "Auto", custom_bossname = "" } 

        d_npcs_panel:DrawCommandNpcs()

    end, Color( 20, 20, 20, 255), Color( 20, 240, 210 ))

    add_npc_tolist:DockMargin(5,5,5,5)
    add_npc_tolist:Dock(TOP)

    function add_npc_tolist:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Добавление NPC"), D_DTrigs_T("Добавляет NPC в список для спавна. Настроить его можно в списке выше."), Color( 30, 20, 230 ), Color( 30, 150, 240 ) , true, 20)
        end

    end

end

D_DTriggers_Command_EditPanel["Spawn NPCS"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Спавнит NPC с их обычным поведением. Если нужны враги и ожидание, пока их ( или часть ) убьют, смотрите команду «Заспавнить врагов».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 80, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    draw_npcs_listpanel( panel, scroll, cmd_tbl )

end}

D_DTriggers_Command_EditPanel["Spawn Enemies"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Спавнит врагов: все выбранные NPC будут враждебны ко всем игрокам. Можно ждать, пока все они умрут ( или пока не останется заданное число ), и получится этап «убей врагов, чтобы пройти дальше».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 105, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    draw_npcs_listpanel( panel, scroll, cmd_tbl )


    local should_yield = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.ShouldYield, D_DTrigs_T("Ждать, пока не останется X"), 1, 1, 550, 50, Color(10, 230, 10) )

    function should_yield:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Ждать, пока не останется X"), D_DTrigs_T("Команды ждут, пока из NPC этой команды не останется в живых заданное число ( задаётся ниже ). Если число больше количества созданных NPC, ожидание пропускается. При выключенных трупах игра чуть дольше засчитывает NPC мёртвым."), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20  )
        end

    end

    function should_yield:D_OnValChanged(val)
        cmd_tbl.ShouldYield = val
    end

    should_yield:DockMargin(5,5,5,5)
    should_yield:Dock(TOP)

    local x_amount_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Число X:"), 10, 10, 100, 35, Color( 240, 255, 240 ) )

    x_amount_lbl:DockMargin(5,5,5,5)
    x_amount_lbl:Dock(TOP)

    local x_amount = D_Dtrig_NumericRaiser( scroll, cmd_tbl.YieldUntilAliveAmount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local x_amount_txt = x_amount:D_GetTextEntry()

    function x_amount:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.YieldUntilAliveAmount = math.Clamp( val, 0, 999999)
    end

    function x_amount:D_PlusClick()
        cmd_tbl.YieldUntilAliveAmount = math.Clamp( cmd_tbl.YieldUntilAliveAmount + 1, 0, 999999 )
        x_amount_txt:SetValue(cmd_tbl.YieldUntilAliveAmount)
    end

    function x_amount:D_MinusClick()
        cmd_tbl.YieldUntilAliveAmount = math.Clamp( cmd_tbl.YieldUntilAliveAmount - 1, 0, 999999 )
        x_amount_txt:SetValue(cmd_tbl.YieldUntilAliveAmount)
    end

    x_amount:DockMargin(5,5,5,5)
    x_amount:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Create Bosses"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Как «Заспавнить врагов», но у врагов показывается полоска здоровья босса, цвет которой меняется по мере потери здоровья. Подходит для битв с боссами, учитывает своё значение здоровья. Боссы автоматически враждебны к игрокам.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 125, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    draw_npcs_listpanel( panel, scroll, cmd_tbl, true )

    local should_yield = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.ShouldYield, D_DTrigs_T("Ждать, пока не останется X"), 1, 1, 550, 50, Color(10, 230, 10) )

    function should_yield:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Ждать, пока не останется X"), D_DTrigs_T("Команды ждут, пока из NPC этой команды не останется в живых заданное число ( задаётся ниже ). Если число больше количества созданных NPC, ожидание пропускается. При выключенных трупах игра чуть дольше засчитывает NPC мёртвым."), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20  )
        end

    end

    function should_yield:D_OnValChanged(val)
        cmd_tbl.ShouldYield = val
    end

    should_yield:DockMargin(5,5,5,5)
    should_yield:Dock(TOP)

    local x_amount_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Число X:"), 10, 10, 100, 35, Color( 240, 255, 240 ) )

    x_amount_lbl:DockMargin(5,5,5,5)
    x_amount_lbl:Dock(TOP)

    local x_amount = D_Dtrig_NumericRaiser( scroll, cmd_tbl.YieldUntilAliveAmount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local x_amount_txt = x_amount:D_GetTextEntry()

    function x_amount:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.YieldUntilAliveAmount = math.Clamp( val, 0, 999999)
    end

    function x_amount:D_PlusClick()
        cmd_tbl.YieldUntilAliveAmount = math.Clamp( cmd_tbl.YieldUntilAliveAmount + 1, 0, 999999 )
        x_amount_txt:SetValue(cmd_tbl.YieldUntilAliveAmount)
    end

    function x_amount:D_MinusClick()
        cmd_tbl.YieldUntilAliveAmount = math.Clamp( cmd_tbl.YieldUntilAliveAmount - 1, 0, 999999 )
        x_amount_txt:SetValue(cmd_tbl.YieldUntilAliveAmount)
    end

    x_amount:DockMargin(5,5,5,5)
    x_amount:Dock(TOP)


end}

--Text Commands List, yep same script from my other addon, it's mine anyway so welp

local function create_light_panel( panel, scroll, cmd_tbl, uses_Entity )

    --Unqiue ID

    local lbl_uniqueid = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Уникальный ID света:"), 10, 10, 100, 35, Color(255,255,255))

    lbl_uniqueid:DockMargin(5,5,5,5)
    lbl_uniqueid:Dock(TOP)

    function lbl_uniqueid:Think()
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Уникальный ID света"), D_DTrigs_T("Уникальный ID света. Если у другого света такой же ID, тот свет будет заменён этим."), Color( 20, 100, 165 ), Color( 80, 210, 178  ), true, 20 )

        end
    end

    local unique_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.unique_id, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_nitxt = unique_num:D_GetTextEntry()

    function unique_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.unique_id = math.Clamp( val, 1, 999999 )
    end

    function unique_num:D_PlusClick()
        cmd_tbl.unique_id = math.Clamp( cmd_tbl.unique_id + 1, 1, 999999 )
        d_nitxt:SetValue(cmd_tbl.unique_id)
    end

    function unique_num:D_MinusClick()
        cmd_tbl.unique_id = math.Clamp( cmd_tbl.unique_id - 1, 1, 999999 )
        d_nitxt:SetValue(cmd_tbl.unique_id)
    end

    unique_num:DockMargin(5,5,5,5)
    unique_num:Dock(TOP)

    if ( uses_Entity == false ) then
        --Position

        local pos = cmd_tbl.Pos

        local pos_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Позиция света: ( ")..pos.x..", "..pos.y..", "..pos.z.." )", 10, 10, 100, 35, Color( 255, 255, 255 ) )

        pos_lbl:DockMargin(5,5,5,5)
        pos_lbl:Dock(TOP)

        function pos_lbl:Think()
            pos = cmd_tbl.Pos
            self:D_SetText(D_DTrigs_T("Позиция света: ( ")..pos.x..", "..pos.y..", "..pos.z.." )")
        end


        --Define buttons

        D_Dtrig_RenderDefinePosButtons( panel, scroll, cmd_tbl, false, true, true )

    else
        D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )
    end
    --Light Color

    local txt_col_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Цвет света:"), 10, 10, 100, 35, cmd_tbl.LightColor)

    txt_col_lbl:DockMargin(5,5,5,5)
    txt_col_lbl:Dock(TOP)

    function txt_col_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Цвет света"), D_DTrigs_T("Каким цветом светит источник"), Color( 210, 20, 155 ), Color( 255, 10, 195  ), true, 20 )

        end

    end 

    local light_col_mixer = D_Dtrigs_CustomColMixer( scroll, cmd_tbl.LightColor, 1, 1, 200, 200 )

    light_col_mixer:DockMargin(5,5,5,5)
    light_col_mixer:Dock(TOP)

    function light_col_mixer:D_ColorChanged(col)
        cmd_tbl.LightColor = col
        txt_col_lbl:D_SetTextColor(cmd_tbl.LightColor )
    end

    --Brightness

    local light_bright_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Яркость света:"), 10, 10, 100, 35, Color( 220, 230, 220 ) )

    light_bright_lbl:DockMargin(5,5,5,5)
    light_bright_lbl:Dock(TOP)

    function light_bright_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Яркость света"), D_DTrigs_T("Насколько ярким будет свет"), Color( 30, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end

    end 

    local brightness_num = D_Dtrigs_CustomNumSlider( scroll, D_DTrigs_T("Яркость света: "), cmd_tbl.LightBrightness, 1, 9, 0, 100, 100, 100, 60, Color( 210, 20, 20 ) )

    local brightness_spq = brightness_num:D_GetNumSlider()

    function brightness_spq:OnValueChanged(val)
        cmd_tbl.LightBrightness = math.Round(val)
    end

    brightness_num:DockMargin(5,5,5,5)
    brightness_num:Dock(TOP)

    --Fadeout Speed

    local lbl_fadeout = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость затухания света:"), 10, 10, 100, 35, Color(255,255,255))

    lbl_fadeout:DockMargin(5,5,5,5)
    lbl_fadeout:Dock(TOP)

    function lbl_fadeout:Think()
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость затухания света"), D_DTrigs_T("Как быстро свет гаснет: 1 - за 1 секунду, 2 - за 0.5 секунды и т.д."), Color( 10, 200, 155 ), Color( 10, 240, 235  ), true, 20 )

        end
    end

    local fadespeed_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.FadeOutSpeed, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_numeric_txt = fadespeed_num:D_GetTextEntry()

    function fadespeed_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.FadeOutSpeed = math.Clamp( val, 0, 20 )
    end

    function fadespeed_num:D_PlusClick()
        cmd_tbl.FadeOutSpeed = math.Clamp( cmd_tbl.FadeOutSpeed + 0.1, 0, 20 )
        d_numeric_txt:SetValue(cmd_tbl.FadeOutSpeed)
    end

    function fadespeed_num:D_MinusClick()
        cmd_tbl.FadeOutSpeed = math.Clamp( cmd_tbl.FadeOutSpeed - 0.1, 0, 20 )
        d_numeric_txt:SetValue(cmd_tbl.FadeOutSpeed)
    end

    fadespeed_num:DockMargin(5,5,5,5)
    fadespeed_num:Dock(TOP)


end

D_DTriggers_Command_EditPanel["Create Light"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Создаёт свет с нужными настройками в любом месте. Свет удаляется вместе с триггером. У каждого света ДОЛЖЕН быть свой уникальный ID: если ID уже занят, старый свет будет заменён, и для «Создать свет», и для «Создать свет на энтити».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 155, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    create_light_panel( panel, scroll, cmd_tbl, false )


end}

D_DTriggers_Command_EditPanel["Create Light On Entity"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Создаёт свет на энтити и привязывает к нему. Если удалить энтити или создавший триггер, свет тоже удалится. Нужна, когда у объекта должен быть свой свет.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 155, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    create_light_panel( panel, scroll, cmd_tbl, true )


end}

D_DTriggers_Command_EditPanel["Remove Light"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Удаляет свет, созданный командой «Создать свет» или «Создать свет на энтити», по указанному уникальному ID")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 155, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    --Unqiue ID

    local lbl_uniqueid = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("ID удаляемого света:"), 10, 10, 100, 35, Color(255,255,255))

    lbl_uniqueid:DockMargin(5,5,5,5)
    lbl_uniqueid:Dock(TOP)

    function lbl_uniqueid:Think()
        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Уникальный ID света"), D_DTrigs_T("Уникальный ID света, который нужно удалить"), Color( 20, 100, 165 ), Color( 80, 210, 178  ), true, 20 )

        end
    end

    local unique_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.unique_id, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local d_nitxt = unique_num:D_GetTextEntry()

    function unique_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.unique_id = math.Clamp( val, 1, 999999 )
    end

    function unique_num:D_PlusClick()
        cmd_tbl.unique_id = math.Clamp( cmd_tbl.unique_id + 1, 1, 999999 )
        d_nitxt:SetValue(cmd_tbl.unique_id)
    end

    function unique_num:D_MinusClick()
        cmd_tbl.unique_id = math.Clamp( cmd_tbl.unique_id - 1, 1, 999999 )
        d_nitxt:SetValue(cmd_tbl.unique_id)
    end

    unique_num:DockMargin(5,5,5,5)
    unique_num:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Remove All Lights"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Удаляет весь свет, созданный командами")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 115, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Set Entity Material"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Задаёт материал энтити")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 60, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

    local mat_picker_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Выбор материала: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    mat_picker_lbl:DockMargin(5,5,5,5)
    mat_picker_lbl:Dock(TOP)


    local d_matpicker = D_DTrigs_MaterialPicker( scroll, cmd_tbl.material, 10, 10, 10, 300 )

    d_matpicker:DockMargin(5,5,5,5)
    d_matpicker:Dock(TOP)

    --Or set by thext

    local mat_by_text = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Или материал текстом: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    mat_by_text:DockMargin(5,5,5,5)
    mat_by_text:Dock(TOP)

    local bck_txt = vgui.Create("DPanel", scroll )
    bck_txt:SetHeight(ScrH() * 40/1080)

    function bck_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
    end

    bck_txt:DockMargin(5,5,5,5)
    bck_txt:Dock(TOP)

    --the text to apply
    local txt_material = vgui.Create( "DTextEntry", bck_txt ) 
    txt_material:DockMargin(5,5,5,5)
    txt_material:Dock( FILL )
    txt_material:SetMultiline(false)
    txt_material:SetUpdateOnType(true)

    txt_material:SetFont( "TargetID")
    txt_material:SetValue(cmd_tbl.material)

    txt_material:SetTextColor(Color(20, 240, 200) )

    txt_material:SetCursorColor(Color(205,0,0,255))
    

    txt_material:SetPaintBackground(false)

    function txt_material:OnValueChange(txt)
        cmd_tbl.material = txt
    end   

    function d_matpicker:D_OnMaterialSelected(mat)
        cmd_tbl.material = mat
        txt_material:SetValue(mat)
    end

end}

D_DTriggers_Command_EditPanel["Set Entity Position"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Мгновенно ставит энтити в новую позицию")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 60, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

    local p = cmd_tbl.Pos

    local pos_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Позиция: ( ")..p.x..", "..p.y..", "..p.z.." ) ", 10, 10, 100, 35, Color( 240, 230, 240 ) )

    pos_lbl:DockMargin(5,5,5,5)
    pos_lbl:Dock(TOP)

    function pos_lbl:Think()
        p = cmd_tbl.Pos
        self:D_SetText(D_DTrigs_T("Позиция: ( ")..p.x..", "..p.y..", "..p.z.." )" )
    end

    D_Dtrig_RenderDefinePosButtons( panel, scroll, cmd_tbl, true, true, true )

end}

D_DTriggers_Command_EditPanel["Set Entity Angle"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Задаёт энтити новый угол")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 60, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

    local a = cmd_tbl.Ang

    local pos_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Угол: ( ")..a.p..", "..a.y..", "..a.r.." ) ", 10, 10, 100, 35, Color( 240, 230, 240 ) )

    pos_lbl:DockMargin(5,5,5,5)
    pos_lbl:Dock(TOP)

    function pos_lbl:Think()
        a = cmd_tbl.Ang
        self:D_SetText(D_DTrigs_T("Угол: ( ")..a.p..", "..a.y..", "..a.r.." )" )
    end

    D_Dtrig_RenderDefinePosButtons( panel, scroll, cmd_tbl, true, true, true )

end}

D_DTriggers_Command_EditPanel["Set Entity Color"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Задаёт энтити новый цвет")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 60, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

    local cor_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Новый цвет:"), 10, 10, 100, 35, cmd_tbl.col )

    cor_lbl:DockMargin(5,5,5,5)
    cor_lbl:Dock(TOP)

    local txt_col_mixer = D_Dtrigs_CustomColMixer( scroll, cmd_tbl.col, 1, 1, 200, 200 )

    txt_col_mixer:DockMargin(5,5,5,5)
    txt_col_mixer:Dock(TOP)

    function txt_col_mixer:D_ColorChanged(col)
        cmd_tbl.col = col
        cor_lbl:D_SetTextColor(cmd_tbl.col)
    end


end}

D_DTriggers_Command_EditPanel["Throw Players By Velocity"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Толкает игроков в заданном направлении. Направление считается от их взгляда ( поворот по горизонтали ). Чтобы оно не зависело от взгляда, включите «Отсчёт от нулевого угла».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 90, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    --FOrward

    local for_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость вперёд: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    for_lbl:DockMargin(5,5,5,5)
    for_lbl:Dock(TOP)

    function for_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость вперёд"), D_DTrigs_T("Сколько добавить скорости вперёд. Отрицательное значение - назад."), Color( 30, 220, 230 ), Color( 30, 150, 240 ) , true, 20)

        end

    end

    local for_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.vel_for, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local for_num_txt = for_num:D_GetTextEntry()

    function for_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.vel_for = val
    end

    function for_num:D_PlusClick()
        cmd_tbl.vel_for = cmd_tbl.vel_for + 10
        for_num_txt:SetValue(cmd_tbl.vel_for)
    end

    function for_num:D_MinusClick()
        cmd_tbl.vel_for = cmd_tbl.vel_for - 10
        for_num_txt:SetValue(cmd_tbl.vel_for)
    end

    for_num:DockMargin(5,5,5,5)
    for_num:Dock(TOP)


    --Right

    local right_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость вправо: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    right_lbl:DockMargin(5,5,5,5)
    right_lbl:Dock(TOP)

    function right_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость вправо"), D_DTrigs_T("Сколько добавить скорости вправо. Отрицательное значение - влево."), Color( 30, 220, 230 ), Color( 30, 150, 240 ) , true, 20)

        end

    end

    local right_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.vel_right, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local right_num_txt = right_num:D_GetTextEntry()

    function right_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.vel_right = val
    end

    function right_num:D_PlusClick()
        cmd_tbl.vel_right = cmd_tbl.vel_right + 10
        right_num_txt:SetValue(cmd_tbl.vel_right)
    end

    function right_num:D_MinusClick()
        cmd_tbl.vel_right = cmd_tbl.vel_right - 10
        right_num_txt:SetValue(cmd_tbl.vel_right)
    end

    right_num:DockMargin(5,5,5,5)
    right_num:Dock(TOP)


    --Upwards

    local up_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость вверх: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    up_lbl:DockMargin(5,5,5,5)
    up_lbl:Dock(TOP)

    function up_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость вверх"), D_DTrigs_T("Сколько добавить скорости вверх. Отрицательное значение - вниз."), Color( 30, 220, 230 ), Color( 30, 150, 240 ) , true, 20)

        end

    end

    local up_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.vel_up, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local up_num_txt = up_num:D_GetTextEntry()

    function up_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.vel_up = val
    end

    function up_num:D_PlusClick()
        cmd_tbl.vel_up = cmd_tbl.vel_up + 10
        up_num_txt:SetValue(cmd_tbl.vel_up)
    end

    function up_num:D_MinusClick()
        cmd_tbl.vel_up = cmd_tbl.vel_up - 10
        up_num_txt:SetValue(cmd_tbl.vel_up)
    end

    up_num:DockMargin(5,5,5,5)
    up_num:Dock(TOP)

    local use_angle_zero = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.use_anglezero, D_DTrigs_T("Отсчёт от нулевого угла"), 1, 1, 550, 50, Color(10, 210, 160) )

    function use_angle_zero:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Отсчёт от нулевого угла"), D_DTrigs_T("Вместо текущего угла игрока берётся угол 0, поэтому толчок всегда идёт в одном и том же направлении."), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20 )
        end

    end

    function use_angle_zero:D_OnValChanged(val)
        cmd_tbl.use_anglezero = val
    end

    use_angle_zero:DockMargin(5,5,5,5)
    use_angle_zero:Dock(TOP)


    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Throw Entity By Velocity"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Толкает энтити в заданном направлении. Направление считается от его угла. Чтобы оно не зависело от угла, включите «Отсчёт от нулевого угла».")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 90, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    --Get Entity

    D_DTrig_RenderGetPhysicsEntity(panel, scroll, cmd_tbl )

    --FOrward

    local for_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость вперёд: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    for_lbl:DockMargin(5,5,5,5)
    for_lbl:Dock(TOP)

    function for_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость вперёд"), D_DTrigs_T("Сколько добавить скорости вперёд. Отрицательное значение - назад."), Color( 30, 220, 230 ), Color( 30, 150, 240 ) , true, 20)

        end

    end

    local for_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.vel_for, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local for_num_txt = for_num:D_GetTextEntry()

    function for_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.vel_for = val
    end

    function for_num:D_PlusClick()
        cmd_tbl.vel_for = cmd_tbl.vel_for + 10
        for_num_txt:SetValue(cmd_tbl.vel_for)
    end

    function for_num:D_MinusClick()
        cmd_tbl.vel_for = cmd_tbl.vel_for - 10
        for_num_txt:SetValue(cmd_tbl.vel_for)
    end

    for_num:DockMargin(5,5,5,5)
    for_num:Dock(TOP)


    --Right

    local right_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость вправо: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    right_lbl:DockMargin(5,5,5,5)
    right_lbl:Dock(TOP)

    function right_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость вправо"), D_DTrigs_T("Сколько добавить скорости вправо. Отрицательное значение - влево."), Color( 30, 220, 230 ), Color( 30, 150, 240 ) , true, 20)

        end

    end

    local right_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.vel_right, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local right_num_txt = right_num:D_GetTextEntry()

    function right_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.vel_right = val
    end

    function right_num:D_PlusClick()
        cmd_tbl.vel_right = cmd_tbl.vel_right + 10
        right_num_txt:SetValue(cmd_tbl.vel_right)
    end

    function right_num:D_MinusClick()
        cmd_tbl.vel_right = cmd_tbl.vel_right - 10
        right_num_txt:SetValue(cmd_tbl.vel_right)
    end

    right_num:DockMargin(5,5,5,5)
    right_num:Dock(TOP)


    --Upwards

    local up_lbl = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Скорость вверх: "), 10, 10, 100, 35, Color( 240, 240, 240 ) )

    up_lbl:DockMargin(5,5,5,5)
    up_lbl:Dock(TOP)

    function up_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Скорость вверх"), D_DTrigs_T("Сколько добавить скорости вверх. Отрицательное значение - вниз."), Color( 30, 220, 230 ), Color( 30, 150, 240 ) , true, 20)

        end

    end

    local up_num =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.vel_up, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local up_num_txt = up_num:D_GetTextEntry()

    function up_num:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.vel_up = val
    end

    function up_num:D_PlusClick()
        cmd_tbl.vel_up = cmd_tbl.vel_up + 10
        up_num_txt:SetValue(cmd_tbl.vel_up)
    end

    function up_num:D_MinusClick()
        cmd_tbl.vel_up = cmd_tbl.vel_up - 10
        up_num_txt:SetValue(cmd_tbl.vel_up)
    end

    up_num:DockMargin(5,5,5,5)
    up_num:Dock(TOP)

    local use_angle_zero = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.use_anglezero, D_DTrigs_T("Отсчёт от нулевого угла"), 1, 1, 550, 50, Color(10, 210, 160) )

    function use_angle_zero:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Отсчёт от нулевого угла"), D_DTrigs_T("Вместо текущего угла энтити берётся угол 0, поэтому толчок всегда идёт в одном и том же направлении."), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20 )
        end

    end

    function use_angle_zero:D_OnValChanged(val)
        cmd_tbl.use_anglezero = val
    end

    use_angle_zero:DockMargin(5,5,5,5)
    use_angle_zero:Dock(TOP)


end}

D_DTriggers_Command_EditPanel["Toggle Entity Collision"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Переключает коллизию энтити так же, как это делает контекстное меню GMod.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 60, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_Dtrig_RenderGenericGetEntity( panel, scroll, cmd_tbl )

    local collide_ornot = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.collide, D_DTrigs_T("Включить коллизию:"), 1, 1, 550, 50, Color(10, 210, 160) )

    function collide_ornot:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Новая коллизия"), D_DTrigs_T("Вернуть обычную коллизию или отключить её."), Color( 30, 100, 230 ), Color( 150, 10, 240 ), true, 20 )
        end

    end

    function collide_ornot:D_OnValChanged(val)
        cmd_tbl.collide = val
    end

    collide_ornot:DockMargin(5,5,5,5)
    collide_ornot:Dock(TOP)



end}

D_DTriggers_Command_EditPanel["Toggle Entity Motion"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Включает или отключает движение энтити с физикой - то же, что делает физган по правому клику с пропом в руках.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 60, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    D_DTrig_RenderGetPhysicsEntity(panel, scroll, cmd_tbl )

    local move_ornot = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.motion, D_DTrigs_T("Разрешить движение:"), 1, 1, 550, 50, Color(230, 150, 10) )

    function move_ornot:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Новое состояние движения"), D_DTrigs_T("Может ли физика энтити двигаться. Без галочки - движение отключено ( заморожен )"), Color( 240, 190, 30 ), Color( 190, 70, 20 ), true, 20 )
        end

    end

    function move_ornot:D_OnValChanged(val)
        cmd_tbl.motion = val
    end

    move_ornot:DockMargin(5,5,5,5)
    move_ornot:Dock(TOP)

end}

--Health and armor edits

D_DTriggers_Command_EditPanel["Give Players Health"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Добавляет здоровье выбранным игрокам. Не путать с «Задать здоровье игрокам», которая ставит точное число. Отрицательное значение отнимет здоровье, но урон не нанесёт: игрок не умрёт, даже если здоровье уйдёт ниже 0.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 110, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local health_value =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local h_for_num = health_value:D_GetTextEntry()

    function health_value:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.amount = math.Clamp( val, -999999, 999999 )
    end

    function health_value:D_PlusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount + 10, -999999, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    function health_value:D_MinusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount - 10, -999999, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    health_value:DockMargin(5,5,5,5)
    health_value:Dock(TOP)

    local goabove_max = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.goabove_maxhealth, D_DTrigs_T("Сверх макс. здоровья: "), 1, 1, 550, 50, Color(10, 120, 140) )

    function goabove_max:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Сверх максимального здоровья"), D_DTrigs_T("Добавленное здоровье не ограничивается максимумом игрока. Сам максимум при этом НЕ растёт, для этого есть команда «Задать макс. здоровье игрокам»."), Color( 90, 20, 230 ), Color( 30, 150, 240 ), true, 20 )
        end


    end

    goabove_max:DockMargin(5,5,5,5)
    goabove_max:Dock(TOP)

    function goabove_max:D_OnValChanged(val)
        cmd_tbl.goabove_maxhealth = val
    end


    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Give Players Armor"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Добавляет броню выбранным игрокам. Не путать с «Задать броню игрокам», которая ставит точное число. Отрицательное значение отнимет броню.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 110, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local health_value =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local h_for_num = health_value:D_GetTextEntry()

    function health_value:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.amount = math.Clamp( val, -999999, 999999 )
    end

    function health_value:D_PlusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount + 10, -999999, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    function health_value:D_MinusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount - 10, -999999, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    health_value:DockMargin(5,5,5,5)
    health_value:Dock(TOP)

    local goabove_max = D_Dtrigs_CustomCheckBox( scroll, cmd_tbl.goabove_maxarmor, D_DTrigs_T("Сверх макс. брони: "), 1, 1, 550, 50, Color(10, 120, 140) )

    function goabove_max:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Сверх максимальной брони"), D_DTrigs_T("Добавленная броня не ограничивается максимумом игрока. Сам максимум при этом НЕ растёт, для этого есть команда «Задать макс. броню игрокам»."), Color( 190, 200, 20 ), Color( 230, 150, 20 ), true, 20 )
        end


    end

    goabove_max:DockMargin(5,5,5,5)
    goabove_max:Dock(TOP)

    function goabove_max:D_OnValChanged(val)
        cmd_tbl.goabove_maxarmor = val
    end


    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Set Players Health"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Ставит игрокам точное значение здоровья.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 110, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local health_value =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local h_for_num = health_value:D_GetTextEntry()

    function health_value:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.amount = math.Clamp( val, -999999, 999999 )
    end

    function health_value:D_PlusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount + 10, -999999, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    function health_value:D_MinusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount - 10, -999999, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    health_value:DockMargin(5,5,5,5)
    health_value:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Set Players Armor"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Ставит игрокам точное значение брони.")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 110, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local health_value =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local h_for_num = health_value:D_GetTextEntry()

    function health_value:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.amount = math.Clamp( val, 0, 999999 )
    end

    function health_value:D_PlusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount + 10, 0, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    function health_value:D_MinusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount - 10, 0, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    health_value:DockMargin(5,5,5,5)
    health_value:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}


D_DTriggers_Command_EditPanel["Set Players Max-Health"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Задаёт игрокам новое максимальное здоровье. ( Можно поставить 0, чтобы игроки не могли лечиться аптечками. )")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 110, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local health_value =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local h_for_num = health_value:D_GetTextEntry()

    function health_value:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.amount = math.Clamp( val, 0, 999999 )
    end

    function health_value:D_PlusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount + 10, 0, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    function health_value:D_MinusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount - 10, 0, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    health_value:DockMargin(5,5,5,5)
    health_value:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}

D_DTriggers_Command_EditPanel["Set Players Max-Armor"] = { showlayout = function( panel, scroll, cmd_tbl, brch_tbl, current_branch_name )

    local titleHead = D_DTrigs_CentralizedLbl( scroll, D_DTrigs_T("Описание команды: "), 10, 10, 100, 35, Color( 240, 20, 240 ) )

    titleHead:DockMargin(5,5,5,5)
    titleHead:Dock(TOP)

    local explain_txt = D_DTrigs_T("Задаёт игрокам новую максимальную броню. ( Можно поставить 0, чтобы игроки не получали броню от батарей. )")

    local explain = D_Dtrigs_ExplanationPanel( scroll, explain_txt, 10, 10, 100, 110, Color(20, 240, 20 ), Color( 10, 10, 10 ), "ChatFont" )

    explain:DockMargin(5,5,5,5)
    explain:Dock(TOP)

    local health_value =  D_Dtrig_NumericRaiser( scroll, cmd_tbl.amount, 100, 1, 400, 40, Color( 15, 15, 15, 255 ))

    local h_for_num = health_value:D_GetTextEntry()

    function health_value:D_OnValChanged(val)
        val = val or 0
        cmd_tbl.amount = math.Clamp( val, 0, 999999 )
    end

    function health_value:D_PlusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount + 10, 0, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    function health_value:D_MinusClick()
        cmd_tbl.amount = math.Clamp( cmd_tbl.amount - 10, 0, 999999 )
        h_for_num:SetValue(cmd_tbl.amount)
    end

    health_value:DockMargin(5,5,5,5)
    health_value:Dock(TOP)

    D_DTrigs_PlayersRankCombobox( scroll, cmd_tbl )


end}



local D_DTrig_TXT_CommandsAndDescriptions = {}

D_DTrig_TXT_CommandsAndDescriptions[1] = { Command = "/!", Description = D_DTrigs_T("Останавливает печать и ждёт: текст продолжится, только когда читающий игрок нажмёт Enter.")}

D_DTrig_TXT_CommandsAndDescriptions[2] = { Command = "/c[R,G,B]", Description = D_DTrigs_T("Меняет цвет следующих букв. Цвет задаётся в формате RGB: /c[255,0,0] сделает дальнейший текст красным. Просто /c без чисел вернёт начальный цвет окна.")}

D_DTrig_TXT_CommandsAndDescriptions[3] = { Command = "/d[0.00]", Description = D_DTrigs_T("Меняет задержку печати следующих букв. Значение - число в секундах: после /d[0.1] между буквами будет задержка 0.1 секунды.")}

D_DTrig_TXT_CommandsAndDescriptions[4] = { Command = "/w[0.00]", Description = D_DTrigs_T("Похожа на предыдущую, но не меняет скорость печати, а просто ждёт заданное время: /w[0.1] приостановит печать на 0.1 секунды.")}

D_DTrig_TXT_CommandsAndDescriptions[5] = { Command = "/n[message]", Description = D_DTrigs_T("Отправляет в чат сообщение от имени читающего игрока. Например, /n[отклонил предложение Нико] выведет всем игрокам: Имя игрока отклонил предложение Нико.")}

D_DTrig_TXT_CommandsAndDescriptions[6] = { Command = "/p", Description = D_DTrigs_T("Вписывает в текст имя читающего игрока.")}

D_DTrig_TXT_CommandsAndDescriptions[7] = { Command = "/q", Description = D_DTrigs_T("Закрывает это окно и переходит к следующему, если оно есть. Если нет, текстовое окно просто закрывается.")}

D_DTrig_TXT_CommandsAndDescriptions[8] = { Command = D_DTrigs_T("( , или . )"), Description = D_DTrigs_T("Запятая или точка в тексте автоматически добавляют небольшую паузу в печати. Работает, только если задержка печати не больше 0.25")}

D_DTRIG_TextCommandsPanel = nil

function D_Dtrigs_Txt_ShowCommandsPanel()

    if ( IsValid(D_DTRIG_TextCommandsPanel) ) then return end

    D_DTRIG_TextCommandsPanel = vgui.Create( "DFrame" )
    D_DTRIG_TextCommandsPanel:SetSize( ScrW() * 800/1920, ScrH() * 900/1080 )
    D_DTRIG_TextCommandsPanel:Center()
    D_DTRIG_TextCommandsPanel:SetDraggable(false)
    D_DTRIG_TextCommandsPanel:SetTitle( D_DTrigs_T("Список текстовых команд") )
    D_DTRIG_TextCommandsPanel:MakePopup()

    function D_DTRIG_TextCommandsPanel:Paint(w,h)
        draw.RoundedBox( 0, 0, 0, w, h, Color( 25, 25, 25 ) ) 
    end

    function D_DTRIG_TextCommandsPanel:OnRemove()
        if ( IsValid(D_DTriggers_CommandEditorPanel) ) then
            D_DTriggers_CommandEditorPanel:SetVisible(true)
        end
    end
    function D_DTRIG_TextCommandsPanel:OnClose()
        if ( IsValid(D_DTriggers_CommandEditorPanel) ) then
            D_DTriggers_CommandEditorPanel:SetVisible(true)
        end
    end

    local scroll = vgui.Create("DScrollPanel", D_DTRIG_TextCommandsPanel)
    scroll:Dock(FILL)

    for _, data in ipairs( D_DTrig_TXT_CommandsAndDescriptions ) do

        local command_panel = vgui.Create("DSizeToContents", scroll)
        command_panel:SetSizeX( false )
        command_panel:Dock( TOP )
        command_panel:DockMargin( 5, 5, 5, 5 )
        command_panel:InvalidateLayout()

        function command_panel:Paint(w,h)
            draw.RoundedBox( 0, 0, 0, w, h, Color( 5, 5, 5 ) ) 
        end

        local lbl = vgui.Create( "DLabel", command_panel )
        lbl:SetPos( ScrW() * 20/1920, ScrH() * 10/1080)
        lbl:SetText( data.Command)
        lbl:SetTextColor( Color( 0, 220, 0, 255 ))
        lbl:SetFont("TargetID")

        lbl:SizeToContents()

        --Counted in letters, not bytes ( a Cyrillic letter is 2 bytes )
        --This table is filled when the file loads, so it is put in the current language here
        local description = D_DTrigs_T( data.Description )

        local size_mul = math.Clamp( ( utf8.len(description) or #description ) / 60, 1, 9999 )

        local r_text = vgui.Create("RichText", command_panel)
        r_text:SetPos( ScrW() * 80/1920, ScrH() * 40/1080)
        r_text:SetWide( ScrW() * 700/1920)
        r_text:SetTall( ScrH() * ( 30 * math.ceil(size_mul))/1080 )
        r_text:AppendText(description)
        r_text:SetMouseInputEnabled( false )

        function r_text:PerformLayout()
            self:SetFontInternal( "TargetID")
        end


    end


end