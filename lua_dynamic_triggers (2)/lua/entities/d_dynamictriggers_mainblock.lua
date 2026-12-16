AddCSLuaFile()

DEFINE_BASECLASS( "base_anim" )

ENT.PrintName = "main_cube_entity_trigger"
ENT.Author = "Dragonred"
ENT.Information = "blablabla"
ENT.Category = D_DTrigs_T("Dragonred - Динамические триггеры")

ENT.Editable = false
ENT.Spawnable = false
ENT.AdminOnly = false

-- Single: Activates only 1 time for each time the entity goes in while they were out
-- Once: Activates only 1 time for each entity and not anymore for that entity, Others Can Still activate this trigger but not this Entity anymore
-- Once Per Exit: Activates 1 time for 1 Entity, which then the trigger will not be active anymore UNTIL the entity who activated it leaves the trigger zone AND has finished their command execution.
-- Multiple: Activates Multiple times as long as the entity is inside the trigger and as long as their last branch command execution has finished ( coroutine will handle that )
-- Only One: Makes the Trigger Non-Active anymore after 1 player goes through it ( could have easily been done with a command but i'll leave this option too, use D_DynamicTrigger_ThirdPartyDeactivate Variable For this)

ENT.D_DynamicTrigger_TriggerType = "Only One"

--If the trigger is active and can register entities triggering it (Will only be edited through the 'Active: checkbox' of the editing panel)
ENT.D_DynamicTrigger_TriggerActive = true

--Will store all the branches with all their list of functions inside them and their branch names
--Format: { Name = "Main", Commands = {} }
--Start_Branch = which branch we'll execute first for the player who crosses the trigger
--D_DTrigs_GetEntityBranchCommandTable(ent, branch_name ).Commands[1] = { Command_Name = "Create Explosion", Pos = Vector(0,0,0), Magnitude = 100 }
--Creation Data about each table of Command_Name type will be stored in d_dynamictriggers_commandtypesdatas.lua
--Execution Data will be on d_dynamictriggers_commandsexecutiondata.lua
ENT.D_DynamicTrigger_BranchesTable = {}

ENT.D_DynamicTrigger_StartingBranch = "Main"

--All entities who got inside the trigger and are currently in it, if the Trigger is set to Once Type, do not use the think process to remove these entities out of the list
ENT.D_DynamicTrigger_EntitiesWhoTriggered = {}

--This list will also add players who triggered the entity, but they'll only be removed once their coroutines finish execution in the while loop
ENT.D_DynamicTrigger_EntitiesInInteraction = {}

--This will define what players can trigger the trigger, 1 = Everyone, 2 = Admins and Clients, 3 = Only Clients
ENT.D_DynamicTrigger_PlayersWhoCanTrigger = 1

--This will define if the players can trigger while on Noclip

ENT.D_DynamicTrigger_PlayerTriggerOnNoclip = false

--If NPCS should trigger this trigger too
ENT.D_DynamicTrigger_NPCSTriggerToo = false

--For the 'Set Execution Branch' command
ENT.D_DynamicTrigger_ThirdPartyBranchName = ""


--Third party deactivate ( deactivate that does not save )
ENT.D_DynamicTrigger_ThirdPartyActive = true


--Little delay before we allow the behaviour to execute, this is in order for when loadiing a save
ENT.D_DynamicTrigger_DelayBeforeBehaviour = 0


--for the 'Stop Commands Execution' Command, Which will make this value be CurTime() + 0.2, making it a Curtime to Guarantee that coroutines will stop even after yielding for long.
ENT.CancelMyCoroutinesCurtime = 0

function ENT:SetupDataTables()

    --This is where the end point of the trigger will be for this entity
    self:NetworkVar( "Vector", 0, "TriggerPosition" )
    self:NetworkVar( "Vector", 1, "DebugColor" )

    if SERVER then
        self:SetTriggerPosition( Vector(0,0,0) ) 
        self:SetDebugColor( Vector(255,0,0) )
    end
    
end

if SERVER then

    --Duplicator function, what save files will run on load

    duplicator.RegisterEntityClass("d_dynamictriggers_mainblock", function(ply, data)

        --PrintTable(data)

        local new_trigger_block = ents.Create( "d_dynamictriggers_mainblock" )

        if ( new_trigger_block ) then

            new_trigger_block:SetPos( data.Pos )
            new_trigger_block:SetAngles( data.Angle )

            new_trigger_block:Spawn()
            new_trigger_block:Activate()

            new_trigger_block.D_DynamicTrigger_StartingBranch = data.D_DynamicTrigger_StartingBranch

            new_trigger_block.D_DynamicTrigger_TriggerType = data.D_DynamicTrigger_TriggerType

            new_trigger_block.D_DynamicTrigger_TriggerActive = data.D_DynamicTrigger_TriggerActive

            new_trigger_block.D_DynamicTrigger_EntitiesWhoTriggered = {}
            new_trigger_block.D_DynamicTrigger_EntitiesInInteraction = {}

            new_trigger_block.D_DynamicTrigger_PlayersWhoCanTrigger = data.D_DynamicTrigger_PlayersWhoCanTrigger

            new_trigger_block.D_DynamicTrigger_PlayerTriggerOnNoclip = data.D_DynamicTrigger_PlayerTriggerOnNoclip

            new_trigger_block.D_DynamicTrigger_Whitelist = data.D_DynamicTrigger_Whitelist

            new_trigger_block.D_DynamicTrigger_ThirdPartyBranchName = ""

            new_trigger_block.D_DynamicTrigger_ThirdPartyActive = true

            new_trigger_block:SetTriggerPosition(data.DT.TriggerPosition)

            new_trigger_block:SetDebugColor( data.DT.DebugColor )


            --Branches table part

            new_trigger_block.D_DynamicTrigger_BranchesTable = data.D_DynamicTrigger_BranchesTable

            --Wait 1 seconds to send the information to the client, and to update the commands to make sure all entities have spawned, max i can do
            D_Timer_DTrigs( 1, 1, function()
            
                if ( !IsValid(new_trigger_block) ) then 
                    --print("Invalid")    
                    return 
                end

                --Method from d_dynamictriggers_important_methods, shared, at the bottom
                D_Dtrig_LoadCommandEntities( new_trigger_block.D_DynamicTrigger_BranchesTable, new_trigger_block )

                local sets = {
                    starting_branch = new_trigger_block.D_DynamicTrigger_StartingBranch,
                    players_that_can_trigger = new_trigger_block.D_DynamicTrigger_PlayersWhoCanTrigger,
                    players_can_with_noclip = new_trigger_block.D_DynamicTrigger_PlayerTriggerOnNoclip,
                    trigger_type = new_trigger_block.D_DynamicTrigger_TriggerType,
                    trigger_active = new_trigger_block.D_DynamicTrigger_TriggerActive,
                    whitelist = new_trigger_block.D_DynamicTrigger_Whitelist
                }

                net.Start("D_DTriggers_UpdateTriggerCubeSettings_CL")
                net.WriteEntity(new_trigger_block)
                net.WriteTable(new_trigger_block.D_DynamicTrigger_BranchesTable)
                net.WriteTable(sets)
                net.Send(player.GetAll())

                --Now we 
            
            end)

            return new_trigger_block
        end

    end, "Data")

end

function ENT:Initialize()

    --Defining it in Shared.
    self.D_DynamicTrigger_BranchesTable[1] = { Name = "Main", Commands = {} }

    self.D_DynamicTrigger_DelayBeforeBehaviour = CurTime() + 0.1

    if ( CLIENT ) then return end

    self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
    
    self:SetRenderMode(RENDERMODE_TRANSALPHA)

    self:DrawShadow(false)

    self:SetColor(Color(0,0,0,255))

    self:RebuildPhysics()

    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)

end

--Do not allow physgun to pick it up.

hook.Add( "PhysgunPickup", "Dragon_DtRIGS_PreventPickupOfCube", function( ply, ent )
	if ( ply:IsAdmin() && IsValid(ent) && ent:GetClass() == "d_dynamictriggers_mainblock" && GetConVar("dragon_dynamictriggers_allowphysgunpickup"):GetInt() <= 0 ) then
		return false
	end
end )

--Do not allow to be duped by tool

function ENT:CanTool( ply, trace, mode, tool, button )

	if ( mode == "duplicator" ) then 
        
        ply:PrintMessage( HUD_PRINTTALK, D_DTrigs_T("Триггеры нельзя копировать дубликатором. Сохраните пресет этого триггера и загрузите его на новом."))

        return false 
    end

	return true

end

function ENT:RebuildPhysics()

    self:PhysicsInit( SOLID_VPHYSICS )
    self:SetMoveType( MOVETYPE_NONE )
    self:SetSolid( SOLID_VPHYSICS )

    self:PhysWake()

end

--Checks if this player can trigger this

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

--Trigger behaviour methods

--This is the main behaviour of the trigger to get the entities and execute the coroutine on them
--Run on think.
function ENT:D_TriggerBehaviour()

    if ( !SERVER ) then return end

    if ( self.D_DynamicTrigger_TriggerActive == false or self.D_DynamicTrigger_ThirdPartyActive == false ) then return end

    if ( self.D_DynamicTrigger_DelayBeforeBehaviour >= CurTime() ) then return end

    local start_branch_name = self.D_DynamicTrigger_StartingBranch

    if ( self.D_DynamicTrigger_ThirdPartyBranchName != "" ) then
        start_branch_name = self.D_DynamicTrigger_ThirdPartyBranchName
    end

    --print(start_branch_name)

    local st_branch_table = self:D_ReturnBranchByName(start_branch_name)

    --print(st_branch_table)

    --if we don't have a branch of the start_name then ignore or also if the commands of it are empty
    if ( st_branch_table == nil ) then return end

    if ( st_branch_table.Commands == nil or #st_branch_table.Commands <= 0 ) then return end

    --If is set to only one type then stop if we have any registered entities in trigger zone. Same for Once Per Exit, but once per exit still updates the PlayersWhoTriggered table.

    if ( (self.D_DynamicTrigger_TriggerType == "Only One" or self.D_DynamicTrigger_TriggerType == "Once Per Exit" ) && #self.D_DynamicTrigger_EntitiesWhoTriggered > 0 ) then return end

    for _, ply in ipairs ( player.GetHumans() ) do

        --if entity is in the list of entities that are still executing their branch commands then ignore
        if ( self:D_IsEntityStillExecutingCoroutine( ply ) ) then
            continue
        end

        --Check if the player is in the rank of players that can trigger this
        if ( self:D_CheckPlayerRank(ply) == false ) then
            continue
        end

        if ( self.D_DynamicTrigger_PlayerTriggerOnNoclip == false && ply:GetMoveType() == MOVETYPE_NOCLIP) then
            continue
        end

        --If we are a Single or Once type and this entity is in the triggerzone still then ignore
        if ( (self.D_DynamicTrigger_TriggerType == "Single" or self.D_DynamicTrigger_TriggerType == "Once") && self:D_IsEntStillInTriggerZone( ply ) ) then
            continue
        end

        if ( ply:Alive() == false ) then
            continue
        end

        local pos = ply:GetPos() + Vector(0,0,5)
        --check eye pos and center pos
        if ( pos:WithinAABox(self:GetPos(), self:GetTriggerPosition() ) or ply:EyePos():WithinAABox(self:GetPos(), self:GetTriggerPosition() ) ) then
            --Located in d_dynamictriggers_important_methods.lua
            D_Dtrigs_DragonExecuteDynamicCoroutine( ply, self.Entity, start_branch_name, self.D_DynamicTrigger_BranchesTable )

            self.D_DynamicTrigger_EntitiesWhoTriggered[#self.D_DynamicTrigger_EntitiesWhoTriggered + 1] = ply

            --The coroutine will handle the removel of this ent from this list below
            self.D_DynamicTrigger_EntitiesInInteraction[#self.D_DynamicTrigger_EntitiesInInteraction + 1] = ply

            continue
        end

    end


end



--Checks and removes players from the D_DynamicTrigger_EntitiesWhoTriggered list if possible ( wont remove if the trigger is set to Once Type )
--Run on think.
function ENT:D_CheckEntsWhoTriggered()

    --Do not remove the players who already triggered even if they are out of the trigger zone for these types of trigger.
    if ( self.D_DynamicTrigger_TriggerType == "Once" or self.D_DynamicTrigger_TriggerType == "Only One" ) then return end

    if ( #self.D_DynamicTrigger_EntitiesWhoTriggered <= 0 ) then return end

    local i = 1

    while( i <= #self.D_DynamicTrigger_EntitiesWhoTriggered ) do

        local v = self.D_DynamicTrigger_EntitiesWhoTriggered[i]

        if ( !IsValid(v) ) then
            table.remove(self.D_DynamicTrigger_EntitiesWhoTriggered, i )
            continue
        end

        if ( self:D_IsEntityStillExecutingCoroutine( v ) ) then
            i = i + 1
            continue
        end
        local pos = v:GetPos() + Vector(0,0,5)
        if ( pos:WithinAABox(self:GetPos(), self:GetTriggerPosition() ) == false && v:EyePos():WithinAABox(self:GetPos(), self:GetTriggerPosition() ) == false ) then
            table.remove(self.D_DynamicTrigger_EntitiesWhoTriggered, i )
            continue
        end

        i = i + 1

    end

end

--Constantly check for our table of entities executing, if some is not valid, remove them from the tbl
function ENT:D_CheckForWhoIsExecuting()

    if ( #self.D_DynamicTrigger_EntitiesInInteraction <= 0 ) then
        return 
    end

    local i = 1

    while( i < #self.D_DynamicTrigger_EntitiesInInteraction ) do

        local ent = self.D_DynamicTrigger_EntitiesInInteraction[i]

        if ( !IsValid(ent) ) then
            table.remove(self.D_DynamicTrigger_EntitiesInInteraction, i )
            continue
        end

        i = i + 1

    end

end

--check if entity is still executing their branch command tbl list of this entity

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

--Checks if entity is still inside the trigger zone

function ENT:D_IsEntStillInTriggerZone( ent )

    if ( #self.D_DynamicTrigger_EntitiesWhoTriggered <= 0 ) then
        return false
    end

    if ( !IsValid(ent) ) then
        return false
    end

    for i = 1, #self.D_DynamicTrigger_EntitiesWhoTriggered do

        local v = self.D_DynamicTrigger_EntitiesWhoTriggered[i]

        if ( v == ent ) then
            return true
        end

    end



    return false

end

--Check if branch exists in our tbl

function ENT:D_ReturnBranchByName(name)

    for _, brnchs in ipairs( self.D_DynamicTrigger_BranchesTable ) do

        if ( brnchs.Name == name ) then
            return brnchs
        end

    end

    return nil

end

--Constantly updates the Entity_Data of all their commands if the convar is active.

function ENT:D_ConstantlyUpdateMyEntityData()

    if ( GetConVar("dragon_dynamictriggers_constantlyupdateentitydata"):GetInt() <= 0 ) then return end

    if ( #self.D_DynamicTrigger_BranchesTable <= 0 ) then return end

    for _, brnchs in ipairs( self.D_DynamicTrigger_BranchesTable ) do

        for i = 1, #brnchs.Commands do

            local cmd_tbl = brnchs.Commands[i]

            if ( cmd_tbl.Entity_Data == nil ) then
                continue
            end

            if ( cmd_tbl.Entity_Data.is_self == true ) then
                continue
            end
            
            if ( IsValid( brnchs.Commands[i].Entity_Data.ent) ) then

                local ent = brnchs.Commands[i].Entity_Data.ent

                brnchs.Commands[i].Entity_Data.ent_pos = ent:GetPos()
                brnchs.Commands[i].Entity_Data.ent_model = ent:GetModel()
                brnchs.Commands[i].Entity_Data.ent_class = ent:GetClass()

                continue
            end

        end

    end

end


function ENT:Think()

    self:D_TriggerBehaviour()

    self:D_CheckEntsWhoTriggered()

    self:D_CheckForWhoIsExecuting()

    --Only does anything if dragon_dynamictriggers_constantlyupdateentitydata is set to 1
    self:D_ConstantlyUpdateMyEntityData()

    self:NextThink( CurTime() + 0.04 )
    return true -- Note: You need to return true to override the default next think time
end

function ENT:Draw()

    if ( LocalPlayer():GetNWBool("D_DynamicTriggers_DrawDebug") == true ) then

        local vec = self:GetDebugColor()
        self:DrawModel()

        self:SetMaterial("models/wireframe")
        self:SetColor( Color(vec.x,vec.y,vec.z) )

    end

end

