--local Organism = hg.organism
hg.organism.module.random_events = {}
local module = hg.organism.module.random_events

module[1] = function(org)
    org.timeToRandom = CurTime() + math.random(120, 320)
end

local function MarkContextEvent(owner, eventName, duration)
    if not IsValid(owner) or not owner:IsPlayer() then return end
    owner:SetNWFloat("hg_context_event_start", CurTime())
    owner:SetNWString("hg_context_event", eventName or "")
    owner:SetNWFloat("hg_context_event_until", CurTime() + (duration or 0.9))
end

local RandomEvents = {
    ["Sneeze"] = function(owner, org)
        MarkContextEvent(owner, "sneeze", 0.95)
        owner:EmitSound(
            ThatPlyIsFemale(owner) and ("zcitysnd/female/sneez_" .. math.random(1, 4) .. ".mp3")
                or ("zcitysnd/male/sneez_" .. math.random(1, 4) .. ".mp3"),
            nil,
            100 + (owner.PlayerClassName == "furry" and 20 or 0)
        )
        timer.Simple(0.5, function()
            if not IsValid(owner) then return end
            owner:ViewPunch(Angle(-4, 0, 0))
            timer.Simple(0.3, function()
                if not IsValid(owner) then return end
                owner:ViewPunch(Angle(9, 0, 0))
                timer.Simple(0.15, function()
                    if not IsValid(owner) then return end
                    owner:ViewPunch(Angle(2, math.Rand(-0.6, 0.6), 0))
                end)
            end)
        end)
    end,
    ["Hungry"] = function(owner, org)
        owner:EmitSound("zcitysnd/uni/hungry_" .. math.random(1, 6) .. ".mp3", nil, 100 + (owner.PlayerClassName == "furry" and 20 or 0))
    end,
    ["Burp"] = function(owner, org)
        owner:EmitSound("snd_jack_hmcd_burp.wav", nil, 100 + (owner.PlayerClassName == "furry" and 20 or 0))
        for i = 1, 10 do
            timer.Simple(i / 20, function()
                if not IsValid(owner) then return end
                owner:ViewPunch(AngleRand(-0.3, 0.3))
            end)
        end
    end,
    ["Fart"] = function(owner, org)
        owner:EmitSound("snd_jack_hmcd_fart.wav")
        for i = 1, 30 do
            timer.Simple(i / 60, function()
                if not IsValid(owner) then return end
                owner:ViewPunch(AngleRand(-0.1, 0.1))
            end)
        end
    end,
    ["Cough"] = function(owner, org)
        MarkContextEvent(owner, "cough", 1.35)
        owner:EmitSound(
            ThatPlyIsFemale(owner) and ("zcitysnd/female/cough_" .. math.random(1, 6) .. ".mp3")
                or ("zcitysnd/male/cough_" .. math.random(1, 6) .. ".mp3"),
            75,
            100 + (owner.PlayerClassName == "furry" and 20 or 0),
            1
        )
        timer.Simple(0.3, function()
            if not IsValid(owner) then return end
            owner:ViewPunch(Angle(6, 0, 0))
            timer.Simple(0.3, function()
                if not IsValid(owner) then return end
                owner:ViewPunch(Angle(4, math.Rand(-0.8, 0.8), 0))
                timer.Simple(0.16, function()
                    if not IsValid(owner) then return end
                    owner:ViewPunch(Angle(2, math.Rand(-0.6, 0.6), 0))
                end)
            end)
        end)
    end,
}

local RandomEventNames = table.GetKeys(RandomEvents)
local RandomEventLookup = {}
for _, name in ipairs(RandomEventNames) do
    RandomEventLookup[string.lower(name)] = name
end

function module.TriggerRandomEvent(owner, eventName)
    if RandomEvents[eventName] then
        if owner:IsRagdoll() then return end
        RandomEvents[eventName](owner, owner.organism)
    end
end

concommand.Add("hg_test_random_event", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end

    if not ply.organism then
        ply:ChatPrint("[RandomEvent] Organism not initialized yet.")
        return
    end

    local requested = string.lower(string.Trim(args[1] or "random"))
    local eventName

    if requested == "" or requested == "random" then
        eventName = table.Random(RandomEventNames)
    else
        eventName = RandomEventLookup[requested]
    end

    if not eventName then
        ply:ChatPrint("[RandomEvent] Unknown event: " .. tostring(args[1] or ""))
        ply:ChatPrint("[RandomEvent] Available: random, " .. table.concat(RandomEventNames, ", "))
        return
    end

    module.TriggerRandomEvent(ply, eventName)
    ply:ChatPrint("[RandomEvent] Triggered: " .. eventName)
end)

module[2] = function(owner, org, timeValue)
    if org.timeToRandom < CurTime() and owner:IsPlayer() and owner:Alive() then
        if owner:GetPlayerClass() and owner:GetPlayerClass().CanEmitRNDSound ~= nil and not owner:GetPlayerClass().CanEmitRNDSound then
            return
        end

        if not org.otrub then
            table.Random(RandomEvents)(owner, org)
        end

        org.timeToRandom = CurTime() + math.random(120, 320)
    end
end

hook.Add("Org Think", "VirusRandomEvents", function(owner, org, timeValue)
    if not owner:IsPlayer() or not owner:Alive() then return end
    if owner:IsPlayer() and owner.Virus and owner.Virus.Infected and (owner.Virus.Stage == 1 or owner.Virus.Stage == 2) then
        if not owner.NextVirusRandomEventTime or CurTime() >= owner.NextVirusRandomEventTime then
            local event = math.random(1, 2) == 1 and "Cough" or "Sneeze"
            module.TriggerRandomEvent(owner, event)
            owner.NextVirusRandomEventTime = CurTime() + math.random(10, 15)
        end
    end
end)

hook.Add("Org Think", "TemperatureSounds", function(owner, org, timeValue)
    if not owner:IsPlayer() or not owner:Alive() or org.otrub then return end
    if owner:IsPlayer() and org.temperature > 24 and org.temperature < 35 then
        if not owner.ColdRandomEventTime or CurTime() >= owner.ColdRandomEventTime then
            local event = math.random(1, 2) == 1 and "Cough" or "Sneeze"
            module.TriggerRandomEvent(owner, event)
            owner.ColdRandomEventTime = CurTime() + math.random(
                math.Remap(org.temperature, 35, 24, 60, 15),
                math.Remap(org.temperature, 35, 24, 120, 30)
            )
        end
    end
end)
