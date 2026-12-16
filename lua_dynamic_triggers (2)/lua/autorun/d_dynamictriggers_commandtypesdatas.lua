
--This will be the dictionary containing all the command names and how the pre-design of the table should look like for each command
-- for example Explosion would have a Pos and a Magnitude variable, to define position and damage

--To define Pos and Ang variables, i will code a system that will make the player be able to move around freely and press H to apply the settings to that table.

--Same for the Select an Entity system, but we'll use J instead of H, and have a Func variable to determine when the adition should return false to prevent adding non-desired entities by the table.


D_DTrigs_CommandsTypes_TableCreationDictionary = {}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name) 
    local tbl = { Name = "Create An Explosion", Pos = Vector(0,0,0), Magnitude = 100 }
    return tbl
end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name) 
    local tbl = { Name = "Yield", Duration = 1 }
    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name) 
    local tbl = { Name = "Yield Until Activator Leaves" }
    return tbl
end}


--Repeat branch for looping

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1]  = { new_tbl = function(trigger_ent, branch_name) 

    local tbl = { Name = "Repeat Branch" }

    return tbl


end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1]  = { new_tbl = function(trigger_ent, branch_name) 

    local tbl = { Name = "Third Party Toggle Trigger", activate = false, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }


    if ( IsValid(trigger_ent) ) then
        tbl.Entity_Data.ent = trigger_ent
        tbl.Entity_Data.ent_pos = trigger_ent:GetPos()
        tbl.Entity_Data.ent_model = trigger_ent:GetModel()
        tbl.Entity_Data.ent_class = trigger_ent:GetClass()
        tbl.Entity_Data.is_self = true
    end


    return tbl


end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1]  = { new_tbl = function(trigger_ent, branch_name) 

    local tbl = { Name = "Toggle Trigger", activate = false, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }


    if ( IsValid(trigger_ent) ) then
        tbl.Entity_Data.ent = trigger_ent
        tbl.Entity_Data.ent_pos = trigger_ent:GetPos()
        tbl.Entity_Data.ent_model = trigger_ent:GetModel()
        tbl.Entity_Data.ent_class = trigger_ent:GetClass()
        tbl.Entity_Data.is_self = true
    end


    return tbl


end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1]  = { new_tbl = function(trigger_ent, branch_name) 

    local tbl = { Name = "Third Party Set Trigger Branch", new_starting_branch = branch_name, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }


    if ( IsValid(trigger_ent) ) then
        tbl.Entity_Data.ent = trigger_ent
        tbl.Entity_Data.ent_pos = trigger_ent:GetPos()
        tbl.Entity_Data.ent_model = trigger_ent:GetModel()
        tbl.Entity_Data.ent_class = trigger_ent:GetClass()
        tbl.Entity_Data.is_self = true
    end


    return tbl


end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1]  = { new_tbl = function(trigger_ent, branch_name) 

    local tbl = { Name = "Set Trigger Branch", new_starting_branch = branch_name, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }


    if ( IsValid(trigger_ent) ) then
        tbl.Entity_Data.ent = trigger_ent
        tbl.Entity_Data.ent_pos = trigger_ent:GetPos()
        tbl.Entity_Data.ent_model = trigger_ent:GetModel()
        tbl.Entity_Data.ent_class = trigger_ent:GetClass()
        tbl.Entity_Data.is_self = true
    end


    return tbl


end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1]  = { new_tbl = function(trigger_ent, branch_name) 

    local tbl = { Name = "Go To Branch", new_branch = branch_name }


    return tbl


end}

--Stops all coroutines in execution of selected trigger, Can Only Select Triggers!

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1]  = { new_tbl = function(trigger_ent, branch_name) 

    local tbl = { Name = "Stop Trigger Commands Execution", Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    if ( IsValid(trigger_ent) ) then
        tbl.Entity_Data.ent = trigger_ent
        tbl.Entity_Data.ent_pos = trigger_ent:GetPos()
        tbl.Entity_Data.ent_model = trigger_ent:GetModel()
        tbl.Entity_Data.ent_class = trigger_ent:GetClass()
        tbl.Entity_Data.is_self = true
    end

    return tbl

end}



--Entity_Data is what will store for every command that uses an entity to execute the command, for example in this case
--The Data will be used for making the Loading of Dupes and Save files possible
--The Data will ONLY be updated once the player chooses the Entity through the Press [G] to get ent in crosshair state

--Activating the dragon_dynamictriggers_constantlyupdateentitydata ConVar will make it so a function in the Think behaviour of triggers will constantly update the
--model, class, and position variables of their commands that possess the Entity_Data table, by first checking if the Entity_Data.ent is valid.

--is_self will be set to true when the entity applied is the entity we are editing, makes it more precise to apply data when loading dupe or save file

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name) 
    local tbl = { Name = "Approach To Position By Velocity", ShouldYield = false, Pos = Vector(0,0,0), Vel_Value = 20, Freeze_On_Arrival = true, FailSafeDuration = 0, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }


    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name) 
    local tbl = { Name = "Show Text Box", ShouldYield = true, PlayersRanks = "Activator", TxtInfo = {Txt = D_DTrigs_T("Пример текста"), Type_Speed = 0.05, Starter_Type_Speed = 0.05, 
    Play_Typing_Sounds = true, Txt_Font = "CloseCaption_Bold", Starter_Color = Color( 255, 255, 255 ), Allow_Player_To_Move = false, Over_Write_TextBoxes = false, Choices = {} } }
    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name) 
    local tbl = { Name = "Text Box with Options", TxtInfo = {Txt = D_DTrigs_T("Пример текста"), Type_Speed = 0.05, Starter_Type_Speed = 0.05, 
    Play_Typing_Sounds = true, Txt_Font = "CloseCaption_Bold", Starter_Color = Color( 255, 255, 255 ), Allow_Player_To_Move = false, Over_Write_TextBoxes = false, Choices = {} } }
    return tbl
end}


--Default Teleport to pos
D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name) 
    --FadeOutTime / FadeInTime = seconds the screen takes to fade to black and back
    local tbl = { Name = "Teleport Players", ShouldYield = true, PlayersRanks = "Activator", Pos = Vector(0,0,0), Ang = Angle(0,0,0), FadeOutScreen = true, FadeOutTime = 1.3, FadeInTime = 1.3, Kill_Velocity = true }
    return tbl
end}


--Teleports by Entity, useful to wield an entity to something then teleport players

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1]  = { new_tbl = function(trigger_ent, branch_name) 

    local tbl = { Name = "Teleport To Entity", ShouldYield = true, PlayersRanks = "Activator", FadeOutScreen = true, FadeOutTime = 1.3, FadeInTime = 1.3, Kill_Velocity = true, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    return tbl


end}


--Variables commands

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Set/Change Match Variable", Variable_Name = "variable_name", Variable_Value = 0, Add_Method = "Add", Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    --remember dragon, d_dynamictriggers_important_methods.lua to know the adding methods and the functions for getting and setting the variables.

    if ( IsValid(trigger_ent) ) then
        tbl.Entity_Data.ent = trigger_ent
        tbl.Entity_Data.ent_pos = trigger_ent:GetPos()
        tbl.Entity_Data.ent_model = trigger_ent:GetModel()
        tbl.Entity_Data.ent_class = trigger_ent:GetClass()
        tbl.Entity_Data.is_self = true
    end

    return tbl

end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Set/Change Save Variable", Variable_Name = "variable_name", Variable_Value = 0, Add_Method = "Add", Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }


    if ( IsValid(trigger_ent) ) then
        tbl.Entity_Data.ent = trigger_ent
        tbl.Entity_Data.ent_pos = trigger_ent:GetPos()
        tbl.Entity_Data.ent_model = trigger_ent:GetModel()
        tbl.Entity_Data.ent_class = trigger_ent:GetClass()
        tbl.Entity_Data.is_self = true
    end

    return tbl

end}

--Conditional Branch

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Conditional Branch", Variable_Name = "variable_name", Variable_Compare_Method = "Higher Than or Equal To", Value_To_Compare = 1, BranchResult = branch_name, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    if ( IsValid(trigger_ent) ) then
        tbl.Entity_Data.ent = trigger_ent
        tbl.Entity_Data.ent_pos = trigger_ent:GetPos()
        tbl.Entity_Data.ent_model = trigger_ent:GetModel()
        tbl.Entity_Data.ent_class = trigger_ent:GetClass()
        tbl.Entity_Data.is_self = true
    end

    return tbl

end}



D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Give Players Weapon", PlayersRanks = "Activator", With_Ammo = true, Equip_on_Give = false, Pretty_Name = "Pistol", real_name = "weapon_pistol" }
    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Give Players Ammo", PlayersRanks = "Activator", Ammo_Name = "Pistol", ammo_id = 3, Amount = 40, Hide_Ammo_Popup = false }
    return tbl
end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Strip Players Weapon", PlayersRanks = "Activator", Pretty_Name = "Pistol", real_name = "weapon_pistol" }
    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Strip Players Ammo", PlayersRanks = "Activator", Ammo_Name = "Pistol", ammo_id = 3, Amount = 40}
    return tbl
end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Strip Players All Ammo/Weapons", PlayersRanks = "Activator", should_removeammo = true, should_removeweapons = true }
    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Deal Damage", Amount = 5, PlayersRanks = "Activator", Damage_Type_PrettyName = "Generic", dmg_type_id = 0 }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Deal Damage To Entity", Amount = 5, Damage_Type_PrettyName = "Generic", dmg_type_id = 0, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Kill Players", PlayersRanks = "Activator" }

    return tbl
end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Players Emit Sound", PlayersRanks = "Activator", Sound_File = "garrysmod/balloon_pop_cute.wav", Snd_Lvl = 75, Snd_Pitch = 100, Snd_Vol = 1 }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Entity Emit Sound", Sound_File = "garrysmod/balloon_pop_cute.wav", Snd_Lvl = 75, Snd_Pitch = 100, Snd_Vol = 1, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Players Stop Sound", Sound_File = "garrysmod/balloon_pop_cute.wav", PlayersRanks = "Activator" }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Entity Stop Sound", Sound_File = "garrysmod/balloon_pop_cute.wav", Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    --Sound_ID is what the 'Stop URL Sound By ID' command uses, Range is the hearing distance in units ( 0 = default game falloff )
    local tbl = { Name = "Play URL Sound At Position", Sound_Link = "", Pos = Vector(0,0,0), Vol = 1, Sound_ID = "", Range = 1500 }

    return tbl
end}

--Ambience Sounds

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Play Ambience Sound", Sound_File = "music/hl2_song13.mp3", Snd_Pitch = 100, Snd_Vol = 1, PlayersRanks = "Everyone" }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Stop Ambience Sound", PlayersRanks = "Everyone" }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Fade-Out Ambience Sound", in_secs = 1, PlayersRanks = "Everyone" }

    return tbl
end}

--URL Ambience

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Play URL Ambience", Sound_Link = "", Vol = 1, PlayersRanks = "Everyone"  }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Stop URL Ambience", PlayersRanks = "Everyone"  }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Fade-Out URL Ambience", decrease_amount_pertick = 2, PlayersRanks = "Everyone" }

    return tbl
end}


--My Marker Commands

--Add marker
D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Add Objective Marker", Marker_Name = "marker_unique_name", Objective_Text = D_DTrigs_T("Иди сюда!"), Text_Color = Color( 255, 10, 210), Marker_Color = Color(255, 0, 0), Dist_To_Remove = 5, Use_OffScreenDisplay = true, Pos = Vector(0,0,0), Show_Distance_Meters = true, PlayersRanks = "Everyone" }

    return tbl
end}

--Remove Marker by Name

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Remove Objective Marker by Name", Marker_Name = "marker_unique_name", PlayersRanks = "Everyone" }

    return tbl
end}

--Remove All Objective Markers

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Remove All Objective Markers",  PlayersRanks = "Everyone" }

    return tbl
end}


---Spawn NPC | Spawn Enemies | Create Boss Enemy

--format : NPC_PrettyName = {NPC_PrettyName = "Alyx Vance", real_name = "npc_alyx", default_weapons = {}, Pos = Vector(0,0,0), Ang = Angle(0,0,0), P_Weaponname = "No Weapon", weapon = "No Weapon", Model = "", custom_health = 0, custom_model = "", custom_model_mode = "Auto", custom_bossname = "" }

--custom_model_mode = how custom_model is applied: "Auto", "Bonemerge" or "Replace" ( see d_apply_custom_model in d_dynamictriggers_cmds_execution.lua )

--default_weapons Will be defined upon selecting an NPC, if the NPC doesn't have a Weapons table from their base_npcs.lua file, leave it empty on selection.
--P_Weaponname will have the 'Default Weapon' Choice at the beggining now for usage with the default_weapons

--custom_bossname only for bosses tables
--Model = npc custom model that can come from an NPC Addon or etc, custom_model = model applied by the player

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Spawn NPCS", NPCS_Table = {} }

    return tbl
end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Spawn Enemies", NPCS_Table = {}, ShouldYield = false, YieldUntilAliveAmount = 0 }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Create Bosses", NPCS_Table = {}, ShouldYield = true, YieldUntilAliveAmount = 0 }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    --the .Ent and .origin_trigger variables will be assigned upon sending the table to the client

    local tbl = { Name = "Create Light", Pos = Vector(0,0,0), unique_id = 1, LightColor = Color(255, 255, 255), LightBrightness = 2, FadeOutSpeed = 1, LightSize = 400 }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    --the .Ent and .origin_trigger variables will be assigned upon sending the table to the client

    local tbl = { Name = "Create Light On Entity",  unique_id = 1, LightColor = Color(255, 255, 255), LightBrightness = 2, FadeOutSpeed = 1, LightSize = 400, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    

    local tbl = { Name = "Remove Light", unique_id = 1 }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    

    local tbl = { Name = "Remove All Lights" }

    return tbl
end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Set Entity Position", Pos = Vector(0,0,0), Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Set Entity Angle", Ang = Angle(0,0,0), Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Remove Entity", Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }
    return tbl

end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Fade Entity's Alpha", Speed = 4, Fade_Desired = 0, ShouldYield = true, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    return tbl

end}



D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)


    local tbl = { Name = "Set Entity Color", col = Color(255,255,255), Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Set Entity Material", material = "", Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Throw Players By Velocity", vel_up = 0, vel_for = 0, vel_right = 0, use_anglezero = false, PlayersRanks = "Activator" }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Throw Entity By Velocity", vel_up = 0, vel_for = 0, vel_right = 0, use_anglezero = false, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false} }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Toggle Entity Collision", collide = false, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }

    return tbl
end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Toggle Entity Motion", motion = false, Entity_Data = { ent = nil, ent_pos = Vector(0,0,0), ent_model = "", ent_class = "", is_self = false}  }

    return tbl
end}


D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Give Players Health", amount = 10, goabove_maxhealth = false, PlayersRanks = "Activator" }

    return tbl
    
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Give Players Armor", amount = 10, goabove_maxarmor = false, PlayersRanks = "Activator" }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Set Players Health", amount = 100, PlayersRanks = "Activator" }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Set Players Armor", amount = 100, PlayersRanks = "Activator" }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Set Players Max-Health", amount = 200, PlayersRanks = "Activator" }

    return tbl
end}

D_DTrigs_CommandsTypes_TableCreationDictionary[#D_DTrigs_CommandsTypes_TableCreationDictionary + 1] = { new_tbl = function(trigger_ent, branch_name)

    local tbl = { Name = "Set Players Max-Armor", amount = 200, PlayersRanks = "Activator" }

    return tbl
end}



function D_DTrig_GetCommandTypeData( cmd_name, trigger, branch_name_lbl )

    for _, cmds in ipairs( D_DTrigs_CommandsTypes_TableCreationDictionary ) do

        local t = cmds.new_tbl( trigger, branch_name_lbl )
        if ( t.Name == cmd_name ) then
            return t
        end

    end

    return nil

end


function D_DTrigs_GetCommandCreationTbl()

    return D_DTrigs_CommandsTypes_TableCreationDictionary

end