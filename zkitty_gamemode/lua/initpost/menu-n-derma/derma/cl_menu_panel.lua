local fontTitle = jct.Font("Bahnschrift@50", "weight:800;antialias:true")
local fontMenu = jct.Font("Bahnschrift@22", "weight:600;antialias:true")
local fontMenuSub = jct.Font("Bahnschrift@14", "weight:300;antialias:true")
local fontRoleTitle = jct.Font("Bahnschrift@26", "weight:600;antialias:true")
local fontRoleDesc = jct.Font("Bahnschrift@16", "weight:300;antialias:true")
local fontButton = jct.Font("Bahnschrift@20", "weight:600;antialias:true")

local color_blacky = Color(25, 25, 30, 220)
local color_reddy = Color(155, 0, 0, 240)

do
    local matGradientToBottom = Material('vgui/gradient-u')
    local matGradientToTop = Material('vgui/gradient-d')
    local matGradientToLeft = Material('vgui/gradient-l')
    local matGradientToRight = Material('vgui/gradient-r')

    local SetMaterial = surface.SetMaterial
    local SetDrawColor = surface.SetDrawColor
    local DrawTexturedRect = surface.DrawTexturedRect

    function vulcan.util.DrawMatGradient(x, y, w, h, dir, color)
        if dir == BOTTOM then
            SetMaterial(matGradientToBottom)
        elseif (dir == LEFT) then
            SetMaterial(matGradientToLeft)
        elseif (dir == RIGHT) then
            SetMaterial(matGradientToRight)
        else
            SetMaterial(matGradientToTop)
        end
        SetDrawColor(color.r, color.g, color.b, color.a or 255)
        DrawTexturedRect(x, y, w, h)
    end
end

local matGlow = Material("sprites/light_glow02_add")

local splasheh = {
    'LIKE HOMICIDED', 'PLUV PLUV PLUVISKI', 'LULU IS NOT DEAD', 
    'THE TRAITOR WAS KILLED', 'NAB HOMICIDE SERVER', 'ALSO TRY MODDED HOMICIDE 2', 
    'HOP ON Z-CITY', 'JOHN Z-CITY', 'SAW51 IS REAL', 'MORE SMALLTOWN', 
    'HELL IS NEAR', 'I WISH YOU GOOD HEALTH, JASON STATHAM'
}


local DrawElegantBackground do
    local bgParticles = {}
    for i = 1, 65 do
        bgParticles[i] = {
            ox = math.random(-100, ScrW() + 100),
            oy = math.random(-100, ScrH() + 100),
            seedX = math.random() * 1000,
            seedY = math.random() * 1000,
            size = math.random(vulcan.scale.Width(6), vulcan.scale.Width(20)),
            alphaMult = math.Rand(0.2, 1)
        }
    end

    DrawElegantBackground = function(w, h)
        local t = RealTime() * 0.04
        local points = {}

        for i = 1, #bgParticles do
            local p = bgParticles[i]
            
            local nx = simplex.Noise2D(p.seedX, t)
            local ny = simplex.Noise2D(p.seedY, t)

            local px = p.ox + nx * vulcan.scale.Width(250)
            local py = p.oy + ny * vulcan.scale.Height(250)

            points[i] = {x = px, y = py, size = p.size, a = p.alphaMult}
        end

        local distThreshold = vulcan.scale.Width(180)

        draw.NoTexture()

        for i = 1, #points do
            local p1 = points[i]
            
            for j = i + 1, #points do
                local p2 = points[j]
                local dist = math.Dist(p1.x, p1.y, p2.x, p2.y)
                
                if dist < distThreshold then
                    local alpha = (1 - (dist / distThreshold)) * 110 * p1.a
                    surface.SetDrawColor(color_reddy.r, color_reddy.g, color_reddy.b, alpha)
                    surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
                end
            end
        end

        surface.SetMaterial(matGlow)
        for i = 1, #points do
            local p = points[i]
            
            surface.SetDrawColor(color_reddy.r, color_reddy.g, color_reddy.b, 160 * p.a)
            surface.DrawTexturedRect(p.x - p.size/2, p.y - p.size/2, p.size, p.size)
            
            surface.SetDrawColor(255, 180, 180, 220 * p.a)
            surface.DrawTexturedRect(p.x - p.size/6, p.y - p.size/6, p.size/3, p.size/3)
        end
    end
end

local MENU_OPTIONS = {
    {
        Title = "Отключиться",
        Func = function() RunConsoleCommand("disconnect") end
    },
    {
        Title = "Сервер #2",
        Func = function() 
            RunConsoleCommand("connect", "194.147.90.17:24222")
        end
    },
    {
        Title = "Главное меню",
        Func = function(pnl)
            gui.ActivateGameUI()
            pnl:Close()
        end
    },
    {
        Title = "Discord",
        Func = function(pnl)
            pnl:Close()
            gui.OpenURL("https://discord.gg/JD3H3sKw8t")
        end
    },
    {
        Title = "Роль трейтора (SOE)",
        GamemodeOnly = true,
        Func = function(pnl, content)
            local lst = vgui.Create("ZRoleList", content)

            local MODE = zb.modes["hmcd"]
            if MODE.RoleChooseRoundTypes and MODE.RoleChooseRoundTypes["standard"] then
                lst:Populate(MODE.RoleChooseRoundTypes["standard"].Traitor, "soe")
            end
        end
    },
    {
        Title = "Роль трейтора (STD)",
        GamemodeOnly = true,
        Func = function(pnl, content)
            local lst = vgui.Create("ZRoleList", content)

            local MODE = zb.modes["hmcd"]
            if MODE.RoleChooseRoundTypes and MODE.RoleChooseRoundTypes["standard"] then
                lst:Populate(MODE.RoleChooseRoundTypes["standard"].Traitor, "standard")
            end
        end
    },
    {
        Title = "Достижения",
        Func = function(pnl, content) if hg.DrawAchievmentsMenu then hg.DrawAchievmentsMenu(content) end end
    },
    {
        Title = "Настройки",
        Func = function(pnl, content) if hg.DrawSettings then hg.DrawSettings(content) end end
    },
    {
        Title = "Внешность",
        Func = function(pnl, content) if hg.CreateApperanceMenu then hg.CreateApperanceMenu(content) end end
    },
    {
        Title = "Вернуться",
        Func = function(pnl) pnl:Close() end
    }
}

local PANEL_MENU_BTN = {}

function PANEL_MENU_BTN:Init()
    self:SetTall(vulcan.scale.Height(38))
    self:SetText("")
    self.HoverLerp = 0
    self.wasHovered = false
end

function PANEL_MENU_BTN:Think()
    local hovered = self:IsHovered() or self:IsChildHovered()
    
    if hovered and not self.wasHovered then
        self.wasHovered = true
        self.hoverTween = hg.tween.new(0.3, self, {HoverLerp = 1}, "outCubic")
    elseif not hovered and self.wasHovered then
        self.wasHovered = false
        self.hoverTween = hg.tween.new(0.4, self, {HoverLerp = 0}, "outCubic")
    end

    if self.hoverTween then
        local done = self.hoverTween:update(FrameTime())
        if done then self.hoverTween = nil end
    end
end

function PANEL_MENU_BTN:Paint(w, h)
    local isHovered = self:IsHovered() or self:IsChildHovered()
    local title = self.Title or ""
    local active = self.IsActive and self:IsActive()
    local displayActive = active or isHovered

    if self.HoverLerp > 0 then
        vulcan.util.DrawMatGradient(0, 0, w, h, RIGHT, Color(color_reddy.r, color_reddy.g, color_reddy.b, 35 * self.HoverLerp))
        surface.SetDrawColor(color_reddy.r, color_reddy.g, color_reddy.b, 255 * self.HoverLerp)
        surface.DrawRect(0, 0, vulcan.scale.Width(4), h)
    end

    local len = utf8.len(title)
    local upperCount = math.ceil(len * self.HoverLerp)
    local ntxt = ""

    local displayTitle = displayActive and ("[ " .. string.upper(title) .. " ]") or title

    if displayActive then
        ntxt = displayTitle
    else
        for i = 1, utf8.len(displayTitle) do
            local char = utf8.sub(displayTitle, i, i)
            if i <= upperCount then
                ntxt = ntxt .. string.upper(char)
            else
                ntxt = ntxt .. char
            end
        end
    end

    local baseX = vulcan.scale.Width(25) + self.HoverLerp * vulcan.scale.Width(12)
    local color = displayActive and color_white or Color(190, 190, 190, 255)

    draw.SimpleText(ntxt, fontMenu, baseX + 1, (h / 2) + 1, Color(0, 0, 0, 160 + 50 * self.HoverLerp), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(ntxt, fontMenu, baseX, h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function PANEL_MENU_BTN:DoClick()
    if self.Action then self.Action() end
end

vgui.Register("ZMenuButton", PANEL_MENU_BTN, "DButton")

local PANEL_MAINMENU = {}

function PANEL_MAINMENU:Init()
    self:SetSize(ScrW(), ScrH())
    self:Center()
    self:MakePopup()
    self:SetAlpha(0)
    
    self.alphaValue = 0
    self.tweenAlpha = hg.tween.new(0.3, self, {alphaValue = 255}, "outQuad")

    local mapname = game.GetMap()
    local prefix = string.find(mapname, "_")
    if prefix then mapname = string.sub(mapname, prefix + 1) end

    local rawTipText = "Map: " .. string.NiceName(mapname) .. " | " .. splasheh[math.random(#splasheh)]

    self.WrappedTip = vulcan.util.WrapText(rawTipText, vulcan.scale.Width(310), fontMenuSub)

    if hg.PluvTown and hg.PluvTown.Active then
        self.PluvMat = table.Random(hg.PluvTown.PluvMats) or Material("pluv/pluvkid.jpg")
        self.TitleText = "    City"
    else
        self.TitleText = "Z-City"
    end

    self.pnlSide = vgui.Create("DPanel", self)
    self.pnlSide:SetSize(vulcan.scale.Width(350), ScrH())
    self.SideX = -self.pnlSide:GetWide()
    self.pnlSide:SetPos(self.SideX, 0)
    self.tweenSide = hg.tween.new(0.55, self, {SideX = 0}, "outExpo")
    
    self.pnlSide.IndicatorY = 0
    self.pnlSide.IndicatorHeight = vulcan.scale.Height(30)
    self.pnlSide.IndicatorAlpha = 0
    
    self.pnlSide.Think = function(s)
        if s.tweenIndicator then 
            if s.tweenIndicator:update(FrameTime()) then s.tweenIndicator = nil end 
        end
        if s.tweenIndHeight then 
            if s.tweenIndHeight:update(FrameTime()) then s.tweenIndHeight = nil end 
        end
        if s.tweenIndAlpha then 
            if s.tweenIndAlpha:update(FrameTime()) then s.tweenIndAlpha = nil end 
        end
    end

    self.pnlSide.Paint = function(s, w, h)
        surface.SetDrawColor(color_blacky.r, color_blacky.g, color_blacky.b, 240)
        surface.DrawRect(0, 0, w, h)

        vulcan.util.DrawMatGradient(0, 0, w, h, RIGHT, Color(color_reddy.r, color_reddy.g, color_reddy.b, 20))

        local titleY = vulcan.scale.Height(70)
        local subY = vulcan.scale.Height(120)
        local titleX = vulcan.scale.Width(25)

        if self.PluvMat then
            surface.SetDrawColor(color_white)
            surface.SetMaterial(self.PluvMat)
            surface.DrawTexturedRect(titleX, titleY - vulcan.scale.Height(25), vulcan.scale.Width(45), vulcan.scale.Height(45))
        end

        if self.TitleText == "Z-City" then
            vulcan.util.DrawMultiColorText(titleX + 2, titleY + 2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,
                {text = "Z", font = fontTitle, color = Color(0, 0, 0, 150)},
                {text = "-City: Classified", font = fontTitle, color = Color(0, 0, 0, 150)}
            )

            vulcan.util.DrawMultiColorText(titleX, titleY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,
                {text = "Z", font = fontTitle, color = color_reddy},
                {text = "-City: Classified", font = fontTitle, color = color_white}
            )
        else
            draw.SimpleText(self.TitleText, fontTitle, titleX + 2, titleY + 2, Color(0, 0, 0, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(self.TitleText, fontTitle, titleX, titleY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        for i, line in ipairs(self.WrappedTip) do
            local lineY = subY + (i - 1) * vulcan.scale.Height(16)
            draw.SimpleText(line, fontMenuSub, titleX + vulcan.scale.Width(2) + 1, lineY + 1, Color(0, 0, 0, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(line, fontMenuSub, titleX + vulcan.scale.Width(2), lineY, Color(170, 170, 170), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        if s.IndicatorAlpha > 0 then
            draw.RoundedBox(0, 0, s.IndicatorY, vulcan.scale.Width(4), s.IndicatorHeight, Color(color_reddy.r, color_reddy.g, color_reddy.b, s.IndicatorAlpha))
            
            surface.SetMaterial(matGlow)
            surface.SetDrawColor(color_reddy.r, color_reddy.g, color_reddy.b, (s.IndicatorAlpha / 255) * 80)
            surface.DrawTexturedRect(-vulcan.scale.Width(10), s.IndicatorY + (s.IndicatorHeight / 2) - vulcan.scale.Height(24), vulcan.scale.Width(20), vulcan.scale.Height(48))
        end
    end

    self.pnlContent = vgui.Create("DPanel", self)
    local sideWide = vulcan.scale.Width(350)
    self.pnlContent:SetPos(sideWide, 0)
    self.pnlContent:SetSize(ScrW() - sideWide, ScrH())
    self.pnlContent.offsetY = 0
    self.pnlContent.alphaValue = 255
    self.pnlContent.Paint = function() end
    
    self.pnlContent.Think = function(s)
        if s.tweenAlpha then
            local done = s.tweenAlpha:update(FrameTime())
            s:SetAlpha(s.alphaValue)
            s:SetPos(sideWide, s.offsetY)
            
            if done then
                s.tweenAlpha = nil
                if s.onTweenComplete then
                    local cb = s.onTweenComplete
                    s.onTweenComplete = nil
                    cb()
                end
            end
        end
    end

    self.CurrentPanelName = nil

    local yOffset = vulcan.scale.Height(152)
    for _, opt in ipairs(MENU_OPTIONS) do
        if opt.GamemodeOnly and engine.ActiveGamemode() ~= "zcity" then continue end

        local btn = vgui.Create("ZMenuButton", self.pnlSide)
        btn:SetPos(0, yOffset)
        btn:SetWide(self.pnlSide:GetWide())
        btn.Title = opt.Title
        btn.IsActive = function() return self.CurrentPanelName == opt.Title end

        btn.Action = function()
            if opt.Title == "Вернуться" or opt.Title == "Отключиться" or opt.Title == "Discord" or opt.Title == "Главное меню" or opt.Title == "Сервер #2" then
                opt.Func(self, self.pnlContent)
                return
            end

            if self.CurrentPanelName == opt.Title then return end

            local targetY = btn:GetY() + (btn:GetTall() / 2) - (vulcan.scale.Height(30) / 2)
            local dist = math.abs(self.pnlSide.IndicatorY - targetY)

            if self.pnlSide.IndicatorAlpha == 0 then
                self.pnlSide.IndicatorY = targetY
                self.pnlSide.tweenIndAlpha = hg.tween.new(0.3, self.pnlSide, {IndicatorAlpha = 255}, "outQuad")
            end

            self.pnlSide.tweenIndicator = hg.tween.new(0.45, self.pnlSide, {IndicatorY = targetY}, "outCubic")

            self.pnlSide.IndicatorHeight = vulcan.scale.Height(30) + (dist * 0.25)
            self.pnlSide.tweenIndHeight = hg.tween.new(0.45, self.pnlSide, {IndicatorHeight = vulcan.scale.Height(30)}, "outCubic")

            self.pnlContent.alphaValue = self.pnlContent.alphaValue or 255
            self.pnlContent.offsetY = self.pnlContent.offsetY or 0

            self.pnlContent.tweenAlpha = hg.tween.new(0.15, self.pnlContent, {alphaValue = 0, offsetY = vulcan.scale.Height(15)}, "outQuad")
            self.pnlContent.onTweenComplete = function()
                if not IsValid(self.pnlContent) then return end
                self.pnlContent:Clear()
                self.CurrentPanelName = opt.Title
                opt.Func(self, self.pnlContent)
                self.pnlContent.offsetY = -vulcan.scale.Height(15)
                self.pnlContent.tweenAlpha = hg.tween.new(0.25, self.pnlContent, {alphaValue = 255, offsetY = 0}, "outCubic")
            end
        end

        yOffset = yOffset + vulcan.scale.Height(42)
    end

    local pnlBottom = vgui.Create("DPanel", self.pnlSide)
    pnlBottom:Dock(BOTTOM)
    pnlBottom:SetTall(vulcan.scale.Height(40))
    pnlBottom:DockMargin(vulcan.scale.Width(25), 0, 0, vulcan.scale.Height(15))
    pnlBottom.Paint = function(s, w, h)
        local c1 = Color(120, 120, 120)
        local cb = Color(0, 0, 0, 150)

        draw.SimpleText(hg.Version or "", fontMenuSub, 1, h - vulcan.scale.Height(10) + 1, cb, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(hg.Version or "", fontMenuSub, 0, h - vulcan.scale.Height(10), c1, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

function PANEL_MAINMENU:Think()
    if self.tweenAlpha then
        local done = self.tweenAlpha:update(FrameTime())
        self:SetAlpha(self.alphaValue)
        if done then
            self.tweenAlpha = nil
            if self.isClosing then self:Remove() end
        end
    end
    if self.tweenSide then
        local done = self.tweenSide:update(FrameTime())
        self.pnlSide:SetPos(self.SideX, 0)
        if done and not self.isClosing then
            self.tweenSide = nil
        end
    end
end

function PANEL_MAINMENU:Paint(w, h)
    surface.SetDrawColor(color_blacky.r, color_blacky.g, color_blacky.b, 140)
    surface.DrawRect(0, 0, w, h)

    hg.DrawBlur(self, 4)

    DrawElegantBackground(w, h)

    vulcan.util.DrawMatGradient(0, 0, w, h, TOP, Color(0, 0, 0, 100))

    vulcan.bshadows.BeginShadow()
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(self.SideX, 0, self.pnlSide:GetWide(), ScrH())
    vulcan.bshadows.EndShadow(1, 1, 3, 100, 90, 3, true)
end

function PANEL_MAINMENU:Close()
    self:SetKeyboardInputEnabled(false)
    self:SetMouseInputEnabled(false)
    self.isClosing = true
    self.tweenSide = hg.tween.new(0.35, self, {SideX = -self.pnlSide:GetWide()}, "inQuad")
    self.tweenAlpha = hg.tween.new(0.35, self, {alphaValue = 0}, "outQuad")
end

vgui.Register("ZMainMenu", PANEL_MAINMENU, "EditablePanel")

hook.Add("OnPauseMenuShow", "OpenMainMenu", function()
    local run = hook.Run("OnShowZCityPause")
    if run ~= nil then return run end
    
    if IsValid(MainMenu) then
        MainMenu:Close()
        MainMenu = nil
        return false
    end

    MainMenu = vgui.Create("ZMainMenu")
    return false
end)