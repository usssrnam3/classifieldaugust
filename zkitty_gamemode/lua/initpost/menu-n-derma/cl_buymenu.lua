local zcity = zcity or {}
zcity.store = zcity.store or {}
zcity.store.colors = {
    primary = hg and hg.VGUI.MainColor or Color(150, 0, 0),
    primaryHover = vulcan and vulcan.util.OffsetColor(hg and hg.VGUI.MainColor or Color(150, 0, 0), 30) or Color(190, 30, 30),
    background = hg and hg.VGUI.BackgroundColor or Color(25, 25, 35, 240),
    dark = Color(15, 15, 20, 250),
    outline = Color(150, 0, 0, 80),
    textMain = color_white,
    textSub = Color(180, 180, 180),
    success = Color(64, 185, 85),
    error = Color(212, 44, 44),
    log = Color(200, 200, 200),
    softLine = Color(255, 255, 255, 10)
}

zcity.store.materials = {
    coin = Material("pluv/pluv.png", "smooth noclamp")
}

zcity.store.fonts = {
    title = jct.Font("Bahnschrift@32", "weight:800"),
    header = jct.Font("Bahnschrift@24", "weight:600"),
    itemTitle = jct.Font("Bahnschrift@18", "weight:600"),
    itemDesc = jct.Font("Bahnschrift@14", "weight:400"),
    price = jct.Font("Bahnschrift@20", "weight:800"),
    tag = jct.Font("Bahnschrift@12", "weight:800"),
    btn = jct.Font("Bahnschrift@16", "weight:600"),
    log = jct.Font("Bahnschrift@14", "weight:400"),
    notifyTitle = jct.Font("Bahnschrift@16", "weight:600"),
    notifyDesc = jct.Font("Bahnschrift@14", "weight:400")
}

-- ИЗМЕНЕНИЕ: Определяем URL-заглушку прямо здесь
local placeholderIconURL = "https://github.com/bebebe3/papochka-ahh/blob/main/7041b43eca56202cc42cf74cc1d6e752.jpg?raw=true"

local function SW(val) return vulcan and vulcan.scale and vulcan.scale.Width(val) or (val / 1920 * ScrW()) end
local function SH(val) return vulcan and vulcan.scale and vulcan.scale.Height(val) or (val / 1080 * ScrH()) end

local colors = zcity.store.colors
local fonts = zcity.store.fonts

local ITEM = {}

function ITEM:Init()
    self:SetText("")
    self.state = { hover = 0 }
end

function ITEM:SetItem(cat, name, data, isOwned)
    self.cat = cat
    self.name = name
    self.data = data
    self.isOwned = isOwned
    
    -- ИЗМЕНЕНИЕ: Полностью переписана логика поиска иконки
    local icon = data.Icon -- 1. Сначала проверяем кастомную иконку из конфига

    if not icon or icon == "" then -- 2. Если ее нет, ищем стандартную
        local weapon = weapons.GetStored(data.ItemClass)
        local ent = scripted_ents.GetStored(data.ItemClass)
        icon = (weapon and (weapon.WepSelectIcon2 or weapon.IconOverride)) or (ent and ent.t and ent.t.IconOverride)
    end
    
    if not icon or icon == "none" or icon == "" then -- 3. Если и ее нет, используем заглушку
        icon = placeholderIconURL
    end

    -- Создаем материал из того, что нашли
    if type(icon) == "IMaterial" then
        self.img = icon
    elseif type(icon) == "string" then
        self.img = Material(icon, "smooth mips")
    end


    if data.Attachments and #data.Attachments > 0 then
        self.atts = self:Add("DHorizontalScroller")
        self.atts:SetTall(SH(36))
        self.atts:SetMouseInputEnabled(true)

        local function paintScrollBtn(s, w, h)
            if not s:IsVisible() then return end
            RNDX.Draw(4, 0, 0, w, h, ColorAlpha(colors.dark, s:IsHovered() and 220 or 150))
            RNDX.DrawOutlined(4, 0, 0, w, h, s:IsHovered() and colors.primaryHover or colors.outline, 1)
            draw.SimpleText(s.ZType == "L" and "<" or ">", fonts.tag, w / 2, h / 2, colors.textMain, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if IsValid(self.atts.btnLeft) then
            self.atts.btnLeft.ZType = "L"
            self.atts.btnLeft.Paint = paintScrollBtn
        end
        if IsValid(self.atts.btnRight) then
            self.atts.btnRight.ZType = "R"
            self.atts.btnRight.Paint = paintScrollBtn
        end

        for _, attName in ipairs(data.Attachments) do
            local attIcon = hg.attachmentsIcons and hg.attachmentsIcons[attName]

            local attPnl = vgui.Create("Panel", self.atts)
            attPnl:SetSize(SH(30) + SW(6), SH(30))

            local btn = vgui.Create("DImageButton", attPnl)
            btn:SetImage(attIcon or "icons/error.png")
            btn:SetSize(SH(30), SH(30))
            btn.DoClick = function()
                net.Start("tdm_buyitem")
                net.WriteTable({cat, name, attName})
                net.SendToServer()
            end
            btn.PaintOver = function(s, w, h)
                if s:IsHovered() then
                    RNDX.DrawOutlined(4, 0, 0, w, h, colors.primary, 1.5)
                end
            end

            self.atts:AddPanel(attPnl)
        end
    end

    local MODE = zb.modes[zb.CROUND] or zb.modes["tdm"]
    if data.Type == "Weapon" then
        local ammoType = nil
        local wepTable = weapons.GetStored(data.ItemClass)
        local maxDepth = 10

        while wepTable and maxDepth > 0 do
            if wepTable.Primary and type(wepTable.Primary) == "table" and wepTable.Primary.Ammo and wepTable.Primary.Ammo ~= "none" and wepTable.Primary.Ammo ~= "" then
                ammoType = string.lower(wepTable.Primary.Ammo)
                break
            end
            if wepTable.Ammo then
                ammoType = string.lower(wepTable.Ammo)
                break
            end
            if wepTable.PrimaryAmmo then
                ammoType = string.lower(wepTable.PrimaryAmmo)
                break
            end
            if wepTable.Base then
                wepTable = weapons.GetStored(wepTable.Base)
            else
                break
            end
            maxDepth = maxDepth - 1
        end

        if ammoType then
            ammoType = string.Replace(ammoType, " ", "")
            local targetClass = "ent_ammo_" .. ammoType
            local ammoItems = MODE.BuyItems["Ammo"]

            if ammoItems then
                for k, v in pairs(ammoItems) do
                    if k == "Priority" then continue end
                    local vClass = string.lower(v.ItemClass or "")
                    if vClass == targetClass then
                        self.ammoName = k
                        self.ammoData = v
                        break
                    end
                end

                if not self.ammoName then
                    for k, v in pairs(ammoItems) do
                        if k == "Priority" then continue end
                        local vClass = string.lower(v.ItemClass or "")
                        if string.find(vClass, ammoType, 1, true) then
                            self.ammoName = k
                            self.ammoData = v
                            break
                        end
                    end
                end
            end
        end
    end

if self.ammoName and self.ammoData then
        local displayName = string.upper(self.ammoName)
        surface.SetFont(fonts.tag)
        local tW = surface.GetTextSize(displayName)
        self.ammoBtnW = math.max(SW(60), tW + SW(16))

        self.ammoBtn = self:Add("DButton")
        self.ammoBtn:SetText("")
        self.ammoBtn:SetSize(self.ammoBtnW, SH(36))
        self.ammoBtn:SetMouseInputEnabled(true)
        self.ammoBtn.hoverAlpha = 0
        self.ammoBtn.Paint = function(s, w, h)
            s.hoverAlpha = math.Approach(s.hoverAlpha, s:IsHovered() and 255 or 0, FrameTime() * 1200)
            local hoverProgress = s.hoverAlpha / 255

            RNDX.Draw(6, 0, 0, w, h, colors.dark)

            if hoverProgress > 0 then
                RNDX.Draw(6, 0, 0, w, h, ColorAlpha(colors.primary, hoverProgress * 30))
                RNDX.DrawOutlined(6, 0, 0, w, h, ColorAlpha(colors.primaryHover, hoverProgress * 255), 1)
            end

            if hoverProgress < 1 then
                RNDX.DrawOutlined(6, 0, 0, w, h, ColorAlpha(colors.outline, (1 - hoverProgress) * colors.outline.a), 1)
            end

            draw.SimpleText(displayName, fonts.tag, w / 2, h / 2 - SH(6), colors.textMain, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("$" .. (self.ammoData.Price or 0), fonts.tag, w / 2, h / 2 + SH(6), colors.success, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        self.ammoBtn.DoClick = function()
            net.Start("tdm_buyitem")
            net.WriteTable({"Ammo", self.ammoName})
            net.SendToServer()
        end
    end
end

function ITEM:Think()
    local main = TDM_OpenedBuyMenu
    if not IsValid(main) then return end

    if IsValid(LocalPlayer()) and self.data and self.data.ItemClass then
        self.isOwned = LocalPlayer():HasWeapon(self.data.ItemClass)
    end

    local delay = (self.index or 0) * 0.04
    local animProgress = math.Clamp(CurTime() - (main.state.switchTime + delay), 0, 0.5) / 0.5
    local eased = 1 - math.pow(1 - animProgress, 4)
    local ySlide = (1 - eased) * SH(20)

    local pad = SW(12)
    local w, h = self:GetWide(), self:GetTall()
    local ammoW = IsValid(self.ammoBtn) and self.ammoBtnW or 0

    if IsValid(self.atts) then
        self.atts:SetPos(pad, ySlide + h - SH(45))
        self.atts:SetWide(w - pad * 2 - (ammoW > 0 and (ammoW + SW(8)) or 0))
    end

    if IsValid(self.ammoBtn) then
        self.ammoBtn:SetPos(w - pad - ammoW, ySlide + h - SH(45))
    end
end

function ITEM:Paint(w, h)
    local main = TDM_OpenedBuyMenu
    if not IsValid(main) then return end

    local delay = (self.index or 0) * 0.04
    local animProgress = math.Clamp(CurTime() - (main.state.switchTime + delay), 0, 0.5) / 0.5
    local eased = 1 - math.pow(1 - animProgress, 4)

    local alpha = eased * (main.state.alpha / 255)
    local ySlide = (1 - eased) * SH(20)

    surface.SetAlphaMultiplier(alpha)

    self.state.hover = math.Approach(self.state.hover, self:IsHovered() and 255 or 0, FrameTime() * 1200)
    local hoverProgress = self.state.hover / 255
    local drawY = ySlide

    RNDX.Draw(8, 0, drawY, w, h, colors.dark)

    if self.isOwned then
        RNDX.Draw(8, 0, drawY, w, h, ColorAlpha(colors.success, 5 + hoverProgress * 25))
        RNDX.DrawOutlined(8, 0, drawY, w, h, ColorAlpha(colors.success, 100 + hoverProgress * 155), 1)
    else
        if hoverProgress > 0 then
            RNDX.Draw(8, 0, drawY, w, h, ColorAlpha(colors.primary, hoverProgress * 30))
            RNDX.DrawOutlined(8, 0, drawY, w, h, ColorAlpha(colors.primaryHover, hoverProgress * 255), 1.2)
        end
        if hoverProgress < 1 then
            RNDX.DrawOutlined(8, 0, drawY, w, h, ColorAlpha(colors.outline, (1 - hoverProgress) * colors.outline.a), 1)
        end
    end

    local pad = SW(12)
    local priceStr = "$" .. (self.data.Price or 0)

    draw.SimpleText(self.name, fonts.itemTitle, pad, drawY + SH(12), colors.textMain, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(priceStr, fonts.price, w - pad, drawY + SH(12), colors.success, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    if self.isOwned then
        draw.SimpleText("EQUIPPED", fonts.tag, w - pad, drawY + SH(28), colors.success, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    if self.img then
        local iW, iH = w * 0.75, h * 0.45
        surface.SetMaterial(self.img)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(w/2 - iW/2, drawY + SH(50), iW, iH)
    end

    surface.SetAlphaMultiplier(1)
end

function ITEM:DoClick()
    net.Start("tdm_buyitem")
    net.WriteTable({self.cat, self.name})
    net.SendToServer()
end

vgui.Register("TDM_BuyItem", ITEM, "DButton")

local MAIN = {}

function MAIN:Init()
    local startTime = zb.ROUND_START or CurTime()
    if startTime + 40 < CurTime() then self:Remove() return end

    self:SetSize(SW(1000), SH(750))
    self:Center()
    self:MakePopup()

    self.state = { alpha = 0, yOff = SH(30), contentAlpha = 0, contentX = SW(20) }
    self.curTw = hg.tween.new(0.4, self.state, { alpha = 255, yOff = 0 }, "outQuint")

    self.header = self:Add("Panel")
    self.header:Dock(TOP)
    self.header:SetTall(SH(75))
    self.header.Paint = function(s, w, h)
        RNDX.Draw(12, 0, 0, w, h, colors.dark, RNDX.NO_BL + RNDX.NO_BR)
        RNDX.Draw(0, 0, h - 2, w, 2, colors.primary)
        draw.SimpleText("EQUIPMENT", fonts.header, SW(25), h / 2, colors.textMain, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local money = LocalPlayer():GetNWInt("TDM_Money", 0)
        draw.SimpleText("$" .. string.Comma(money), fonts.header, w - SW(80), h / 2, colors.success, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    self.btnClose = self.header:Add("DButton")
    self.btnClose:SetText("✕")
    self.btnClose:SetFont(fonts.header)
    self.btnClose:SetTextColor(colors.textSub)
    self.btnClose:Dock(RIGHT)
    self.btnClose:SetWide(SW(60))
    self.btnClose.Paint = function(s, w, h)
        s:SetTextColor(s:IsHovered() and colors.primary or colors.textSub)
    end
    self.btnClose.DoClick = function() self:Close() end

    self.side = self:Add("DScrollPanel")
    self.side:Dock(LEFT)
    self.side:SetWide(SW(200))
    self.side:GetCanvas():DockPadding(SW(12), SH(15), SW(12), SH(15))
    self.side.Paint = function(s, w, h)
        RNDX.Draw(0, 0, 0, w, h, ColorAlpha(color_black, 100))
        RNDX.Draw(0, w - 1, 0, 1, h, ColorAlpha(colors.outline, 40))
    end

    local sideVBar = self.side:GetVBar()
    sideVBar:SetWide(0)
    sideVBar:SetHideButtons(true)

    self.footer = self:Add("Panel")
    self.footer:Dock(BOTTOM)
    self.footer:SetTall(SH(40))
    self.footer.Paint = function(s, w, h)
        local timeL = zb.ROUND_START or CurTime()
        local timeLeft = math.max(0, timeL + 40 - CurTime())
        draw.SimpleText("Preparation ends in: " .. string.FormattedTime(timeLeft, "%02i:%02i"), fonts.itemDesc, w / 2, h / 2, colors.textSub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.scroll = self:Add("DScrollPanel")
    self.scroll:Dock(FILL)

    local sbar = self.scroll:GetVBar()
    sbar:SetWide(SW(6))
    sbar:SetHideButtons(true)
    sbar:DockMargin(0, SH(10), SW(6), SH(10))
    sbar.Paint = function(s, w, h) RNDX.Draw(3, 0, 0, w, h, ColorAlpha(colors.outline, 20)) end
    sbar.btnGrip.Paint = function(s, w, h) RNDX.Draw(3, 0, 0, w, h, colors.primary) end

    self.grid = self.scroll:Add("Panel")
    self.grid:Dock(TOP)
    self.grid.Items = {}
    self.grid.PerformLayout = function(s, w, h)
        local count = 3
        local spacing = SW(15)
        local border = SW(20)
        local itemW = (w - (border * 2) - (spacing * (count - 1))) / count
        local x, y = border, border

        for i, pnl in ipairs(s.Items) do
            if not IsValid(pnl) then continue end
            pnl:SetSize(itemW, pnl.targetH or SH(190))
            pnl:SetPos(x, y)
            if i % count == 0 then
                x = border
                y = y + pnl:GetTall() + spacing
            else
                x = x + itemW + spacing
            end
        end

        local rows = math.ceil(#s.Items / count)
        local itemHeight = s.Items[1] and s.Items[1]:GetTall() or SH(190)
        local totalH = (rows * itemHeight) + (math.max(0, rows - 1) * spacing) + (border * 2)
        s:SetTall(totalH)
    end

    self.tabs = {}
    self.activeTab = nil

    local MODE = zb.modes[zb.CROUND] or zb.modes["tdm"]
    if not MODE or not MODE.BuyItems then 
        self:Remove() 
        return 
    end
    
    local sorted = {}
    for catName, _ in SortedPairsByMemberValue(MODE.BuyItems, "Priority") do
        sorted[#sorted + 1] = catName
        self:AddTab(catName)
    end

    if sorted[1] then self:SwitchTab(sorted[1]) end
end

function MAIN:AddTab(name)
    local btn = self.side:Add("DButton")
    btn:SetText(string.utf8upper(name))
    btn:SetFont(fonts.itemTitle)
    btn:Dock(TOP)
    btn:SetTall(SH(50))
    btn:DockMargin(0, 0, 0, SH(10))
    btn.Paint = function(s, w, h)
        local active = self.activeTab == name
        if active then
            RNDX.Draw(8, 0, 0, w, h, colors.primary)
            s:SetTextColor(colors.textMain)
        else
            RNDX.Draw(8, 0, 0, w, h, ColorAlpha(colors.dark, 150))
            RNDX.DrawOutlined(8, 0, 0, w, h, colors.outline, 1)
            s:SetTextColor(s:IsHovered() and colors.primary or colors.textSub)
        end
    end
    btn.DoClick = function() self:SwitchTab(name) end
    self.tabs[name] = btn
end

function MAIN:SwitchTab(name)
    if self.activeTab == name then return end
    self.activeTab = name

    self.state.switchTime = CurTime()
    self.state.contentAlpha = 255

    local MODE = zb.modes[zb.CROUND] or zb.modes["tdm"]
    if not MODE or not MODE.BuyItems then return end

    for _, v in ipairs(self.grid.Items) do if IsValid(v) then v:Remove() end end
    self.grid.Items = {}

    local items = MODE.BuyItems[name]
    if not items then return end
    
    local itemsToCreate = {}
    local ply = LocalPlayer()

    for itemName, itemData in pairs(items) do
        if itemName == "Priority" then continue end
        itemsToCreate[#itemsToCreate + 1] = {
            name = itemName,
            data = itemData,
            owned = ply:HasWeapon(itemData.ItemClass)
        }
    end

    table.sort(itemsToCreate, function(a, b)
        if a.owned ~= b.owned then
            return a.owned
        end
        return a.name < b.name
    end)

    for i, itemData in ipairs(itemsToCreate) do
        local card = vgui.Create("TDM_BuyItem", self.grid)
        card.index = i
        -- ИЗМЕНЕНИЕ: Устанавливаем одинаковую высоту для всех карточек
        card.targetH = SH(200)
        card:SetItem(name, itemData.name, itemData.data, itemData.owned)
        self.grid.Items[#self.grid.Items + 1] = card
    end

    self.scroll:GetVBar():SetScroll(0)
    self.grid:InvalidateLayout(true)
end

function MAIN:Close()
    if self.closing then return end
    self.closing = true
    self.curTw = hg.tween.new(0.3, self.state, { alpha = 0, yOff = SH(30) }, "inQuart")
    timer.Simple(0.3, function() if IsValid(self) then self:Remove() end end)
end

function MAIN:Think()
    if self.curTw then self.curTw:update(FrameTime()) end
    if self.contentTw then self.contentTw:update(FrameTime()) end
    self:SetAlpha(self.state.alpha)
    self:SetPos(ScrW() / 2 - self:GetWide() / 2, ScrH() / 2 - self:GetTall() / 2 + self.state.yOff)

    local startTime = zb.ROUND_START or CurTime()
    if not LocalPlayer():Alive() or startTime + 40.2 < CurTime() then
        self:Close()
    end
end

function MAIN:Paint(w, h)
    local a = self.state.alpha
    RNDX.DrawShadows(16, 0, 0, w, h, ColorAlpha(color_black, a * 0.7), 40, 40)
    if hg and hg.DrawBlur then hg.DrawBlur(self, (a / 255) * 8) end
    RNDX.Draw(16, 0, 0, w, h, ColorAlpha(colors.background, a))
    RNDX.DrawOutlined(16, 0, 0, w, h, ColorAlpha(colors.primary, a * 0.4), 1)
end

vgui.Register("TDM_BuyMenu_New", MAIN, "EditablePanel")

net.Receive("tdm_open_buymenu", function()
    local startTime = zb.ROUND_START or CurTime()
    if startTime + 40 < CurTime() then return end
    if IsValid(TDM_OpenedBuyMenu) then TDM_OpenedBuyMenu:Close()
    else TDM_OpenedBuyMenu = vgui.Create("TDM_BuyMenu_New") end
end)