TOOL.Category = D_DTrigs_T("Dragonred: Динамические инструменты")
TOOL.Name = D_DTrigs_T("Инструмент интерактивных объектов")

TOOL.ClientConVar[ "outline_color_r" ] = 255
TOOL.ClientConVar[ "outline_color_g" ] = 0
TOOL.ClientConVar[ "outline_color_b" ] = 0

TOOL.ClientConVar[ "show_outline" ] = 1

TOOL.ClientConVar[ "starter_type" ] = "Single Press"

TOOL.ClientConVar[ "interacting_text" ] = D_DTrigs_T("Взаимодействие...")
TOOL.ClientConVar[ "beforeinteraction_text" ] = D_DTrigs_T("Нажмите [Использовать] для взаимодействия")

TOOL.ClientConVar[ "timerequired_interaction_seconds" ] = 1

TOOL.ClientConVar[ "maxplayers_tointeract" ] = 2




if CLIENT then

    TOOL.Information = {

        { name = "info", stage = 1 },
        { name = "left" },
        { name = "right" },
        { name = "reload" },
    }

    D_DTrigs_LangAdd( "tool.d_dynamictrigger_interactables_tool.name", D_DTrigs_T("Динамические триггеры - интерактивные объекты") )
    D_DTrigs_LangAdd( "tool.d_dynamictrigger_interactables_tool.desc", D_DTrigs_T("Создание и настройка интерактивных объектов") )
    D_DTrigs_LangAdd( "tool.d_dynamictrigger_interactables_tool.left", D_DTrigs_T("Наведитесь на prop_physics, и он станет интерактивным объектом с той же моделью, цветом и материалом ( соединения не копируются ) | Применяет настройки к уже существующему интерактивному объекту") )
    D_DTrigs_LangAdd( "tool.d_dynamictrigger_interactables_tool.right",D_DTrigs_T("Выбрать интерактивный объект для редактирования или снять выбор") )
    D_DTrigs_LangAdd( "tool.d_dynamictrigger_interactables_tool.reload",D_DTrigs_T("Снова включает выключенный интерактивный объект, чтобы игроки могли им пользоваться. То же делает команда «Вкл/выкл триггер». НЕ меняет настройки триггера, только временное состояние.") )

end

TOOL.ConfigName = "" 

function TOOL:LeftClick( trace, worldweld )

    if ( GetConVar("dragon_dynamictriggers_onlyadminscanusetriggertools"):GetInt() >= 1 && self:GetOwner():IsAdmin() == false ) then

        self:GetOwner():PrintMessage( HUD_PRINTCENTER, D_DTrigs_T("Инструменты триггеров сейчас отключены для обычных игроков."))

        return false

    end

    if ( IsValid( trace.Entity) && trace.Entity:GetClass() == "d_dynamictriggers_interactable" ) then

        self:ApplyInteractableSettings(trace.Entity)

        return true
    end

    if ( IsValid( trace.Entity) && trace.Entity:GetClass() == "prop_physics" ) then
        self:MakeInteractable(trace.Entity)

        return true
    end

end


local function dragon_tobool( num )

    if ( num > 0 ) then
        return true
    end

    return false

end

local function dragon_tonum( bool )

    if ( bool == true ) then
        return 1
    end

    return 0

end

function TOOL:ApplyInteractableSettings(ent)

    if ( !IsValid(ent) ) then
        return
    end

    local interacting_text = self:GetClientInfo("interacting_text")
    local beforeinteraction_text = self:GetClientInfo("beforeinteraction_text")

    local r_col = math.Clamp( self:GetClientNumber("outline_color_r"), 0, 255 )
    local g_col = math.Clamp( self:GetClientNumber("outline_color_g"), 0, 255 )
    local b_col = math.Clamp( self:GetClientNumber("outline_color_b"), 0, 255 )

    local show_outline = self:GetClientNumber("show_outline")

    local time_tointeract = math.Clamp( self:GetClientNumber("timerequired_interaction_seconds"), 0.1, 500 )
    local max_plys = math.Clamp( self:GetClientNumber("maxplayers_tointeract"), 1, 5 )

    ent:SetInteractingText(interacting_text)
    ent:SetBeforeInteractText(beforeinteraction_text)

    ent:SetOutlineColor( Vector(r_col, g_col, b_col) )

    ent:SetShowOutline(dragon_tonum(show_outline))

    ent:SetInteractionRequired(time_tointeract)

    ent.D_DynamicTrigger_Plys_MaxHoldingEAllowed = max_plys

    local trig_type = self:GetClientInfo("starter_type")

    if ( SERVER ) then

        ent.D_DynamicTrigger_TriggerType = trig_type

        local sets = {
            starting_branch = ent.D_DynamicTrigger_StartingBranch,
            players_that_can_trigger = ent.D_DynamicTrigger_PlayersWhoCanTrigger,
            players_can_with_noclip = ent.D_DynamicTrigger_PlayerTriggerOnNoclip,
            trigger_type = ent.D_DynamicTrigger_TriggerType,
            trigger_active = ent.D_DynamicTrigger_TriggerActive
        }

        net.Start("D_DTriggers_UpdateTriggerCubeSettings_CL")
        net.WriteEntity(ent)
        net.WriteTable(ent.D_DynamicTrigger_BranchesTable)
        net.WriteTable(sets)
        net.Send(player.GetAll())
    end

end

function TOOL:MakeInteractable(prop)

    if ( !SERVER ) then return end

    local p = prop

    local Interactable = ents.Create("d_dynamictriggers_interactable")

    if ( !IsValid(Interactable) ) then
        return
    end
    

    Interactable:SetPos( prop:GetPos() )
    Interactable:SetAngles( prop:GetAngles() )

    Interactable.StoredModel = prop:GetModel()

    Interactable:Spawn()
    Interactable:Activate()

    Interactable:SetColor( p:GetColor() )

    local phy = p:GetPhysicsObject()
    local x = Interactable:GetPhysicsObject()

    x:EnableMotion( phy:IsMotionEnabled() )

    x:SetMass( phy:GetMass() )
    
    prop:Remove()

    undo.Create(D_DTrigs_T("Интерактивный объект"))
	    undo.AddEntity(Interactable)
	    undo.SetPlayer(self:GetOwner())
    undo.Finish()

    D_Timer_DTrigs( 0.1, 1, function()
    
        if ( IsValid( Interactable) ) then
            self:ApplyInteractableSettings(Interactable)

            self:GetOwner().D_DTrigs_EditingEntity = Interactable
            net.Start("D_DTrigs_UpdateCurrentEditingTrigger")
            net.WriteEntity(Interactable)
            net.Send( self:GetOwner() )

        end

        
    
    end)

end

function TOOL:Deploy()

    if ( GetConVar("dragon_dynamictriggers_onlyadminscanusetriggertools"):GetInt() >= 1 && self:GetOwner():IsAdmin() == false ) then
        return 
    end

    if ( IsValid(self:GetOwner() ) && SERVER ) then
        self:GetOwner():SetNWBool("D_DynamicTriggers_DrawDebug", true )
    end

end

function TOOL:RightClick( trace )

    if ( GetConVar("dragon_dynamictriggers_onlyadminscanusetriggertools"):GetInt() >= 1 && self:GetOwner():IsAdmin() == false ) then

        self:GetOwner():PrintMessage( HUD_PRINTCENTER, D_DTrigs_T("Инструменты триггеров сейчас отключены для обычных игроков."))

        return false

    end

    local ply = self:GetOwner()

    if ( IsValid( trace.Entity ) && trace.Entity:GetClass() == "d_dynamictriggers_interactable") then

        if ( SERVER ) then
            ply.D_DTrigs_EditingEntity = trace.Entity
            net.Start("D_DTrigs_UpdateCurrentEditingTrigger")
            net.WriteEntity(trace.Entity)
            net.Send( ply )
        end

        return true

    end 

    if ( ply.D_DTrigs_EditingEntity != nil && IsValid(ply.D_DTrigs_EditingEntity ) )  then
        if ( SERVER ) then
            ply.D_DTrigs_EditingEntity = nil
            net.Start("D_Dtrigs_NulifyCurrentEditingTrigger")
            net.Send( ply )
        end
        return true
    end


    return false

end

function TOOL:Holster()

    local ply = self:GetOwner()

    if ( IsValid(self.TriggerBeingDefined) ) then

        self.TriggerBeingDefined = nil
        if SERVER then
            net.Start("D_DTrigs_NulifyCEP")
            net.Send(self:GetOwner())
        end

    end

    if ( IsValid(self:GetOwner() ) && SERVER && !IsValid(ply.D_DTrigs_EditingEntity ) ) then
        self:GetOwner():SetNWBool("D_DynamicTriggers_DrawDebug", false )
        self.TriggerBeingDefined = nil
        net.Start("D_DTrigs_NulifyCEP")
        net.Send(self:GetOwner())
    end

end

function TOOL:Reload( trace )

    if ( IsValid( trace.Entity) && trace.Entity:GetClass() == "d_dynamictriggers_interactable" ) then

        local ent = trace.Entity

        if ( SERVER ) then
            ent.D_DynamicTrigger_ThirdPartyActive = true

            net.Start("D_DTriggers_UpdateTriggerThirdPartyActive_CL")
            net.WriteEntity(ent)
            net.WriteBool(ent.D_DynamicTrigger_ThirdPartyActive)
            net.Send(player.GetAll())
        end
        

        return true
    end

end

if !CLIENT then return end

local function my_textentry( ply, panel, variable )
    local background_txt = vgui.Create("DPanel", panel )
    background_txt:SetHeight(ScrH() * 40/1080)

    function background_txt:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 15, 15, 15, 255) )
    end

    background_txt:DockMargin(5,5,5,5)
    background_txt:Dock(TOP)

    --the text to apply
    local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
    TextInfo_Text:DockMargin(5,5,5,5)
	TextInfo_Text:Dock( FILL )
    TextInfo_Text:SetMultiline(false)
    TextInfo_Text:SetUpdateOnType(true)

    TextInfo_Text:SetFont( "DebugFixedSmall")
    TextInfo_Text:SetValue(ply:GetInfo(variable) )

    TextInfo_Text:SetTextColor(Color( 0, 250, 210 ))

    TextInfo_Text:SetCursorColor(Color(205,0,0,255))

    TextInfo_Text:SetPaintBackground(false)

    function TextInfo_Text:OnValueChange(txt)
        --Sent as one argument, so spaces, quotes, ';' and non-English letters arrive exactly as written
        RunConsoleCommand( variable, txt )
    end


end

local function my_numberraiser( ply, panel, variable, min, max, mathvalue )

    local vari = ply:GetInfoNum( variable, 1 )

    local d_numberraiser = D_Dtrig_NumericRaiser( panel, vari, 1, 1, 20, 35, Color(15,15,15,255))

    function d_numberraiser:D_OnValChanged(val)

        val = val or 1
        ply:ConCommand( variable.." "..math.Clamp(val, min, max))

    end

    function d_numberraiser:D_PlusClick()

        local new_val = math.Clamp(vari + mathvalue, min, max)

        ply:ConCommand( variable.." "..new_val)

        vari = new_val

        self:D_SetTXTVal(new_val)
    end

    function d_numberraiser:D_MinusClick()

        local new_val = math.Clamp(vari - mathvalue, min, max)

        ply:ConCommand( variable.." "..new_val)

        vari = new_val
        self:D_SetTXTVal(new_val)
    end

    d_numberraiser:DockMargin(5,5,5,5)
    d_numberraiser:Dock(TOP)


end


function TOOL.BuildCPanel( panel, ent )

    local ply = LocalPlayer()

    panel:Help( D_DTrigs_T("Здесь задаются настройки для создания интерактивного объекта; их же можно применить к уже существующему.") )

    panel:Help( D_DTrigs_T("-----Тип срабатывания ( интерактивный объект )-----") )

    local start_type_val = ply:GetInfo("d_dynamictrigger_interactables_tool_starter_type", 1) 

    local t_types = D_DTrigs_CustomComboBox( panel, start_type_val, start_type_val, 15, 15, 15, 35, Color( 20, 20, 210 ), 300, false )

    local av_types = {
        "Single Press",
        "Hold",
        "Hold No-Reset",
    }

    local t_tips = {
        D_DTrigs_T("Срабатывает сразу, как только активатор нажмёт клавишу использования. Интерактивные объекты после использования становятся неактивными; чтобы пользоваться ими снова, включите их командой в любом месте ветки."),

        D_DTrigs_T("Несколько игроков ( число задаётся в настройках инструмента ) удерживают взаимодействие, пока не пройдёт нужное время. Чем больше игроков, тем быстрее. Активатором считается последний, кто удерживал. Если все отпустят, прогресс сбросится в 0."),

        D_DTrigs_T("Как «Удержание», но прогресс не сбрасывается в 0, когда все отпускают, и его можно продолжить позже."),
    }

    for _, t in ipairs( av_types ) do

        t_types:D_AddChoice( t, t, t_tips[_] )

    end

    function t_types:D_OnChoiceSelected( choice_name, choice_value )
        ply:ConCommand( "d_dynamictrigger_interactables_tool_starter_type".." "..choice_name )
    end

    t_types:DockMargin(5,5,5,5)
    t_types:Dock(TOP)

    panel:Help( D_DTrigs_T("-----Настройки текста-----") )

    panel:Help( D_DTrigs_T("Текст до взаимодействия:") )

    my_textentry( ply, panel, "d_dynamictrigger_interactables_tool_beforeinteraction_text" )

    panel:Help( D_DTrigs_T("Текст во время взаимодействия: ") )

    my_textentry( ply, panel, "d_dynamictrigger_interactables_tool_interacting_text" )

    panel:Help( D_DTrigs_T("-----Числовые настройки-----") )

    panel:Help( D_DTrigs_T("Время удержания для взаимодействия: ") )

    my_numberraiser( ply, panel, "d_dynamictrigger_interactables_tool_timerequired_interaction_seconds", 0.1, 500, 0.1 )

    panel:Help( D_DTrigs_T("Макс. игроков одновременно: ") )

    my_numberraiser( ply, panel, "d_dynamictrigger_interactables_tool_maxplayers_tointeract", 1, 5, 1 )

    panel:Help( D_DTrigs_T("-----Обводка-----") )

    panel:Help( D_DTrigs_T("Цвет обводки: ") )

    local r_col = math.Clamp( ply:GetInfoNum("d_dynamictrigger_interactables_tool_outline_color_r",255), 0, 255 )
    local g_col = math.Clamp( ply:GetInfoNum("d_dynamictrigger_interactables_tool_outline_color_g",255), 0, 255 )
    local b_col = math.Clamp( ply:GetInfoNum("d_dynamictrigger_interactables_tool_outline_color_b",255), 0, 255 )

    local d_outlinecol = vgui.Create("DColorMixer", panel)
    d_outlinecol:DockMargin(5,5,5,5)
    d_outlinecol:Dock(TOP)					
    d_outlinecol:SetPalette(true)  			
    d_outlinecol:SetAlphaBar(false) 			
    d_outlinecol:SetWangs(true) 			
    d_outlinecol:SetColor(Color(r_col,g_col,b_col)) 
    
    function d_outlinecol:ValueChanged(col)
        ply:ConCommand( "d_dynamictrigger_interactables_tool_outline_color_r".." "..col.r )
        ply:ConCommand( "d_dynamictrigger_interactables_tool_outline_color_g".." "..col.g )
        ply:ConCommand( "d_dynamictrigger_interactables_tool_outline_color_b".." "..col.b )
    end

    panel:Help( D_DTrigs_T("Включить обводку: ") )

    local check_value = dragon_tobool( ply:GetInfoNum("d_dynamictrigger_interactables_tool_show_outline", 1) )

    local d_checkoutlines = D_Dtrigs_CustomCheckBox( panel, check_value, D_DTrigs_T("Показывать обводку: "), 5, 15, 270, 50, Color( 0, 250, 10 ) )
    
    function d_checkoutlines:D_OnValChanged(val)
        ply:ConCommand( "d_dynamictrigger_interactables_tool_show_outline".." "..dragon_tonum(val) )
    end

    d_checkoutlines:DockMargin(5,5,5,5)
    d_checkoutlines:Dock(TOP)


end
