
if SERVER then

    util.AddNetworkString("DRAGON_DTRIG_CREATETRIGLIGHT")

    util.AddNetworkString("DRAGON_DTRIG_REMOVETRIGLIGHT")

    util.AddNetworkString("DRAGON_DTRIG_REMOVETRIGLIGHT_All")

end

if CLIENT then

    net.Receive( "DRAGON_DTRIG_CREATETRIGLIGHT", function()
    
        local trigger_Ent = net.ReadEntity()
        local tbl = net.ReadTable()

        if ( !IsValid(trigger_Ent) ) then
            return
        end
    
        D_S_DTRIG_CreateLight( trigger_Ent, tbl )

    end)

    net.Receive("DRAGON_DTRIG_REMOVETRIGLIGHT", function()
    
        local unique_id = net.ReadInt(32)

        D_S_DTRIG_RemoveLight( D_S_DTRIG_NORMALLIGHTS, unique_id )
        D_S_DTRIG_RemoveLight( D_S_DTRIG_ENTITYLIGHTS, unique_id )
    
    end)

    net.Receive("DRAGON_DTRIG_REMOVETRIGLIGHT_All", function()
    
        D_S_DTRIG_NORMALLIGHTS = {}

        D_S_DTRIG_ENTITYLIGHTS = {}

    end)

    --The Table for lights the wont be parented to an entity, but still use the trigger who created them, for when the trigger gets removed, the light gets aswell.
    D_S_DTRIG_NORMALLIGHTS = {}

    function D_S_DTRIG_ProcessNormalLights()

        if ( #D_S_DTRIG_NORMALLIGHTS <= 0 ) then
            return
        end

        for _, light_data in ipairs( D_S_DTRIG_NORMALLIGHTS ) do

            if ( !IsValid(light_data.origin_trigger ) ) then
                table.remove( D_S_DTRIG_NORMALLIGHTS, _ )
                return
            end

            --the unique_id will always be 1000 + the defined id by the player upon adding lights, this is to avoid conflicting with lights of the game
            --not a perfect solution but works

            local lit = DynamicLight( light_data.unique_id )
            if ( lit ) then
                lit.pos = light_data.LightPosition
                lit.r = light_data.LightColor.r
                lit.g = light_data.LightColor.g
                lit.b = light_data.LightColor.b
                lit.brightness = light_data.LightBrightness
                lit.decay = light_data.FadeOutSpeed
                lit.size = light_data.LightSize
                lit.dietime = CurTime() + 1
            end

        end


    end


    --Lights that will be parented to entities but also confirm the validation of their trigger origin
    D_S_DTRIG_ENTITYLIGHTS = {}

    function D_S_DTRIG_ProcessEntityLights()

        if ( #D_S_DTRIG_ENTITYLIGHTS <= 0 ) then
            return
        end

        for _, light_data in ipairs( D_S_DTRIG_ENTITYLIGHTS ) do

            if ( !IsValid(light_data.origin_trigger ) ) then
                table.remove( D_S_DTRIG_ENTITYLIGHTS, _ )
                return
            end

            if ( !IsValid(light_data.Ent ) ) then
                table.remove( D_S_DTRIG_ENTITYLIGHTS, _ )
                return
            end

            --the unique_id will always be 1000 + the defined id by the player upon adding lights, this is to avoid conflicting with lights of the game
            --not a perfect solution but works

            local p = Vector(0,0,0)

            if ( IsValid(light_data.Ent) ) then
                p = light_data.Ent:GetPos()
            end

            local lit = DynamicLight( light_data.unique_id )
            if ( lit ) then
                lit.pos = p
                lit.r = light_data.LightColor.r
                lit.g = light_data.LightColor.g
                lit.b = light_data.LightColor.b
                lit.brightness = light_data.LightBrightness
                lit.decay = light_data.FadeOutSpeed
                lit.size = light_data.LightSize
                lit.dietime = CurTime() + 1
            end

        end


    end


    hook.Add("Think", "D_S_DTRIG_PROCESSLIGHTSHOOK", function()
    
        D_S_DTRIG_ProcessNormalLights()

        D_S_DTRIG_ProcessEntityLights()
        
    end)

    function D_S_DTRIG_CreateLight( trigger_ent, light_data )

        D_S_DTRIG_RemoveLight( D_S_DTRIG_NORMALLIGHTS, light_data.unique_id )
        D_S_DTRIG_RemoveLight( D_S_DTRIG_ENTITYLIGHTS, light_data.unique_id )

        if ( light_data.Ent != nil && IsValid(light_data.Ent) ) then
            D_S_DTRIG_ENTITYLIGHTS[#D_S_DTRIG_ENTITYLIGHTS + 1] = { Ent = light_data.Ent, origin_trigger = trigger_ent, unique_id = light_data.unique_id, LightColor = Color(light_data.LightColor.r,light_data.LightColor.g,light_data.LightColor.b), LightBrightness = light_data.LightBrightness, FadeOutSpeed = light_data.FadeOutSpeed, LightSize = light_data.LightSize }
            return
        end

        D_S_DTRIG_NORMALLIGHTS[#D_S_DTRIG_NORMALLIGHTS + 1] = { LightPosition = light_data.LightPosition, origin_trigger = trigger_ent, unique_id = light_data.unique_id, LightColor = Color(light_data.LightColor.r,light_data.LightColor.g,light_data.LightColor.b), LightBrightness = light_data.LightBrightness, FadeOutSpeed = light_data.FadeOutSpeed, LightSize = light_data.LightSize }


    end

    function D_S_DTRIG_RemoveLight( tbl, light_uniqueid )

        for _, v in ipairs( tbl ) do

            if ( v.unique_id == light_uniqueid ) then
                table.remove( tbl, _ )
                return
            end

        end

    end

end