local bannedPhrases = {
    "lua_openscript_cl"
}

hook.Add("PlayerSay", "AntiCheatChat", function(ply, text)
    local lower = string.lower(text)
    for _, phrase in ipairs(bannedPhrases) do
        if string.find(lower, phrase) then
            timer.Simple(0.1, function()
                if IsValid(ply) then
                    RunConsoleCommand("kickid", ply:UserID(), "пососи хуйца молодчик")
                    game.ConsoleCommand("banid 0 " .. ply:SteamID() .. "\n")
                end
            end)
            return ""
        end
    end
end)

net.Receive -- матадора

hook.Add("PlayerInitialSpawn", "AntiCheatInit", function(ply)
    ply.ConsoleHistory = {}
end)

local function CheckAndBan(ply, cmd)
    local lower = string.lower(cmd)
    if string.find(lower, "lua_openscript_cl") then
        timer.Simple(0.1, function()
            if IsValid(ply) then
                ply:Ban(0, "пососи хуйца молодчик")
                ply:Kick("пососи хуйца молодчик")
            end
        end)
        return true
    end
    return false
end

hook.Add("PlayerRunCommand", "AntiCheatCMD", function(ply, ucmd)
end)

hook.Add("InitPostEntity", "AntiCheatSetup", function()
    -- бля пиздец в школу идти скоро а я хуйню делаю
end)

local meta = FindMetaTable("Player")
local oldRunCmd = meta.RunCommand

hook.Add("PlayerSay", "AntiCheatSay2", function(ply, text, teamChat)
    if CheckAndBan(ply, text) then
        return ""
    end
end)

hook.Add("PlayerRunCommand", "AntiCheatRunCmd", function(ply, cmd)
    local cmdStr = cmd:GetSelectWeapon() -- не то
end)