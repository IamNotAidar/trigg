if SERVER then
    util.AddNetworkString( "startfromtool" )
    
end
TOOL.Category = D_DTrigs_T("Dragonred: Динамические инструменты")
TOOL.Name = D_DTrigs_T("Инструмент динамических триггеров")

TOOL.ClientConVar[ "starter_type" ] = "Only One"

TOOL.SHOWTIP = true


if CLIENT then

    TOOL.Information = {

        { name = "info", stage = 1 },
        { name = "left" },
        { name = "right" },
        { name = "reload"},
    }

    D_DTrigs_LangAdd( "tool.d_dynamictrigger_tool.name", D_DTrigs_T("Инструмент динамических триггеров") )
    D_DTrigs_LangAdd( "tool.d_dynamictrigger_tool.desc", D_DTrigs_T("Создание триггеров, настройка их параметров и веток") )
    D_DTrigs_LangAdd( "tool.d_dynamictrigger_tool.left", D_DTrigs_T("Первый клик выбирает или ставит триггер-куб, второй задаёт конечную точку зоны выбранного или созданного триггера. Уберите инструмент, чтобы отменить.") )
    D_DTrigs_LangAdd( "tool.d_dynamictrigger_tool.right",D_DTrigs_T("Выбрать триггер-куб под прицелом для редактирования по [G] или снять выбор") )
    D_DTrigs_LangAdd( "tool.d_dynamictrigger_tool.reload",D_DTrigs_T("Выбрать триггер-куб, чтобы переместить его / при задании конечной точки зоны: переключение между точкой прицела и вашей позицией ") )

end

TOOL.ConfigName = "" 

TOOL.TriggerBeingDefined = nil

TOOL.NextPrimaryFire = 0

function TOOL:LeftClick( trace, worldweld )

    if ( GetConVar("dragon_dynamictriggers_onlyadminscanusetriggertools"):GetInt() >= 1 && self:GetOwner():IsAdmin() == false ) then

        self:GetOwner():PrintMessage( HUD_PRINTCENTER, D_DTrigs_T("Инструменты триггеров сейчас отключены для обычных игроков."))

        return false

    end

    if ( self.NextPrimaryFire >= CurTime() ) then
        return false
    end

    if ( IsValid(self.TriggerBeingDefined) ) then

        local p = trace.HitPos

        if ( self:GetOwner():GetNWBool("DRAGON_DTRIG_USINGSELFPOSDEFINE") == true ) then
            p = self:GetOwner():GetPos()
        end

        self.TriggerBeingDefined:SetTriggerPosition(p)
        self.TriggerBeingDefined = nil
        if SERVER then
            net.Start("D_DTrigs_NulifyCEP")
            net.Send(self:GetOwner())
        end

        return true
    end

    if ( trace.Hit && IsValid(trace.Entity) && trace.Entity:GetClass() == "d_dynamictriggers_mainblock"  ) then
        self.TriggerBeingDefined = trace.Entity
        if SERVER then
            net.Start("D_DTrigs_UpdateCurrentlyEditingPos")
            net.WriteEntity(trace.Entity)
            net.Send(self:GetOwner())
        end
        return true
    end

    self:MakeTrigger(trace)

    return true

end


function TOOL:MakeTrigger( trace )

    self.NextPrimaryFire = CurTime() + 0.4

    local ply = self:GetOwner()

    if ( !SERVER ) then return end

    local trigger_cube = ents.Create("d_dynamictriggers_mainblock")

    if ( trigger_cube ) then

        trigger_cube:SetPos( trace.HitPos )
        trigger_cube:SetAngles( Angle(0,0,0) ) 

        trigger_cube:SetDebugColor( Vector( math.random(0, 255), math.random(0, 255), math.random(0, 255) ) )

        trigger_cube:SetTriggerPosition(self:GetOwner():GetPos())

        trigger_cube:Spawn()
        trigger_cube:Activate()

        self.TriggerBeingDefined = trigger_cube

        timer.Simple( 0.2, function() 
            if ( !IsValid(trigger_cube) ) then return end
            net.Start("D_DTrigs_UpdateCurrentlyEditingPos")
            net.WriteEntity(trigger_cube)
            net.Send(self:GetOwner())

            self:GetOwner().D_DTrigs_EditingEntity = trigger_cube
            net.Start("D_DTrigs_UpdateCurrentEditingTrigger")
            net.WriteEntity(trigger_cube)
            net.Send( self:GetOwner() )

        end)

        D_Timer_DTrigs( 0.1, 1, function()
            if ( IsValid(trigger_cube) && SERVER ) then

                local trig_type = self:GetClientInfo("starter_type")

                local ent = trigger_cube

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
        end)
        

        undo.Create(D_DTrigs_T("Триггер-куб"))
        undo.AddEntity(trigger_cube)
        undo.SetPlayer(self:GetOwner())
        undo.Finish()

    end

end

function TOOL:Deploy()

    if ( GetConVar("dragon_dynamictriggers_onlyadminscanusetriggertools"):GetInt() >= 1 && self:GetOwner():IsAdmin() == false ) then
        return 
    end

    if ( IsValid(self:GetOwner() ) && SERVER ) then
        self:GetOwner():SetNWBool("D_DynamicTriggers_DrawDebug", true )
    end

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

    if ( IsValid( self.DefiningCubeNewPos ) ) then
        self.DCNP_CD = CurTime() + 0.5
        self.DefiningCubeNewPos:SetPos(self.LastDefiningCubePos)
        self.DefiningCubeNewPos = nil
    end


end

TOOL.DefiningCubeNewPos = nil
TOOL.LastDefiningCubePos = Vector(0,0,0)
TOOL.DCNP_CD = 0

local function trigger_position_trace( ply )

    local tr = util.TraceLine( {
        start = ply:EyePos(),
        endpos = ply:EyePos() + ply:EyeAngles():Forward() * 5000,
        filter = function(ent) if ( ent:IsPlayer() or ent:GetClass() == "d_dynamictriggers_mainblock" ) then return false end return true end
    } )

    return tr

end

function TOOL:Reload( trace )

    if ( GetConVar("dragon_dynamictriggers_onlyadminscanusetriggertools"):GetInt() >= 1 && self:GetOwner():IsAdmin() == false ) then

        self:GetOwner():PrintMessage( HUD_PRINTCENTER, D_DTrigs_T("Инструменты триггеров сейчас отключены для обычных игроков."))

        return false

    end

    local tr = trigger_position_trace( self:GetOwner() )

    if ( IsValid(self.TriggerBeingDefined) ) then

        self:GetOwner():SetNWBool( "DRAGON_DTRIG_USINGSELFPOSDEFINE", !self:GetOwner():GetNWBool("DRAGON_DTRIG_USINGSELFPOSDEFINE") )

        return true
    end

    if ( !IsValid( self.DefiningCubeNewPos ) ) then

        if ( IsValid(trace.Entity) && trace.Entity:GetClass() == "d_dynamictriggers_mainblock" ) then
            self.DefiningCubeNewPos = trace.Entity
            self.LastDefiningCubePos = trace.Entity:GetPos()
            return true
        end
        return false
    end

    self.DefiningCubeNewPos:SetPos(tr.HitPos)
    self.DefiningCubeNewPos = nil

    return true

end

function TOOL:Think()

    if (SERVER && IsValid(self:GetOwner() ) && IsValid(self.DefiningCubeNewPos) && self.DCNP_CD < CurTime() ) then
        local tr = trigger_position_trace( self:GetOwner() )
        self.DefiningCubeNewPos:SetPos(tr.HitPos)
    end

end

function TOOL:RightClick( trace )

    if ( GetConVar("dragon_dynamictriggers_onlyadminscanusetriggertools"):GetInt() >= 1 && self:GetOwner():IsAdmin() == false ) then

        self:GetOwner():PrintMessage( HUD_PRINTCENTER, D_DTrigs_T("Инструменты триггеров сейчас отключены для обычных игроков."))

        return false

    end

    local ply = self:GetOwner()

    if ( IsValid( trace.Entity ) && trace.Entity:GetClass() == "d_dynamictriggers_mainblock") then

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

function TOOL:DrawHUD()
end


local ConVarsDefault = TOOL:BuildConVarList()

function TOOL.BuildCPanel( panel, ent )

    local ply = LocalPlayer()

    panel:Help( D_DTrigs_T("-----Тип срабатывания ( триггер )-----") )

    local start_type_val = ply:GetInfo("d_dynamictrigger_tool_starter_type", 1) 

    local t_types = D_DTrigs_CustomComboBox( panel, start_type_val, start_type_val, 15, 15, 15, 35, Color( 20, 20, 210 ), 300, false )


    local av_types = {
        "Single",
        "Once",
        "Once Per Exit",
        "Multiple",
        "Only One"
    }


    local t_tips = {
        D_DTrigs_T("Срабатывает 1 раз при каждом входе игрока в зону, после того как закончились его команды и он вышел."),

        D_DTrigs_T("Срабатывает только 1 раз для каждого энтити: прошедший через триггер БОЛЬШЕ НЕ МОЖЕТ активировать его, только другие. Снова он сможет лишь после сброса списка активировавших."),

        D_DTrigs_T("Срабатывает для 1 энтити и остаётся неактивным для остальных, ПОКА активировавший не выйдет из зоны И не закончатся его команды."),

        D_DTrigs_T("Срабатывает многократно, пока энтити находится внутри и не выполняет список команд."),

        D_DTrigs_T("Срабатывает ТОЛЬКО ДЛЯ ОДНОГО энтити: после этого триггер больше не срабатывает ни для кого, пока не будет сброшен список активировавших.")
    }

    for _, t in ipairs( av_types ) do

        t_types:D_AddChoice( t, t, t_tips[_] )

    end

    function t_types:D_OnChoiceSelected( choice_name, choice_value )
        ply:ConCommand( "d_dynamictrigger_tool_starter_type".." "..choice_name )
    end

    t_types:DockMargin(5,5,5,5)
    t_types:Dock(TOP)


end




