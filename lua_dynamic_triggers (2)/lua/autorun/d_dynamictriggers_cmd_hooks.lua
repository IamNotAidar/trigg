
--All server and client hooks required for the functional parts of the execution of commands.

--Shared 

--KillVelocity

hook.Add( "SetupMove", "DRAGONRED_KILLMOVEMENT_DTRIGS", function(ply, mv, cmd)

    if ( ply:GetNWFloat( "D_DTRIG_KILLMOVEMENT") <= CurTime() ) then
        return
    end

    mv:SetVelocity( Vector(0,0,0) )

end)


if CLIENT then

    --The screen fade, recently now being used by the Teleport command

    hook.Add( "PostDrawHUD", "DRAGON_DTrigs_ScreenFade", function()
    
        if ( LocalPlayer():GetNWInt("D_DTrigs_ScreenFade") <= 0 ) then
            return
        end
        
        surface.SetDrawColor( 0, 0, 0, LocalPlayer():GetNWInt("D_DTrigs_ScreenFade")  )
		surface.DrawRect( 0, 0, ScrW(), ScrH() )
    
    end)

end