D_DTrigs_Commands_DupeMethods = {}

D_DTrigs_Commands_DupeMethods["Create An Explosion"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Pos = tbl_to_dupe.Pos, Magnitude = tbl_to_dupe.Magnitude }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Yield"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Duration = tbl_to_dupe.Duration}

    return tbl

end}

D_DTrigs_Commands_DupeMethods["Yield Until Activator Leaves"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name }

    return tbl

end}

--Trigs 

D_DTrigs_Commands_DupeMethods["Third Party Toggle Trigger"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, activate = tbl_to_dupe.activate, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl

end}

D_DTrigs_Commands_DupeMethods["Toggle Trigger"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, activate = tbl_to_dupe.activate, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl

end}


D_DTrigs_Commands_DupeMethods["Third Party Set Trigger Branch"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, new_starting_branch = tbl_to_dupe.new_starting_branch, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl

end}


D_DTrigs_Commands_DupeMethods["Set Trigger Branch"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, new_starting_branch = tbl_to_dupe.new_starting_branch, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl

end}

D_DTrigs_Commands_DupeMethods["Go To Branch"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, new_branch = tbl_to_dupe.new_branch }

    return tbl

end}


D_DTrigs_Commands_DupeMethods["Teleport Players"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = Name.tbl_to_dupe, ShouldYield = tbl_to_dupe.ShouldYield, PlayersRanks = tbl_to_dupe.PlayersRanks, Pos = tbl_to_dupe.Pos, Ang = tbl_to_dupe.Ang, FadeOutScreen = tbl_to_dupe.FadeOutScreen, Kill_Velocity = tbl_to_dupe.Kill_Velocity }
    return tbl

end}


D_DTrigs_Commands_DupeMethods["Teleport To Entity"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, ShouldYield = tbl_to_dupe.ShouldYield, PlayersRanks = tbl_to_dupe.PlayersRanks, FadeOutScreen = tbl_to_dupe.FadeOutScreen, Kill_Velocity = tbl_to_dupe.Kill_Velocity, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl

end}


D_DTrigs_Commands_DupeMethods["Approach To Position By Velocity"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, ShouldYield = tbl_to_dupe.ShouldYield, Pos = tbl_to_dupe.Pos, Vel_Value = tbl_to_dupe.Vel_Value, Freeze_On_Arrival = tbl_to_dupe.Freeze_On_Arrival, FailSafeDuration = tbl_to_dupe.FailSafeDuration, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl

end}


D_DTrigs_Commands_DupeMethods["Show Text Box"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, ShouldYield = tbl_to_dupe.ShouldYield, PlayersRanks = tbl_to_dupe.PlayersRanks, TxtInfo = {Txt = tbl_to_dupe.TxtInfo.Txt, Type_Speed = tbl_to_dupe.TxtInfo.Type_Speed, Starter_Type_Speed = tbl_to_dupe.TxtInfo.Starter_Type_Speed, 
    Play_Typing_Sounds = tbl_to_dupe.TxtInfo.Play_Typing_Sounds, Txt_Font = tbl_to_dupe.TxtInfo.Txt_Font, Starter_Color = tbl_to_dupe.TxtInfo.Starter_Color, Allow_Player_To_Move = tbl_to_dupe.TxtInfo.Allow_Player_To_Move, Over_Write_TextBoxes = tbl_to_dupe.Over_Write_TextBoxes,  Choices = {} } }

    for _, choice in ipairs( tbl_to_dupe.TxtInfo.Choices ) do
        tbl.TxtInfo.Choices[#tbl.TxtInfo.Choices + 1] = { Text = choice.Text, BranchResult = choice.BranchResult }
    end

    return tbl

end}


D_DTrigs_Commands_DupeMethods["Text Box with Options"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, ShouldYield = tbl_to_dupe.ShouldYield, PlayersRanks = tbl_to_dupe.PlayersRanks, TxtInfo = {Txt = tbl_to_dupe.TxtInfo.Txt, Type_Speed = tbl_to_dupe.TxtInfo.Type_Speed, Starter_Type_Speed = tbl_to_dupe.TxtInfo.Starter_Type_Speed, 
    Play_Typing_Sounds = tbl_to_dupe.TxtInfo.Play_Typing_Sounds, Txt_Font = tbl_to_dupe.TxtInfo.Txt_Font, Starter_Color = tbl_to_dupe.TxtInfo.Starter_Color, Allow_Player_To_Move = tbl_to_dupe.TxtInfo.Allow_Player_To_Move, Over_Write_TextBoxes = tbl_to_dupe.Over_Write_TextBoxes, Choices = {} } }

    for _, choice in ipairs( tbl_to_dupe.TxtInfo.Choices ) do
        tbl.TxtInfo.Choices[#tbl.TxtInfo.Choices + 1] = { Text = choice.Text, BranchResult = choice.BranchResult }
    end

    return tbl

end}


D_DTrigs_Commands_DupeMethods["Set/Change Match Variable"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Variable_Name = tbl_to_dupe.Variable_Name, Variable_Value = tbl_to_dupe.Variable_Value, Add_Method = tbl_to_dupe.Add_Method, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl

end}


D_DTrigs_Commands_DupeMethods["Set/Change Save Variable"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Variable_Name = tbl_to_dupe.Variable_Name, Variable_Value = tbl_to_dupe.Variable_Value, Add_Method = tbl_to_dupe.Add_Method, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl
end}


D_DTrigs_Commands_DupeMethods["Conditional Branch"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Variable_Name = tbl_to_dupe.Variable_Name, Variable_Compare_Method = tbl_to_dupe.Variable_Compare_Method, Value_To_Compare = tbl_to_dupe.Value_To_Compare, BranchResult = tbl_to_dupe.BranchResult, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }
    return tbl

end}


D_DTrigs_Commands_DupeMethods["Repeat Branch"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Stop Trigger Commands Execution"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Fade Entity's Alpha"] = {duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Speed = tbl_to_dupe.Speed, Fade_Desired = tbl_to_dupe.Fade_Desired, ShouldYield = tbl_to_dupe.ShouldYield, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Remove Entity"] = {duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Give Players Weapon"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks, With_Ammo = tbl_to_dupe.With_Ammo, Equip_on_Give = tbl_to_dupe.Equip_on_Give, Pretty_Name = tbl_to_dupe.Pretty_Name, real_name = tbl_to_dupe.real_name }
    return tbl

end}


D_DTrigs_Commands_DupeMethods["Give Players Ammo"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks, Ammo_Name = tbl_to_dupe.Ammo_Name, ammo_id = tbl_to_dupe.ammo_id, Amount = tbl_to_dupe.Amount, Hide_Ammo_Popup = tbl_to_dupe.Hide_Ammo_Popup }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Strip Players Weapon"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks, Pretty_Name = tbl_to_dupe.Pretty_Name, real_name = tbl_to_dupe.real_name }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Strip Players Ammo"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks, Ammo_Name = tbl_to_dupe.Ammo_Name, ammo_id = tbl_to_dupe.ammo_id, Amount = tbl_to_dupe.Amount}
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Strip Players All Ammo/Weapons"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks, should_removeammo = tbl_to_dupe.should_removeammo, should_removeweapons = tbl_to_dupe.should_removeweapons }
    return tbl

end}


D_DTrigs_Commands_DupeMethods["Deal Damage"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, Amount = tbl_to_dupe.Amount, PlayersRanks = tbl_to_dupe.PlayersRanks, Damage_Type_PrettyName = tbl_to_dupe.Damage_Type_PrettyName, dmg_type_id = tbl_to_dupe.dmg_type_id }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Deal Damage To Entity"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, Amount = tbl_to_dupe.Amount, Damage_Type_PrettyName = tbl_to_dupe.Damage_Type_PrettyName, dmg_type_id = tbl_to_dupe.dmg_type_id, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Kill Players"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Players Emit Sound"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks, Sound_File = tbl_to_dupe.Sound_File, Snd_Lvl = tbl_to_dupe.Snd_Lvl, Snd_Pitch = tbl_to_dupe.Snd_Pitch, Snd_Vol = tbl_to_dupe.Snd_Vol }
    return tbl

end}


D_DTrigs_Commands_DupeMethods["Entity Emit Sound"] = {duplicate = function( tbl_to_dupe)
    
    local tbl = { Name = tbl_to_dupe.Name, Sound_File = tbl_to_dupe.Sound_File, Snd_Lvl = tbl_to_dupe.Snd_Lvl, Snd_Pitch = tbl_to_dupe.Snd_Pitch, Snd_Vol = tbl_to_dupe.Snd_Vol, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }
    return tbl

end}

D_DTrigs_Commands_DupeMethods["Players Stop Sound"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Sound_File = tbl_to_dupe.Sound_File, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Entity Stop Sound"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Sound_File = tbl_to_dupe.Sound_File, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl
end}


D_DTrigs_Commands_DupeMethods["Play URL Sound At Position"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Sound_Link = tbl_to_dupe.Sound_Link, Pos = tbl_to_dupe.Pos, Vol = tbl_to_dupe.Vol }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Play Ambience Sound"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Sound_File = tbl_to_dupe.Sound_File, Snd_Pitch = tbl_to_dupe.Snd_Pitch, Snd_Vol = tbl_to_dupe.Snd_Vol, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Stop Ambience Sound"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Fade-Out Ambience Sound"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, in_secs = tbl_to_dupe.in_secs, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

--URL Ambience

D_DTrigs_Commands_DupeMethods["Play URL Ambience"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Sound_Link = tbl_to_dupe.Sound_Link, Vol = tbl_to_dupe.Vol, PlayersRanks = tbl_to_dupe.PlayersRanks}

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Stop URL Ambience"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks}

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Fade-Out URL Ambience"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, decrease_amount_pertick = tbl_to_dupe.decrease_amount_pertick, PlayersRanks = tbl_to_dupe.PlayersRanks}

    return tbl
end}


D_DTrigs_Commands_DupeMethods["Add Objective Marker"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Marker_Name = tbl_to_dupe.Marker_Name, Objective_Text = tbl_to_dupe.Objective_Text, Text_Color = tbl_to_dupe.Text_Color, Marker_Color = tbl_to_dupe.Marker_Color, Dist_To_Remove = tbl_to_dupe.Dist_To_Remove, Use_OffScreenDisplay = tbl_to_dupe.Use_OffScreenDisplay, Pos = tbl_to_dupe.Pos, Show_Distance_Meters = tbl_to_dupe.Show_Distance_Meters, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Remove Objective Marker by Name"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Marker_Name = tbl_to_dupe.Marker_Name, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Remove All Objective Markers"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}



--Npcs dupes

D_DTrigs_Commands_DupeMethods["Spawn NPCS"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, NPCS_Table = {} }

    if ( tbl_to_dupe.NPCS_Table != nil && #tbl_to_dupe.NPCS_Table > 0 ) then
        for _, npcs_tbl in ipairs( tbl_to_dupe.NPCS_Table ) do
            tbl.NPCS_Table[_] = { NPC_PrettyName = npcs_tbl.NPC_PrettyName, real_name = npcs_tbl.real_name, Pos = npcs_tbl.Pos, Ang = npcs_tbl.Ang, P_Weaponname = npcs_tbl.P_Weaponname, weapon = npcs_tbl.NPC_PrettyName.weapon, custom_health = npcs_tbl.custom_health, custom_model = npcs_tbl.custom_model }

            if ( npcs_tbl.default_weapons != nil ) then
                tbl.NPCS_Table[_].default_weapons = npcs_tbl.default_weapons
            end

        end

    end

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Spawn Enemies"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, NPCS_Table = {}, ShouldYield = tbl_to_dupe.ShouldYield, YieldUntilAliveAmount = tbl_to_dupe.YieldUntilAliveAmount }

    if ( tbl_to_dupe.NPCS_Table != nil && #tbl_to_dupe.NPCS_Table > 0 ) then
        for _, npcs_tbl in ipairs( tbl_to_dupe.NPCS_Table ) do
            tbl.NPCS_Table[_] = { NPC_PrettyName = npcs_tbl.NPC_PrettyName, real_name = npcs_tbl.real_name, Pos = npcs_tbl.Pos, Ang = npcs_tbl.Ang, P_Weaponname = npcs_tbl.P_Weaponname, weapon = npcs_tbl.NPC_PrettyName.weapon, custom_health = npcs_tbl.custom_health, custom_model = npcs_tbl.custom_model }
            
            if ( npcs_tbl.default_weapons != nil ) then
                tbl.NPCS_Table[_].default_weapons = npcs_tbl.default_weapons
            end
        end

    end

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Create Bosses"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, NPCS_Table = {}, ShouldYield = tbl_to_dupe.ShouldYield, YieldUntilAliveAmount = tbl_to_dupe.YieldUntilAliveAmount }

    if ( tbl_to_dupe.NPCS_Table != nil && #tbl_to_dupe.NPCS_Table > 0 ) then
        for _, npcs_tbl in ipairs( tbl_to_dupe.NPCS_Table ) do
            tbl.NPCS_Table[_] = { NPC_PrettyName = npcs_tbl.NPC_PrettyName, real_name = npcs_tbl.real_name, Pos = npcs_tbl.Pos, Ang = npcs_tbl.Ang, P_Weaponname = npcs_tbl.P_Weaponname, weapon = npcs_tbl.NPC_PrettyName.weapon, custom_health = npcs_tbl.custom_health, custom_model = npcs_tbl.custom_model, custom_bossname = npcs_tbl.custom_bossname }
            
            if ( npcs_tbl.default_weapons != nil ) then
                tbl.NPCS_Table[_].default_weapons = npcs_tbl.default_weapons
            end
        end

    end

    return tbl
end}

--lights

D_DTrigs_Commands_DupeMethods["Create Light"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Pos = tbl_to_dupe.Pos, unique_id = tbl_to_dupe.unique_id, LightColor = tbl_to_dupe.LightColor, LightBrightness = tbl_to_dupe.LightBrightness, FadeOutSpeed = tbl_to_dupe.FadeOutSpeed, LightSize = tbl_to_dupe.LightSize }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Create Light On Entity"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, unique_id = tbl_to_dupe.unique_id, LightColor = tbl_to_dupe.LightColor, LightBrightness = tbl_to_dupe.LightBrightness, FadeOutSpeed = tbl_to_dupe.FadeOutSpeed, LightSize = tbl_to_dupe.LightSize, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self } }

    return tbl
end}


D_DTrigs_Commands_DupeMethods["Remove Light"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, unique_id = tbl_to_dupe.unique_id }

    return tbl
end}


D_DTrigs_Commands_DupeMethods["Remove All Lights"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name }

    return tbl
end}


D_DTrigs_Commands_DupeMethods["Set Entity Position"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Pos = tbl_to_dupe.Pos, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self }  }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Set Entity Angle"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, Ang = tbl_to_dupe.Ang, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self }  }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Set Entity Color"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, col = tbl_to_dupe.col, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self }  }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Set Entity Material"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, material = tbl_to_dupe.material, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self }  }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Throw Players By Velocity"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, vel_up = tbl_to_dupe.vel_up, vel_for = tbl_to_dupe.vel_up, vel_right = tbl_to_dupe.vel_up, use_anglezero = tbl_to_dupe.use_anglezero, PlayersRanks = tbl_to_dupe.PlayersRanks  }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Throw Entity By Velocity"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, vel_up = tbl_to_dupe.vel_up, vel_for = tbl_to_dupe.vel_up, vel_right = tbl_to_dupe.vel_up, use_anglezero = tbl_to_dupe.use_anglezero, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self }  }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Toggle Entity Collision"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, collide = tbl_to_dupe.collide, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self }  }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Toggle Entity Motion"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, motion = tbl_to_dupe.motion, Entity_Data = { ent = tbl_to_dupe.Entity_Data.ent, ent_pos = tbl_to_dupe.Entity_Data.ent_pos, ent_model = tbl_to_dupe.Entity_Data.ent_model, ent_class = tbl_to_dupe.Entity_Data.ent_class, is_self = tbl_to_dupe.Entity_Data.is_self }  }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Give Players Health"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, amount = tbl_to_dupe.amount, goabove_maxhealth = tbl_to_dupe.goabove_maxhealth, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Give Players Armor"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, amount = tbl_to_dupe.amount, goabove_maxarmor = tbl_to_dupe.goabove_maxarmor, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Set Players Health"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, amount = tbl_to_dupe.amount, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Set Players Armor"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, amount = tbl_to_dupe.amount, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Set Players Max-Health"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, amount = tbl_to_dupe.amount, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}

D_DTrigs_Commands_DupeMethods["Set Players Max-Armor"] = { duplicate = function( tbl_to_dupe)

    local tbl = { Name = tbl_to_dupe.Name, amount = tbl_to_dupe.amount, PlayersRanks = tbl_to_dupe.PlayersRanks }

    return tbl
end}





