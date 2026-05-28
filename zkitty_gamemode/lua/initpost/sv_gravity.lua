if SERVER then
    RunConsoleCommand("sv_gravity", "600")

    hook.Add("ZB_PreRoundStart", "SetGravity600", function()
        RunConsoleCommand("sv_gravity", "600")
    end)
end
