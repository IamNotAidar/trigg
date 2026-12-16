

if SERVER then

    util.AddNetworkString("D_DTRIG_AddMarker_FromSv")

    util.AddNetworkString("D_DTRIG_RemoveMarkerName_FromSv")

    util.AddNetworkString("D_DTRIG_ClearMarkers_FromSv")

end

if CLIENT then

    net.Receive("D_DTRIG_AddMarker_FromSv", function()
    
        local marker_tbl = net.ReadTable()

        D_S_DTrigs_AddMarker(marker_tbl)
    
    end)

    net.Receive("D_DTRIG_RemoveMarkerName_FromSv", function()
    
        local marker_name = net.ReadString()

        D_S_DTrig_RemoveMarker(marker_name)
    
    end)

    net.Receive("D_DTRIG_ClearMarkers_FromSv", function()
    
        D_S_DTrig_Markers = {}
    
    end)

    D_S_DTrig_Markers = D_S_DTrig_Markers or {}

    --Table Format: {Marker_Name = "name", Objective_Text = "Come Here!", Text_Color = Color( 255, 10, 210), Marker_Color = Color(255, 0, 0), Dist_To_Remove = 70 ( 0 - 200 ), Use_OffScreenDisplay = true, Pos = Vector(0,0,0), Show_Distance_Meters = true }

    function D_S_DTrigs_AddMarker( mark_tbl )

        D_S_DTrig_RemoveMarker( mark_tbl.Marker_Name )

        D_S_DTrig_Markers[#D_S_DTrig_Markers + 1] = { Marker_Name = mark_tbl.Marker_Name, Objective_Text = mark_tbl.Objective_Text, Text_Color = mark_tbl.Text_Color, Marker_Color = mark_tbl.Marker_Color, Dist_To_Remove = mark_tbl.Dist_To_Remove, Use_OffScreenDisplay = mark_tbl.Use_OffScreenDisplay, Pos = mark_tbl.Pos, Show_Distance_Meters = mark_tbl.Show_Distance_Meters}

    end


    function D_S_DTrig_RemoveMarker( marker_name )

        for _, markers in ipairs( D_S_DTrig_Markers ) do

            if ( markers.Marker_Name == marker_name ) then
                table.remove( D_S_DTrig_Markers, _ )   
                return
            end

        end

    end

    function vecproject( vector1, vector2) 

        local vec = Vector( 0, 0 , 0 )
        
        vec = vector2*( vector1:Dot(vector2) / ((vector2):Length() )^2 )
        
        return vec
        
    end

    local my_marker_icon = Material("dragon_dtrigs_materials/dragon_objective_dot")

    --Thanks a lot nico for being an expert at math my brother
    local function nico_math_drawoffscreendisplay( pos, text, txt_col, marker_col, draw_distance )
        local rotate = 0

        local displac = pos - LocalPlayer():EyePos()
        
        local imagheight = vecproject( displac, LocalPlayer():GetUp() )
        local imagwidth = vecproject( displac, LocalPlayer():GetRight() )
        
        local imagheightsign = (imagheight:GetNormalized()):Dot((LocalPlayer():GetUp()):GetNormalized() )
        
        local imagwidthsign = ( imagwidth:GetNormalized() ):Dot( (LocalPlayer():GetRight()):GetNormalized() )
        
        local maintrigfunc = (imagheight:Length())/(imagwidth:Length() )
            rotate = math.atan(maintrigfunc)
        
        if ( imagheightsign > 0 && imagwidthsign > 0 ) then
            rotate = math.atan(maintrigfunc)
        end
        
        if ( imagheightsign < 0 && imagwidthsign > 0 ) then
            rotate = -math.atan(maintrigfunc)
        end
        
        if ( imagheightsign > 0 && imagwidthsign < 0 ) then
            rotate = 3.141592 - math.atan(maintrigfunc)
        end
        
        if (imagheightsign < 0 && imagwidthsign < 0) then
            rotate = 3.141592 + math.atan( maintrigfunc )
        end
        
        local rota = (LocalPlayer():EyePos() - pos ):Angle().y - LocalPlayer():EyeAngles().y + 45
        
        local rotate_c = math.cos( -rotate )
        local rotate_s = math.sin( -rotate )
        
        ---local rotation_x = 140 * rotate_s - 140 * rotate_c
        --local rotation_y = 140 * rotate_c + 140 * rotate_s

        local ref_dist = ( pos - LocalPlayer():GetShootPos())
        
        local icon_size = math.Clamp( math.ceil( ref_dist:Length() / 30), 20, 600 )
        
        draw.SimpleText( text, "TargetID", (ScrW() * 0.5 ) + 500 * rotate_c, (ScrH() * 0.5) + 300 * rotate_s - 30, txt_col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

        --Icon
        surface.SetDrawColor( marker_col )
        surface.SetMaterial( my_marker_icon )
        surface.DrawTexturedRect( (ScrW() * 0.5 ) + 500 * rotate_c - 15, (ScrH() * 0.5) + 300 * rotate_s - 15, 30, 30 ) 

        if ( draw_distance == true ) then

            --closest i can approach to 1m with hammer units is hammer_unit/53, since 1 hammer unit is 1,90 cm

            draw.SimpleText( ( math.ceil(ref_dist:Length()/ 53) )..D_DTrigs_T("м"), "TargetID", (ScrW() * 0.5 ) + 500 * rotate_c, (ScrH() * 0.5) + 300 * rotate_s + 30, Color(255,255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

        end

    end

    hook.Add( "HUDPaint", "DRAGON_DTrig_DrawObjectiveMarkers", function()
    
        if ( #D_S_DTrig_Markers <= 0 ) then
            return
        end

        local ply = LocalPlayer()

        for _, marker in ipairs( D_S_DTrig_Markers ) do

            local ref_dist = ( marker.Pos - ply:GetShootPos() )


            if ( marker.Dist_To_Remove > 0 && math.ceil( ref_dist:Length() / 53 ) <= marker.Dist_To_Remove ) then
                table.remove( D_S_DTrig_Markers, _ )
                break
            end

            if ( marker.Use_OffScreenDisplay == true ) then
                local diff = marker.Pos - ply:GetShootPos()
                if ( ply:GetAimVector():Dot(diff) / diff:Length() < 0.55 ) then
                    nico_math_drawoffscreendisplay( marker.Pos, marker.Objective_Text, marker.Text_Color, marker.Marker_Color, marker.Show_Distance_Meters )
                    continue
                end
            end

            local pos_2d = marker.Pos:ToScreen()

            if ( !pos_2d.visible ) then
                continue
            end

            draw.SimpleText( marker.Objective_Text, "TargetID", pos_2d.x, pos_2d.y - 20, marker.Text_Color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

            local icon_size = math.Clamp( math.ceil( ref_dist:Length() / 30), 10, 600 )

            cam.Start3D() 
                render.SetMaterial( my_marker_icon ) 
                render.DrawSprite( marker.Pos, icon_size, icon_size, marker.Marker_Color )
            cam.End3D() 

            if ( marker.Show_Distance_Meters == false ) then
                continue
            end
            
            --closest i can approach to 1m with hammer units is hammer_unit/53, since 1 hammer unit is 1,90 cm

            draw.SimpleText( ( math.ceil(ref_dist:Length()/ 53) )..D_DTrigs_T("м"), "TargetID", pos_2d.x, pos_2d.y + 20, txt_col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

        end
    
    end)


end
