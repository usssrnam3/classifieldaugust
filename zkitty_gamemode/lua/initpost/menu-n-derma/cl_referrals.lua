local PANEL = {}

local function SW(val)
    return vulcan and vulcan.scale and vulcan.scale.Width(val) or (val / 1920 * ScrW())
end

local function SH(val)
    return vulcan and vulcan.scale and vulcan.scale.Height(val) or (val / 1080 * ScrH())
end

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

local function SW(val)
    return vulcan and vulcan.scale and vulcan.scale.Width(val) or (val / 1920 * ScrW())
end

local function SH(val)
    return vulcan and vulcan.scale and vulcan.scale.Height(val) or (val / 1080 * ScrH())
end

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

function PANEL:Init()
    local w, h = SW(800), SH(600)
    self:SetSize(w, h)
    self:Center()
    self:MakePopup()
    self.state = {
        alpha = 0,
        yOff = SH(40)
    }

    self.twIn = hg.tween.new(0.4, self.state, {
        alpha = 255,
        yOff = 0
    }, "outCubic")

    self.twOut = hg.tween.new(0.3, self.state, {
        alpha = 0,
        yOff = SH(40)
    }, "inCubic")

    self.curTw = self.twIn
    self.closing = false
    self.header = self:Add("Panel")
    self.header:Dock(TOP)
    self.header:SetTall(SH(60))
    self.title = self.header:Add("DLabel")
    self.title:SetText("РЕФЕРАЛЬНАЯ СИСТЕМА")
    self.title:SetFont(zcity.store.fonts.header)
    self.title:SetTextColor(zcity.store.colors.textMain)
    self.title:Dock(LEFT)
    self.title:DockMargin(SW(20), 0, 0, 0)
    self.title:SizeToContentsX()
    self.btnClose = self.header:Add("DButton")
    self.btnClose:SetText("✕")
    self.btnClose:SetFont(zcity.store.fonts.header)
    self.btnClose:SetTextColor(zcity.store.colors.textSub)
    self.btnClose:Dock(RIGHT)
    self.btnClose:DockMargin(0, 0, SW(15), 0)
    self.btnClose:SetWide(SW(40))
    self.btnClose.Paint = function(s, bw, bh) s:SetTextColor(s:IsHovered() and zcity.store.colors.primary or zcity.store.colors.textSub) end
    self.btnClose.DoClick = function() self:Close() end
    self.header.Paint = function(s, w, h)
        RNDX.Draw(12, 0, 0, w, h, zcity.store.colors.dark, RNDX.NO_BL + RNDX.NO_BR)
        surface.SetDrawColor(zcity.store.colors.primary)
        surface.DrawRect(0, h - 2, w, 2)
    end

    self.container = self:Add("Panel")
    self.container:Dock(FILL)
    self.container:DockMargin(SW(20), SH(20), SW(20), SH(20))
    self.leftPanel = self.container:Add("Panel")
    self.leftPanel:Dock(LEFT)
    self.leftPanel:SetWide(SW(340))
    self.myCodeBox = self.leftPanel:Add("Panel")
    self.myCodeBox:Dock(TOP)
    self.myCodeBox:SetTall(SH(160))
    self.myCodeBox.Paint = function(s, w, h)
        RNDX.Draw(8, 0, 0, w, h, zcity.store.colors.dark)
        RNDX.DrawOutlined(8, 0, 0, w, h, zcity.store.colors.outline, 1)
        draw.SimpleText("ВАШ ПРОМОКОД", zcity.store.fonts.itemTitle, w / 2, SH(20), zcity.store.colors.textMain, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        RNDX.Draw(6, SW(20), SH(60), w - SW(40), SH(40), ColorAlpha(color_black, 150))
        draw.SimpleText(self.promoData or "", zcity.store.fonts.price, w / 2, SH(80), zcity.store.colors.primary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.btnCopy = self.myCodeBox:Add("ZCity_Button")
    self.btnCopy:SetSize(SW(160), SH(35))
    self.btnCopy:SetPos(SW(340) / 2 - SW(80), SH(110))
    self.btnCopy:SetLabel("КОПИРОВАТЬ")
    self.btnCopy.DoClick = function()
        SetClipboardText(self.promoData or "")
    end

    self.useCodeBox = self.leftPanel:Add("Panel")
    self.useCodeBox:Dock(TOP)
    self.useCodeBox:DockMargin(0, SH(20), 0, 0)
    self.useCodeBox:SetTall(SH(200))
    self.useCodeBox.Paint = function(s, w, h)
        RNDX.Draw(8, 0, 0, w, h, zcity.store.colors.dark)
        RNDX.DrawOutlined(8, 0, 0, w, h, zcity.store.colors.outline, 1)
        draw.SimpleText("АКТИВАЦИЯ КОДА", zcity.store.fonts.itemTitle, w / 2, SH(20), zcity.store.colors.textMain, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        if self.isUsed then draw.SimpleText("Вы уже использовали промокод", zcity.store.fonts.itemDesc, w / 2, SH(100), zcity.store.colors.textSub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
    end

    self.entryBg = self.useCodeBox:Add("Panel")
    self.entryBg:SetSize(SW(300), SH(45))
    self.entryBg:SetPos(SW(20), SH(60))
    self.entry = self.entryBg:Add("DTextEntry")
    self.entry:Dock(FILL)
    self.entry:DockMargin(SW(10), SH(5), SW(10), SH(5))
    self.entry:SetFont(zcity.store.fonts.btn)
    self.entry:SetTextColor(zcity.store.colors.textMain)
    self.entry:SetCursorColor(zcity.store.colors.primary)
    self.entry:SetPaintBackground(false)
    self.entry:SetPlaceholderText("Введите код...")
    self.entryBg.Paint = function(s, w, h)
        RNDX.Draw(6, 0, 0, w, h, ColorAlpha(color_black, 150))
        local outline = self.entry:IsEditing() and zcity.store.colors.primary or zcity.store.colors.outline
        RNDX.DrawOutlined(6, 0, 0, w, h, outline, 1)
    end

    self.btnUse = self.useCodeBox:Add("ZCity_Button")
    self.btnUse:SetSize(SW(300), SH(40))
    self.btnUse:SetPos(SW(20), SH(125))
    self.btnUse:SetLabel("АКТИВИРОВАТЬ")
    self.btnUse.DoClick = function()
        local code = self.entry:GetValue()
        if code == "" then return end
        net.Start("ZCity_Referral_Use")
        net.WriteString(code)
        net.SendToServer()
    end

    self.rightPanel = self.container:Add("Panel")
    self.rightPanel:Dock(FILL)
    self.rightPanel:DockMargin(SW(20), 0, 0, 0)
    self.rightPanel.Paint = function(s, w, h)
        RNDX.Draw(8, 0, 0, w, h, zcity.store.colors.dark)
        RNDX.DrawOutlined(8, 0, 0, w, h, zcity.store.colors.outline, 1)
        draw.SimpleText("ВАШИ ПРИГЛАШЕНИЯ", zcity.store.fonts.itemTitle, SW(20), SH(20), zcity.store.colors.textMain, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local count = self.invitedCount or 0
        draw.SimpleText("Всего: " .. count, zcity.store.fonts.itemTitle, w - SW(20), SH(20), zcity.store.colors.textSub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        local step = hg.refferal.config.milestone_step
        local progress = count % step
        local pct = progress / step
        draw.SimpleText("Прогресс бонуса (" .. progress .. "/" .. step .. ")", zcity.store.fonts.itemDesc, SW(20), SH(55), zcity.store.colors.textSub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local pw = w - SW(40)
        local ph = SH(10)
        local py = SH(80)
        RNDX.Draw(4, SW(20), py, pw, ph, ColorAlpha(color_black, 150))
        if pct > 0 then RNDX.Draw(4, SW(20), py, pw * pct, ph, zcity.store.colors.primary) end
    end

    self.scroll = self.rightPanel:Add("DScrollPanel")
    self.scroll:SetPos(SW(20), SH(110))
    self.scroll:SetSize(SW(360), SH(350))
    local sbar = self.scroll:GetVBar()
    sbar:SetHideButtons(true)
    sbar:SetWide(SW(8))
    sbar.Paint = function(s, w, h) RNDX.Draw(4, 0, 0, w, h, ColorAlpha(zcity.store.colors.primary, 40)) end
    sbar.btnGrip.Paint = function(s, w, h)
        local col = s:IsHovered() and zcity.store.colors.primaryHover or zcity.store.colors.primary
        RNDX.Draw(4, 0, 0, w, h, col)
    end
end

function PANEL:SetData(promo, count, history, used)
    self.promoData = promo
    self.invitedCount = count
    self.isUsed = used
    self.entryBg:SetVisible(not used)
    self.btnUse:SetVisible(not used)
    self.scroll:Clear()
    for _, v in ipairs(history) do
        local item = self.scroll:Add("Panel")
        item:Dock(TOP)
        item:DockMargin(0, 0, SW(10), SH(10))
        item:SetTall(SH(60))
        item.Paint = function(s, w, h)
            RNDX.Draw(6, 0, 0, w, h, ColorAlpha(color_black, 100))
            draw.SimpleText(v.name, zcity.store.fonts.btn, SW(70), SH(10), zcity.store.colors.textMain, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(util.SteamIDFrom64(v.sid) or v.sid, zcity.store.fonts.itemDesc, SW(70), SH(30), zcity.store.colors.textSub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(os.date("%d.%m.%Y", v.time), zcity.store.fonts.itemDesc, w - SW(15), SH(10), zcity.store.colors.textSub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end

        local av = item:Add("ZCity_Avatar")
        av:SetSize(SH(40), SH(40))
        av:SetPos(SW(15), SH(10))
        av:SetPlayer(player.GetBySteamID64(v.sid) or LocalPlayer(), 64)
        if not IsValid(player.GetBySteamID64(v.sid)) then av.avatar:SetSteamID(v.sid, 64) end
    end
end

function PANEL:Close()
    if self.closing then return end
    self.closing = true
    self.curTw = self.twOut
    timer.Simple(0.3, function() if IsValid(self) then self:Remove() end end)
end

function PANEL:Think()
    self.curTw:update(FrameTime())
    self:SetAlpha(self.state.alpha)
    self:SetPos(ScrW() / 2 - self:GetWide() / 2, ScrH() / 2 - self:GetTall() / 2 + self.state.yOff)
end

function PANEL:Paint(w, h)
    local a = self.state.alpha
    RNDX.DrawShadows(12, 0, 0, w, h, ColorAlpha(color_black, a), 20, 30)
    if hg and hg.DrawBlur then hg.DrawBlur(self, (a / 255) * 8) end
    RNDX.Draw(12, 0, 0, w, h, zcity.store.colors.background)
    RNDX.DrawOutlined(12, 0, 0, w, h, zcity.store.colors.outline, 1)
end

vgui.Register("ZCity_ReferralMain", PANEL, "EditablePanel")
local ref_menu = nil
net.Receive("ZCity_Referral_Open", function()
    local promo = net.ReadString()
    local count = net.ReadUInt(32)
    local history = util.JSONToTable(net.ReadString()) or {}
    local used = net.ReadBool()
    if IsValid(ref_menu) then ref_menu:Close() end
    ref_menu = vgui.Create("ZCity_ReferralMain")
    ref_menu:SetData(promo, count, history, used)
end)