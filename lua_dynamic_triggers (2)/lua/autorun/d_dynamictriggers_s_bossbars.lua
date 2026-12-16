
if ( SERVER ) then

    util.AddNetworkString("DRAGON_DTRIG_BOSSBARHEALTHAdd")
end

if !CLIENT then return end
D_DTRIGS_HEalthBars = D_DTRIGS_HEalthBars or {}

--table structure = { Boss_Ent = entity, Txt_name = entity_name, h_approach = 0 }

local function d_approach( initial, target, rate )

    if ( initial < target ) then

        if ( initial + rate > target ) then
            return target
        end

        return initial + rate
    end

    if ( initial >  target ) then

        if ( initial - rate < target ) then

            return target
        end

        return initial - rate
    end

    return target

end

net.Receive("DRAGON_DTRIG_BOSSBARHEALTHAdd", function()

    local ent = net.ReadEntity()
    local name = net.ReadString()

    --print(ent, name)

    D_DTRIGS_HEalthBars[#D_DTRIGS_HEalthBars + 1] = { Boss_Ent = ent, Txt_name = name, h_approach = 0}

end)

hook.Add("HUDPaint", "DRAGONRED_DTRIGS_BOSSESHEALTHBARDRAW", function()

    if ( #D_DTRIGS_HEalthBars <= 0 ) then return end

    for _, boss_bar in ipairs( D_DTRIGS_HEalthBars ) do

        if ( _ >= 5 ) then
            break
        end

        if ( !IsValid(boss_bar.Boss_Ent)) then 
            table.remove(D_DTRIGS_HEalthBars, _)
            continue 
        end
        if ( boss_bar.Boss_Ent:Health() <= 0 ) then
             table.remove(D_DTRIGS_HEalthBars, _)
             continue
        end
         
        boss_bar.h_approach = d_approach(boss_bar.h_approach, boss_bar.Boss_Ent:Health(), 5 )

        local col = Color( 510*(1- boss_bar.h_approach/boss_bar.Boss_Ent:GetMaxHealth() ), 255, 0, 255 )

        if ( boss_bar.h_approach < boss_bar.Boss_Ent:GetMaxHealth() /2 ) then
            col = Color( 255, 510 * boss_bar.h_approach/boss_bar.Boss_Ent:GetMaxHealth() * 2, 0, 255 )
        end

        if ( boss_bar.h_approach > boss_bar.Boss_Ent:GetMaxHealth() * 2 ) then
            col = Color( 255, 0, 0, 255 )
        end

        draw.RoundedBox( 0, ScrW() * 240/1920, ScrH() * (40 * _ + (15 * (_ - 1)))/1080, ScrW() * 1440/1920, ScrH() * 45/1080, Color( 10, 10, 10, 255 ) )

        draw.RoundedBox( 0, ScrW() * 245/1920, ScrH() * (45 * _ + ( 10 * (_ - 1)))/1080, ScrW() * ( boss_bar.h_approach / boss_bar.Boss_Ent:GetMaxHealth() * 1430)/1920, ScrH() * 35/1080, col )

        draw.SimpleText( D_DTrigs_T("Босс: ")..boss_bar.Txt_name, "TargetID", ScrW() * 960/1920, ScrH() * (50 * _ + ( 5 * (_-1)))/1080, color_white, TEXT_ALIGN_CENTER )

    end


end)
