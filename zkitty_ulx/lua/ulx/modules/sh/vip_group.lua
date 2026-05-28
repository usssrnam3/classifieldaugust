if SERVER then
    hook.Add("Initialize", "CreateVIPGroup", function()
        timer.Simple(1, function()
            if not ULib.ucl.groups["vip"] then
                ULib.ucl.addGroup("vip", {}, "user")
                ULib.ucl.groupAllow("vip", "ulx seeasay")
                print("VIP Group created successfully!")
            else
                print("VIP Group already exists")
            end
        end)
    end)
end
