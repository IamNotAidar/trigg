

D_DTrig_PatreonPanel = nil

function D_DTrig_OpenPatreonsPanel()

    if ( IsValid(D_DTrig_PatreonPanel) ) then
        return
    end

    D_DTrig_PatreonPanel = vgui.Create( "DFrame" )

    D_DTrig_PatreonPanel:SetSize( ScrW() * 1000/1920, ScrH() * 900/1080 )
    D_DTrig_PatreonPanel:Center()
    D_DTrig_PatreonPanel:SetTitle( D_DTrigs_T("Патроны автора") )
    D_DTrig_PatreonPanel:SetDraggable(false)

    D_DTrig_PatreonPanel:MakePopup()

    function D_DTrig_PatreonPanel:Paint(w,h)

        draw.RoundedBox( 4, 0, 0, w, h, Color( 55, 55, 55, 255 ) )
        draw.RoundedBox( 4, 0, 0, w, 25, Color( 10, 150, 130, 255) )

    end

    local patreons_lbl = D_DTrigs_CentralizedLbl( D_DTrig_PatreonPanel, D_DTrigs_T("Патроны автора"), 250, 50, 500, 50, Color( 10, 240, 230), "TargetID" )

    local star_silkicon = Material("icon16/star.png")

    function patreons_lbl:Paint(w,h)

        draw.RoundedBox( 4, 0, 0, w, h, Color( 15, 15, 15, 255 ) )
        draw.DrawText( D_DTrigs_T("Патроны автора"), "CloseCaption_Bold", w * 0.5, h * 0.2, Color( 10, 250, 230 ), TEXT_ALIGN_CENTER )

        surface.SetMaterial( star_silkicon )
        surface.SetDrawColor( color_white )
        surface.DrawTexturedRect( w * 0.05, 15, 15, 15 )

        surface.SetMaterial( star_silkicon )
        surface.SetDrawColor( color_white )
        surface.DrawTexturedRect( w * 0.9, 15, 15, 15 )

    end

    local r_text_patreon_text = vgui.Create( "RichText", D_DTrig_PatreonPanel )

    r_text_patreon_text:SetPos( ScrW() * 50/1920, ScrH() * 110 /1080 )
    r_text_patreon_text:SetSize( ScrW() * 900/1920, ScrH() * 110/1080 )

    r_text_patreon_text:SetVerticalScrollbarEnabled(false)

    r_text_patreon_text:InsertColorChange( 5, 250, 230, 255 )
    r_text_patreon_text:AppendText(D_DTrigs_T("Это все, кто поддерживает или поддерживал автора. Если этот и другие моды получают обновления, то это благодаря им! VIP-подписчики с ранним доступом получают бонусы: могут предлагать функции и новые моды и раньше получают обновления и проекты. Если вам нравится эта работа, поддержите автора: "))

    r_text_patreon_text:InsertClickableTextStart("Open_patreon")
    r_text_patreon_text:AppendText("patreon.com/dragon_red_dnp")
    r_text_patreon_text:InsertClickableTextEnd()

    r_text_patreon_text:AppendText(D_DTrigs_T(" ( нажмите, чтобы открыть ссылку )"))

    function r_text_patreon_text:PerformLayout()
        self:SetFontInternal("TargetIDSmall")
    end

    function r_text_patreon_text:OnTextClicked( id )

        if ( id == "Open_patreon" ) then
            gui.OpenURL( "https://patreon.com/dragon_red_dnp" ) 
        end
    
    end


    function D_DTrig_PatreonPanel:OnClose()
        if ( IsValid(D_DTriggers_MainEditor) ) then
            D_DTriggers_MainEditor:SetVisible(true)
        end
    end

    local d_mainsubpanel = vgui.Create("DPanel", D_DTrig_PatreonPanel )
    d_mainsubpanel:SetSize( ScrW() * 1000/1920, ScrH() * 690/1080 )
    d_mainsubpanel:SetY( ScrW() * 120/1080 )

    function d_mainsubpanel:Paint(w,h)
        draw.RoundedBox( 4, 0, 0, w, h, Color( 35, 35, 35, 255 ) )
    end

    local main_scroll = vgui.Create("DScrollPanel", d_mainsubpanel )
    main_scroll:Dock(FILL)

    local patreon_scroll = main_scroll:GetVBar()
    function patreon_scroll:Paint(w, h)
        surface.SetDrawColor(0, 0, 0, 30)
        surface.DrawRect(0, 0, w, h)
    end
    function patreon_scroll.btnUp:Paint(w, h)
        surface.SetDrawColor(20, 20, 50)
        surface.DrawRect(0, 0, w, h)
    end
    function patreon_scroll.btnDown:Paint(w, h)
        surface.SetDrawColor(20, 20, 50)
        surface.DrawRect(0, 0, w, h)
    end
    function patreon_scroll.btnGrip:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(100, 10, 10))
    end


    --VIP Supporters


    --Lbl
    local vip_sups_lbl = D_DTrigs_CentralizedLbl( main_scroll, D_DTrigs_T("VIP-подписчики с ранним доступом"), 1, 1, 15, 40, Color( 10, 240, 230), "TargetID" )
    vip_sups_lbl:Dock(TOP)

    function vip_sups_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("VIP-подписчики с ранним доступом"), D_DTrigs_T("Те, кто помогает больше всех: у них ранний доступ к обновлениям этого мода, они могут предлагать новые функции и идеи модов."), Color(20, 240, 20), Color( 20, 155, 240 ) )

        end

    end

    --Panel 

    local vip_divider = math.Clamp( math.ceil(#D_DTrigs_PatreonFive / 3), 1, 999999 )

    local vip_supporters_panel = vgui.Create( "DPanel", main_scroll )

    vip_supporters_panel:SetHeight(ScrH() * ( 60 * vip_divider - (10 * (vip_divider - 1)))/1080  )
    vip_supporters_panel:DockMargin(5,5,5,5)
    vip_supporters_panel:Dock(TOP)
    vip_supporters_panel:SetPaintBackground(false)

    D_DTrig_PatreonsDrawCoroutine( vip_supporters_panel, D_DTrigs_PatreonFive, true )

    --Supporters

    if ( #D_DTrigs_PatreonTwo <= 0 ) then return end

    --Lbl supps
    local norm_sups_lbl = D_DTrigs_CentralizedLbl( main_scroll, D_DTrigs_T("Подписчики"), 1, 1, 15, 40, Color( 10, 240, 230), "TargetID" )
    norm_sups_lbl:Dock(TOP)

    function norm_sups_lbl:Think()

        if ( self:IsHovered() ) then
            D_DTrigs_ToolTip( self, D_DTrigs_T("Подписчики"), D_DTrigs_T("Подписчики, которые помогают меньшей суммой. Это тоже большая помощь, спасибо всем подписчикам Patreon!"), Color(20, 240, 20), Color( 20, 155, 240 ) )

        end

    end

    --Panel 

    local sup_div = math.Clamp( math.ceil(#D_DTrigs_PatreonTwo/3), 1, 999999 )

    local norm_supporters_panel = vgui.Create( "DPanel", main_scroll )

    norm_supporters_panel:SetHeight(ScrH() * ( 60 * sup_div - (10 * (sup_div - 1)) )/1080  )
    norm_supporters_panel:DockMargin(5,5,5,5)
    norm_supporters_panel:Dock(TOP)
    norm_supporters_panel:SetPaintBackground(false)

    D_DTrig_PatreonsDrawCoroutine( norm_supporters_panel, D_DTrigs_PatreonTwo, false )


end

local function continue_co( co, delay )

    if ( !co ) then return end

    D_Timer_DTrigs( delay, 1, function()
    
        coroutine.resume(co) 

    end)

end

function D_DTrig_PatreonsDrawCoroutine( panel, patreons_tbl, gold )

    if ( patreons_tbl == nil ) then
        return
    end

    if ( #patreons_tbl <= 0 ) then
        return
    end

    local co = coroutine.create( function(co)
    
        local x,y = 1,1

        local cellsize_x = 330
        local cellsize_y = 50

        local x_origin = 5
        local y_origin = 10

        local i = 1

        while( i <= #patreons_tbl ) do

            if ( x > 3 ) then
                x = 1
                y = y + 1
            end

            local patreon = patreons_tbl[i]

            local patreon_panel = vgui.Create( "DPanel", panel )

            patreon_panel:SetPos( ScrW() * ( (x-1) * cellsize_x + x_origin )/1920, ScrH() * ( (y-1) * cellsize_y + y_origin )/1080 )
            patreon_panel:SetSize( ScrW() * (cellsize_x - 10)/1920, ScrH() * (cellsize_y - 10)/1080 )

            function patreon_panel:Paint(w,h)

                local col = Color( 20, 240, 20 )

                if ( gold == true ) then
                    col = Color( 255, 215, 0 )
                end

                draw.RoundedBox( 4, 0, 0, w, h, Color( 15, 15, 15, 255 ) )
                draw.DrawText( patreon.Name, "TargetID", w * 0.5, h * 0.25, col, TEXT_ALIGN_CENTER )

            end

            x = x + 1

            i = i + 1

            coroutine.yield(continue_co( co, 0.05 ))

        end

        return
    
    end)

    coroutine.resume(co,co)

end