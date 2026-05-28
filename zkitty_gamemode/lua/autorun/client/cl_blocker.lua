hook.Add("ChatText", "BlockGenericWelcomeMessage", function(index, name, text, type)
    if (string.match(text, "^You're playing on .*, enjoy your stay!$")) then
        return true
    end
end)

local blockedMessages = {}
local oldPrintMessage = PrintMessage
function PrintMessage(type, msg)
    if msg and (string.find(msg, "enjoy your stay", 1, true) or string.find(msg, "You're playing on", 1, true) or string.find(msg, "приятного пребывания", 1, true) or string.find(msg, "Вы играете на", 1, true)) then
        return
    end
    return oldPrintMessage(type, msg)
end