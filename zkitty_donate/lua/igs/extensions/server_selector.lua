
if CLIENT then
    local selectedServer = nil
    
    hook.Add("IGS.OnItemInfoOpen", "ServerSelector", function(ITEM, fr)
        if not IsValid(fr) or not IsValid(fr.act) then return end
        if IGS.SERVERS.TOTAL <= 1 then return end
        local serverPanel = uigs.Create("Panel", function(panel)
            panel:Dock(TOP)
            panel:SetTall(60)
            panel:DockMargin(0, 5, 0, 5)
            
            panel.Paint = function(self, w, h)
                draw.RoundedBox(4, 0, 0, w, h, Color(30, 30, 30, 200))
                draw.SimpleText("Выберите сервер:", "igs.18", 10, 10, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end, fr.act)
        
        -- Создаем кнопки для каждого сервера
        local buttonContainer = uigs.Create("Panel", function(container)
            container:Dock(FILL)
            container:DockMargin(10, 30, 10, 5)
            container.Paint = function() end
        end, serverPanel)
        
        local currentServer = IGS.SERVERS:ID()
        selectedServer = currentServer
        
        local buttons = {}
        local buttonWidth = (buttonContainer:GetWide() - 10) / math.min(IGS.SERVERS.TOTAL, 3)
        
        local x = 0
        for serverID, serverName in pairs(IGS.SERVERS.MAP) do
            local btn = uigs.Create("igs_button", function(button)
                button:SetPos(x, 0)
                button:SetSize(buttonWidth - 5, 20)
                button:SetText(serverName)
                
                if serverID == currentServer then
                    button:SetActive(true)
                end
                
                button.DoClick = function(self)
                    selectedServer = serverID
                    
                    for _, otherBtn in pairs(buttons) do
                        otherBtn:SetActive(false)
                    end
                    self:SetActive(true)
                end
                
                table.insert(buttons, button)
            end, buttonContainer)
            
            x = x + buttonWidth
        end
    end)
    
    local oldPurchase = IGS.Purchase
    function IGS.Purchase(itemUID, callback)
        if selectedServer and selectedServer ~= IGS.SERVERS:ID() then
            net.Start("IGS.PurchaseOnServer")
            net.WriteString(itemUID)
            net.WriteUInt(selectedServer, 16)
            net.SendToServer()
            
            if callback then
                timer.Simple(0.5, function()
                    callback(nil, 0)
                end)
            end
        else
            oldPurchase(itemUID, callback)
        end
    end
end

if SERVER then
    util.AddNetworkString("IGS.PurchaseOnServer")
    
    net.Receive("IGS.PurchaseOnServer", function(len, ply)
        local itemUID = net.ReadString()
        local serverID = net.ReadUInt(16)
        
        local ITEM = IGS.GetItemByUID(itemUID)
        if not ITEM or ITEM.isnull then
            ply:ChatPrint("Ошибка: предмет не найден")
            return
        end
        
        local price = ITEM:GetPrice(ply)
        if not IGS.CanAfford(ply, price) then
            ply:ChatPrint("Недостаточно средств")
            return
        end
        
        IGS.TakeFunds(ply:SteamID64(), price, function(ok, errMsg)
            if not ok then
                ply:ChatPrint("Ошибка покупки: " .. (errMsg or "неизвестная ошибка"))
                return
            end
            
            IGS.StorePurchase(ply:SteamID64(), itemUID, ITEM:Term(), serverID, function(dbID)
                if dbID then
                    local serverName = IGS.SERVERS(serverID) or "Сервер #" .. serverID
                    ply:ChatPrint("Покупка успешна! Предмет будет доступен на сервере: " .. serverName)
                    hook.Run("IGS.PlayerPurchased", ply, ITEM, dbID)
                else
                    ply:ChatPrint("Ошибка создания покупки")
                end
            end)
        end)
    end)
end
