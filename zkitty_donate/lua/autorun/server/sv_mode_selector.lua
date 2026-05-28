util.AddNetworkString("IGS_OpenAdminModeMenu")
util.AddNetworkString("IGS_SelectModeFromAdmin")

net.Receive("IGS_SelectModeFromAdmin", function(len, ply)
    local modeId = net.ReadString()
    
    if zb and zb.modes and zb.modes[modeId] and modeId ~= "event" then
        NextRound(modeId)
        
        local modeName = zb.modes[modeId].PrintName or modeId
        
        for _, p in ipairs(player.GetAll()) do
            p:ChatPrint(ply:Nick() .. " купил '" .. modeName .. "' за 100 pts!!!")
        end
        
        ply:ChatPrint("Вы выбрали режим: " .. modeName .. ". Он будет запущен в следующем раунде!")
        
        if IGS and IGS.RemovePlayerPurchase then
            local purchases = IGS.PlayerPurchases(ply)
            if purchases then
                for invId, purchase in pairs(purchases) do
                    if purchase.uid == "mode_selector" then
                        IGS.RemovePlayerPurchase(ply, invId)
                        break
                    end
                end
            end
        end
    else
        ply:ChatPrint("Ошибка: выбранный режим недоступен!")
    end
end)
