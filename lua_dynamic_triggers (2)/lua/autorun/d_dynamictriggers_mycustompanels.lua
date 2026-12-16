

if CLIENT then

    --Fonts made with the extended character set, so the Cyrillic alphabet is always there
    surface.CreateFont( "DTrigs_Small", { font = "Tahoma", size = 14, weight = 700, antialias = true, extended = true } )
    surface.CreateFont( "DTrigs_TipTitle", { font = "Tahoma", size = 16, weight = 600, underline = true, antialias = true, extended = true } )

    --Russian texts are longer than the English ones the panels were sized for.
    --D_DTrigs_DrawFit draws a text like draw.DrawText, but steps down to a smaller font when it doesn't fit in max_w,
    --and translates the internal names ( command names, trigger types... ) with D_DTrigs_L from d_dynamictriggers__lang_ru.lua

    local smaller_font = {
        ["CloseCaption_Bold"] = "TargetID",
        ["TargetID"] = "TargetIDSmall",
        ["CreditsText"] = "TargetIDSmall",
        ["TargetIDSmall"] = "DTrigs_Small",
        ["ChatFont"] = "DTrigs_Small"
    }

    local width_cache = {}
    local width_cache_count = 0

    local function text_width( text, font )

        local of_font = width_cache[font]

        if ( of_font == nil ) then
            of_font = {}
            width_cache[font] = of_font
        end

        local width = of_font[text]

        if ( width == nil ) then

            --Texts that keep changing ( positions being defined ) would fill it forever
            if ( width_cache_count > 3000 ) then
                width_cache = {}
                width_cache_count = 0
                of_font = {}
                width_cache[font] = of_font
            end

            surface.SetFont( font )

            width = surface.GetTextSize( text )

            of_font[text] = width
            width_cache_count = width_cache_count + 1

        end

        return width

    end

    function D_DTrigs_DrawFit( text, font, x, y, col, align, max_w )

        text = D_DTrigs_L( text )

        if ( isstring(text) && max_w != nil ) then

            while( smaller_font[font] != nil && text_width( text, font ) > max_w ) do
                font = smaller_font[font]
            end

        end

        draw.DrawText( text, font, x, y, col, align )

    end

    --Simple centralized label
    function D_DTrigs_CentralizedLbl( parent, txt, x_pos, y_pos, x_size, y_size, txt_col, font, center_offset, panel_color )


        local d_labelpanel = vgui.Create("DPanel", parent )
        d_labelpanel:SetPos( ScrW() * x_pos/1920, ScrH() * y_pos/1080 )
        d_labelpanel:SetSize( ScrW() * x_size/1920, ScrH() * y_size/1080 )

        d_labelpanel.mytxt = txt or ""

        d_labelpanel.mytxtcol = txt_col or Color( 255, 255, 255, 255 )

        function d_labelpanel:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( panel_color or Color( 5, 5, 5, 255) ) )
            D_DTrigs_DrawFit( self.mytxt, ( font or "TargetID" ), w * 0.5, h * ( center_offset or 0.25 ), self.mytxtcol, TEXT_ALIGN_CENTER, w - 8 )
        end

        function d_labelpanel:D_SetText(txt)
            self.mytxt = txt
        end

        function d_labelpanel:D_SetTextColor(col)
            self.mytxtcol = col
        end


        return d_labelpanel

    end

    --Simple Explanation label with wrap

    function D_Dtrigs_ExplanationPanel( parent, txt, x_pos, y_pos, x_size, y_size, txt_col, panel_color, font )

        local d_labelpanel = vgui.Create("DPanel", parent )
        d_labelpanel:SetPos( ScrW() * x_pos/1920, ScrH() * y_pos/1080 )
        d_labelpanel:SetSize( ScrW() * x_size/1920, ScrH() * y_size/1080 )
        d_labelpanel.mytxt = txt or ""
        function d_labelpanel:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( panel_color or Color( 5, 5, 5, 255) ) )
        end

        local d_lbl = vgui.Create("DLabel", d_labelpanel )
        d_lbl:SetWrap(true)
        d_lbl:SetText( D_DTrigs_L(txt or "") )
        d_lbl:SetFont( font or "ChatFont" )
        d_lbl:SetTextColor( txt_col or Color(10, 210, 10) )
        d_lbl:DockMargin(10,5,10,5)
        d_lbl:Dock( TOP )

        --The label takes exactly the height its wrapped text needs and the panel always follows it, bigger or smaller.
        --( The heights given by the callers were measured for the English texts. Only growing is not enough either: before the
        --panel gets its real width the label is still very narrow, its text wraps into a tall column, and the panel would stay that tall. )
        d_lbl:SetAutoStretchVertical(true)

        local min_tall = math.ceil( ScrH() * 30/1080 )

        function d_lbl:OnSizeChanged( new_w, new_h )

            local needed = math.max( new_h + 12, min_tall )

            if ( d_labelpanel:GetTall() != needed ) then
                d_labelpanel:SetTall( needed )
            end

        end

        function d_labelpanel:D_SetText(txt)
            d_lbl:SetText( D_DTrigs_L(txt or "") )
        end

        return d_labelpanel
    end

    --Button
    function D_DTrigs_CustomButton( parent, name, x_pos, y_pos, x_size, y_size, click_func, panel_col, txt_col, txt_font )

        local but = vgui.Create("DButton", parent)

        but:SetText("")
        but:SetPos( ScrW() * x_pos/1920, ScrH() * y_pos/1080 )
        but:SetSize( ScrW() * x_size/1920, ScrH() * y_size/1080 )
        but.Txt = name
        but.PanelColor = (panel_col or Color(5,5,5,255))
        but.TxtCol = ( txt_col or Color( 10, 240, 10, 255 ))
        function but:DoClick()
            click_func()
        end

        function but:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, self.PanelColor )
            D_DTrigs_DrawFit( self.Txt, (txt_font or "TargetID"), w * 0.5, h * 0.25, self.TxtCol, TEXT_ALIGN_CENTER, w - 8 )
        end
        
        function but:D_SetPanelColor(col)
            self.PanelColor = col
        end

        function but:D_SetTextCol( col )
            self.TxtCol = col
        end

        function but:D_SetText(txt)
            self.Txt = txt
        end

        return but 

    end

    --Search function for my combo boxes

    
    local function dragonred_filtersearch( filter_name, name )

        if ( filter_name == "" ) then
            return true
        end

        --Plain text search, works the same for any alphabet
        return string.find( name, filter_name, 1, true ) != nil

    end

    --My Custom Dropbox

    --The dropbox itself
    function D_DTrigs_CustomComboBox( parent, start_value_name, start_value, pos_x, pos_y, size_x, size_y, txt_col, selection_y_size, use_searchbar )

        local d_combo = vgui.Create("DButton", parent )
        d_combo:SetPos( ScrW() * pos_x/1920, ScrH() * pos_y/1080 )
        d_combo:SetSize( ScrW() * size_x/1920, ScrH() * size_y/1080 )
        d_combo:SetText("")
        d_combo.value_name = start_value_name
        d_combo.real_value = start_value
        d_combo.values_tbl = {}
        d_combo.comboboxopen = false
        d_combo.panel_col = Color( 15,15,15,255)

        function d_combo:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, self.panel_col )
            D_DTrigs_DrawFit( self.value_name, "TargetID", w * 0.5, h * 0.25, ( txt_col or Color( 10, 240, 10, 255 ) ), TEXT_ALIGN_CENTER, w * 0.82 )
            if ( self.comboboxopen ) then
                draw.DrawText( "^", "TargetID", w * 0.95, h * 0.25, ( txt_col or Color( 10, 240, 10, 255 ) ), TEXT_ALIGN_CENTER )
            else
                draw.DrawText( "v", "TargetID", w * 0.95, h * 0.25, ( txt_col or Color( 10, 240, 10, 255 ) ), TEXT_ALIGN_CENTER )
            end
        end

        function d_combo:D_GetRealValue()
            return self.real_value
        end

        function d_combo:D_GetNameValue()
            return self.value_name
        end

        function d_combo:D_SetPanelColor(col)
            self.panel_col = col
        end

        function d_combo:D_AddChoice( value_name, value_real, tooltip )
            self.values_tbl[#self.values_tbl + 1] = { name = value_name, value = value_real, value_tip = (tooltip or "") }
        end

        function d_combo:D_OnChoiceSelected( choice_name, choice_value )
        end

        function d_combo:D_IsOpen()
            return self.comboboxopen
        end

        function d_combo:D_ClearChoices()
            self.values_tbl = {}
        end

        function d_combo:DoClick()
            D_Dtrigs_CustomComboChoicesPanel(self, self.values_tbl, selection_y_size, use_searchbar)
        end

        return d_combo

    end


    local function dragon_mouseishoveringpanel(panel) 

        local x, y =  gui.MouseX(),  gui.MouseY()

        if ( x >= panel:GetX() && y >= panel:GetY() && x < ( panel:GetX() + panel:GetWide() ) && y < ( panel:GetY() + panel:GetTall() ) ) then
            return true
        end

        return false

    end

    local mouses_pressed = {}

    local function dragon_mouseclicked(mouse_enum)

        if ( input.IsMouseDown(mouse_enum) == false ) then
            return false
        end

        if ( mouses_pressed[mouse_enum] != nil && mouses_pressed[mouse_enum] >= CurTime() ) then
            mouses_pressed[mouse_enum] =  CurTime() + 0.13
            return false
        end

        mouses_pressed[mouse_enum] =  CurTime() + 0.13
        return true

    end

    --the list panel that will show below the custom combo box upon clicking, do not call this independently

    D_DTrigs_ComboChoicesPanel = nil
    D_Dtrigs_LastComboClicked = nil

    function D_Dtrigs_CustomComboChoicesPanel( d_combobox, choices_tbl, selection_y_size, search_bar )

        if ( !IsValid(d_combobox) or #choices_tbl <= 0) then
            return
        end

        if ( IsValid(D_DTrigs_ComboChoicesPanel) ) then
            if ( D_Dtrigs_LastComboClicked == d_combobox ) then
                D_DTrigs_ComboChoicesPanel:Remove()
                D_Dtrigs_LastComboClicked = nil
                d_combobox.comboboxopen = false
                return
            end

            D_DTrigs_ComboChoicesPanel:Remove()
        end

        d_combobox.comboboxopen = true

        D_Dtrigs_LastComboClicked = d_combobox

        local real_x,real_y = d_combobox:GetParent():LocalToScreen( d_combobox:GetX(), d_combobox:GetY() )

        local started_height = real_y

        D_DTrigs_ComboChoicesPanel = vgui.Create( "EditablePanel" )
        D_DTrigs_ComboChoicesPanel:SetSize( d_combobox:GetWide(), ScrH() * ( selection_y_size or 175 )/1080 )
        D_DTrigs_ComboChoicesPanel:SetPos( real_x, real_y + d_combobox:GetTall()  )
        D_DTrigs_ComboChoicesPanel:SetDrawOnTop(true)
        D_DTrigs_ComboChoicesPanel:MakePopup()

        function D_DTrigs_ComboChoicesPanel:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( panel_col or Color( 25, 25, 25, 255) ) )

            if ( !IsValid(d_combobox) ) then
                self:Remove()
                return
            end

            --if ( dragon_mouseclicked( 107 ) && dragon_mouseishoveringpanel(self) == false ) then
                --self:Remove()
                --return
            --end

            local real_x,real_y = d_combobox:GetParent():LocalToScreen( d_combobox:GetX(), d_combobox:GetY() )

            if ( real_y != started_height ) then
                self:Remove()
            end

        end

        function D_DTrigs_ComboChoicesPanel:OnRemove()
            if ( IsValid(d_combobox) ) then
                d_combobox.comboboxopen = false
            end
        end

        local last_search = ""

        local scroll = vgui.Create("DScrollPanel", D_DTrigs_ComboChoicesPanel )
        scroll:Dock(FILL)

        local choices_scroll = scroll:GetVBar()
        function choices_scroll:Paint(w, h)
            surface.SetDrawColor(0, 0, 0, 30)
            surface.DrawRect(0, 0, w, h)
        end
        function choices_scroll.btnUp:Paint(w, h)
            surface.SetDrawColor(70, 20, 50)
            surface.DrawRect(0, 0, w, h)
        end
        function choices_scroll.btnDown:Paint(w, h)
            surface.SetDrawColor(70, 20, 20)
            surface.DrawRect(0, 0, w, h)
        end
        function choices_scroll.btnGrip:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(10, 150, 10))
        end

        
        if ( search_bar == true ) then

            local background_txt = vgui.Create("DPanel", scroll )
            background_txt:SetHeight( ScrH() * 40/1080 )
            background_txt:DockMargin(5,5,5,5)
            background_txt:Dock(TOP)
        
            function background_txt:Paint(w,h)
                draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
                if ( last_search == "" ) then
                    draw.DrawText( D_DTrigs_T("Нажмите для поиска.."), "ChatFont", 10, h * 0.25, Color( 225, 255, 20, 50 ), TEXT_ALIGN_LEFT )
                end
            end
        
            --the text to apply
            local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
            TextInfo_Text:DockMargin(5,5,5,5)
            TextInfo_Text:Dock( FILL )
            TextInfo_Text:SetMultiline(false)
            TextInfo_Text:SetUpdateOnType(true)
        
            TextInfo_Text:SetFont( "ChatFont")
            TextInfo_Text:SetValue("")
        
            TextInfo_Text:SetTextColor(Color(20, 240, 200) )
        
            TextInfo_Text:SetCursorColor(Color(205,0,0,255))
            
        
            TextInfo_Text:SetPaintBackground(false)
        
            function TextInfo_Text:OnValueChange(txt)
                last_search = string.Trim(D_DTrigs_UTF8Lower(txt))
                D_DTrigs_ComboChoicesPanel:DrawChoices()
            end        

        end

        local drawn_panels = {}

        function D_DTrigs_ComboChoicesPanel:DrawChoices()

            for k, v in ipairs( drawn_panels ) do
                if ( IsValid(v) ) then
                    v:Remove()
                end
            end

            drawn_panels = {}

            for _, choices in ipairs( choices_tbl ) do

                if ( dragonred_filtersearch(last_search, D_DTrigs_UTF8Lower(D_DTrigs_L(choices.name)).." "..D_DTrigs_UTF8Lower(choices.name) ) == false ) then
                    continue
                end

                local choice_but = vgui.Create("DButton", scroll )
                choice_but:SetText("")
                choice_but:SetHeight( ScrH() * 50/1080 )
                choice_but:Dock(TOP)
                choice_but:DockMargin(5,5,5,0)

                function choice_but:Paint(w,h)

                    local col = Color( 10, 240, 10, 255 )

                    if ( d_combobox.value_name == choices.name ) then
                        col = Color( 10, 10, 240, 255 )
                    end

                    draw.RoundedBox( 4, 0, 0, w, h, ( panel_col or Color( 5, 5, 5, 255) ) )
                    D_DTrigs_DrawFit( choices.name, "TargetID", w * 0.5, h * 0.25, col, TEXT_ALIGN_CENTER, w - 8 )
                    if ( self:IsHovered() && choices.value_tip != "" ) then
                        D_DTrigs_ToolTip( self, "", choices.value_tip, Color( 240, 20, 20 ) )
                    end
                end

                function choice_but:DoClick()
                    if ( IsValid(d_combobox) ) then
                        d_combobox.value_name = choices.name
                        d_combobox.real_value = choices.value
                        d_combobox:D_OnChoiceSelected( choices.name, choices.value )
                    end
                    D_DTrigs_ComboChoicesPanel:Remove()
                end

                drawn_panels[#drawn_panels + 1] = choice_but

            end
        end

        D_DTrigs_ComboChoicesPanel:DrawChoices()

    end


    --GridBox, a panel i came up with, just like a combo box but with a grid like selection instead of just multiple on top of each other.

    --grid_box_settings = { x_size = number, left_pos = number, y_size = number, use_Searchbar = true }

    function D_DTrigs_CustomGridBox( parent, start_value_name, start_value, pos_x, pos_y, size_x, size_y, x_maxelements, grid_box_settings, txt_col )

        local d_combo = vgui.Create("DButton", parent )
        d_combo:SetPos( ScrW() * pos_x/1920, ScrH() * pos_y/1080 )
        d_combo:SetSize( ScrW() * size_x/1920, ScrH() * size_y/1080 )
        d_combo:SetText("")
        d_combo.value_name = start_value_name
        d_combo.real_value = start_value
        d_combo.values_tbl = {}
        d_combo.comboboxopen = false
        d_combo.panel_col = Color( 15,15,15,255)

        function d_combo:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, self.panel_col )
            D_DTrigs_DrawFit( self.value_name, "TargetID", w * 0.5, h * 0.25, ( txt_col or Color( 10, 240, 10, 255 ) ), TEXT_ALIGN_CENTER, w * 0.82 )
            if ( self.comboboxopen ) then
                draw.DrawText( "^", "TargetID", w * 0.95, h * 0.25, ( txt_col or Color( 10, 240, 10, 255 ) ), TEXT_ALIGN_CENTER )
            else
                draw.DrawText( "v", "TargetID", w * 0.95, h * 0.25, ( txt_col or Color( 10, 240, 10, 255 ) ), TEXT_ALIGN_CENTER )
            end
        end

        function d_combo:D_GetRealValue()
            return self.real_value
        end

        function d_combo:D_GetNameValue()
            return self.value_name
        end

        function d_combo:D_SetPanelColor(col)
            self.panel_col = col
        end

        function d_combo:D_AddChoice( value_name, value_real, tooltip )
            self.values_tbl[#self.values_tbl + 1] = { name = value_name, value = value_real, value_tip = (tooltip or "") }
        end

        function d_combo:D_OnChoiceSelected( choice_name, choice_value )
        end

        function d_combo:D_IsOpen()
            return self.comboboxopen
        end

        function d_combo:D_ClearChoices()
            self.values_tbl = {}
        end

        function d_combo:DoClick()
            D_DTrig_GenerateGridComboBoX(self, self.values_tbl, x_maxelements, grid_box_settings)
        end

        return d_combo

    end


    D_DTrigs_GridComboBoxPanel = nil

    function D_DTrig_GenerateGridComboBoX( d_combobox, choices_tbl, x_maxelements, grid_box_settings)

        if ( !IsValid(d_combobox) or #choices_tbl <= 0) then
            return
        end

        if ( IsValid(D_DTrigs_GridComboBoxPanel) ) then
            if ( D_Dtrigs_LastComboClicked == d_combobox ) then
                D_DTrigs_GridComboBoxPanel:Remove()
                D_Dtrigs_LastComboClicked = nil
                d_combobox.comboboxopen = false
                return
            end

            D_DTrigs_GridComboBoxPanel:Remove()
        end

        d_combobox.comboboxopen = true

        D_Dtrigs_LastComboClicked = d_combobox

        local real_x,real_y = d_combobox:GetParent():LocalToScreen( d_combobox:GetX(), d_combobox:GetY() )

        local started_height = real_y

        local x_size = d_combobox:GetWide() 

        D_DTrigs_GridComboBoxPanel = vgui.Create( "EditablePanel" )
        D_DTrigs_GridComboBoxPanel:SetSize( ScrW() * ( grid_box_settings.x_size or x_size)/1920, ScrH() * ( grid_box_settings.y_size or 175 )/1080 )
        D_DTrigs_GridComboBoxPanel:SetPos( real_x - (ScrW() * ( grid_box_settings.left_pos or 0) /1920), real_y + d_combobox:GetTall()  )
        D_DTrigs_GridComboBoxPanel:SetDrawOnTop(true)
        D_DTrigs_GridComboBoxPanel:MakePopup()

        function D_DTrigs_GridComboBoxPanel:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( panel_col or Color( 25, 25, 25, 255) ) )

            if ( !IsValid(d_combobox) ) then
                self:Remove()
                return
            end

            local real_x,real_y = d_combobox:GetParent():LocalToScreen( d_combobox:GetX(), d_combobox:GetY() )

            if ( real_y != started_height ) then
                self:Remove()
            end

        end

        function D_DTrigs_GridComboBoxPanel:OnRemove()
            if ( IsValid(d_combobox) ) then
                d_combobox.comboboxopen = false
            end
        end

        local scroll = vgui.Create("DScrollPanel", D_DTrigs_GridComboBoxPanel )
        scroll:Dock(FILL)

        local choices_scroll = scroll:GetVBar()
        function choices_scroll:Paint(w, h)
            surface.SetDrawColor(0, 0, 0, 30)
            surface.DrawRect(0, 0, w, h)
        end
        function choices_scroll.btnUp:Paint(w, h)
            surface.SetDrawColor(70, 20, 50)
            surface.DrawRect(0, 0, w, h)
        end
        function choices_scroll.btnDown:Paint(w, h)
            surface.SetDrawColor(70, 20, 20)
            surface.DrawRect(0, 0, w, h)
        end
        function choices_scroll.btnGrip:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(10, 150, 10))
        end

        --search bar

        local last_search = ""

        if ( grid_box_settings.use_Searchbar == true ) then

            local background_txt = vgui.Create("DPanel", scroll )
            background_txt:SetSize( D_DTrigs_GridComboBoxPanel:GetWide() - 40, ScrH() * 40/1080)
            background_txt:SetPos( ScrW() * 10/1920, ScrH() * 10/1080 )
        
            function background_txt:Paint(w,h)
                draw.RoundedBox( 4, 0, 0, w, h, Color( 20, 20, 20, 255) )
                if ( last_search == "" ) then
                    draw.DrawText( D_DTrigs_T("Нажмите для поиска.."), "ChatFont", 10, h * 0.25, Color( 225, 255, 20, 50 ), TEXT_ALIGN_LEFT )
                end
            end
        
            --the text to apply
            local TextInfo_Text = vgui.Create( "DTextEntry", background_txt ) 
            TextInfo_Text:DockMargin(5,5,5,5)
            TextInfo_Text:Dock( FILL )
            TextInfo_Text:SetMultiline(false)
            TextInfo_Text:SetUpdateOnType(true)
        
            TextInfo_Text:SetFont( "ChatFont")
            TextInfo_Text:SetValue("")
        
            TextInfo_Text:SetTextColor(Color(20, 240, 200) )
        
            TextInfo_Text:SetCursorColor(Color(205,0,0,255))
            
        
            TextInfo_Text:SetPaintBackground(false)
        
            function TextInfo_Text:OnValueChange(txt)
                last_search = string.Trim(D_DTrigs_UTF8Lower(txt))
                D_DTrigs_GridComboBoxPanel:DrawChoices()
            end        

        end

        --Choices rendering part

        local drawn_panels = {}

        function D_DTrigs_GridComboBoxPanel:DrawChoices()
            for k, v in ipairs( drawn_panels ) do
                if ( IsValid(v) ) then
                    v:Remove()
                end
            end

            drawn_panels = {}

            local x,y = 1,1

            local cellsize_x = d_combobox:GetWide() + 10
            local cellsize_y = 60
    
            local x_origin = 10
            local y_origin = 10

            if ( grid_box_settings.use_Searchbar == true ) then
                y_origin = 60
            end
    
            for _, choices in ipairs( choices_tbl ) do
    
                if ( dragonred_filtersearch( last_search, D_DTrigs_UTF8Lower(D_DTrigs_L(choices.name)).." "..D_DTrigs_UTF8Lower(choices.name) ) == false ) then
                    continue
                end

                if ( x > x_maxelements ) then
                    x = 1
                    y = y + 1
                end
    
    
                local choice_but = vgui.Create("DButton", scroll )
                choice_but:SetPos( ScrW() * ( (x - 1) * cellsize_x + x_origin )/1920, ScrH() * ( (y - 1) * cellsize_y + y_origin )/1080 )
                choice_but:SetText("")
                choice_but:SetWide( ScrW() * d_combobox:GetWide()/1920 )
                choice_but:SetHeight( ScrH() * 50/1080 )
    
                function choice_but:Paint(w,h)
    
                    local col = Color( 10, 240, 10, 255 )
    
                    if ( d_combobox.value_name == choices.name ) then
                        col = Color( 10, 10, 240, 255 )
                    end
    
                    draw.RoundedBox( 4, 0, 0, w, h, ( panel_col or Color( 5, 5, 5, 255) ) )
                    D_DTrigs_DrawFit( choices.name, "ChatFont", w * 0.5, h * 0.25, col, TEXT_ALIGN_CENTER, w - 8 )
                    if ( self:IsHovered() && choices.value_tip != "" ) then
                        D_DTrigs_ToolTip( self, "", choices.value_tip, Color( 240, 20, 20 ), nil, nil, nil, 230 )
                    end
                end
    
                function choice_but:DoClick()
                    if ( IsValid(d_combobox) ) then
                        d_combobox.value_name = choices.name
                        d_combobox.real_value = choices.value
                        d_combobox:D_OnChoiceSelected( choices.name, choices.value )
                    end
                    D_DTrigs_GridComboBoxPanel:Remove()
                end
    
                x = x + 1

                drawn_panels[#drawn_panels + 1] = choice_but
    
            end
    

        end

        D_DTrigs_GridComboBoxPanel:DrawChoices()

    end



    --My Custom Checkbox
    function D_Dtrigs_CustomCheckBox( parent, start_value, text_desc, pos_x, pos_y, size_x, size_y, txt_col )

        local d_checkbasepanel = vgui.Create("EditablePanel", parent )
        d_checkbasepanel:SetPos( ScrW() * pos_x/1920, ScrH() * pos_y/1080 )
        d_checkbasepanel:SetSize( ScrW() * size_x/1920, ScrH() * size_y/1080 )
        d_checkbasepanel:SetText("")
        d_checkbasepanel.real_value = (start_value or false)

        function d_checkbasepanel:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, Color( 5, 5, 5, 255) )
            D_DTrigs_DrawFit( text_desc, "TargetID", w * 0.05, h * 0.3, ( txt_col or Color( 10, 240, 10, 255 ) ), TEXT_ALIGN_LEFT, w * 0.95 - 60 )
        end

        function d_checkbasepanel:D_GetRealValue()
            return self.real_value
        end

        local d_checkbutton = vgui.Create("DButton", d_checkbasepanel )
        d_checkbutton:SetText("")
        d_checkbutton:SetPos( d_checkbasepanel:GetWide() - 50, ScrH() * 10/1080 )
        d_checkbutton:SetSize( ScrW() * 30/1920, d_checkbasepanel:GetTall() - 15 )

        function d_checkbutton:Paint(w,h)

            draw.RoundedBox( 4, 0, 0, w, h, Color( 25, 25, 25, 255) )

            if ( d_checkbasepanel.real_value == true ) then
                draw.DrawText( "X", "CreditsText", w * 0.5, h * 0.15, ( txt_col or Color( 10, 240, 10, 255 ) ), TEXT_ALIGN_CENTER )
            end

        end

        function d_checkbasepanel:D_OnValChanged(val)
        end

        function d_checkbutton:DoClick()
            d_checkbasepanel.real_value = !d_checkbasepanel.real_value

            d_checkbasepanel:D_OnValChanged(d_checkbasepanel.real_value)
        end


        function d_checkbasepanel:D_GetButtonPanel()
            return d_checkbutton
        end

        return d_checkbasepanel

    end


    --My 'Custom' numeric Slider
    function D_Dtrigs_CustomNumSlider( parent, lbl_txt, start_value, min_value, max_value, decimals, pos_x, pos_y, size_x, size_y, txt_col )

        local d_numslidepan = vgui.Create("EditablePanel", parent )
        d_numslidepan:SetPos( ScrW() * pos_x/1920, ScrH() * pos_y/1080 )
        d_numslidepan:SetSize( ScrW() * size_x/1920, ScrH() * size_y/1080 )
        d_numslidepan:SetText("")

        local slidernumeric = vgui.Create( "DNumSlider", d_numslidepan )
        slidernumeric:Dock( FILL )
        slidernumeric:SetText( lbl_txt or D_DTrigs_T("Значение: ") )	
        slidernumeric:SetMin( min_value )				 	
        slidernumeric:SetMax( max_value )	
        slidernumeric:SetValue(start_value)			
        slidernumeric:SetDecimals( decimals )

        function d_numslidepan:D_GetRealValue()
            return slidernumeric:GetValue()
        end

        function d_numslidepan:D_GetRoundedValue()
            return math.Round(slidernumeric:GetValue())
        end

        function d_numslidepan:D_GetNumSlider()
            return slidernumeric
        end

        return d_numslidepan

    end

    --My 'Custom' Textbox 

    function D_Dtrigs_CustomTxtBox( parent, start_value, pos_x, pos_y, size_x, size_y, place_holder, font, txt_col, background_col )

        local d_txtbackground = vgui.Create("EditablePanel", parent )
        d_txtbackground:SetPos( ScrW() * pos_x/1920, ScrH() * pos_y/1080 )
        d_txtbackground:SetSize( ScrW() * size_x/1920, ScrH() * size_y/1080 )
        d_txtbackground:SetText("")
        function d_txtbackground:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( background_col or Color( 5, 5, 5, 255) ) )
        end

        local d_txtpan = vgui.Create("DTextEntry", d_txtbackground )
        d_txtpan:Dock(FILL)
        d_txtpan:SetFont( font or "TargetID" )
        d_txtpan:SetTextColor( txt_col or Color( 20, 230, 20 ))
        d_txtpan:SetValue(start_value)
        d_txtpan:SetPlaceholderText( place_holder or "" )
        d_txtpan:SetPaintBackground( false )

        function d_txtbackground:D_SetText(val)
            d_txtpan:SetValue(val)
        end

        function d_txtbackground:D_GetText()
            return d_txtpan:GetValue()
        end

        function d_txtbackground:D_GetTxtBox()
            return d_txtpan
        end

        return d_txtbackground

    end

    --my  Numeric Raiser panel ( panel with - text_entry + layout)

    function D_Dtrig_NumericRaiser( parent, start_value, pos_x, pos_y, size_x, size_y, background_col)

        local d_numericraiser = vgui.Create("EditablePanel", parent )
        d_numericraiser:SetPos( ScrW() * pos_x/1920, ScrH() * pos_y/1080 )
        d_numericraiser:SetSize( ScrW() * size_x/1920, ScrH() * size_y/1080 )
        d_numericraiser:SetText("")
        function d_numericraiser:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( background_col or Color( 5, 5, 5, 255) ) )
        end

        function d_numericraiser:D_OnValChanged(val)
        end

        local minus_button = vgui.Create( "DButton", d_numericraiser )
        minus_button:DockMargin(5,5,5,5)
        minus_button:Dock( LEFT )
        minus_button:SetText("")
        function minus_button:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( background_col or Color( 5, 5, 5, 255) ) )
            draw.DrawText( "-", "ChatFont", w * 0.5, h * 0.25, Color( 230, 20, 20 ), TEXT_ALIGN_CENTER )
        end

        local add_button = vgui.Create( "DButton", d_numericraiser )
        add_button:DockMargin(5,5,5,5)
        add_button:Dock( RIGHT )
        add_button:SetText("")
        function add_button:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( background_col or Color( 5, 5, 5, 255) ) )
            draw.DrawText( "+", "ChatFont", w * 0.5, h * 0.25, Color( 20, 230, 20), TEXT_ALIGN_CENTER )
        end

        local txt_Entry = vgui.Create( "DTextEntry", d_numericraiser ) 
        txt_Entry:DockMargin(5,5,5,5)
        txt_Entry:Dock( FILL )
        txt_Entry:SetMultiline(false)
        txt_Entry:SetUpdateOnType(true)
        txt_Entry:SetNumeric(true)
    
        txt_Entry:SetFont("TargetID")
        txt_Entry:SetValue(start_value)
    
        --txt_Entry:SetTextColor(Color(255,0,0,255))
    
        txt_Entry:SetCursorColor(Color(205,0,0,255))
    
        txt_Entry:SetPaintBackground(true)
    
        function txt_Entry:OnValueChange(txt)
            d_numericraiser:D_OnValChanged(tonumber(txt))
        end

        function d_numericraiser:D_SetTXTVal(txt)
            txt_Entry:SetValue(txt)
        end

        function d_numericraiser:D_GetTextEntry()
            return txt_Entry
        end

        function d_numericraiser:D_PlusClick()
        end

        function d_numericraiser:D_MinusClick()
        end

        function minus_button:DoClick()
            d_numericraiser:D_MinusClick()
        end

        function add_button:DoClick()
            d_numericraiser:D_PlusClick()
        end

        return d_numericraiser

    end



    --my 'Custom' Color mixer

    function D_Dtrigs_CustomColMixer( parent, start_col, pos_x, pos_y, size_x, size_y )

        local d_colmixpanel = vgui.Create("EditablePanel", parent )
        d_colmixpanel:SetPos( ScrW() * pos_x/1920, ScrH() * pos_y/1080 )
        d_colmixpanel:SetSize( ScrW() * size_x/1920, ScrH() * size_y/1080 )
        d_colmixpanel:SetText("")
        function d_colmixpanel:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( background_col or Color( 5, 5, 5, 255) ) )
        end

        
        local d_colmix = vgui.Create("DColorMixer", d_colmixpanel)
        d_colmix:Dock(FILL)							
        d_colmix:SetAlphaBar(false) 	
        d_colmix:SetWangs(true) 		
        d_colmix:SetPalette(true)  			
        d_colmix:SetColor(start_col) 	

        function d_colmixpanel:D_ColorChanged(col)

        end

        function d_colmix:ValueChanged(col)

            d_colmixpanel:D_ColorChanged(col)

        end

        return d_colmixpanel
        

    end


    --custom sound file selector

    local function name_Without_snd( name )

        local rslt = ""

        if ( #name <= 6 ) then
            return rslt
        end

        for i = 7, #name do
            rslt = rslt..""..name[i]
        end

        return rslt

    end

    local function get_sndfolder( snd_file )

        local rslt = ""

        for i = 1, #snd_file do

            if ( snd_file[i] == "/" ) then
                break
            end

            rslt = rslt..""..snd_file[i]

        end

        return rslt

    end

    function D_DTrigs_SoundFileSelector( parent, start_file, cmd_tbl, pos_x, pos_y, size_x, size_y, no_double_click )

        no_double_click =  no_double_click or false
        size_y = size_y or 300

        if ( size_y < 250 ) then
            size_y = 400
        end

        local d_sndpanelmain = vgui.Create("EditablePanel", parent )
        d_sndpanelmain:SetPos( ScrW() * pos_x/1920, ScrH() * pos_y/1080 )
        d_sndpanelmain:SetSize( ScrW() * size_x/1920, ScrH() * size_y/1080 )
        d_sndpanelmain:SetText("")
        function d_sndpanelmain:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( background_col or Color( 5, 5, 5, 255) ) )
        end

        function d_sndpanelmain:D_OnSoundSelected(file_name)
        end

        -- Create a file browser inside the frame
        local snd_browser = vgui.Create( "DFileBrowser", d_sndpanelmain )

        snd_browser:SetFileTypes("*.wav *.mp3 *.ogg")
        snd_browser:SetPath("GAME")
        snd_browser:SetBaseFolder( "sound" )  
        snd_browser:SetOpen( true ) 

        snd_browser:SetCurrentFolder( get_sndfolder(start_file))

        snd_browser:DockMargin(5,5,5,5)
        snd_browser:Dock(FILL)
        snd_browser.snd_cs = nil

        function snd_browser:OnSelect(file_path)

            local cor_path = name_Without_snd(file_path) 

            d_sndpanelmain:D_OnSoundSelected(cor_path)
            
        end

        function d_sndpanelmain:D_TestSound(file_name, pitch, vol )

            if ( snd_browser.snd_cs != nil ) then
                snd_browser.snd_cs:Stop()
            end

            snd_browser.snd_cs = CreateSound(LocalPlayer(), file_name) 

            snd_browser.snd_cs:PlayEx( vol, pitch )

        end

        function snd_browser:OnDoubleClick(path)
            if ( no_double_click == true ) then
                return
            end
            d_sndpanelmain:D_TestSound(cmd_tbl.Sound_File, cmd_tbl.Snd_Pitch, cmd_tbl.Snd_Vol )
        end

        function d_sndpanelmain:D_UpdatePitch(pitch)

            if ( snd_browser.snd_cs == nil ) then
                return
            end

            snd_browser.snd_cs:ChangePitch(pitch)

        end

        function d_sndpanelmain:D_UpdateVolume(vol)
            if ( snd_browser.snd_cs == nil ) then
                return
            end

            snd_browser.snd_cs:ChangeVolume(vol)

        end

        function d_sndpanelmain:D_StopSound()
            if ( snd_browser.snd_cs == nil ) then
                return
            end

            snd_browser.snd_cs:Stop()

        end

        function d_sndpanelmain:OnRemove()
            if ( snd_browser.snd_cs != nil ) then
                snd_browser.snd_cs:Stop()
            end

        end

        return d_sndpanelmain

    end


    --My Custom material Picker

    function D_DTrigs_MaterialPicker( parent, start_material, pos_x, pos_y, size_x, size_y )

        local d_matpicker = vgui.Create("EditablePanel", parent )
        d_matpicker:SetPos( ScrW() * pos_x/1920, ScrH() * pos_y/1080 )
        d_matpicker:SetSize( ScrW() * size_x/1920, ScrH() * size_y/1080 )
        d_matpicker:SetText("")
        function d_matpicker:Paint(w,h)
            draw.RoundedBox( 4, 0, 0, w, h, ( background_col or Color( 5, 5, 5, 255) ) )
        end

        d_matpicker.selected_material = start_material

        function d_matpicker:D_OnMaterialSelected(mat_name)
        end

        local mat_scroll = vgui.Create("DScrollPanel", d_matpicker)
        mat_scroll:Dock(FILL)

        local mat_pickerscroll = mat_scroll:GetVBar()
        function mat_pickerscroll:Paint(w, h)
            surface.SetDrawColor(0, 0, 0, 30)
            surface.DrawRect(0, 0, w, h)
        end
        function mat_pickerscroll.btnUp:Paint(w, h)
            surface.SetDrawColor(70, 20, 50)
            surface.DrawRect(0, 0, w, h)
        end
        function mat_pickerscroll.btnDown:Paint(w, h)
            surface.SetDrawColor(70, 20, 20)
            surface.DrawRect(0, 0, w, h)
        end
        function mat_pickerscroll.btnGrip:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(10, 150, 10))
        end


        local x,y = 0,0

        local x_origin = 5
        local y_origin = 5

        local cellsize_x = 140
        local cellsize_y = 140

        local size_x_reduc = 10
        local size_y_reduc = 10

        local mats = list.Get("OverrideMaterials")

        if ( GetConVar("dragon_dynamictriggers_useservertables"):GetInt() >= 1) then
            mats = D_DTrigs_ServerMaterials
        end

        for _, mat in ipairs( mats ) do

            if ( x > 4 ) then
                x = 0
                y = y + 1
            end

            local texture_mat = Material( mat )

            local mat_button = vgui.Create("DButton", mat_scroll )

            mat_button:SetPos( ScrW() * ( x * cellsize_x + x_origin )/1920, ScrH() * ( y * cellsize_y + y_origin )/1080 )
            mat_button:SetSize( ScrW() * (cellsize_x - size_x_reduc )/1920, ScrH() * (cellsize_y - size_y_reduc )/1080 )

            mat_button:SetText("")

            function mat_button:Paint(w,h)

                local select_col = Color( 5, 5, 5, 255) 
                if ( d_matpicker.selected_material == mat ) then
                    select_col = Color( 5, 200, 170, 255 * ( 1 - 0.95 * math.sin( 6 * CurTime() ) ) )
                end

                draw.RoundedBox( 4, 0, 0, w, h, select_col )

                surface.SetDrawColor( 255, 255, 255, 255 ) 
                surface.SetMaterial( texture_mat ) 
                surface.DrawTexturedRect( 5, 5, w - 10, h - 10 ) 

                if ( self:IsHovered() ) then
                    D_DTrigs_ToolTip( self, "", mat, Color(255, 0, 0), Color(255,0,0), false, nil, 190 )
                end

            end

            function mat_button:DoClick()

                d_matpicker.selected_material = mat

                d_matpicker:D_OnMaterialSelected(mat)

            end

            x = x + 1

        end

        return d_matpicker

    end

    --My Custom Tooltip ( use on hover)

    D_DTrigs_CustomToolTipPanel = nil

    function D_DTrigs_ToolTip( panel, title, desc, desc_col, title_col, draw_to_right, extra_right_pos, custom_alpha )

        if ( IsValid(D_DTrigs_CustomToolTipPanel) ) then 
            return 
        end

        if ( GetConVar("dragon_dynamictriggers_tooltip_enabled"):GetInt() <= 0 ) then
            return
        end

        draw_to_right = draw_to_right or false
        extra_right_pos = extra_right_pos or 5

        custom_alpha = custom_alpha or 255

        if ( GetConVar("dragon_dynamictriggers_tooltip_backgroundalpha"):GetInt() < custom_alpha ) then
            custom_alpha = GetConVar("dragon_dynamictriggers_tooltip_backgroundalpha"):GetInt()
        end

        if ( GetConVar("dragon_dynamictriggers_tooltip_allowrightside"):GetInt() <= 0 ) then
            draw_to_right = false
        end

        D_DTrigs_CustomToolTipPanel = vgui.Create("DPanel")

        local d_tooltip = D_DTrigs_CustomToolTipPanel

        title = D_DTrigs_L( title )
        desc = D_DTrigs_L( desc or "" )

        --Only the first guess of the size, counted in letters and not bytes ( a Cyrillic letter is 2 bytes ).
        --The real height is set at the bottom of this function, from the height the text really takes
        local siz_div = math.Clamp( math.ceil( ( utf8.len(desc) or #desc ) / 45), 1, 9999 )

        d_tooltip:SetSize( ScrW() * 450/1920, ScrH() * (( 55 * siz_div ) - ( 25 * (siz_div - 1)))/1080 )

        if ( draw_to_right == false ) then

            local x_pos = math.Clamp( gui.MouseX() - ( d_tooltip:GetWide()/2), 0, ScrW() - ( d_tooltip:GetWide()) )
            local y_pos = math.Clamp( gui.MouseY() - ( d_tooltip:GetTall() ) - 15, 0, ScrH() - ( d_tooltip:GetTall()) )

            d_tooltip:SetPos(x_pos,y_pos)

        else

            local screen_x, screen_y = panel:GetParent():LocalToScreen( panel:GetX(),panel:GetY() )

            local x_pos = math.Clamp( (screen_x + panel:GetWide()) + extra_right_pos , 0, ScrW() - ( d_tooltip:GetWide()) )
            local y_pos = math.Clamp( ( screen_y + panel:GetTall()) - ( d_tooltip:GetTall()/2), 0, ScrH() - ( d_tooltip:GetTall()) )

            d_tooltip:SetPos(x_pos,y_pos)

        end

        
        d_tooltip:SetDrawOnTop(true)

        function D_DTrigs_CustomToolTipPanel:Paint(w,h)
            surface.SetDrawColor(15,15,15,custom_alpha)
            surface.DrawRect(0, 0, w, h)

            draw.DrawText( title or D_DTrigs_T("Подсказка"), "DTrigs_TipTitle", w * 0.5, h * 0.05, (title_col or Color(20,240,20,255) ), TEXT_ALIGN_CENTER )

            if ( !IsValid(panel) or panel:IsHovered() == false ) then
                self:Remove()
                return
            end

            if ( draw_to_right == false ) then

                local x_pos_a = math.Clamp( gui.MouseX() - ( self:GetWide() / 2), 0, ScrW() - ( self:GetWide()) )
                local y_pos_a = math.Clamp( gui.MouseY() - ( self:GetTall()  ) - 15, 0, ScrH() - ( self:GetTall()) )
        
                self:SetPos( x_pos_a, y_pos_a)

            
            else

                local screen_x, screen_y = panel:GetParent():LocalToScreen( panel:GetX(),panel:GetY() )

                local x_pos = math.Clamp( (screen_x + panel:GetWide()) + extra_right_pos , 0, ScrW() - ( self:GetWide()) )
                local y_pos = math.Clamp( ( screen_y + panel:GetTall()) - ( self:GetTall()/2), 0, ScrH() - ( self:GetTall()) )

                self:SetPos(x_pos,y_pos)

            end

        end

        local d_desc = vgui.Create( "DLabel", d_tooltip )
        d_desc:SetPos( ScrW() * 20/1920, ScrH() * 25/1080 )
        if ( title == "" ) then
            d_desc:SetPos( ScrW() * 20/1920, ScrH() * 15/1080 )
        end
        d_desc:SetFont("TargetIDSmall")
        d_desc:SetText(desc)
        d_desc:SetTextColor( desc_col or Color(20, 230, 20, 255))
        d_desc:SetWrap(true)
        d_desc:SetSize( ScrW() * 430/1920, ScrH() * ( 30 * siz_div )/1080 )

        --The tool tip is exactly as tall as its text, no empty space under it and nothing cut off
        d_desc:SetAutoStretchVertical(true)

        local desc_x, desc_y = d_desc:GetPos()

        function d_desc:OnSizeChanged( new_w, new_h )

            if ( IsValid(d_tooltip) ) then
                d_tooltip:SetTall( desc_y + new_h + math.ceil( ScrH() * 10/1080 ) )
            end

        end


    end

end