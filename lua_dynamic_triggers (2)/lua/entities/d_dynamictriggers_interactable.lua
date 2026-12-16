AddCSLuaFile()

DEFINE_BASECLASS( "base_anim" )

ENT.PrintName = "interactable_entity"
ENT.Author = "Dragonred"
ENT.Information = "blablabla"
ENT.Category = D_DTrigs_T("Dragonred - Динамические триггеры")

ENT.Editable = false
ENT.Spawnable = false
ENT.AdminOnly = false

--Modes:

--Single Press: Activates Instantly with the press of an E

--Hold: Allows multiple players ( setted up by the tool ) to hold E on the Entity to Activate it, the More Players the faster it will activate. Resets to 0 If nobody is Interacting. The Activator will always be the first Player of the HoldingE table

--Hold No-Reset: Same as Hold but does not reset the interaction value to 0 upon nobody interacting with it anymore. The Activator will always be the first Player of the HoldingE table.

ENT.D_DynamicTrigger_TriggerType = "Single Press"

ENT.D_DynamicTrigger_TriggerActive = true

ENT.D_DynamicTrigger_ThirdPartyActive = true

ENT.D_DynamicTrigger_PlayersWhoCanTrigger = 1

ENT.D_DynamicTrigger_PlayerTriggerOnNoclip = false

ENT.D_DynamicTrigger_BranchesTable = {}

ENT.D_DynamicTrigger_StartingBranch = "Main"

--Specific table of this type of entity, contains all players who are holding E on this entity currently.
ENT.D_DynamicTrigger_Plys_HoldingE = {}

ENT.D_DynamicTrigger_Plys_MaxHoldingEAllowed = 1

ENT.D_DynamicTrigger_EntitiesInInteraction = {}

ENT.D_DynamicTrigger_ThirdPartyBranchName = ""

ENT.D_DynamicTrigger_DelayBeforeBehaviour = 0

ENT.CancelMyCoroutinesCurtime = 0

ENT.StoredModel = "models/props_borealis/bluebarrel001.mdl"

function ENT:SetupDataTables()

    self:NetworkVar( "Vector", 0, "OutlineColor" )
    self:NetworkVar( "Bool", 0, "ShowOutline" )

    self:NetworkVar( "String", 0, "InteractingText" )
    self:NetworkVar( "String", 1, "BeforeInteractText" )

    self:NetworkVar( "Float", 0, "InteractionValue" )

    self:NetworkVar( "Float", 1, "InteractionRequired" )


    if SERVER then
        self:SetOutlineColor( Vector(255,0,0) )
        self:SetShowOutline(true)
        self:SetBeforeInteractText( D_DTrigs_T("Нажмите [Использовать] для взаимодействия") )
        self:SetInteractingText( D_DTrigs_T("Взаимодействие...") )
        self:SetInteractionValue(0)
        self:SetInteractionRequired(1)
    end
    
end

function ENT:Initialize()

    --Defining it in Shared.
    self.D_DynamicTrigger_BranchesTable[1] = { Name = "Main", Commands = {} }

    self.D_DynamicTrigger_DelayBeforeBehaviour = CurTime() + 0.1

    if ( CLIENT ) then return end

    self:SetModel(self.StoredModel)
    
    self:SetRenderMode(RENDERMODE_TRANSALPHA)

    self:RebuildPhysics()

end

function ENT:RebuildPhysics()

    self:PhysicsInit( SOLID_VPHYSICS )
    self:SetMoveType( MOVETYPE_VPHYSICS )
    self:SetSolid( SOLID_VPHYSICS )

    self:PhysWake()

end

if SERVER then

    --Duplicator function, what save files will run on load

    duplicator.RegisterEntityClass("d_dynamictriggers_interactable", function(ply, data)

        --PrintTable(data)

        local new_interactable = ents.Create( "d_dynamictriggers_interactable" )

        if ( new_interactable ) then

            duplicator.DoGeneric( new_interactable, data )

            duplicator.DoGenericPhysics( new_interactable, nil, data )

            new_interactable.StoredModel = data.StoredModel

            

            new_interactable:Spawn()
            new_interactable:Activate()

            new_interactable:SetModel(data.StoredModel)

            new_interactable:RebuildPhysics()

            new_interactable.D_DynamicTrigger_StartingBranch = data.D_DynamicTrigger_StartingBranch

            new_interactable.D_DynamicTrigger_TriggerType = data.D_DynamicTrigger_TriggerType

            new_interactable.D_DynamicTrigger_TriggerActive = data.D_DynamicTrigger_TriggerActive

            new_interactable.D_DynamicTrigger_EntitiesWhoTriggered = {}
            new_interactable.D_DynamicTrigger_EntitiesInInteraction = {}

            new_interactable.D_DynamicTrigger_PlayersWhoCanTrigger = data.D_DynamicTrigger_PlayersWhoCanTrigger

            new_interactable.D_DynamicTrigger_PlayerTriggerOnNoclip = data.D_DynamicTrigger_PlayerTriggerOnNoclip

            new_interactable.D_DynamicTrigger_Whitelist = data.D_DynamicTrigger_Whitelist

            new_interactable.D_DynamicTrigger_ThirdPartyBranchName = ""

            new_interactable.D_DynamicTrigger_ThirdPartyActive = true

            new_interactable.D_DynamicTrigger_Plys_MaxHoldingEAllowed = data.D_DynamicTrigger_Plys_MaxHoldingEAllowed

            new_interactable:SetOutlineColor(data.DT.OutlineColor)

            new_interactable:SetShowOutline( data.DT.ShowOutline )

            new_interactable:SetBeforeInteractText( data.DT.BeforeInteractText )

            new_interactable:SetInteractingText( data.DT.InteractingText )

            new_interactable:SetInteractionValue(0)

            new_interactable:SetInteractionRequired(data.DT.InteractionRequired )


            --Branches table part

            new_interactable.D_DynamicTrigger_BranchesTable = data.D_DynamicTrigger_BranchesTable

            local phy = new_interactable:GetPhysicsObject()

            if ( IsValid(phy) && data.PhysicsObjects != nil && data.PhysicsObjects[0] != nil ) then
                phy:EnableMotion(!data.PhysicsObjects[0].Frozen)
            end

            --Wait 1 seconds to send the information to the client, and to update the commands to make sure all entities have spawned, max i can do
            D_Timer_DTrigs( 1, 1, function()
            
                if ( !IsValid(new_interactable) ) then 
                    --print("Invalid")    
                    return 
                end

                --Method from d_dynamictriggers_important_methods, shared, at the bottom
                D_Dtrig_LoadCommandEntities( new_interactable.D_DynamicTrigger_BranchesTable, new_interactable )

                local sets = {
                    starting_branch = new_interactable.D_DynamicTrigger_StartingBranch,
                    players_that_can_trigger = new_interactable.D_DynamicTrigger_PlayersWhoCanTrigger,
                    players_can_with_noclip = new_interactable.D_DynamicTrigger_PlayerTriggerOnNoclip,
                    trigger_type = new_interactable.D_DynamicTrigger_TriggerType,
                    trigger_active = new_interactable.D_DynamicTrigger_TriggerActive,
                    whitelist = new_interactable.D_DynamicTrigger_Whitelist
                }

                net.Start("D_DTriggers_UpdateTriggerCubeSettings_CL")
                net.WriteEntity(new_interactable)
                net.WriteTable(new_interactable.D_DynamicTrigger_BranchesTable)
                net.WriteTable(sets)
                net.Send(player.GetAll())

            end)

            return new_interactable
        end

    end, "Data")

end

function ENT:D_CheckPlayerRank( ply )

    if ( !IsValid(ply) ) then 
        return false
    end

    --While the whitelist of this entity is On it is the only thing that decides ( d_dynamictriggers_whitelist.lua )
    local whitelisted = D_DTrigs_WhitelistAllows( self, ply )

    if ( whitelisted != nil ) then
        return whitelisted
    end

    if ( ply:IsListenServerHost() && self.D_DynamicTrigger_PlayersWhoCanTrigger > 1 ) then
        return false
    end

    --if is admin or super admin
    if ( (ply:IsAdmin() or ply:IsSuperAdmin()) && self.D_DynamicTrigger_PlayersWhoCanTrigger > 2 ) then
        return false
    end

    --self.D_DynamicTrigger_PlayersWhoCanTrigger = 3 only clients can activate.

    return true

end


function ENT:CancelInteraction()

    self:SetInteractionValue(0)

end


function ENT:RunInteraction(activator)

    if ( !IsValid(activator) ) then
        self:CancelInteraction()
        return
    end

    local start_branch_name = self.D_DynamicTrigger_StartingBranch

    if ( self.D_DynamicTrigger_ThirdPartyBranchName != "" ) then
        start_branch_name = self.D_DynamicTrigger_ThirdPartyBranchName
    end

    self:SetInteractionValue(0)

    local st_branch_table = self:D_ReturnBranchByName(start_branch_name)

    if ( st_branch_table == nil ) then return end

    if ( st_branch_table.Commands == nil or #st_branch_table.Commands <= 0 ) then return end

    D_Dtrigs_DragonExecuteDynamicCoroutine( activator, self.Entity, start_branch_name, self.D_DynamicTrigger_BranchesTable )

    self.D_DynamicTrigger_EntitiesInInteraction[#self.D_DynamicTrigger_EntitiesInInteraction + 1] = activator

    self.D_DynamicTrigger_ThirdPartyActive = false

    self.D_DynamicTrigger_Plys_HoldingE = {}

    --From commands execution lua
    net.Start("D_DTriggers_UpdateTriggerThirdPartyActive_CL")
    net.WriteEntity(self)
    net.WriteBool(self.D_DynamicTrigger_ThirdPartyActive)
    net.Send(player.GetAll())

end


function ENT:CanBeInteracted(ply)

    if ( self.D_DynamicTrigger_TriggerActive == false or self.D_DynamicTrigger_ThirdPartyActive == false ) then
        return false
    end

    if ( #self.D_DynamicTrigger_BranchesTable <= 0 ) then
        return false
    end

    if ( self:D_CheckPlayerRank( ply ) == false ) then
        return false
    end

    if ( self:D_IsEntityStillExecutingCoroutine( ply ) ) then
        return false
    end

    if ( #self.D_DynamicTrigger_Plys_HoldingE >= self.D_DynamicTrigger_Plys_MaxHoldingEAllowed ) then
        return false
    end

    return true

end

function ENT:D_IsEntityStillExecutingCoroutine( ent )

    for _, e in ipairs( self.D_DynamicTrigger_EntitiesInInteraction ) do

        if ( e == ent ) then
            return true
        end

    end

    return false

end

--Removes those who are in executing coroutine list

function ENT:D_RemoveFromExecutingList(ent)

    if ( #self.D_DynamicTrigger_EntitiesInInteraction <= 0 ) then return end

    for _, x in ipairs( self.D_DynamicTrigger_EntitiesInInteraction ) do

        if ( x == ent ) then
            table.remove( self.D_DynamicTrigger_EntitiesInInteraction, _ )
            return
        end

    end

end

function ENT:D_RemoveHoldingEPlayer(ply)

    for _, p in ipairs( self.D_DynamicTrigger_Plys_HoldingE ) do

        if ( p == ply ) then

            table.remove( self.D_DynamicTrigger_Plys_HoldingE, _ )
            return
        end

    end

end


function ENT:D_CheckHoldingETable()

    if ( #self.D_DynamicTrigger_Plys_HoldingE <= 0 ) then
        return
    end

    local i = 1

    while( i <= #self.D_DynamicTrigger_Plys_HoldingE ) do

        local v = self.D_DynamicTrigger_Plys_HoldingE[i]

        if ( !IsValid(v) ) then
            table.remove( self.D_DynamicTrigger_Plys_HoldingE, i )
            continue
        end

        i = i + 1

    end

end

function ENT:Think()

    self:D_CheckHoldingETable()

end

function ENT:OnTakeDamage( dmginfo )

    local phy = self:GetPhysicsObject()

    if ( IsValid(phy) ) then
        phy:ApplyForceCenter( dmginfo:GetDamageForce() * ( dmginfo:GetDamage() * 0.25), dmginfo:GetReportedPosition() )
    end

end

function ENT:D_ReturnBranchByName(name)

    for _, brnchs in ipairs( self.D_DynamicTrigger_BranchesTable ) do

        if ( brnchs.Name == name ) then
            return brnchs
        end

    end

    return nil

end