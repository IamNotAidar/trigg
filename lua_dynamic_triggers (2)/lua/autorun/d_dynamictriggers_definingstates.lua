
--Here will be all the states of when a player starts defining a setting of a command where they need to move, such as the 
--Press H To define Position and Angle state, 
-- or Press G To Get an Entity in Crosshair ( will be used for the Set Variable and Conditional Branch, and also for the Create Entity command)


if ( SERVER ) then

    util.AddNetworkString("D_DTrigs_SetupDefiningVarsSV")

    net.Receive("D_DTrigs_SetupDefiningVarsSV", function()
    
        local ply = net.ReadEntity()

        if ( IsValid(ply) ) then
            --When these are set to true we'll run the behaviour to update them clientside with their respective values
            --in Clientside D_Dtrigs_Defining_PosAngTbl will be the table we wanna update for example, sv side will be a nwvar bool
            ply:SetNWBool( "D_Dtrigs_Defining_PosAngTbl_Bool",false )

            --For when getting an Entity with G ( globally, allows all entity)
            ply:SetNWBool( "D_Dtrigs_Defining_GetEntity_Bool",false )

        end
    
    end)

    --For getting any entity that isn't player
    function D_DTrigs_NormalTrace(ply)

        if ( !IsValid(ply) ) then return nil end

        local tr = util.TraceHull( {
            start = ply:EyePos(),
            endpos = ply:EyePos() + ply:EyeAngles():Forward() * 5000,
            mins = Vector(-1,-1,-1),
            maxs = Vector(1,1,1),
            filter = function(ent) if ( ent:IsPlayer() ) then return false end return true end
        } )

        if ( IsValid(tr.Entity) ) then
            return tr.Entity
        end
    
        return nil

    end


    --Getting physicsobjects
    function D_DTrigs_PhysTrace(ply)

        if ( !IsValid(ply) ) then return nil end

        local tr = util.TraceHull( {
            start = ply:EyePos(),
            endpos = ply:EyePos() + ply:EyeAngles():Forward() * 5000,
            mins = Vector(-1,-1,-1),
            maxs = Vector(1,1,1),
            filter = function(ent) if ( ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() or !IsValid(ent:GetPhysicsObject()) ) then return false end return true end
        } )

        if ( IsValid(tr.Entity) ) then
            return tr.Entity
        end
    
        return nil

    end

    --Gets Triggers only
    function D_DTrigs_TriggersTrace(ply)

        if ( !IsValid(ply) ) then return nil end

        local tr = util.TraceHull( {
            start = ply:EyePos(),
            endpos = ply:EyePos() + ply:EyeAngles():Forward() * 5000,
            mins = Vector(-1,-1,-1),
            maxs = Vector(1,1,1),
            filter = function(ent) if ( ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() or ent.D_DynamicTrigger_StartingBranch == nil ) then return false end return true end
        } )

        if ( IsValid(tr.Entity) ) then
            return tr.Entity
        end
    
        return nil

    end


    --Re opens the command editor panel
    util.AddNetworkString("D_DTrigs_ReOpenCommandEditorFromSv")


    --Starts defining from CL to SV ( Define position and Angle by Player Position, do not confuse with Crosshair or Get Entity Position dragon. )
    util.AddNetworkString("D_DTrigs_StartDefiningPosAng_ToSv")

    net.Receive("D_DTrigs_StartDefiningPosAng_ToSv", function( len, sender )

        --The player that defines is always the one who sent the message, and has to be allowed to use the trigger tools
        net.ReadEntity()
        local ply = sender
        local mode = net.ReadInt(16)

        if ( !D_DTrigs_CanUseTools( ply ) ) then return end
    
        ply:SetNWBool( "D_Dtrigs_Defining_PosAngTbl_Bool", true )
    
        ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", mode )

    end)


    --The main network message to start defining an entity for Entity_Data, this is for general entity and not Physics entities only
    util.AddNetworkString("D_DTrigs_StartDefiningEntity_ToSv")

    net.Receive("D_DTrigs_StartDefiningEntity_ToSv", function( len, sender )
    
        --The player that defines is always the one who sent the message, and has to be allowed to use the trigger tools
        net.ReadEntity()
        local ply = sender
        local mode = net.ReadInt(16)

        if ( !D_DTrigs_CanUseTools( ply ) ) then return end

        ply:SetNWBool( "D_Dtrigs_Defining_GetEntity_Bool", true )

        ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", mode )
    
    end)


    util.AddNetworkString("D_DTrigs_SendCommandTablePositionAndAngFromSv")

    --Sends the entity along with their model, class and position to update the table on client of Entity_Data
    util.AddNetworkString("D_DTrigs_SendCommandEntityDataInfoFromSv")

    --Press H States

    local h_states = {}
    h_states[1] = { be = function(ply, button)

        if ( button == KEY_H) then

            net.Start("D_DTrigs_SendCommandTablePositionAndAngFromSv")
            net.WriteVector( ply:GetPos() )
            net.WriteAngle( ply:EyeAngles() )
            net.Send( ply )

            ply:SetNWBool( "D_Dtrigs_Defining_PosAngTbl_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end

        if ( button == KEY_N ) then
            net.Start("D_DTrigs_ReOpenCommandEditorFromSv")
            net.Send(ply)
            ply:SetNWBool( "D_Dtrigs_Defining_PosAngTbl_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end
    
    end}

    h_states[2] = { be = function(ply,button)
    
        if ( button == KEY_H) then

            net.Start("D_DTrigs_SendCommandTablePositionAndAngFromSv")
            net.WriteVector( ply:GetEyeTrace().HitPos )
            net.WriteAngle( ply:EyeAngles() )
            net.Send( ply )

            ply:SetNWBool( "D_Dtrigs_Defining_PosAngTbl_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end

        if ( button == KEY_N ) then
            net.Start("D_DTrigs_ReOpenCommandEditorFromSv")
            net.Send(ply)

            ply:SetNWBool( "D_Dtrigs_Defining_PosAngTbl_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end
    
    end}

    
    h_states[3] = { be = function(ply,button)

        if ( button == KEY_H) then

            local ent = D_DTrigs_NormalTrace(ply)

            if ( !IsValid(ent) ) then
                ply:PrintMessage( HUD_PRINTCENTER, D_DTrigs_T("Наведитесь на действительный энтити."))
                return
            end

            net.Start("D_DTrigs_SendCommandTablePositionAndAngFromSv")
            net.WriteVector( ent:GetPos() )
            net.WriteAngle( ent:GetAngles() )
            net.Send( ply )

            ply:SetNWBool( "D_Dtrigs_Defining_PosAngTbl_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end

        if ( button == KEY_N ) then
            net.Start("D_DTrigs_ReOpenCommandEditorFromSv")
            net.Send(ply)
            ply:SetNWBool( "D_Dtrigs_Defining_PosAngTbl_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end

    end}

    --Down here will be the Press H to define pos and ang variables Delegate(Hook), N to Cancel
    hook.Add( "PlayerButtonDown", "Dragon_DTrigs_UpdatePosAndAngOfTableHook", function( ply, button )

        if ( ply:GetNWBool("D_Dtrigs_Defining_PosAngTbl_Bool") == false or ply:GetNWInt("D_Dtrigs_Defining_ModeIndex") <= 0 ) then return end


        h_states[ply:GetNWInt("D_Dtrigs_Defining_ModeIndex")].be(ply,button)

    end)

    -- I will make them ( G and H States) separated to avoid confusion to myself, only takes an extra delegate subscription anyways

    --Press G States

    local g_states = {}
    g_states[4] = { be = function(ply, button)
    
        if ( button == KEY_G ) then

            local ent = D_DTrigs_NormalTrace(ply)

            if ( !IsValid(ent) ) then
                ply:PrintMessage( HUD_PRINTCENTER, D_DTrigs_T("Наведитесь на действительный энтити."))
                return
            end

            net.Start("D_DTrigs_SendCommandEntityDataInfoFromSv")
            net.WriteEntity( ent )
            net.WriteString( ent:GetClass() )
            net.WriteString( ent:GetModel() )
            net.WriteVector( ent:GetPos() )
            net.Send( ply )

            ply:SetNWBool( "D_Dtrigs_Defining_GetEntity_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end

        if ( button == KEY_N ) then
            net.Start("D_DTrigs_ReOpenCommandEditorFromSv")
            net.Send(ply)
            ply:SetNWBool( "D_Dtrigs_Defining_GetEntity_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end
    
    end}

    g_states[5] = { be = function(ply, button)

        if ( button == KEY_G) then

            local ent = D_DTrigs_PhysTrace(ply)

            if ( !IsValid(ent) ) then
                ply:PrintMessage( HUD_PRINTCENTER, D_DTrigs_T("Наведитесь на действительный энтити."))
                return
            end

            net.Start("D_DTrigs_SendCommandEntityDataInfoFromSv")
            net.WriteEntity( ent )
            net.WriteString( ent:GetClass() )
            net.WriteString( ent:GetModel() )
            net.WriteVector( ent:GetPos() )
            net.Send( ply )

            ply:SetNWBool( "D_Dtrigs_Defining_GetEntity_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end

        if ( button == KEY_N ) then
            net.Start("D_DTrigs_ReOpenCommandEditorFromSv")
            net.Send(ply)
            ply:SetNWBool( "D_Dtrigs_Defining_GetEntity_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end

    end}

    g_states[6] = { be = function(ply, button)
    
        if ( button == KEY_G ) then

            local ent = D_DTrigs_TriggersTrace(ply)

            if ( !IsValid(ent) ) then
                ply:PrintMessage( HUD_PRINTCENTER, D_DTrigs_T("Нужно навестись на триггер."))
                return
            end

            net.Start("D_DTrigs_SendCommandEntityDataInfoFromSv")
            net.WriteEntity( ent )
            net.WriteString( ent:GetClass() )
            net.WriteString( ent:GetModel() )
            net.WriteVector( ent:GetPos() )
            net.Send( ply )

            ply:SetNWBool( "D_Dtrigs_Defining_GetEntity_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end

        if ( button == KEY_N ) then
            net.Start("D_DTrigs_ReOpenCommandEditorFromSv")
            net.Send(ply)
            ply:SetNWBool( "D_Dtrigs_Defining_GetEntity_Bool",false )
            ply:SetNWInt( "D_Dtrigs_Defining_ModeIndex", 0 )
        end
    
    end}


    --Normal entities press g
    hook.Add( "PlayerButtonDown", "Dragon_DTrigs_UpdateEntityDataNormal", function( ply, button )

        if ( ply:GetNWBool("D_Dtrigs_Defining_GetEntity_Bool") == false or ply:GetNWInt("D_Dtrigs_Defining_ModeIndex") <= 0 ) then return end

        g_states[ply:GetNWInt("D_Dtrigs_Defining_ModeIndex")].be(ply,button)

    end)


    hook.Add("PlayerPostThink", "DRAGONRED_DONTSHOOTWHILEDEFNING", function(ply)
    
        if ( ply:GetNWInt("D_Dtrigs_Defining_ModeIndex") > 0 && IsValid(ply:GetActiveWeapon()) ) then
            ply:GetActiveWeapon():SetNextPrimaryFire( CurTime() + 1 )
        end
    
    end)


end


if CLIENT then

    --prepare the variables serverside and cl side

    hook.Add( "InitPostEntity", "Dragon_DTrigs_SetupDefiningClientVars", function()
    
        --For commands with Pos and Ang variables
        LocalPlayer().D_Dtrigs_Defining_PosAngTbl = {}

        --For Commands with Entity_Data to get the entity
        LocalPlayer().D_Dtrigs_Defining_GetEntity = {}

        LocalPlayer().D_Dtrigs_Defining_EntityForSelfDefinition = nil

        net.Start("D_DTrigs_SetupDefiningVarsSV")
        net.WriteEntity(LocalPlayer())
        net.SendToServer()
    
    end)

    local posang_defining_modes = {}

    posang_defining_modes[1] = { execute = function(ply)
    
        net.Start("D_DTrigs_StartDefiningPosAng_ToSv")
        net.WriteEntity(ply)
        net.WriteInt(1,16)
        net.SendToServer()

    end}

    posang_defining_modes[2] = { execute = function(ply)
    
        net.Start("D_DTrigs_StartDefiningPosAng_ToSv")
        net.WriteEntity(ply)
        net.WriteInt(2,16)
        net.SendToServer()

    end}

    posang_defining_modes[3] = { execute = function(ply)
    
        net.Start("D_DTrigs_StartDefiningPosAng_ToSv")
        net.WriteEntity(ply)
        net.WriteInt(3,16)
        net.SendToServer()

    end}

    --Starts defining a pos and ang of a cmd_tbl from client side through editor panel
    --Mode indexes = [ 1: ply pos & eye ang, 2: crosshair + eyeang, 3: get entity on trace pos and ang]
    function D_DTrigs_Define_CL_StartPosAngDefine( ply, cmd_tbl, mode_index )

        ply.D_Dtrigs_Defining_PosAngTbl = cmd_tbl

        posang_defining_modes[(mode_index or 1)].execute(ply)

    end

    local entity_data_modes = {}

    entity_data_modes[1] = { execute = function(ply)
    
        net.Start("D_DTrigs_StartDefiningEntity_ToSv")
        net.WriteEntity(ply)
        net.WriteInt(4,16)
        net.SendToServer()
    
    end}

    --Physics objects only
    entity_data_modes[2] = { execute = function(ply)
    
        net.Start("D_DTrigs_StartDefiningEntity_ToSv")
        net.WriteEntity(ply)
        net.WriteInt(5,16)
        net.SendToServer()
    
    end}

    --Trigger only
    entity_data_modes[3] = { execute = function(ply)
    
        net.Start("D_DTrigs_StartDefiningEntity_ToSv")
        net.WriteEntity(ply)
        net.WriteInt(6,16)
        net.SendToServer()
    
    end}



    --Starts defining to get entity data
    function D_DTrigs_Define_CL_StartEntityDataDefine( ply, entity_Data, mode_index )

        ply.D_Dtrigs_Defining_GetEntity = entity_Data

        entity_data_modes[(mode_index or 1)].execute(ply)

    end

    net.Receive("D_DTrigs_ReOpenCommandEditorFromSv", function()
    
        D_DTrigs_ReOpenCMDEditor()

        LocalPlayer().D_Dtrigs_Defining_GetEntity = {}

        hook.Run("DRAGON_DTRIG_EntSelectedCanceledClient")
    
    end)

    D_DTRIG_DEFINEPANELTOOPEN = nil

    function D_DTrigs_ReOpenCMDEditor()

        if ( IsValid(D_DTRIG_DEFINEPANELTOOPEN) ) then
            D_DTRIG_DEFINEPANELTOOPEN:SetVisible(true)
        end

    end

    --Receives information from the sv side to update the defined table
    net.Receive("D_DTrigs_SendCommandTablePositionAndAngFromSv", function()
    
        local pos = net.ReadVector()
        local ang = net.ReadAngle()

        if ( LocalPlayer().D_Dtrigs_Defining_PosAngTbl != nil ) then

            local t = LocalPlayer().D_Dtrigs_Defining_PosAngTbl

            if ( t.Pos != nil ) then
                t.Pos = pos
            end

            if ( t.Ang != nil ) then
                t.Ang = ang
            end

        end
        D_DTrigs_ReOpenCMDEditor()
    end)

    hook.Add( "DRAGON_DTRIG_EntSelectedClient", "D_TRIG_ENTSELECTHOOK_MAIN", function( ent )
    
    end)

    hook.Add( "DRAGON_DTRIG_EntSelectedCanceledClient", "D_TRIG_ENTSELECTCANCELHOOK_MAIN", function( ent )
    
    end)

    --Receives Entity_Data info
    net.Receive("D_DTrigs_SendCommandEntityDataInfoFromSv", function()
    
        local ent = net.ReadEntity()
        local class = net.ReadString()
        local mdl = net.ReadString()
        local pos = net.ReadVector()

        LocalPlayer().D_Dtrigs_Defining_GetEntity.ent = ent
        LocalPlayer().D_Dtrigs_Defining_GetEntity.ent_class = class
        LocalPlayer().D_Dtrigs_Defining_GetEntity.ent_model = mdl
        LocalPlayer().D_Dtrigs_Defining_GetEntity.ent_pos = pos

        LocalPlayer().D_Dtrigs_Defining_GetEntity.is_self = false

        if ( IsValid(D_DTriggers_CurrentEditingEntity) && ent == D_DTriggers_CurrentEditingEntity ) then
            LocalPlayer().D_Dtrigs_Defining_GetEntity.is_self = true
        end

        
        hook.Run( "DRAGON_DTRIG_EntSelectedClient", ent )

        LocalPlayer().D_Dtrigs_Defining_GetEntity = {}

        D_DTrigs_ReOpenCMDEditor()

    
    end)


    local defining_texts = {}
        --default pos and ang definition

        defining_texts[1] = D_DTrigs_T("Вы задаёте позицию и угол для команды.\n Встаньте в нужное место, поверните камеру и нажмите [H], чтобы передать их команде.\n [N] - отмена.")
        
        --Define position by crosshair

        defining_texts[2] = D_DTrigs_T("Вы задаёте позицию и угол для команды по точке прицела.\n Наведитесь на нужное место, поверните камеру и нажмите [H], чтобы передать их команде.\n [N] - отмена.")

        defining_texts[3] = D_DTrigs_T("Вы задаёте позицию и угол для команды по энтити.\n Наведитесь на энтити и нажмите [H], чтобы передать команде его позицию и угол.\n [N] - отмена.")

        --Press G default
        defining_texts[4] = D_DTrigs_T("Вы выбираете энтити для команды\n Наведитесь на нужный энтити и нажмите [G], чтобы передать его команде\n Его позиция, класс и модель запомнятся для сохранений и дубликатов.\n [N] - отмена.")

        defining_texts[5] = D_DTrigs_T("Вы выбираете энтити с физикой для команды\n Наведитесь на энтити с физикой и нажмите [G], чтобы передать его команде\n Его позиция, класс и модель запомнятся для сохранений и дубликатов.\n [N] - отмена.")
        
        defining_texts[6] = D_DTrigs_T("Вы выбираете триггер для команды\n Наведитесь на триггер и нажмите [G], чтобы передать его команде.\n[N] - отмена.") 

    --defining texts end

    
    hook.Add("PostDrawHUD", "Dragon_DTrigs_DrawDefiningHuds", function()
    
        local ply = LocalPlayer()

        if ( ply:GetNWInt("D_Dtrigs_Defining_ModeIndex") <= 0 ) then return end

        --Have to add this otherwise text looks weird
        cam.Start2D() 
            draw.DrawText( D_DTrigs_T( defining_texts[ply:GetNWInt("D_Dtrigs_Defining_ModeIndex")] or "" ), "CloseCaption_Bold", ScrW() * 0.5, ScrH() * 0.75, Color(255, 255, 255, 255 * ( 1 - 0.75 * math.sin( 4 * CurTime() ) ) ), TEXT_ALIGN_CENTER )
        cam.End2D() 

        if ( LocalPlayer().D_Dtrigs_Defining_GetEntity != {} ) then

            if ( IsValid( LocalPlayer().D_Dtrigs_Defining_GetEntity.ent ) ) then

                local ent = LocalPlayer().D_Dtrigs_Defining_GetEntity.ent 

                local pos_n = ent:GetPos()
                local screenpos = pos_n:ToScreen() 

                draw.DrawText( D_DTrigs_T("Я выбранный энтити!"), "CloseCaption_Bold", screenpos.x, screenpos.y - 40, Color(245, 25, 195, 255 * ( 1 - 0.85 * math.sin( 3 * CurTime() ) ) ), TEXT_ALIGN_CENTER )


            end

        end
    
    end)

    
    hook.Add( "PreDrawHalos", "DRAGON_DTRIG_DrawHaloOnSelected", function()
        if ( LocalPlayer().D_Dtrigs_Defining_GetEntity == {} ) then 
            return
        end
        if ( IsValid( LocalPlayer().D_Dtrigs_Defining_GetEntity.ent ) ) then

            local ent = LocalPlayer().D_Dtrigs_Defining_GetEntity.ent 
            halo.Add( { ent }, Color(245, 25, 195, 255 * ( 1 - 0.85 * math.sin( 3 * CurTime() ) ) ), 5, 5, 2, true, true )

        end
    end )

end