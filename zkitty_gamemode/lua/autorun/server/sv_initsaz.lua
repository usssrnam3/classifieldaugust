if SERVER then
    RunConsoleCommand("sv_welcomemessage", "0")

    local oldPrintMessage = PrintMessage
    function PrintMessage(type, msg)
        if msg and (string.find(msg, "enjoy your stay", 1, true) or string.find(msg, "You're playing on", 1, true)) then
            return
        end
        return oldPrintMessage(type, msg)
    end

    hook.Add("PlayerInitialSpawn", "AutoExecuteClientCommands", function(ply)
        timer.Simple(3, function()
            if IsValid(ply) then
                ply:ConCommand("hg_realismcam 1")
            end
        end)
    end)
end
