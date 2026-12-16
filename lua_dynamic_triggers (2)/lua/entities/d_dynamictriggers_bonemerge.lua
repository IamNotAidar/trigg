AddCSLuaFile()

--The visible body of an NPC that uses a Custom Model that has no NPC animations ( player models for example ).
--The NPC keeps its own model, hull, animations and AI and is made invisible, this entity is merged on its bones and is what the players see.
--Created by d_apply_custom_model in d_dynamictriggers_cmds_execution.lua

ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "npc_custom_model_visual"
ENT.Author = "Dragonred"

ENT.Spawnable = false
ENT.AdminOnly = false

ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:Initialize()

    self:AddEffects( bit.bor( EF_BONEMERGE, EF_BONEMERGE_FASTCULL ) )

    if ( CLIENT ) then return end

    self:SetMoveType( MOVETYPE_NONE )
    self:SetSolid( SOLID_NONE )
    self:SetNotSolid( true )

    self:DrawShadow( true )

end

if CLIENT then

    function ENT:Draw()
        self:DrawModel()
    end

end
