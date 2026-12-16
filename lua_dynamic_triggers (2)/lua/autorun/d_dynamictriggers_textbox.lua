
local function d_coroutine_continue( co, delay )

    timer.Simple( delay, function()

        coroutine.resume(co)

    end)

end

--To prevent player walking while textbox is open with the block player movement option

hook.Add( "SetupMove", "DRAGON_DTRIGS_FreezeTextBoxMovement", function( ply, mv, cmd )

    if ( ply:GetNWBool("DRAGON_DTRIGTXTBOX_FREEZE") == false ) then return end

    mv:SetMaxClientSpeed(1)


end)

--Networked Messages

-- I will just re-use the script i made for the undertale textbox addon, no point in making everything from scratch again since the script is mine after all

if SERVER then 

    util.AddNetworkString( "D_DTRIG_TXTBOX_NotifyToPlayers_SV")
    util.AddNetworkString( "D_DTRIG_TXTBOX_NotifyToPlayers_CL")

    --For the notification txt-command
    net.Receive( "D_DTRIG_TXTBOX_NotifyToPlayers_SV", function( len, ply )

        local message = net.ReadString()

        --The player is the one who sent the message, never the entity the client wrote
        if ( !IsValid(ply) ) then return end

        net.Start( "D_DTRIG_TXTBOX_NotifyToPlayers_CL" )
        net.WriteString( ply:Nick().." "..message)
        net.Send( player.GetAll() )
    
    end)

    --Opens the dialogue box from server side with a network mes, sends txt_info class, trigger ent and choice variable for yielding choices commands
    util.AddNetworkString( "D_DTrig_OpenDialogueBox_SV" )

    util.AddNetworkString( "D_DTRIG_TXTBOX_Toggle_Movement")

    net.Receive("D_DTRIG_TXTBOX_Toggle_Movement", function( len, ply )
    
        --Only the sender can be frozen by their own text box, the entity the client wrote is ignored
        net.ReadEntity()
        local freeze = net.ReadBool()

        if ( !IsValid(ply) ) then return end

        ply:SetNWBool( "DRAGON_DTRIGTXTBOX_FREEZE", freeze )

    end)

    --To call the server hook when needed
    util.AddNetworkString( "D_DTrig_Callclosedtextbox_SV" )


    net.Receive("D_DTrig_Callclosedtextbox_SV", function()
    
        local command_index = net.ReadInt(32)

        hook.Run( "Dragon_TextBoxClosed_Sv", command_index)
    
    end)

    --The hook that will be used by the commands to update the table of players who have the textbox opened
    --we'll add a hook based on the static variable D_DTRIG_DialoguesCreatedGlobally as the unique identifier

    hook.Add( "Dragon_TextBoxClosed_Sv", "D_DTRIG_MainTextBoxClosedSv", function( command_index )
    
    end)


    --This is what will take care of the yieldind for the dialogue choices box, since it's meant for 1 player only
    util.AddNetworkString( "D_Dtrig_TXTBox_SendChoiceMadeToSv" )

    net.Receive( "D_Dtrig_TXTBox_SendChoiceMadeToSv", function()
    
        local branch_result = net.ReadString()
        local command_index = net.ReadInt(32)

        hook.Run( "Dragon_TextBoxChoiceMade_SV", branch_result, command_index)
    
    end)

    hook.Add( "Dragon_TextBoxChoiceMade_SV", "D_DTRIG_MainOnChoiceMadeHookSV", function( choice_made_name, command_index )
    
    end)


end

--TextBox Contents functions and system
if CLIENT then

    --Fonts made with the extended character set, they always have the Cyrillic alphabet ( and the rest of the non-English letters )
    surface.CreateFont( "DTrigs_Roboto_24", { font = "Roboto", size = 24, weight = 500, antialias = true, extended = true } )
    surface.CreateFont( "DTrigs_Roboto_Bold_26", { font = "Roboto", size = 26, weight = 800, antialias = true, extended = true } )
    surface.CreateFont( "DTrigs_Roboto_34", { font = "Roboto", size = 34, weight = 500, antialias = true, extended = true } )

    D_DTrigs_TXT_ToReadTbl = {}

    net.Receive("D_DTrig_OpenDialogueBox_SV", function()

        local txt_info = net.ReadTable()
        local trigger_ent = net.ReadEntity()
        local choice_var = net.ReadInt(32)

        if ( txt_info.Over_Write_TextBoxes == true ) then
            D_DTrigs_TXT_ToReadTbl = {}
            D_DTrigs_TXT_ToReadTbl[1] = { txt_info = txt_info, trigger_ent = trigger_ent, choice_var = choice_var }
            D_DTrig_TXTBOX_OpenTextBox(txt_info,trigger_ent,choice_var, false)
            return
        end

        if ( #D_DTrigs_TXT_ToReadTbl > 0 ) then
            D_DTrigs_TXT_ToReadTbl[#D_DTrigs_TXT_ToReadTbl + 1] = { txt_info = txt_info, trigger_ent = trigger_ent, choice_var = choice_var }
            return
        end

        D_DTrigs_TXT_ToReadTbl[1] = { txt_info = txt_info, trigger_ent = trigger_ent, choice_var = choice_var }

        D_DTrig_TXTBOX_OpenTextBox(txt_info,trigger_ent,choice_var, false)

    end)

    net.Receive( "D_DTRIG_TXTBOX_NotifyToPlayers_CL", function()

        local message = net.ReadString()

        chat.AddText( Color( 235, 255, 0 ), message )
    
    end)

    --Similiar to my original addon this was meant for
    --Table Format = 
    /*{ Txt = "Sample Text", Type_Speed = 0.05, Starter_Type_Speed = 0.05, 
    Play_Typing_Sounds = false, Txt_Font = "TargetID", Starter_Color = Color( 255, 255, 255 ), Allow_Player_To_Move = false
    Choices = {} ( Choices[1] = { Text = "choice1", BranchResult = "Main" } ) } 
    */

    D_DTrigTXTBox_PressEnter = false
    D_DTrigTXTBox_PauseTexting = false
    D_DTrigTXTBox_PressEnterToClose = false

    D_DTrigTXTBox_Frame = {}
    D_DTrigTXTBox_Frame.Main = nil
    D_DTrigTXTBox_Frame.RText = nil

    D_DTrigTXTBox_ChoicesBox = nil

    --Current letter being typed, delay of typing in curtime

    D_DTrigTXTBox_Typewriter_LetterIndex = 1
    D_DTrigTXTBox_Typewriter_TypeCur = 0

    D_DTrigTXTBox_Typewriter_BannedIndexes = {}

    D_DTrigTXTBox_PreviousCMDIndex = 0

    function D_DTrig_TXTBox_IsIndexBanned(index)

        for _, ind in ipairs( D_DTrigTXTBox_Typewriter_BannedIndexes ) do

            if ( ind == index ) then

                return true
            end
        end

        return false

    end

    --Functions for strings


    --Searches through a text and then returns the text between those letters, the index of the first letter and the index of the second

    local function D_TextFind( txt, start_index, first_letter, second_letter )

        local i_fletter = nil
        local i_sletter = nil

        local txt_rslt = ""

        if ( txt[start_index + 2] != "[" ) then
            return nil
        end

        for i = start_index, #txt do

            if ( txt[i] == first_letter ) then

                i_fletter = i

                --Start a second loop from after the found letter, then break once it finds the second letter
                for x = i + 1, #txt do 

                    if ( txt[x] == second_letter ) then
                        i_sletter = x
                        
                        break   
                    end

                    txt_rslt = txt_rslt..""..txt[x]

                end
                break
            end

        end
        
        return txt_rslt, i_fletter, i_sletter
    end

    --Function to return the color table for /c[] function

    local function D_ReturnColor( txt )

        local tbl_ = {}

        tbl_[1] = 255
        tbl_[2] = 255
        tbl_[3] = 255

        local times_splitted = 0
        local add_tbl_index = 1
        local txt_acumulated = ""

        --go over the text limit so we can find the closure to the colors
        for i = 1, #txt + 1 do

            if ( txt[i] == "," or i > #txt ) then
                tbl_[add_tbl_index] = tonumber(txt_acumulated)
                txt_acumulated = ""
                add_tbl_index = add_tbl_index + 1
                continue
            end

            txt_acumulated = txt_acumulated..""..txt[i]

        end

        return tbl_

    end

    --Below here is all the functions that players can do through the text making

    D_DTrigTXTBox_Dialogue_Functions = {}
    --Executes the Press-Enter to continue Behaviour
    D_DTrigTXTBox_Dialogue_Functions["!"] = { D_DTRIG_TXT_ACT = function(entity,txt_info,index, skipped, cmd_index)
        if ( skipped == false ) then
            D_DTrigTXTBox_PressEnter = true
        end

        D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = index + 1

    end}
    --Changes color of the following text
    D_DTrigTXTBox_Dialogue_Functions["c"] = { D_DTRIG_TXT_ACT = function(entity,txt_info, index, skipped, cmd_index)


        local col_txt, f_index, s_index = D_TextFind( txt_info.Txt, index, "[", "]" )

        if ( txt_info.Txt[index + 2] != "[" ) then
            D_DTrigTXTBox_Frame.RText:InsertColorChange( txt_info.Starter_Color.r, txt_info.Starter_Color.g, txt_info.Starter_Color.b, 255 )
            D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = index + 1
            return
        end

        if ( f_index == nil or s_index == nil ) then
            D_DTrigTXTBox_Frame.RText:InsertColorChange( txt_info.Starter_Color.r, txt_info.Starter_Color.g, txt_info.Starter_Color.b, 255 )
            D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = index + 1
            return
        end

        

        --Adds the c letter to forbidden txt too
        D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = index + 1

        --Add all letters to the forbidden letters txt
        for i = f_index, s_index do
            D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = i
        end

        local color = D_ReturnColor(col_txt)

        

        D_DTrigTXTBox_Frame.RText:InsertColorChange( color[1], color[2], color[3], 255 )

    end}
    --Changes the delay of the typing towards the next letters
    D_DTrigTXTBox_Dialogue_Functions["d"] = { D_DTRIG_TXT_ACT = function(entity,txt_info,index, skipped, cmd_index)
        
        local _delay, f_index, s_index = D_TextFind( txt_info.Txt, index, "[", "]")

        if ( f_index == nil ) then
            return
        end

        txt_info.Type_Speed = tonumber(_delay)

        --Adds the d to the banned indexes
        D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = D_DTrigTXTBox_Typewriter_LetterIndex + 1

        for i = f_index, s_index do
            D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = i
        end

    end}

    --Notifies with the player's name
    D_DTrigTXTBox_Dialogue_Functions["n"] = { D_DTRIG_TXT_ACT = function(entity,txt_info,index, skipped, cmd_index)

        local _message, f_index, s_index = D_TextFind( txt_info.Txt, index, "[", "]")

        if ( f_index == nil ) then
            return
        end

        D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = D_DTrigTXTBox_Typewriter_LetterIndex + 1

        for i = f_index, s_index do
            D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = i
        end

        net.Start( "D_DTRIG_TXTBOX_NotifyToPlayers_SV" )
        net.WriteString(_message)
        net.WriteEntity( LocalPlayer() )
        net.SendToServer()

    end}

    D_DTrigTXTBox_Dialogue_Functions["p"] = { D_DTRIG_TXT_ACT = function(entity,txt_info,index, skipped, cmd_index)

        if ( skipped == true ) then
            D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = D_DTrigTXTBox_Typewriter_LetterIndex + 1
            D_DTrigTXTBox_Frame.RText:AppendText( LocalPlayer():Name() )
            return
        end

        D_DTrigTXTBox_PauseTexting = true

        D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = D_DTrigTXTBox_Typewriter_LetterIndex + 1

        local co = coroutine.create( function( co )

            local i = 1
            local name = LocalPlayer():Name()
            local type_sounds = D_DTrig_TXTBOX_GetSoundTable()

            while( i <= #name ) do

                --Whole UTF-8 letters, a Cyrillic letter is 2 bytes
                local letter, letter_len = D_DTrigs_UTF8CharAt( name, i )

                D_DTrigTXTBox_Frame.RText:AppendText( letter )

                i = i + letter_len


                if ( txt_info.Play_Typing_Sounds ) then
                    surface.PlaySound(type_sounds[math.random(#type_sounds)])
                end

                if ( input.IsKeyDown( KEY_G ) && txt_info.Type_Speed > 0.04 && GetConVar( "dragon_dynamictriggers_textbox_allowquickread" ):GetInt() > 0  ) then 
                    coroutine.yield(d_coroutine_continue( co, 0.04 ))
                    continue
                end
                
                coroutine.yield(d_coroutine_continue( co, txt_info.Type_Speed ))
            end

            D_DTrigTXTBox_PauseTexting = false

            coroutine.yield()

        end)

        coroutine.resume( co, co )

    end}

    D_DTrigTXTBox_Dialogue_Functions["q"] = { D_DTRIG_TXT_ACT = function(entity,txt_info,index, skipped, cmd_index)
        D_DTrigTXTBox_PauseTexting = true
        timer.Simple( 0.05, function()
            if ( IsValid(D_DTrigTXTBox_Frame.Main )) then
                D_DTrig_TXTBOX_TextEndFunction(cmd_index)
            end

        end)
    end}

    D_DTrigTXTBox_Dialogue_Functions["w"] = { D_DTRIG_TXT_ACT = function(entity,txt_info,index, skipped, cmd_index)
        local _delay, f_index, s_index = D_TextFind( txt_info.Txt, index, "[", "]")

        if ( f_index == nil ) then
            return
        end


        D_DTrigTXTBox_Typewriter_TypeCur = CurTime() + _delay

        D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = D_DTrigTXTBox_Typewriter_LetterIndex + 1

        for i = f_index, s_index do
            D_DTrigTXTBox_Typewriter_BannedIndexes[#D_DTrigTXTBox_Typewriter_BannedIndexes + 1] = i
        end

    end}


    function D_DTrig_TXTBOX_IsLetterAFunction(l)

        for letter, funcs in pairs( D_DTrigTXTBox_Dialogue_Functions ) do
            if ( letter == string.lower(l) ) then

                return true
            end
        end

        return false

    end

    local D_KeysPressing = {}

    --My own function to detect if the key was pressed
    local function D_KeyPressed( key )

        if ( input.IsKeyDown(key) ) then

            if ( D_KeysPressing[key] != nil && D_KeysPressing[key] >= CurTime() ) then
                D_KeysPressing[key] = CurTime() + 0.1
                return false
            end

            D_KeysPressing[key] = CurTime() + 0.1

            return true
        end

        return false
    end

    --Command choice variable will be the index to pass to the serverside hook to update the table containing the players who have their textbox open for the 'Yield Until Closure' Option

    function D_DTrig_TXTBOX_OpenTextBox(txt_info, trigger_ent, command_choice_variable, came_from_testing)

        --Don't open if we don't have any dialogues, and also update the command_choice_variable if valid
        if ( txt_info == nil ) then

            --D_DTrig_TXTBox_CloseDialogue()

            return
        end

        if ( IsValid(D_DTrigTXTBox_Frame.Main) ) then

            D_DTrigTXTBox_Frame.Main:Remove()

            D_DTrig_TXTBOX_ResetVarsToDefault()

            net.Start("D_DTrig_Callclosedtextbox_SV")
            net.WriteInt(D_DTrigTXTBox_PreviousCMDIndex,32)
            net.SendToServer()

        end

        D_DTrigTXTBox_PreviousCMDIndex = command_choice_variable

        D_DTrigTXTBox_Frame.Main = vgui.Create("DFrame")
        D_DTrigTXTBox_Frame.Main:SetSize( ScrW() * 960/1920, ScrH() * 300/1080 )
        D_DTrigTXTBox_Frame.Main:Center()
        D_DTrigTXTBox_Frame.Main:SetY( ScrH() * 740/1080 )
        D_DTrigTXTBox_Frame.Main:MakePopup()
        D_DTrigTXTBox_Frame.Main:SetTitle("")
        D_DTrigTXTBox_Frame.Main:ShowCloseButton(false)
        D_DTrigTXTBox_Frame.Main:ParentToHUD()

        if ( txt_info.Allow_Player_To_Move == true ) then

            D_DTrigTXTBox_Frame.Main:SetKeyboardInputEnabled( false )
            D_DTrigTXTBox_Frame.Main:SetMouseInputEnabled(false)

        else

            net.Start("D_DTRIG_TXTBOX_Toggle_Movement")
            net.WriteEntity(LocalPlayer())
            net.WriteBool(true)
            net.SendToServer()

        end

        function D_DTrigTXTBox_Frame.Main:OnClose()

            table.remove( D_DTrigs_TXT_ToReadTbl, 1 )

            net.Start("D_DTrig_Callclosedtextbox_SV")
            net.WriteInt(command_choice_variable,32)
            net.SendToServer()

            if ( came_from_testing == true && IsValid(D_DTriggers_CommandEditorPanel) ) then
                D_DTriggers_CommandEditorPanel:SetVisible(true)
            end

            if ( txt_info != nil ) then
                txt_info.Type_Speed = txt_info.Starter_Type_Speed
            end

            net.Start("D_DTRIG_TXTBOX_Toggle_Movement")
            net.WriteEntity(LocalPlayer())
            net.WriteBool(false)
            net.SendToServer()

            if ( #D_DTrigs_TXT_ToReadTbl >= 1 ) then
                local t = D_DTrigs_TXT_ToReadTbl[1]
                D_DTrig_TXTBOX_OpenTextBox(t.txt_info, t.trigger_ent, t.choice_var, false )
            end

        end

        --Hold Q and Press space Labels
        local close_label = vgui.Create("DLabel")
        close_label:SetPos( ScrW() * 800/1920, ScrH() * 690/1080 )
        close_label:SetFont( "DermaLarge" )
        close_label:SetText( D_DTrigs_T("Удерживайте [G] для быстрого чтения"))
        close_label:SizeToContents()
        --Centered above the text box whatever the length of the text is
        close_label:SetX( ScrW() * 0.5 - close_label:GetWide() * 0.5 )

        function close_label:Think()

            if ( GetConVar( "dragon_dynamictriggers_textbox_allowquickread" ):GetInt() <= 0 ) then
                self:SetText("")
                return
            end

            local current_txtinfo = txt_info

            if ( current_txtinfo != nil ) then
                local txt = D_DTrigs_T("Удерживайте [G] для быстрого чтения")

                if ( input.IsKeyDown(KEY_G) or D_DTrigTXTBox_Typewriter_LetterIndex >= #current_txtinfo.Txt or D_DTrigTXTBox_PressEnter == true ) then
                    txt = ""
                end

                self:SetText(txt)
            end

            if ( !IsValid(D_DTrigTXTBox_Frame.Main) ) then
                self:Remove()
            end
        end

        local skip_label = vgui.Create("DLabel")
        skip_label:SetPos( ScrW() * 845/1920, ScrH() * 650/1080 )
        skip_label:SetFont( "DermaLarge" )
        skip_label:SetText( D_DTrigs_T("Нажмите [H], чтобы пропустить"))
        skip_label:SizeToContents()
        skip_label:SetX( ScrW() * 0.5 - skip_label:GetWide() * 0.5 )

        function skip_label:Think()

            if ( GetConVar( "dragon_dynamictriggers_textbox_allowskip" ):GetInt() <= 0 ) then
                self:SetText("")
                return
            end

            local current_txtinfo = txt_info

            if ( current_txtinfo != nil ) then
                local txt = D_DTrigs_T("Нажмите [H], чтобы пропустить")

                if ( D_DTrigTXTBox_Typewriter_LetterIndex >= #current_txtinfo.Txt or D_DTrigTXTBox_PressEnter == true  ) then
                    txt = ""
                end

                self:SetText(txt)
            end

            if ( !IsValid(D_DTrigTXTBox_Frame.Main) ) then
                self:Remove()
            end
        end

        function D_DTrigTXTBox_Frame.Main:Paint(w,h)
            draw.RoundedBox( 8, 0, 0, w, h, Color( 255, 255, 255 ) )

            draw.RoundedBox( 8, 10, 10, w - 20, h - 20, Color( 0, 0, 0 ) )


            local flicker_value = ( 1 - 0.6 * math.sin( CurTime() * 15 ) )

            if ( D_DTrigTXTBox_PressEnter ) then
                draw.DrawText( D_DTrigs_T("Нажмите [ENTER], чтобы продолжить"), "TargetID", ScrW() * 480/1920, ScrH() * 260/1080, Color( 255, 255, 255, 255 * flicker_value ), TEXT_ALIGN_CENTER )
            end

            if ( D_DTrigTXTBox_PressEnterToClose ) then
                draw.DrawText( D_DTrigs_T("Нажмите [ENTER], чтобы закрыть диалог"), "TargetID", ScrW() * 480/1920, ScrH() * 260/1080, Color( 255, 255, 255, 255 * flicker_value ), TEXT_ALIGN_CENTER )
            end

            --27 is the key for Q
            --if ( D_KeyPressed( 27 ) ) then
           --     D_DTrig_TXTBOX_TextEndFunction()
            --end

        end

        D_DTrigTXTBox_Frame.RText = vgui.Create("RichText", D_DTrigTXTBox_Frame.Main)
        D_DTrigTXTBox_Frame.RText:SetPos( ScrW() * 30/1920, ScrH() * 20/1080 )
        D_DTrigTXTBox_Frame.RText:SetSize( ScrW() * 940/1920, ScrH() * 250/1080 )
        
        function D_DTrigTXTBox_Frame.RText:Think()
            D_DTrig_TXTBOX_TypeWrite(trigger_ent,txt_info,command_choice_variable)
        end

        function D_DTrigTXTBox_Frame.RText:PerformLayout()
            if ( txt_info != nil ) then
                self:SetFontInternal( txt_info.Txt_Font or "TargetID" )
                self:SetFGColor( txt_info.Starter_Color or color_white )
            end
        end



    end


    function D_DTrig_TXTBOX_ShowOptionsText(txt_info, cmd_index)
        if ( !IsValid(D_DTrigTXTBox_Frame.Main) ) then return end

        if ( IsValid( D_DTrigTXTBox_ChoicesBox ) ) then return end

        D_DTrigTXTBox_ChoicesBox = vgui.Create( "DPanel" )
        local pnl =  D_DTrigTXTBox_ChoicesBox
        pnl:SetPos( ScrW() * 1140/1920, ScrH() * 520/1080)
        pnl:SetSize( ScrW() * 300/1920, ScrH() * 200/1080 )
        
        function pnl:Paint(w,h)
        
            draw.RoundedBox( 4, 0, 0, w, h, Color( 255, 255, 255 ) )
            draw.RoundedBox( 4, 10, 10, w - 20, h - 20, Color( 0, 0, 0 ) )

            if ( !IsValid(D_DTrigTXTBox_Frame.Main )) then
                self:Remove()
            end
            
        end

        local scroll = vgui.Create( "DScrollPanel", pnl )
        scroll:Dock(FILL)
        scroll:DockMargin( 10, 20, 10, 20)

        --Makes the scrollbar look more like an undertale style scrollbar.
        local sbar = scroll:GetVBar()
        function sbar:Paint(w, h)
        	draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 0))
        end
        function sbar.btnUp:Paint(w, h)
        	draw.RoundedBox(0, 0, 0, w, h, Color(240, 240, 240))
        end
        function sbar.btnDown:Paint(w, h)
        	draw.RoundedBox(0, 0, 0, w, h, Color(240, 240, 240))
        end
        function sbar.btnGrip:Paint(w, h)
        	draw.RoundedBox(0, 0, 0, w, h, Color(200, 200, 200))
        end

        for _, choices in ipairs( txt_info.Choices ) do

            local d_panelsizer = scroll:Add("DPanel") 
            d_panelsizer:Dock(TOP)

            local d_choice_button = vgui.Create( "DButton", d_panelsizer )
            d_choice_button:Dock(TOP)
            d_choice_button:SetTall(ScrH() * 50/1080)
            d_choice_button:SetText("")
            function d_choice_button:Paint(w,h)
                local flicker_value = 0

                if ( self:IsHovered() ) then
                    flicker_value = 30 * ( 1 - 0.6 * math.sin( CurTime() * 5 ) )
                end

                draw.RoundedBox(4, 0, 0, w, h, Color(flicker_value, flicker_value, flicker_value, 255))

                draw.DrawText( choices.Text, "TargetID", w / 2, h * 0.25, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER )

            end

            function d_choice_button:DoClick()
                D_DTrig_TXTBOX_TextEndFunction()

                D_DTrig_TXTBOX_SelectChoice( cmd_index, choices.BranchResult )

            end

            d_panelsizer:InvalidateLayout( true )
            d_panelsizer:SizeToChildren( false, true )


        end


    end

    function D_DTrig_TXTBOX_SelectChoice( cmd_index, choice_branch )

        net.Start("D_Dtrig_TXTBox_SendChoiceMadeToSv")
        net.WriteString(choice_branch)
        net.WriteInt(cmd_index,32)
        net.SendToServer()

    end


    --Function to detect if the text is starting a function with /function_letter
    function D_DTrig_TXTBOX_DetectFunctionStarter(ent, txt, txt_info, skipped_dialogue,cmd_index)
        local cur_letter = txt[ D_DTrigTXTBox_Typewriter_LetterIndex ] 
        local next_letter = string.lower(txt[ math.Clamp(D_DTrigTXTBox_Typewriter_LetterIndex + 1, 1, #txt) ] )

        if ( txt[D_DTrigTXTBox_Typewriter_LetterIndex] == "/" ) then
            if ( D_DTrig_TXTBOX_IsLetterAFunction(next_letter) ) then
                
                D_DTrigTXTBox_Dialogue_Functions[next_letter].D_DTRIG_TXT_ACT( ent, txt_info, D_DTrigTXTBox_Typewriter_LetterIndex, skipped_dialogue,cmd_index ) 
                --Always proceed to the next index to avoid the / stucking the text
                D_DTrigTXTBox_Typewriter_LetterIndex = D_DTrigTXTBox_Typewriter_LetterIndex + 1
                return true
            end
        end

        return false

    end

    --Only use the hl2 keyboard typing sfx for now, just like my old one for the roleplay eh nico , as if he would read this
    function D_DTrig_TXTBOX_GetSoundTable()

        return { "ambient/machines/keyboard1_clicks.wav", "ambient/machines/keyboard2_clicks.wav", "ambient/machines/keyboard3_clicks.wav", 
        "ambient/machines/keyboard4_clicks.wav", "ambient/machines/keyboard5_clicks.wav", "ambient/machines/keyboard6_clicks.wav" }

    end


    function D_DTrig_TXTBOX_ReturnTypeSpeed(txt_info)

        if ( input.IsKeyDown( KEY_G ) && txt_info.Type_Speed > 0.04 && GetConVar( "dragon_dynamictriggers_textbox_allowquickread" ):GetInt() > 0  ) then 
            return 0.04
        end

        if ( txt_info.Type_Speed != nil ) then 
            return txt_info.Type_Speed
        end

        return 0.05
    end

    --Function used by the panel behaviour to write the letters
    function D_DTrig_TXTBOX_TypeWrite(ent, txt_info, cmd_index)

        if ( !IsValid(D_DTrigTXTBox_Frame.RText) ) then
            return
        end 

        --For when the /! command is used
        if ( D_DTrigTXTBox_PressEnter == true ) then
            if (input.IsKeyDown( KEY_ENTER ) ) then
                D_DTrigTXTBox_PressEnter = false
            end
            return
        end

        --For when the text is at it's end
        if ( D_DTrigTXTBox_PressEnterToClose == true ) then
            if ( input.IsKeyDown( KEY_ENTER )) then
                D_DTrig_TXTBOX_TextEndFunction(cmd_index)
            end
            return
        end
        --For when the text needs to be paused for any other reason, example = /p which starts a coroutine to write the player's name.
        if ( D_DTrigTXTBox_PauseTexting == true ) then
            return
        end

        --If the dialogue branch is nil/empty with no dialogues, then just end the text
        if ( txt_info == nil ) then
            D_DTrig_TXTBOX_TextEndFunction()
            return
        end
        
        local txt = txt_info.Txt

        local type_sounds = D_DTrig_TXTBOX_GetSoundTable()

        local extra_comm_delay = 0

        --Skip the dialogue entirely, meaning show the whole text and finish if allowed by the server, 18 = KEY_H
        if (  D_KeyPressed( 18 ) && GetConVar( "dragon_dynamictriggers_textbox_allowskip" ):GetInt() > 0 ) then
            D_DTrig_TXTBOX_SkipDialogue(ent, txt_info,cmd_index)
        end

        --Delay of Typing
        if ( D_DTrigTXTBox_Typewriter_TypeCur >= CurTime() ) then
            return
        end

        --Create the Choices Panel upon text finishing and choices are available
        if ( D_DTrigTXTBox_Typewriter_LetterIndex > #txt && #txt_info.Choices > 0 && !IsValid(D_DTrigTXTBox_ChoicesBox) ) then

            D_DTrig_TXTBOX_ShowOptionsText(txt_info, cmd_index)

            return
        end

        if ( D_DTrig_TXTBOX_DetectFunctionStarter(ent,txt,txt_info,false,cmd_index) == true ) then
            return
        end

        --If the letter is banned ( can't be typed ) then we proceed

        if ( D_DTrig_TXTBox_IsIndexBanned(D_DTrigTXTBox_Typewriter_LetterIndex) ) then
            D_DTrigTXTBox_Typewriter_LetterIndex = D_DTrigTXTBox_Typewriter_LetterIndex + 1
            return
        end

        --Type letter by letter and increase the index to the next
        if ( D_DTrigTXTBox_Typewriter_LetterIndex <= #txt ) then

            --Type whole UTF-8 letters: a Cyrillic letter is 2 bytes, typing them one byte at a time breaks the text
            --Function from d_dynamictriggers_extras.lua
            local letter, letter_len = D_DTrigs_UTF8CharAt( txt, D_DTrigTXTBox_Typewriter_LetterIndex )

            D_DTrigTXTBox_Frame.RText:AppendText(letter)

            --If the letter is a comma or a dot and the delay is low, increase the delay for the next typing.
            if ( txt[D_DTrigTXTBox_Typewriter_LetterIndex] == "," or txt[D_DTrigTXTBox_Typewriter_LetterIndex] == "." ) then
                if ( txt_info.Type_Speed <= 0.25 && !input.IsKeyDown( KEY_G ) ) then
                    extra_comm_delay = txt_info.Type_Speed + 0.1
                end
            end

            D_DTrigTXTBox_Typewriter_LetterIndex = D_DTrigTXTBox_Typewriter_LetterIndex + letter_len

            D_DTrigTXTBox_Typewriter_TypeCur = CurTime() + ( D_DTrig_TXTBOX_ReturnTypeSpeed(txt_info) + extra_comm_delay )

            if ( txt_info.Play_Typing_Sounds ) then
                surface.PlaySound(type_sounds[math.random(#type_sounds)])
            end

        end

        --if ( txt_info.Options_Table != nil ) then
            --ShowOptions()
            --return
        --end

        --Will only execute if choices are not available.
        if ( D_DTrigTXTBox_Typewriter_LetterIndex > #txt && #txt_info.Choices <= 0 ) then
            D_DTrigTXTBox_PressEnterToClose = true
        end

    end

    function D_DTrig_TXTBOX_SkipDialogue(ent,txt_info,cmd_index)

        if ( txt_info == nil ) then
            return
        end
        local txt = txt_info.Txt

        if ( D_DTrigTXTBox_Typewriter_LetterIndex >= #txt ) then
            return
        end

        D_DTrigTXTBox_PauseTexting = true

        D_DTrigTXTBox_Frame.RText:SetText("")

        D_DTrigTXTBox_Typewriter_LetterIndex = 1

        while ( D_DTrigTXTBox_Typewriter_LetterIndex <= #txt ) do

            if ( D_DTrig_TXTBOX_DetectFunctionStarter(ent,txt,txt_info,true,cmd_index) == true ) then
                continue 
            end

                --If the letter is banned ( can't be typed ) then we proceed

            if ( D_DTrig_TXTBox_IsIndexBanned(D_DTrigTXTBox_Typewriter_LetterIndex) ) then
                D_DTrigTXTBox_Typewriter_LetterIndex = D_DTrigTXTBox_Typewriter_LetterIndex + 1
                continue
            end

            --Type letter by letter and increase the index to the next


            local letter, letter_len = D_DTrigs_UTF8CharAt( txt, D_DTrigTXTBox_Typewriter_LetterIndex )

            D_DTrigTXTBox_Frame.RText:AppendText(letter)

            D_DTrigTXTBox_Typewriter_LetterIndex = D_DTrigTXTBox_Typewriter_LetterIndex + letter_len
      
        end
        D_DTrigTXTBox_PauseTexting = false

    end

    --Clears text from richtext box
    function D_DTrig_TXTBOX_ClearText()
        if ( !IsValid( D_DTrigTXTBox_Frame.RText) ) then return end

        D_DTrigTXTBox_Frame.RText:SetText("")

    end


    function D_DTrig_TXTBOX_ResetVarsToDefault()
        
        D_DTrigTXTBox_PressEnter = false
        D_DTrigTXTBox_PauseTexting = false
        D_DTrigTXTBox_PressEnterToClose = false

        D_DTrigTXTBox_Typewriter_LetterIndex = 1
        D_DTrigTXTBox_Typewriter_TypeCur = 0
        D_DTrigTXTBox_Typewriter_BannedIndexes = {}

    end

    --Lets make it just remove the text box and reset the variables of typewriting
    function D_DTrig_TXTBOX_TextEndFunction(cmd_index)

        D_DTrig_TXTBOX_ResetVarsToDefault()

        if ( !IsValid(D_DTrigTXTBox_Frame.Main) ) then return end

        D_DTrigTXTBox_Frame.Main:Close()

        --Only use cmd_index when it's a choices text box
        if ( cmd_index != nil ) then
            net.Start("D_Dtrig_TXTBox_SendChoiceMadeToSv")
            net.WriteString("None")
            net.WriteInt( cmd_index, 32 )
            net.SendToServer()
        end

    end


end
