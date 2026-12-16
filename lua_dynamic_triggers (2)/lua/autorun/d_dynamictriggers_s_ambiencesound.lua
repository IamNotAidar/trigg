
--To handle the Ambience Sound System of the Players
local function continue_co(co, delay)

    if ( !co ) then return end

    D_Timer_DTrigs( delay, 1, function()
    
        coroutine.resume(co)

    end)

end


if SERVER then

    util.AddNetworkString("D_DTRIG_AmbienceSoundPlayFromSv")
    util.AddNetworkString("D_DTRIG_AmbienceSound_fade_fromsv")
    util.AddNetworkString("D_DTRIG_AmbienceSound_stop_fromsv")

    --For URL Ambience and Playtest sounds and Play Sound on Pos

    util.AddNetworkString("D_DTRIG_URLPlaySound_AtPos")

    util.AddNetworkString("D_DTRIG_URLAmbiencePlay_FromSv")
    util.AddNetworkString("D_DTRIG_URLAmbience_Stop_FromSv")
    util.AddNetworkString("D_DTRIG_URLAmbience_Fade_FromSv")

    --3D URL Sounds with an ID ( Play URL Sound At Position / Play URL Sound On Entity / Stop URL Sound By ID )

    util.AddNetworkString("D_DTRIG_URLSound3D_Play")
    util.AddNetworkString("D_DTRIG_URLSound3D_Stop")
    util.AddNetworkString("D_DTRIG_URLSound3D_StopAll")
    util.AddNetworkString("D_DTRIG_URLSound3D_StopEntity")

    --Sounds that were started without an ID still need a name of their own
    local auto_id = 0

    --id = sound id ( any text ), range = hearing distance in units ( 0 = default game falloff ), ent = optional entity the sound follows
    function D_DTrigs_URLSound3D_Play( id, link, vol, range, pos, ent )

        link = string.Trim( tostring(link or "") )

        if ( link == "" ) then
            return
        end

        id = string.Trim( tostring(id or "") )

        if ( id == "" ) then
            auto_id = auto_id + 1
            id = "d_dtrigs_auto_"..auto_id
        end

        local ent_index = 0

        if ( IsValid(ent) ) then

            ent_index = ent:EntIndex()

            --So its sounds can be stopped when the entity gets removed
            ent.D_DTrigs_HasURLSounds = true

        end

        net.Start("D_DTRIG_URLSound3D_Play")
        net.WriteString( id )
        net.WriteString( link )
        net.WriteFloat( tonumber(vol) or 1 )
        net.WriteFloat( tonumber(range) or 0 )
        net.WriteVector( pos )
        net.WriteUInt( ent_index, 16 )
        net.Broadcast()

    end

    function D_DTrigs_URLSound3D_Stop( id )

        id = string.Trim( tostring(id or "") )

        if ( id == "" ) then
            return
        end

        net.Start("D_DTRIG_URLSound3D_Stop")
        net.WriteString( id )
        net.Broadcast()

    end

    function D_DTrigs_URLSound3D_StopAll()

        net.Start("D_DTRIG_URLSound3D_StopAll")
        net.Broadcast()

    end

    --A sound that is playing on an entity ends together with that entity
    hook.Add( "EntityRemoved", "DRAGON_DTRIGS_StopURLSoundsOfRemovedEntity", function( ent )

        if ( ent.D_DTrigs_HasURLSounds != true ) then
            return
        end

        net.Start("D_DTRIG_URLSound3D_StopEntity")
        net.WriteUInt( ent:EntIndex(), 16 )
        net.Broadcast()

    end)


end

if CLIENT then


    D_S_DTRIG_AmbienceSound = nil

    D_S_DTRIG_URL_AmbienceSound = nil

    net.Receive("D_DTRIG_AmbienceSoundPlayFromSv", function()
    
        local snd = net.ReadString()
        local pitch = net.ReadInt(16)
        local vol = net.ReadFloat()

        D_S_PlayAmbienceSound( snd, pitch, vol )
    
    end)


    function D_S_PlayAmbienceSound( snd, pitch, vol )

        if ( D_S_DTRIG_AmbienceSound != nil ) then
            D_S_DTRIG_AmbienceSound:Stop()
        end

        D_S_DTRIG_AmbienceSound = CreateSound( LocalPlayer(), snd )

        D_S_DTRIG_AmbienceSound:PlayEx(vol,pitch)


    end

    net.Receive("D_DTRIG_AmbienceSound_fade_fromsv", function()
    
        local secs = net.ReadFloat()

        D_S_FadeOutAmbience( secs or 0.2 )
    
    end)

    function D_S_FadeOutAmbience( secs )
        if ( D_S_DTRIG_AmbienceSound != nil ) then
            D_S_DTRIG_AmbienceSound:FadeOut(secs)
        end
    end

    net.Receive("D_DTRIG_AmbienceSound_stop_fromsv", function()

        D_S_StopAmbience()
    
    end)

    function D_S_StopAmbience()
        if ( D_S_DTRIG_AmbienceSound != nil ) then
            D_S_DTRIG_AmbienceSound:Stop()
        end

        if ( IsValid(D_S_DTRIG_URL_AmbienceSound) && D_S_DTRIG_URL_AmbienceSound != nil ) then
            D_S_DTRIG_URL_AmbienceSound:Stop()
        end

    end

    --URL Stuff down here

    D_DYNAMICTRIG_TestingURLSound = nil

    function D_DTRIG_TestURLSound(link,vol)

        if ( IsValid(D_DYNAMICTRIG_TestingURLSound) && D_DYNAMICTRIG_TestingURLSound != nil ) then
            D_DYNAMICTRIG_TestingURLSound:Stop()
        end

        sound.PlayURL( link, "", function( station )
            if ( IsValid( station ) ) then

                station:SetVolume(vol)
            
                station:Play()
                D_DYNAMICTRIG_TestingURLSound = station
        
            else

                LocalPlayer():ChatPrint( D_DTrigs_T("Указанная ссылка недействительна.") )

            end
        end)

    end

    function D_DTRIG_StopTestURLSound()

        if ( IsValid(D_DYNAMICTRIG_TestingURLSound) && D_DYNAMICTRIG_TestingURLSound != nil ) then
            D_DYNAMICTRIG_TestingURLSound:Stop()
        end

    end


    --3D URL Sounds: at a position or following an entity, every one has an ID so it can be stopped

    --[id] = { link, vol, range, pos, ent_index, station }
    D_DTRIG_URLSounds3D = D_DTRIG_URLSounds3D or {}

    --With a hearing distance the volume is: full next to the source, silent at 'range' units
    local function urlsound3d_volume( snd )

        if ( snd.range <= 0 ) then
            return snd.vol
        end

        local ply = LocalPlayer()

        if ( !IsValid(ply) ) then
            return 0
        end

        local frac = 1 - ( ply:EyePos():Distance( snd.pos ) / snd.range )

        if ( frac <= 0 ) then
            return 0
        end

        --A bit of curve so it doesn't sound like a linear slider
        return snd.vol * math.pow( frac, 1.5 )

    end

    function D_DTRIG_URLSound3D_Stop( id )

        local snd = D_DTRIG_URLSounds3D[id]

        if ( snd == nil ) then
            return
        end

        if ( IsValid(snd.station) ) then
            snd.station:Stop()
        end

        D_DTRIG_URLSounds3D[id] = nil

    end

    function D_DTRIG_URLSound3D_StopAll()

        for id, snd in pairs( D_DTRIG_URLSounds3D ) do

            if ( IsValid(snd.station) ) then
                snd.station:Stop()
            end

        end

        D_DTRIG_URLSounds3D = {}

    end

    function D_DTRIG_URLSound3D_Play( id, link, vol, range, pos, ent_index )

        --Same ID = replace the sound that is playing
        D_DTRIG_URLSound3D_Stop( id )

        local snd = { link = link, vol = vol, range = range, pos = pos, ent_index = ent_index, last_vol = -1 }

        D_DTRIG_URLSounds3D[id] = snd

        sound.PlayURL( link, "3d noplay", function( station )

            --Stopped or replaced while the link was still loading
            if ( D_DTRIG_URLSounds3D[id] != snd ) then

                if ( IsValid( station ) ) then
                    station:Stop()
                end

                return
            end

            if ( !IsValid( station ) ) then
                D_DTRIG_URLSounds3D[id] = nil
                return
            end

            snd.station = station

            station:SetPos( snd.pos )

            --With a hearing distance we fade the volume ourselves ( urlsound3d_volume ), so the game's own distance falloff is pushed
            --out of the map, that falloff is what used to tie the reach of the sound to its volume
            if ( snd.range > 0 ) then
                station:Set3DFadeDistance( 100000, 1000000000 )
            end

            snd.last_vol = urlsound3d_volume( snd )

            station:SetVolume( snd.last_vol )

            station:Play()

        end)

    end

    hook.Add( "Think", "DRAGON_DTRIGS_URLSounds3DThink", function()

        for id, snd in pairs( D_DTRIG_URLSounds3D ) do

            local station = snd.station

            --Still loading the link
            if ( station == nil ) then
                continue
            end

            --Finished playing or stopped
            if ( !IsValid(station) or station:GetState() == GMOD_CHANNEL_STOPPED ) then
                D_DTRIG_URLSounds3D[id] = nil
                continue
            end

            --Follow the entity while we can see it, otherwise stay on the last place we knew
            if ( snd.ent_index > 0 ) then

                local ent = Entity( snd.ent_index )

                if ( IsValid(ent) && !ent:IsDormant() ) then
                    snd.pos = ent:WorldSpaceCenter()
                    station:SetPos( snd.pos )
                end

            end

            if ( snd.range > 0 ) then

                local vol = urlsound3d_volume( snd )

                if ( math.abs( vol - snd.last_vol ) > 0.005 or ( vol <= 0 && snd.last_vol > 0 ) ) then
                    snd.last_vol = vol
                    station:SetVolume( vol )
                end

            end

        end

    end)

    net.Receive("D_DTRIG_URLSound3D_Play", function()

        local id = net.ReadString()
        local link = net.ReadString()
        local vol = net.ReadFloat()
        local range = net.ReadFloat()
        local pos = net.ReadVector()
        local ent_index = net.ReadUInt(16)

        D_DTRIG_URLSound3D_Play( id, link, vol, range, pos, ent_index )

    end)

    net.Receive("D_DTRIG_URLSound3D_Stop", function()

        D_DTRIG_URLSound3D_Stop( net.ReadString() )

    end)

    net.Receive("D_DTRIG_URLSound3D_StopAll", function()

        D_DTRIG_URLSound3D_StopAll()

    end)

    --The entity a sound was playing on got removed
    net.Receive("D_DTRIG_URLSound3D_StopEntity", function()

        local ent_index = net.ReadUInt(16)

        for id, snd in pairs( D_DTRIG_URLSounds3D ) do

            if ( snd.ent_index == ent_index ) then
                D_DTRIG_URLSound3D_Stop( id )
            end

        end

    end)

    --Play URL Ambience

    net.Receive("D_DTRIG_URLAmbiencePlay_FromSv", function()
    
        local snd = net.ReadString()
        local vol = net.ReadFloat()

        D_DTRIG_PlayURLSound(snd,vol)
    
    end)

    function D_DTRIG_PlayURLSound(link,vol)

        if ( IsValid(D_S_DTRIG_URL_AmbienceSound) && D_S_DTRIG_URL_AmbienceSound != nil ) then
            D_S_DTRIG_URL_AmbienceSound:Stop()
        end

        sound.PlayURL( link, "", function( station )
            if ( IsValid( station ) ) then

                station:SetVolume(vol)
            
                station:Play()
                D_S_DTRIG_URL_AmbienceSound = station
        
            else

                --LocalPlayer():ChatPrint( "The Inserted URL Isn't Valid." )

            end
        end)

    end

    net.Receive("D_DTRIG_URLAmbience_Stop_FromSv", function()
    
        if ( IsValid(D_S_DTRIG_URL_AmbienceSound) && D_S_DTRIG_URL_AmbienceSound != nil ) then
            D_S_DTRIG_URL_AmbienceSound:Stop()
        end
    
    end)

    local function fade_out_url( speed )

        if ( !IsValid(D_S_DTRIG_URL_AmbienceSound) or D_S_DTRIG_URL_AmbienceSound == nil ) then
            return
        end

        local co = coroutine.create( function(co)
        
            local vol = D_S_DTRIG_URL_AmbienceSound:GetVolume()

            while( vol > 0 ) do
                vol = vol - speed
                D_S_DTRIG_URL_AmbienceSound:SetVolume(vol)
                coroutine.yield(continue_co(co, 0.05))
            end

            D_S_DTRIG_URL_AmbienceSound:Stop()

            return
        
        end)

        coroutine.resume(co,co)

    end

    net.Receive("D_DTRIG_URLAmbience_Fade_FromSv", function()
    
        local fade_Speed = net.ReadFloat()

        if ( IsValid(D_S_DTRIG_URL_AmbienceSound) && D_S_DTRIG_URL_AmbienceSound != nil ) then
            fade_out_url( fade_Speed )
        end
    
    end)

    

end