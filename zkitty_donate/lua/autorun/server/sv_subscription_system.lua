if SERVER then
    util.AddNetworkString("IGS_SubscriptionExpired")
    util.AddNetworkString("IGS_RenewSubscription")
    util.AddNetworkString("IGS_EquipSubSkin")
    util.AddNetworkString("IGS_UnequipSkin")

    local SUBSCRIPTION_SKINS = {
        sub_mellstroy = {
            model = "models/mellstroy/mellstroy.mdl", 
            name = "Меллстрой", 
            price = 999
        },
        sub_hachi = {
            model = "models/dejtriyev/armen_06/male_06.mdl", 
            name = "Хачина", 
            price = 899
        },
        sub_walter = {
            model = "models/walterwhite/Playermodels/walterwhitechem.mdl", 
            name = "Валтер Вайт", 
            price = 899
        },
        sub_priest = {
            model = "models/wassim/priest/6orthodoxpriest.mdl", 
            name = "Батюшка", 
            price = 499
        },
        sub_chigurh = {
            model = "models/Anton Chigurh/Anton Chigurh.mdl", 
            name = "Антон Чигур", 
            price = 899
        },
    }

    -- Проверка активности подписки
    local function IsSubscriptionActive(ply, subId)
        if not IsValid(ply) or not IGS then return false end
        if not ply:HasPurchase(subId) then return false end

        local inv = IGS.Inventory(ply, "map")
        if not inv then return false end

        for invDbID, invData in pairs(inv) do
            if invData.Item == subId then
                local expireTime = tonumber(invData.Expire) or 0
                if expireTime == 0 or expireTime > os.time() then
                    return true
                end
            end
        end
        return false
    end

    -- Проверка истечения подписок
    local function CheckPlayerSubscriptions(ply)
        if not IsValid(ply) or not IGS then return end

        for subId, data in pairs(SUBSCRIPTION_SKINS) do
            if not ply:HasPurchase(subId) then continue end

            local inv = IGS.Inventory(ply, "map")
            if not inv then continue end

            for invDbID, invData in pairs(inv) do
                if invData.Item ~= subId then continue end

                local expireTime = tonumber(invData.Expire) or 0
                local currentTime = os.time()
                local timeLeft = expireTime - currentTime

                -- Подписка истекла
                if expireTime > 0 and timeLeft <= 0 then
                    -- Снимаем скин если он был надет
                    if ply:GetNWString("EquippedSkin", "") == data.model then
                        ply:SetNWString("EquippedSkin", "")
                        ply:ChatPrint("Скин " .. data.name .. " снят - подписка истекла!")
                    end
                    
                    -- Показываем уведомление о продлении
                    net.Start("IGS_SubscriptionExpired")
                        net.WriteString(subId)
                        net.WriteString(data.name)
                        net.WriteUInt(data.price, 16)
                    net.Send(ply)
                    
                -- Предупреждение за день до истечения
                elseif expireTime > 0 and timeLeft <= 86400 and timeLeft > 82800 then
                    local hoursLeft = math.floor(timeLeft / 3600)
                    ply:ChatPrint("Подписка на " .. data.name .. " истекает через " .. hoursLeft .. " часов!")
                end
            end
        end
    end

    -- Хуки и таймеры
    hook.Add("PlayerInitialSpawn", "SubSystem_CheckOnJoin", function(ply)
        timer.Simple(5, function()
            if IsValid(ply) then
                CheckPlayerSubscriptions(ply)
            end
        end)
    end)

    timer.Create("SubSystem_CheckAll", 3600, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            CheckPlayerSubscriptions(ply)
        end
    end)

    -- Продление подписки
    net.Receive("IGS_RenewSubscription", function(len, ply)
        if not IsValid(ply) then return end

        local subId = net.ReadString()
        local skinData = SUBSCRIPTION_SKINS[subId]

        if not skinData then
            ply:ChatPrint("Ошибка: подписка не найдена")
            return
        end

        if ply:GetIGSFunds() < skinData.price then
            ply:ChatPrint("Недостаточно поинтов! Нужно: " .. skinData.price .. " pts")
            return
        end

        local ITEM = IGS.GetItemByUID(subId)
        if not ITEM then
            ply:ChatPrint("Ошибка: предмет не найден")
            return
        end

        ply:TakeIGSFunds(skinData.price, "Продление подписки: " .. skinData.name)

        IGS.AddToInventory(ply, subId, function(newDbID)
            if newDbID then
                IGS.PlayerPurchases(ply)[subId] = true
                ply:ChatPrint("Подписка на " .. skinData.name .. " продлена на 30 дней!")
            else
                ply:AddIGSFunds(skinData.price, "Возврат за ошибку продления")
                ply:ChatPrint("Ошибка продления подписки")
            end
        end)
    end)

    -- Надеть скин
    net.Receive("IGS_EquipSubSkin", function(len, ply)
        if not IsValid(ply) then return end
        
        local subId = net.ReadString()
        local skinData = SUBSCRIPTION_SKINS[subId]
        
        if not skinData then 
            ply:ChatPrint("Ошибка: скин не найден")
            return 
        end

        if not IsSubscriptionActive(ply, subId) then
            ply:ChatPrint("Подписка на " .. skinData.name .. " неактивна или истекла!")
            return
        end
        
        ply:SetNWString("EquippedSkin", skinData.model)
        ply:ChatPrint("Скин " .. skinData.name .. " надет!")
    end)

    -- Снять скин
    net.Receive("IGS_UnequipSkin", function(len, ply)
        if not IsValid(ply) then return end
        
        ply:SetNWString("EquippedSkin", "")
        ply:ChatPrint("Скин снят!")
    end)

    -- Применение скина к игроку
    hook.Add("PlayerSpawn", "SubSystem_ApplySkin", function(ply)
        timer.Simple(0.1, function()
            if not IsValid(ply) then return end
            
            local equippedSkin = ply:GetNWString("EquippedSkin", "")
            if equippedSkin ~= "" then
                -- Проверяем что подписка все еще активна
                local isActive = false
                for subId, skinData in pairs(SUBSCRIPTION_SKINS) do
                    if skinData.model == equippedSkin and IsSubscriptionActive(ply, subId) then
                        isActive = true
                        break
                    end
                end
                
                if isActive then
                    ply:SetModel(equippedSkin)
                else
                    -- Снимаем скин если подписка неактивна
                    ply:SetNWString("EquippedSkin", "")
                end
            end
        end)
    end)

    -- Консольная команда для проверки подписок (для админов)
    concommand.Add("sub_check", function(ply, cmd, args)
        if not ply:IsAdmin() then return end
        
        local target = ply
        if args[1] then
            target = player.GetBySteamID(args[1]) or player.GetByName(args[1])
        end
        
        if not IsValid(target) then
            ply:ChatPrint("Игрок не найден")
            return
        end
        
        ply:ChatPrint("=== Подписки игрока " .. target:Name() .. " ===")
        for subId, skinData in pairs(SUBSCRIPTION_SKINS) do
            local active = IsSubscriptionActive(target, subId)
            ply:ChatPrint(skinData.name .. ": " .. (active and "АКТИВНА" or "НЕАКТИВНА"))
        end
    end)
end