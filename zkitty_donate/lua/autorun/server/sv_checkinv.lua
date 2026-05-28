if SERVER then
    util.AddNetworkString("IGS_CheckInv_Open")
    util.AddNetworkString("IGS_CheckInv_Delete")

    concommand.Add("igs_checkinv_test", function(ply)
        ply:ChatPrint("[IGS CheckInv] Команда загружена успешно!")
        ply:ChatPrint("[IGS CheckInv] Ваш статус: " .. ply:GetUserGroup())
        ply:ChatPrint("[IGS CheckInv] IsAdmin: " .. tostring(ply:IsAdmin()))
    end)

    concommand.Add("igs_checkinv", function(ply, cmd, args)
        local ug = ply:GetUserGroup()
        if not ply:IsAdmin() and ug ~= "admin" and ug ~= "superadmin" then
            ply:ChatPrint("Нет доступа!")
            return
        end

        local targetName = table.concat(args, " ")
        if not targetName or targetName == "" then
            ply:ChatPrint("Использование: igs_checkinv <ник>")
            return
        end

        local target = nil
        for _, p in ipairs(player.GetAll()) do
            if string.find(string.lower(p:Nick()), string.lower(targetName), 1, true) then
                target = p
                break
            end
        end

        if not IsValid(target) then
            ply:ChatPrint("Игрок не найден: " .. targetName)
            return
        end

        local inv = IGS.Inventory(target, "map")
        if not inv then
            ply:ChatPrint("Инвентарь пуст или недоступен")
            return
        end

        local items = {}
        for dbID, v in pairs(inv) do
            local ITEM = IGS.GetItemByUID(v.Item)
            table.insert(items, {
                dbID = dbID,
                uid = v.Item,
                name = ITEM and ITEM:Name() or v.Item,
            })
        end

        print("[IGS] Отправляю инвентарь игрока " .. target:Nick() .. " админу " .. ply:Nick() .. ". Предметов: " .. #items)

        net.Start("IGS_CheckInv_Open")
            net.WriteString(target:Nick())
            net.WriteUInt(target:UserID(), 16)
            net.WriteUInt(#items, 16)
            for _, item in ipairs(items) do
                net.WriteUInt(item.dbID, 16)
                net.WriteString(item.uid)
                net.WriteString(item.name)
            end
        net.Send(ply)
        
        ply:ChatPrint("Открыто меню инвентаря для " .. target:Nick() .. " (" .. #items .. " предметов)")
    end)

    net.Receive("IGS_CheckInv_Delete", function(len, ply)
        local ug = ply:GetUserGroup()
        if not ply:IsAdmin() and ug ~= "admin" and ug ~= "superadmin" then return end

        local targetUID = net.ReadUInt(16)
        local dbID = net.ReadUInt(16)

        local target = nil
        for _, p in ipairs(player.GetAll()) do
            if p:UserID() == targetUID then target = p break end
        end

        if not IsValid(target) then return end

        local inv = IGS.Inventory(target, "map")
        if not inv or not inv[dbID] then return end

        IGS.DeletePlayerInventoryItemLocally(target, dbID)
        IGS.DeleteInventoryItem(function(ok)
            if ok then
                ply:ChatPrint("Предмет удалён из инвентаря " .. target:Nick())
            end
        end, dbID)
    end)
end
