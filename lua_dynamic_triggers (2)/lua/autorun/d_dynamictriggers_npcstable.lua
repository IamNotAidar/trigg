

--So we can use it for the triggers that also accept NPCS activating them
if SERVER then

    D_DTrigs_NPCS = {}

    local function remove_npc_list(npc)

        for _, npcs in ipairs( D_DTrigs_NPCS ) do

            if ( npcs == npc ) then
                table.remove(D_DTrigs_NPCS, _)
                return
            end

        end

    end

    hook.Add( "OnEntityCreated", "Dragon_DTrigs_NPCCreatedHook", function(ent)
    
        if ( ent:IsNPC() ) then
            D_DTrigs_NPCS[#D_DTrigs_NPCS + 1] = ent
        end

    end)

    hook.Add( "EntityRemoved", "DRAGON_Dtrigs_NPCRemovedHook", function( ent, fullupdate )
    
        if ( fullupdate ) then return end

        if ( ent:IsNPC() == false ) then return end

        remove_npc_list(ent)

    end)



end