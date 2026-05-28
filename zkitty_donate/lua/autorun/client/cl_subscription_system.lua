if CLIENT then
    local COL_RED = Color(180, 20, 20, 255)
    local COL_WHITE = Color(240, 240, 240, 255)
    local COL_GRAY = Color(120, 120, 120, 255)
    local COL_GOLD = Color(220, 180, 50, 255)
    
    local activeSubFrame = nil
    
    local function BlurBG(panel)
        local x, y = panel:LocalToScreen(0, 0)
        local mat = Material("pp/blurscreen")
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        for i = 1, 5 do
            mat:SetFloat("$blur", i * 2)
            mat:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
        end
        surface.SetDrawColor(0, 0, 0, 220)
        surface.DrawRect(0, 0, panel:GetWide(), panel:GetTall())
    end
    
    local function OpenRenewalPanel(subId, subName, price)
        if IsValid(activeSubFrame) then activeSubFrame:Remove() end
        
        local frame = vgui.Create("EditablePanel")
        frame:SetSize(ScrW(), ScrH())
        frame:SetPos(0, 0)
        frame:MakePopup()
        activeSubFrame = frame
        
        frame.Paint = function(self, w, h)
            BlurBG(self)
            draw.SimpleText("ПОДПИСКА ИСТЕКЛА", "DermaLarge", w/2, h/2 - 100, COL_RED, TEXT_ALIGN_CENTER)
            draw.SimpleText("Ваша подписка на " .. subName .. " истекла!", "DermaDefaultBold", w/2, h/2 - 50, COL_WHITE, TEXT_ALIGN_CENTER)
            draw.SimpleText("Стоимость продления: " .. price .. " pts", "DermaDefault", w/2, h/2 - 20, COL_GRAY, TEXT_ALIGN_CENTER)
        end
        
        local btnRenew = vgui.Create("DButton", frame)
        btnRenew:SetSize(200, 50)
        btnRenew:SetPos(ScrW()/2 - 210, ScrH()/2 + 30)
        btnRenew:SetText("")
        btnRenew.Paint = function(s, w, h)
            draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and Color(0, 180, 0) or Color(0, 100, 0))
            surface.SetDrawColor(Color(0, 255, 0))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("Продлить", "DermaLarge", w/2, h/2, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btnRenew.DoClick = function()
            net.Start("IGS_RenewSubscription")
                net.WriteString(subId)
            net.SendToServer()
            frame:Remove()
        end
        
        local btnClose = vgui.Create("DButton", frame)
        btnClose:SetSize(200, 50)
        btnClose:SetPos(ScrW()/2 + 10, ScrH()/2 + 30)
        btnClose:SetText("")
        btnClose.Paint = function(s, w, h)
            draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and COL_RED or Color(50, 15, 15))
            surface.SetDrawColor(COL_RED)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("Закрыть", "DermaLarge", w/2, h/2, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btnClose.DoClick = function()
            frame:Remove()
        end
        
        surface.PlaySound("ambient/alarms/warningbell1.wav")
    end
    
    net.Receive("IGS_SubscriptionExpired", function()
        local subId = net.ReadString()
        local subName = net.ReadString()
        local price = net.ReadUInt(16)
        
        OpenRenewalPanel(subId, subName, price)
    end)

    local subscriptionData = {
        sub_mellstroy = {model = "models/mellstroy/mellstroy.mdl",                      name = "Меллстрой",   price = 999},
        sub_hachi     = {model = "models/dejtriyev/armen_06/male_06.mdl",               name = "Хачина",      price = 899},
        sub_walter    = {model = "models/walterwhite/Playermodels/walterwhitechem.mdl", name = "Валтер Вайт", price = 899},
        sub_priest    = {model = "models/wassim/priest/6orthodoxpriest.mdl",            name = "Батюшка",     price = 499},
        sub_chigurh   = {model = "models/Anton Chigurh/Anton Chigurh.mdl",              name = "Антон Чигур", price = 899},
    }

    local function MakeModel(parent, mdlPath, x, y, w, h)
        local mdl = vgui.Create("DModelPanel", parent)
        mdl:SetSize(w, h) mdl:SetPos(x, y) mdl:SetModel(mdlPath)
        mdl.LayoutEntity = function(s, e)
            if IsValid(e) then e:SetAngles(Angle(0, RealTime() * 30, 0)) end
        end
        local ent = mdl:GetEntity()
        if IsValid(ent) then
            local mn, mx = ent:GetRenderBounds()
            local sz = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z)
            mdl:SetCamPos(Vector(sz * 1.3, sz * 0.3, sz * 0.6))
            mdl:SetLookAt((mn + mx) / 2)
        end
        return mdl
    end

    local function OpenSubscriptionManager(subId, data)
        if IsValid(activeSubFrame) then activeSubFrame:Remove() end

        local frame = vgui.Create("EditablePanel")
        frame:SetSize(ScrW(), ScrH()) frame:SetPos(0, 0) frame:MakePopup()
        activeSubFrame = frame

        MakeModel(frame, data.model, ScrW()/2 - 150, ScrH()/2 - 220, 300, 280)

        local isEquipped = LocalPlayer():GetNWString("EquippedSkin", "") == data.model

        frame.Paint = function(self, w, h)
            BlurBG(self)
            draw.SimpleText(data.name, "DermaLarge", w/2, h/2 + 65, COL_WHITE, TEXT_ALIGN_CENTER)
            draw.SimpleText("Подписка на 30 дней", "DermaDefaultBold", w/2, h/2 + 95, COL_GRAY, TEXT_ALIGN_CENTER)
        end

        local btnEquip = vgui.Create("DButton", frame)
        btnEquip:SetSize(200, 44) btnEquip:SetPos(ScrW()/2 - 210, ScrH()/2 + 130) btnEquip:SetText("")
        
        -- Функция для обновления состояния кнопки
        local function UpdateButton()
            isEquipped = LocalPlayer():GetNWString("EquippedSkin", "") == data.model
        end
        
        btnEquip.Paint = function(s, w, h)
            UpdateButton() -- Обновляем состояние каждый кадр
            local color = isEquipped and Color(180, 20, 20) or Color(20, 120, 20)
            local hoverColor = isEquipped and Color(200, 40, 40) or Color(40, 140, 40)
            draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and hoverColor or color)
            surface.SetDrawColor(isEquipped and COL_RED or Color(0, 255, 0))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText(isEquipped and "Снять" or "Надеть", "DermaDefaultBold", w/2, h/2, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        btnEquip.DoClick = function()
            if isEquipped then
                net.Start("IGS_UnequipSkin") net.SendToServer()
            else
                net.Start("IGS_EquipSubSkin") net.WriteString(subId) net.SendToServer()
            end
            -- Не закрываем панель сразу, даем время на обновление
            timer.Simple(0.1, function()
                if IsValid(frame) then
                    UpdateButton()
                end
            end)
        end

        local btnClose = vgui.Create("DButton", frame)
        btnClose:SetSize(200, 44) btnClose:SetPos(ScrW()/2 + 10, ScrH()/2 + 130) btnClose:SetText("")
        btnClose.Paint = function(s, w, h)
            draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and Color(60,60,60) or Color(30,30,30))
            surface.SetDrawColor(COL_GRAY) surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("Закрыть", "DermaDefaultBold", w/2, h/2, COL_GRAY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btnClose.DoClick = function() frame:Remove() end
    end

    hook.Add("Think", "IGS_SubPatch", function()
        if not IGS or not IGS.Activate then return end
        hook.Remove("Think", "IGS_SubPatch")

        local origActivate = IGS.Activate
        IGS.Activate = function(dbID, cb)
            local uid = ""
            if clientInventory and clientInventory[dbID] then
                uid = clientInventory[dbID]
            end

            local subData = subscriptionData[uid]
            if subData then
                OpenSubscriptionManager(uid, subData)
                if cb then cb(false, nil, "") end
                return
            end

            origActivate(dbID, cb)
        end
    end)
end
