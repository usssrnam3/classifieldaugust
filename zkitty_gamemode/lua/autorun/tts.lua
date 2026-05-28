if SERVER then
    util.AddNetworkString( "PlayTTS" )

    local govorilkaItems = {
        ["govorilkaperm"] = true,
        ["govorilka14days"] = true,
        ["govorilka30days"] = true
    }

    hook.Add("PostPlayerSay", "TTSCommandHandler", function(sender, _, text)
        if not IsValid(sender) or not sender:IsPlayer() then return false end
        if sender:IsBot() then return false end

        if not text or text:match("%S") == nil then return false end

        local maxLen = 200
        if utf8.len(text) > maxLen then return false end

        local first = text:sub(1,1)
        if first == "!" or first == "/" then return false end

        if sender:GetInfo("hg_tts_enabled") == "0" then return false end
        if sender:Team() == TEAM_SPECTATOR then return false end


        local govorilkaAllow

        if IGS then
            if sender.HasPurchase then
                for itemID, _ in pairs(govorilkaItems) do
                    if sender:HasPurchase(itemID) then
                        govorilkaAllow = true
                        break
                    end
                end
            end
        end

        if sender:IsSuperAdmin() then
            govorilkaAllow = true
        end

        if not govorilkaAllow then return false end

        net.Start( "PlayTTS" )
            net.WriteEntity( sender )
            net.WriteString( sender:GetInfo( "hg_tts_voice" ) )
            net.WriteString( text )
        net.SendPAS( sender:GetPos() )
    end)
elseif CLIENT then
    CreateClientConVar("hg_tts_enabled", "1", true, false, "Enable or disable voice synthesis", 0, 1)
    CreateClientConVar("hg_tts_voice", "ru_def", true, true, "Voice ID (ru_def, ru_man, ru_kid, en_gb, en_au, uk_def, uk_man, de_def, fr_def, es_def)")

    TTSVoices = {
        ['ru_def'] = { lang = 'ru', pitch = 1 },
        ['ru_man'] = { lang = 'ru', pitch = 0.75 },
        ['ru_kid'] = { lang = 'ru', pitch = 1.3 },['en_us']  = { lang = 'en-US', pitch = 1 },

        ['en_gb']  = { lang = 'en-GB', pitch = 1 },
        ['en_au']  = { lang = 'en-AU', pitch = 1 },

        ['uk_def'] = { lang = 'uk', pitch = 1 },
        ['uk_man'] = { lang = 'uk', pitch = 0.75 },

        ['de_def'] = { lang = 'de', pitch = 1 },
        ['fr_def'] = { lang = 'fr', pitch = 1 },['es_def'] = { lang = 'es', pitch = 1 },
    }

    local function formatURL(lang, text)
        return string.format( "https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&tl=%s&q=%s&.mp3", lang, text )
    end

    local CharToHex = function( char ) return string.format( "%%%02X", string.byte(char) ) end

    local function UrlEncode( str )
        return str:gsub( "[^%w_~%.%-]", CharToHex )
    end

    local delay = {}
    local channels = {}

    net.Receive( "PlayTTS", function()
        if !GetConVar( "hg_tts_enabled" ):GetBool() then return end

        local sender = net.ReadEntity()
        local tts_speaker = net.ReadString()
        local pureText = net.ReadString()

        local voiceData = TTSVoices[tts_speaker]
        if (not voiceData) then
            voiceData = TTSVoices['ru_def']
        end

        if ((delay[sender] or 0) > CurTime()) then
            return
        end

        delay[sender] = CurTime() + .33

        local text = UrlEncode( pureText )
        local url = formatURL( voiceData.lang, text )
        local sound_type = '3d noplay'

        sound.PlayURL( url, sound_type, function( sound_channel )
            if IsValid( sound_channel ) and IsValid( sender ) then
                table.insert(channels, {
                    sender = sender,
                    channel = sound_channel,
                    pitch = voiceData.pitch
                })
            end
        end )
    end )

    hook.Add('Think', 'tts.UpdateSpeechPos', function()
        for i = #channels, 1, -1 do
            local data = channels[i]
            local sender = data.sender
            local channel = data.channel

            if (IsValid(sender) and sender:Alive()) then
                channel:SetPos(sender:GetPos())

                if (not data.initialized) then
                    channel:SetPlaybackRate(data.pitch)
                    channel:Play()
                    data.initialized = true
                    data.gracePeriod = CurTime() + 0.5
                elseif (channel:GetState() == GMOD_CHANNEL_STOPPED) then
                    if (CurTime() > data.gracePeriod) then
                        channel:Stop()
                        table.remove(channels, i)
                    end
                end
            else
                channel:Stop()
                table.remove(channels, i)
            end
        end
    end)
end