local MODE = MODE

local function set_role(role, mode)
    if mode == "soe" then
        RunConsoleCommand(MODE.ConVarName_SubRole_Traitor_SOE, role)
    else
        RunConsoleCommand(MODE.ConVarName_SubRole_Traitor, role)
    end
end

local fontRoleTitle = jct.Font("Bahnschrift@26", "weight:600;antialias:true")
local fontRoleDesc = jct.Font("Bahnschrift@16", "weight:300;antialias:true")
local fontButton = jct.Font("Bahnschrift@20", "weight:600;antialias:true")

local PANEL_SCROLL = {}
AccessorFunc(PANEL_SCROLL, "m_iOverlap", "Overlap")

function PANEL_SCROLL:Init()
    self.Panels = {}
    self.OffsetX = 0
    self.FrameTime = 0

    self.pnlCanvas = vgui.Create("DDragBase", self)
    self.pnlCanvas:SetUseLiveDrag(false)
    self:SetOverlap(0)

    self.btnLeft = vgui.Create("DButton", self)
    self.btnLeft:SetText("")
    self.btnLeft.Paint = function(s, w, h) 
        if not s:IsVisible() then return end
        draw.SimpleText("<", fontTitle, (w / 2) + 2, (h / 2) + 2, Color(0, 0, 0, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("<", fontTitle, w / 2, h / 2, s:IsDown() and hg.VGUI.MainColor or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.btnRight = vgui.Create("DButton", self)
    self.btnRight:SetText("")
    self.btnRight.Paint = function(s, w, h) 
        if not s:IsVisible() then return end
        draw.SimpleText(">", fontTitle, (w / 2) + 2, (h / 2) + 2, Color(0, 0, 0, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(">", fontTitle, w / 2, h / 2, s:IsDown() and hg.VGUI.MainColor or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function PANEL_SCROLL:AddPanel(pnl)
    table.insert(self.Panels, pnl)
    pnl:SetParent(self.pnlCanvas)
    self:InvalidateLayout(true)
end

function PANEL_SCROLL:Clear()
    self.pnlCanvas:Clear()
    self.Panels = {}
end

function PANEL_SCROLL:OnMouseWheeled(dlta)
    self.OffsetX = self.OffsetX + dlta * -60
    self:InvalidateLayout(true)
    return true
end

function PANEL_SCROLL:Think()
    local FrameRate = VGUIFrameTime() - self.FrameTime
    self.FrameTime = VGUIFrameTime()
    if self.btnRight:IsDown() then
        self.OffsetX = self.OffsetX + (600 * FrameRate)
        self:InvalidateLayout(true)
    end
    if self.btnLeft:IsDown() then
        self.OffsetX = self.OffsetX - (600 * FrameRate)
        self:InvalidateLayout(true)
    end
end

function PANEL_SCROLL:PerformLayout()
    local w, h = self:GetSize()
    self.pnlCanvas:SetTall(h)
    local x = 0
    
    for k, v in pairs(self.Panels) do
        if not IsValid(v) or not v:IsVisible() then continue end
        v:SetPos(x, 0)
        v:SetTall(h)
        if v.ApplySchemeSettings then v:ApplySchemeSettings() end
        x = x + v:GetWide() - self.m_iOverlap
    end

    local total_width = x
    if total_width > 0 then
        total_width = total_width + self.m_iOverlap
    end

    self.pnlCanvas:SetWide(total_width)
    
    if w >= total_width then
        self.OffsetX = 0
        self.pnlCanvas.x = (w - total_width) / 2
    else
        self.OffsetX = math.Clamp(self.OffsetX, 0, total_width - w)
        self.pnlCanvas.x = self.OffsetX * -1
    end
    
    local btnSize = vulcan.scale.Height(40)
    
    self.btnLeft:SetSize(btnSize, btnSize)
    self.btnLeft:SetPos(0, (h / 2) - (btnSize / 2))
    
    self.btnRight:SetSize(btnSize, btnSize)
    self.btnRight:SetPos(w - btnSize, (h / 2) - (btnSize / 2))
    
    self.btnLeft:SetVisible(w < total_width and self.pnlCanvas.x < 0)
    self.btnRight:SetVisible(w < total_width and (self.pnlCanvas.x + total_width) > w)
    
    if IsValid(self:GetParent()) then
        self:GetParent():InvalidateLayout()
    end
end


vgui.Register("ZHorizontalScroller", PANEL_SCROLL, "Panel")

local delta = 0
hook.Add("CreateMove", "HMCD_RolePanelClick", function()
    local dlta = (input.WasMousePressed(MOUSE_WHEEL_DOWN) and -1) or (input.WasMousePressed(MOUSE_WHEEL_UP) and 1) or 0
    delta = Lerp(FrameTime() * 15, delta, dlta)
    
    if math.abs(delta) > 0.01 then
        local hovered_panel = vgui.GetHoveredPanel()
        local parent_panel = IsValid(hovered_panel) and hovered_panel:GetParent()
        local parent_panel2 = IsValid(parent_panel) and parent_panel:GetParent()
        local parent_panel3 = IsValid(parent_panel2) and parent_panel2:GetParent()
        
        if IsValid(hovered_panel) and hovered_panel.OnMouseWheeled then hovered_panel:OnMouseWheeled(delta * 2) end
        if IsValid(parent_panel) and parent_panel.OnMouseWheeled then parent_panel:OnMouseWheeled(delta * 2) end
        if IsValid(parent_panel2) and parent_panel2.OnMouseWheeled then parent_panel2:OnMouseWheeled(delta * 2) end
        if IsValid(parent_panel3) and parent_panel3.OnMouseWheeled then parent_panel3:OnMouseWheeled(delta * 2) end
    end
end)

local PANEL_ROLE_CARD = {}

function PANEL_ROLE_CARD:Init()
    self:SetSize(vulcan.scale.Width(250), vulcan.scale.Height(400))
    self.HoverLerp = 0
    self.wasHovered = false
    
    self.btnSelect = vgui.Create("DButton", self)
    self.btnSelect:Dock(BOTTOM)
    self.btnSelect:DockMargin(vulcan.scale.Width(15), vulcan.scale.Height(10), vulcan.scale.Width(15), vulcan.scale.Height(15))
    self.btnSelect:SetTall(vulcan.scale.Height(40))
    self.btnSelect:SetText("")
    
    self.btnSelect.HoverLerp = 0
    self.btnSelect.wasHovered = false
    
    self.btnSelect.Think = function(s)
        local hov = s:IsHovered()
        if hov and not s.wasHovered then
            s.wasHovered = true
            s.tweenHover = hg.tween.new(0.2, s, {HoverLerp = 1}, "outQuart")
        elseif not hov and s.wasHovered then
            s.wasHovered = false
            s.tweenHover = hg.tween.new(0.3, s, {HoverLerp = 0}, "outCubic")
        end
        if s.tweenHover then
            if s.tweenHover:update(FrameTime()) then s.tweenHover = nil end
        end
    end
    
    self.btnSelect.Paint = function(s, w, h)
        local mode = self:GetParent().Mode or "soe"
        local cvar = mode == "soe" and MODE.ConVar_SubRole_Traitor_SOE or MODE.ConVar_SubRole_Traitor
        local selected = cvar and cvar:GetString() == self:GetParent().Role
        
        surface.SetDrawColor(20, 20, 25, 240)
        surface.DrawRect(0, 0, w, h)
        
        if s.HoverLerp > 0 or selected then
            local intensity = selected and 1 or s.HoverLerp
            vulcan.util.DrawMatGradient(0, 0, w, h, BOTTOM, Color(hg.VGUI.MainColor.r, hg.VGUI.MainColor.g, hg.VGUI.MainColor.b, 60 * intensity))
        end
        
        local outR = Lerp(s.HoverLerp, 60, hg.VGUI.MainColor.r)
        local outG = Lerp(s.HoverLerp, 60, hg.VGUI.MainColor.g)
        local outB = Lerp(s.HoverLerp, 65, hg.VGUI.MainColor.b)
        
        if selected then
            outR, outG, outB = hg.VGUI.MainColor.r, hg.VGUI.MainColor.g, hg.VGUI.MainColor.b
        end
        
        surface.SetDrawColor(outR, outG, outB, 255)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        local txt = selected and "ВЫБРАНО" or "ВЫБРАТЬ"
        local txtColor = selected and color_white or Color(200, 200, 200)
        
        draw.SimpleText(txt, fontButton, (w / 2) + 1, (h / 2) + 1, Color(0, 0, 0, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(txt, fontButton, w / 2, h / 2, txtColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    self.btnSelect.DoClick = function()
        set_role(self.Role, self.Mode or "soe")
    end

    self.lblDesc = vgui.Create("DLabel", self)
    self.lblDesc:Dock(FILL)
    self.lblDesc:DockMargin(vulcan.scale.Width(15), vulcan.scale.Height(60), vulcan.scale.Width(15), vulcan.scale.Height(5))
    self.lblDesc:SetWrap(true)
    self.lblDesc:SetContentAlignment(7)
    self.lblDesc:SetFont(fontRoleDesc)
    self.lblDesc:SetTextColor(Color(200, 200, 200))
end

function PANEL_ROLE_CARD:SetupCard(title, desc, role, mode)
    self.Title = title
    self.Role = role
    self.Mode = mode or "soe"
    self.lblDesc:SetText(desc or "")
end

function PANEL_ROLE_CARD:Think()
    local hov = self:IsHovered() or self:IsChildHovered()
    if hov and not self.wasHovered then
        self.wasHovered = true
        self.hoverTween = hg.tween.new(0.3, self, {HoverLerp = 1}, "outCubic")
    elseif not hov and self.wasHovered then
        self.wasHovered = false
        self.hoverTween = hg.tween.new(0.4, self, {HoverLerp = 0}, "outCubic")
    end

    if self.hoverTween then
        if self.hoverTween:update(FrameTime()) then self.hoverTween = nil end
    end
end

function PANEL_ROLE_CARD:Paint(w, h)
    local mode = self.Mode or "soe"
    local cvar = mode == "soe" and MODE.ConVar_SubRole_Traitor_SOE or MODE.ConVar_SubRole_Traitor
    local selected = cvar and cvar:GetString() == self.Role

    surface.SetDrawColor(25, 25, 30, 220)
    surface.DrawRect(0, 0, w, h)

    if self.HoverLerp > 0 then
        vulcan.util.DrawMatGradient(0, 0, w, h, TOP, Color(hg.VGUI.MainColor.r, hg.VGUI.MainColor.g, hg.VGUI.MainColor.b, 30 * self.HoverLerp))
    end

    if selected then
        vulcan.util.DrawMatGradient(0, 0, w, h, BOTTOM, Color(hg.VGUI.MainColor.r, hg.VGUI.MainColor.g, hg.VGUI.MainColor.b, 40))
    end
    
    local outlineClr = selected and hg.VGUI.MainColor or Color(50, 50, 55, 255)
    local outR, outG, outB = outlineClr.r, outlineClr.g, outlineClr.b
    
    if not selected and self.HoverLerp > 0 then
        outR = Lerp(self.HoverLerp, 50, hg.VGUI.MainColor.r)
        outG = Lerp(self.HoverLerp, 50, hg.VGUI.MainColor.g)
        outB = Lerp(self.HoverLerp, 55, hg.VGUI.MainColor.b)
    end
    
    surface.SetDrawColor(outR, outG, outB, 255)
    surface.DrawOutlinedRect(0, 0, w, h, 2)

    draw.SimpleText(self.Title or "", fontRoleTitle, (w / 2) + 1, vulcan.scale.Height(25) + 1, Color(0, 0, 0, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(self.Title or "", fontRoleTitle, w / 2, vulcan.scale.Height(25), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("ZRoleCard", PANEL_ROLE_CARD, "DPanel")

local PANEL_ROLE_LIST = {}

function PANEL_ROLE_LIST:Init()
    self:Dock(FILL)
    
    self:SetAlpha(0)
    self.alphaValue = 0
    self.tweenShow = hg.tween.new(0.3, self, {alphaValue = 255}, "outQuad")
    
    self.Scroll = vgui.Create("ZHorizontalScroller", self)
    self.Scroll:Dock(FILL)
    self.Scroll:SetOverlap(vulcan.scale.Width(-20))
    
    self.Scroll:DockMargin(
        vulcan.scale.Width(40), 
        vulcan.scale.Height(40), 
        vulcan.scale.Width(40), 
        vulcan.scale.Height(110)
    )
    
    self.btnApply = vgui.Create("DButton", self)
    self.btnApply:SetSize(vulcan.scale.Width(200), vulcan.scale.Height(45))
    self.btnApply:SetText("")
    
    self.btnApply.HoverLerp = 0
    self.btnApply.wasHovered = false
    
    self.btnApply.Think = function(s)
        local hov = s:IsHovered()
        if hov and not s.wasHovered then
            s.wasHovered = true
            s.tweenHover = hg.tween.new(0.3, s, {HoverLerp = 1}, "outCubic")
        elseif not hov and s.wasHovered then
            s.wasHovered = false
            s.tweenHover = hg.tween.new(0.4, s, {HoverLerp = 0}, "outCubic")
        end
        if s.tweenHover then
            if s.tweenHover:update(FrameTime()) then s.tweenHover = nil end
        end
    end
    
    self.btnApply.Paint = function(s, w, h)
        surface.SetDrawColor(20, 20, 25, 240)
        surface.DrawRect(0, 0, w, h)
        
        if s.HoverLerp > 0 then
            vulcan.util.DrawMatGradient(0, 0, w, h, BOTTOM, Color(hg.VGUI.MainColor.r, hg.VGUI.MainColor.g, hg.VGUI.MainColor.b, 60 * s.HoverLerp))
        end
        
        local outR = Lerp(s.HoverLerp, 60, hg.VGUI.MainColor.r)
        local outG = Lerp(s.HoverLerp, 60, hg.VGUI.MainColor.g)
        local outB = Lerp(s.HoverLerp, 65, hg.VGUI.MainColor.b)

        surface.SetDrawColor(outR, outG, outB, 255)
        surface.DrawOutlinedRect(0, 0, w, h, 2)

        draw.SimpleText("ПРИМЕНИТЬ И ЗАКРЫТЬ", fontButton, (w / 2) + 1, (h / 2) + 1, Color(0, 0, 0, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("ПРИМЕНИТЬ И ЗАКРЫТЬ", fontButton, w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.btnApply.DoClick = function()
        if IsValid(self:GetParent()) then
            if not self.closing then
                self.closing = true
                self.tweenShow = hg.tween.new(0.2, self, {alphaValue = 0}, "outQuad")
            end
        end
    end
end

function PANEL_ROLE_LIST:Think()
    if self.tweenShow then
        local done = self.tweenShow:update(FrameTime())
        self:SetAlpha(self.alphaValue)
        if done then
            self.tweenShow = nil
            if self.closing and IsValid(self:GetParent()) then
                self:Remove()
            end
        end
    end
end

function PANEL_ROLE_LIST:PerformLayout(w, h)
    if not IsValid(self.Scroll) or not IsValid(self.Scroll.pnlCanvas) then return end

    local scrollX = self.Scroll:GetX()
    local canvasRightEdge = self.Scroll.pnlCanvas.x + self.Scroll.pnlCanvas:GetWide()

    local rightEdgeAbsolute = scrollX + canvasRightEdge

    local applyBtnX = rightEdgeAbsolute - self.btnApply:GetWide()
    local applyBtnY = h - vulcan.scale.Height(40) - self.btnApply:GetTall()

    self.btnApply:SetPos(applyBtnX, applyBtnY)
end

function PANEL_ROLE_LIST:Populate(roles, mode)
    if not roles or not MODE then return end

    for role_id, _ in pairs(roles) do
        local role_info = MODE.SubRoles[role_id]
        if not role_info then continue end

        local card = vgui.Create("ZRoleCard", self.Scroll)
        card:SetupCard(role_info.Name, role_info.Description, role_id, mode)
        self.Scroll:AddPanel(card)
    end

    self:InvalidateLayout(true)
end

vgui.Register("ZRoleList", PANEL_ROLE_LIST, "DPanel")