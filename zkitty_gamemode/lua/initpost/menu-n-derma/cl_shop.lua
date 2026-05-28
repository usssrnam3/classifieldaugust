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

kent = kent or {}
kent.ui = kent.ui or {}
kent.ui.polygon = kent.ui.polygon or {}
function kent.ui.polygon.generateCircle(x, y, radius, step)
    step = step or 10
    local circle = {}
    for i = 1, 360, step do
        table.insert(circle, {
            x = x + radius * math.cos(math.rad(i)),
            y = y + radius * math.sin(math.rad(i))
        })
    end
    return circle
end

local function niceSum(i, iFallback)
    return math.Truncate(tonumber(i) or iFallback, 2)
end

if IGS then
    function IGS.ProcessActivate(dbID, cb)
        IGS.Activate(dbID, function(ok, iPurchID, sMsg_)
            sMsg_ = sMsg_ or "Предмет успешно активирован!"
            if sMsg_ ~= nil then
                if ok then
                    zcity.store.AddNotify("УСПЕШНАЯ АКТИВАЦИЯ", sMsg_, "success")
                else
                    zcity.store.AddNotify("ОШИБКА АКТИВАЦИИ", sMsg_, "error")
                end
            end
            if cb then cb(ok, iPurchID, sMsg_) end
        end)
    end
end

local function ApplyBodygroupsToEntity(ent, bgs)
    if istable(bgs) then
        for k, v in pairs(bgs) do
            if isstring(k) then
                local bgID = ent:FindBodygroupByName(k)
                if bgID > -1 then ent:SetBodygroup(bgID, v) end
            else
                ent:SetBodygroup(k, v)
            end
        end
    elseif isstring(bgs) then
        ent:SetBodyGroups(bgs)
    elseif isnumber(bgs) then
        ent:SetBodygroup(1, bgs)
    end
end

local function SetupZCityItemModel(self, item, iconStr)
    self.model = self:Add("DModelPanel")
    self.model:SetMouseInputEnabled(false)
    self.model:SetModel(iconStr)

    local isBonemerge = item.GetMeta and item:GetMeta("bonemerge")
    local isWepSkin = item.GetMeta and (item:GetMeta("skin") or item:GetMeta("submaterial") or item:GetMeta("submaterials"))
    local isBodygroupItem = item.GetMeta and item:GetMeta("is_bodygroup")

    if isWepSkin then
        local skin = item:GetMeta("skin")
        if isfunction(skin) then skin = tonumber(skin(self.model.Entity)) end
        if skin then self.model.Entity:SetSkin(skin) end

        local submat = item:GetMeta("submaterial") or item:GetMeta("submaterials")
        if type(submat) == "table" then
            for k, v in pairs(submat) do self.model.Entity:SetSubMaterial(k, v) end
        elseif type(submat) == "string" then
            self.model.Entity:SetSubMaterial(0, submat)
        end
    end

    local accBodygroups = item.GetMeta and item:GetMeta("bodygroups")
    if accBodygroups then
        ApplyBodygroupsToEntity(self.model.Entity, accBodygroups)
    end

    if IsValid(self.model.Entity) then
        if isBonemerge then
            local pos = item.GetMeta and item:GetMeta("show_position") or "torso"
            local center = Vector(0, 0, 40)
            local dist = 45

            if pos == "head" or pos == "face" or pos == "ears" then
                center = Vector(0, 0, 64)
                dist = 25
            elseif pos == "legs" then
                center = Vector(0, 0, 15)
                dist = 30
            end

            self.model:SetLookAt(center)
            self.model:SetCamPos(center + Vector(dist, dist, dist * 0.2))
        else
            local mn, mx = self.model.Entity:GetRenderBounds()
            local center = (mn + mx) / 2
            local dist = center:Distance(mx)
            self.model:SetLookAt(center)
            self.model:SetCamPos(center + Vector(dist * 1.5, dist * 1.5, dist * 0.5))
        end
    end

    self.model.LayoutEntity = function() end

    local oldPaint = self.model.Paint
    self.model.Paint = function(pnl, mw, mh)
        if self.state and self.state.iconAlpha <= 0 then return end
        local alpha = self.state and self.state.iconAlpha or 255
        if alpha < 255 then render.SetBlend(alpha / 255) end
        oldPaint(pnl, mw, mh)
        if alpha < 255 then render.SetBlend(1) end
    end
end

zcity.store.notifies = zcity.store.notifies or {}

function zcity.store.AddNotify(title, text, type)
    surface.SetFont(zcity.store.fonts.notifyTitle)
    local tw = surface.GetTextSize(title)

    local w = math.max(SW(280), tw + SW(40))
    local lines = vulcan.util.WrapText(text, w - SW(40), zcity.store.fonts.notifyDesc)
    local h = SH(38) + (#lines * SH(16))

    table.insert(zcity.store.notifies, 1, {
        title = title,
        lines = lines,
        type = type,
        w = w,
        h = h,
        x = ScrW() / 2 - w / 2,
        y = -h,
        targetY = 0,
        alpha = 0,
        dieTime = SysTime() + 4
    })
end

hook.Add("PostRenderVGUI", "ZCity_Store_Notifies", function()
    if #zcity.store.notifies == 0 then return end

    local curY = SH(140)
    local ft = FrameTime() * 10
    local curTime = SysTime()

    for i = #zcity.store.notifies, 1, -1 do
        local notif = zcity.store.notifies[i]

        if curTime >= notif.dieTime then
            notif.alpha = math.Approach(notif.alpha, 0, FrameTime() * 1000)
            if notif.alpha <= 0 then
                table.remove(zcity.store.notifies, i)
                continue
            end
        else
            notif.alpha = math.Approach(notif.alpha, 255, FrameTime() * 1000)
        end

        notif.targetY = curY
        notif.y = Lerp(ft, notif.y, notif.targetY)

        local col = zcity.store.colors.primary
        if notif.type == "error" then col = zcity.store.colors.error
        elseif notif.type == "success" then col = zcity.store.colors.success
        elseif notif.type == "info" then col = zcity.store.colors.textMain end

        surface.SetAlphaMultiplier(notif.alpha / 255)

        RNDX.DrawShadows(8, notif.x, notif.y, notif.w, notif.h, ColorAlpha(color_black, 150), 10, 10)
        RNDX.Draw(8, notif.x, notif.y, notif.w, notif.h, zcity.store.colors.dark)
        RNDX.Draw(8, notif.x, notif.y, SW(6), notif.h, col, RNDX.NO_TR + RNDX.NO_BR)
        RNDX.DrawOutlined(8, notif.x, notif.y, notif.w, notif.h, ColorAlpha(col, 100), 1)

        draw.SimpleText(notif.title, zcity.store.fonts.notifyTitle, notif.x + SW(20), notif.y + SH(10), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local ly = notif.y + SH(28)
        for _, line in ipairs(notif.lines) do
            draw.SimpleText(line, zcity.store.fonts.notifyDesc, notif.x + SW(20), ly, zcity.store.colors.textSub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            ly = ly + SH(16)
        end

        surface.SetAlphaMultiplier(1)
        curY = curY + notif.h + SH(10)
    end
end)

local PANEL = {}
AccessorFunc(PANEL, "m_iColumns", "Columns", FORCE_NUMBER)
function PANEL:Init()
    self:SetColumns(4)
    self.cells = {}
end

function PANEL:PerformLayout(w, h)
    if w <= 0 then return end
    local count = self:GetColumns()
    local spaceX = SW(15)
    local spaceY = SH(15)
    local cW = math.max(1, math.floor((w - ((count - 1) * spaceX)) / count))
    local cH = SH(220)
    local curX, curY = 0, 0
    for i, item in ipairs(self.cells) do
        if not IsValid(item) then continue end
        item:SetSize(cW, cH)
        item:SetPos(curX, curY)
        if i % count == 0 then
            curX = 0
            curY = curY + cH + spaceY
        else
            curX = curX + cW + spaceX
        end
    end

    local rows = math.ceil(#self.cells / count)
    local totalTall = (rows * cH) + ((rows - 1) * spaceY)
    if totalTall < 0 then totalTall = 0 end
    if self:GetTall() ~= totalTall then
        self:SetTall(totalTall)
        self:InvalidateParent(true)
    end
end

function PANEL:AddCell(panel)
    panel:SetParent(self)
    table.insert(self.cells, panel)
    panel.spawnIndex = #self.cells
    self:InvalidateLayout(true)
end

function PANEL:Clear()
    for _, child in ipairs(self.cells) do
        if IsValid(child) then child:Remove() end
    end
    self.cells = {}
end
vgui.Register("ZCity_Grid", PANEL, "Panel")

local PANEL = {}
function PANEL:Init()
    self.avatar = self:Add("AvatarImage")
    self.avatar:SetPaintedManually(true)
end
function PANEL:SetPlayer(ply, size) self.avatar:SetPlayer(ply, size) end
function PANEL:PerformLayout(w, h) self.avatar:SetSize(w, h) end
function PANEL:Paint(w, h)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    surface.SetDrawColor(color_white)
    draw.NoTexture()
    surface.DrawPoly(kent.ui.polygon.generateCircle(w / 2, h / 2, w / 2, 5))
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    self.avatar:PaintManual()
    render.SetStencilEnable(false)
    RNDX.DrawCircleOutlined(w / 2, h / 2, w, zcity.store.colors.primary, 1.5)
end
vgui.Register("ZCity_Avatar", PANEL, "Panel")

local PANEL = {}
function PANEL:Init()
    self:SetText("")
    self.state = { hover = 0 }
    self.isHovering = false
    self.label = ""
end
function PANEL:SetLabel(txt) self.label = txt end
function PANEL:SetMainColor(col) self.mainColor = col end
function PANEL:OnCursorEntered() self.isHovering = true end
function PANEL:OnCursorExited() self.isHovering = false end
function PANEL:Think()
    self.state.hover = math.Approach(self.state.hover, self.isHovering and 255 or 0, FrameTime() * 1000)
end
function PANEL:Paint(w, h)
    RNDX.Draw(6, 0, 0, w, h, zcity.store.colors.dark)
    if self.state.hover > 0 then RNDX.Draw(6, 0, 0, w, h, ColorAlpha(zcity.store.colors.primary, self.state.hover * 0.15)) end
    local drawCol = self.mainColor or zcity.store.colors.outline
    RNDX.DrawOutlined(6, 0, 0, w, h, drawCol, 1)
    if self.state.hover > 0 then RNDX.DrawOutlined(6, 0, 0, w, h, ColorAlpha(zcity.store.colors.primaryHover, self.state.hover), 1) end
    draw.SimpleText(self.label, zcity.store.fonts.btn, w / 2, h / 2, zcity.store.colors.textMain, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
vgui.Register("ZCity_Button", PANEL, "DButton")

local PANEL = {}
function PANEL:Init()
    self:SetSize(SW(900), SH(650))
    self:Center()
    self:MakePopup()
    self:SetDrawOnTop(true)
    
    self.state = { alpha = 0, yOff = SH(30) }
    self.curTw = hg.tween.new(0.4, self.state, { alpha = 255, yOff = 0 }, "outCubic")
    self.closing = false

    self.header = self:Add("Panel")
    self.header:Dock(TOP)
    self.header:SetTall(SH(60))
    self.header.Paint = function(s, w, h)
        RNDX.Draw(12, 0, 0, w, h, zcity.store.colors.dark, RNDX.NO_BL + RNDX.NO_BR)
        surface.SetDrawColor(zcity.store.colors.primary)
        surface.DrawRect(0, h - 2, w, 2)
    end
    
    self.title = self.header:Add("DLabel")
    self.title:SetFont(zcity.store.fonts.header)
    self.title:SetTextColor(zcity.store.colors.textMain)
    self.title:Dock(LEFT)
    self.title:DockMargin(SW(20), 0, 0, 0)
    self.title:SetText("ПРЕДПРОСМОТР ПРЕДМЕТА")
    self.title:SizeToContentsX()
    
    self.btnClose = self.header:Add("DButton")
    self.btnClose:SetText("✕")
    self.btnClose:SetFont(zcity.store.fonts.header)
    self.btnClose:SetTextColor(zcity.store.colors.textSub)
    self.btnClose:Dock(RIGHT)
    self.btnClose:DockMargin(0, 0, SW(15), 0)
    self.btnClose:SetWide(SW(40))
    self.btnClose.Paint = function(s, w, h)
        s:SetTextColor(s:IsHovered() and zcity.store.colors.primary or zcity.store.colors.textSub)
    end
    self.btnClose.DoClick = function() self:Close() end
    
    self.content = self:Add("Panel")
    self.content:Dock(FILL)
    
    self.leftPanel = self.content:Add("Panel")
    self.leftPanel:Dock(LEFT)
    self.leftPanel:SetWide(SW(550))
    self.leftPanel.Paint = function(s, w, h)
        RNDX.Draw(0, 0, 0, w, h, ColorAlpha(color_black, 100))
    end
    
    self.model = self.leftPanel:Add("DModelPanel")
    self.model:Dock(FILL)
    self.model.aYaw = 0
    self.model:SetFOV(45)
    
    self.rightPanel = self.content:Add("Panel")
    self.rightPanel:Dock(FILL)
    self.rightPanel:DockPadding(SW(20), SH(20), SW(20), SH(20))
    
    self.itemName = self.rightPanel:Add("DLabel")
    self.itemName:SetFont(zcity.store.fonts.title)
    self.itemName:SetTextColor(zcity.store.colors.textMain)
    self.itemName:Dock(TOP)
    self.itemName:SetTall(SH(40))
    
    /*self.itemDesc = self.rightPanel:Add("DLabel")
    self.itemDesc:SetFont(zcity.store.fonts.itemDesc)
    self.itemDesc:SetTextColor(zcity.store.colors.textSub)
    self.itemDesc:Dock(TOP)
    self.itemDesc:SetWrap(true)
    self.itemDesc:SetTall(SH(100))
    self.itemDesc:DockMargin(0, SH(10), 0, SH(20))
    */
    
    self.chkHide = self.rightPanel:Add("DButton")
    self.chkHide:Dock(TOP)
    self.chkHide:SetTall(SH(40))
    self.chkHide:DockMargin(0, SH(10), 0, SH(20))
    self.chkHide:SetText("")
    self.chkHide.isTicked = false
    self.chkHide.DoClick = function(s)
        s.isTicked = not s.isTicked
        self:UpdateModel()
    end
    self.chkHide.Paint = function(s, w, h)
        RNDX.Draw(6, 0, 0, w, h, zcity.store.colors.dark)
        RNDX.DrawOutlined(6, 0, 0, w, h, zcity.store.colors.outline, 1)
        
        local boxSz = SH(20)
        local boxY = (h - boxSz) / 2
        RNDX.Draw(4, SW(10), boxY, boxSz, boxSz, ColorAlpha(color_black, 150))
        if s.isTicked then
            RNDX.Draw(4, SW(12), boxY + 2, boxSz - 4, boxSz - 4, zcity.store.colors.primary)
        end
        draw.SimpleText("Скрыть надетые предметы", zcity.store.fonts.btn, SW(10) + boxSz + SW(10), h/2, zcity.store.colors.textMain, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    self.btnBuy = self.rightPanel:Add("ZCity_Button")
    self.btnBuy:Dock(BOTTOM)
    self.btnBuy:SetTall(SH(50))
end

function PANEL:SetItem(item)
    self.item = item
    self.itemName:SetText(item.name or (item.Name and item:Name()) or "Предмет")
    --self.itemDesc:SetText(item.description or (item.Description and item:Description()) or "")
    
    local price = item.price or (item.Price and item:Price()) or 0
    self.btnBuy:SetLabel("КУПИТЬ ЗА " .. string.Comma(price))
    
    self.btnBuy.DoClick = function()
        if LocalPlayer():IGSFunds() < price then
            zcity.store.AddNotify("ОШИБКА ОПЛАТЫ", "На вашем балансе недостаточно средств.", "error")
            return
        end
        local uid = self.item.uid or (self.item.UID and self.item:UID())
        if uid then
            if IGS and IGS.Purchase then
                IGS.Purchase(uid, function(err, invID)
                    if err then
                        zcity.store.AddNotify("ОШИБКА ПОКУПКИ", tostring(err), "error")
                    else
                        zcity.store.AddNotify("УСПЕШНАЯ ПОКУПКА", "Вы успешно приобрели товар.", "success")
                        self:Close()
                    end
                end)
            else
                RunConsoleCommand("igs", "buy", uid)
                self:Close()
            end
        end
    end
    
    self:UpdateModel()
end

function PANEL:UpdateModel()
    local item = self.item
    local ply = LocalPlayer()
    
    local isBonemerge = item.GetMeta and item:GetMeta("bonemerge")
    local isAccessory = item.GetMeta and item:GetMeta("accessory")
    local isBodygroupItem = item.GetMeta and item:GetMeta("is_bodygroup")
    local isWepSkin = item.GetMeta and (item:GetMeta("skin") or item:GetMeta("submaterial") or item:GetMeta("submaterials"))
    
    local iconStr = type(item.icon) == "table" and item.icon.icon or item.icon
    
    if IsValid(self.model.PreviewAcc) then self.model.PreviewAcc:Remove() end
    
    if isBonemerge or isAccessory or isBodygroupItem then
        local pm = ply:GetModel()
        if not util.IsValidModel(pm) then pm = "models/player/group01/male_01.mdl" end
        self.model:SetModel(pm)
        
        if isBodygroupItem then
            self.chkHide:SetVisible(false)
            
            self.model.Entity:SetSkin(ply:GetSkin() or 0)
            for _, bg in ipairs(ply:GetBodyGroups() or {}) do
                self.model.Entity:SetBodygroup(bg.id, ply:GetBodygroup(bg.id) or 0)
            end
            
            local accBodygroups = item.GetMeta and item:GetMeta("bodygroups")
            if accBodygroups then ApplyBodygroupsToEntity(self.model.Entity, accBodygroups) end
            
            local pos = item.GetMeta and item:GetMeta("show_position") or "torso"
            local basePos = self.model.Entity:GetPos()
            
            if pos == "head" or pos == "face" or pos == "ears" then
                self.model:SetLookAt(basePos + Vector(0, 0, 65))
                self.model:SetCamPos(basePos + Vector(35, 35, 65))
            elseif pos == "legs" then
                self.model:SetLookAt(basePos + Vector(0, 0, 15))
                self.model:SetCamPos(basePos + Vector(40, 40, 20))
            elseif pos == "boots" or pos == "shoes" then
                self.model:SetLookAt(basePos + Vector(0, 0, 4))
                self.model:SetCamPos(basePos + Vector(30, 30, 10))
            else
                self.model:SetLookAt(basePos + Vector(0, 0, 40))
                self.model:SetCamPos(basePos + Vector(55, 55, 45))
            end

            self.model.LayoutEntity = function(pnl, ent)
                if pnl.bDragging then
                    local x, y = gui.MousePos()
                    pnl.aYaw = pnl.aYaw + (x - pnl.xLast)
                    pnl.xLast = x
                end
                ent:SetAngles(Angle(0, pnl.aYaw or 0, 0))
            end
        else
            self.model.PreviewAcc = ClientsideModel(iconStr, RENDERGROUP_OPAQUE)
            self.model.PreviewAcc:SetNoDraw(true)
            
            local accSkin = item.GetMeta and item:GetMeta("skin")
            if accSkin then self.model.PreviewAcc:SetSkin(accSkin) end
            
            local accBodygroups = item.GetMeta and item:GetMeta("bodygroups")
            if accBodygroups then ApplyBodygroupsToEntity(self.model.PreviewAcc, accBodygroups) end
            
            local accSubMat = item.GetMeta and item:GetMeta("submaterial")
            if accSubMat then
                if type(accSubMat) == "table" then
                    for k, v in pairs(accSubMat) do self.model.PreviewAcc:SetSubMaterial(k, v) end
                elseif type(accSubMat) == "string" then
                    self.model.PreviewAcc:SetSubMaterial(0, accSubMat)
                end
            end

            if not self.chkHide.isTicked then
                self.model.Entity:SetSkin(ply:GetSkin() or 0)
                for _, bg in ipairs(ply:GetBodyGroups() or {}) do
                    self.model.Entity:SetBodygroup(bg.id, ply:GetBodygroup(bg.id) or 0)
                end
                for k, v in ipairs(ply:GetMaterials() or {}) do
                    self.model.Entity:SetSubMaterial(k - 1, ply:GetSubMaterial(k - 1))
                end
                if ply.GetPlayerColor then
                    self.model.Entity.GetPlayerColor = function() return ply:GetPlayerColor() end
                end
            else
                self.model.Entity:SetSkin(0)
                for _, bg in ipairs(ply:GetBodyGroups() or {}) do
                    self.model.Entity:SetBodygroup(bg.id, 0)
                end
                for k, v in ipairs(ply:GetMaterials() or {}) do
                    self.model.Entity:SetSubMaterial(k - 1, "")
                end
                self.model.Entity.GetPlayerColor = function() return Vector(1, 1, 1) end
            end
            
            local pos = item.GetMeta and item:GetMeta("show_position") or "torso"
            local basePos = self.model.Entity:GetPos()
            
            if pos == "head" or pos == "face" or pos == "ears" then
                self.model:SetLookAt(basePos + Vector(0, 0, 65))
                self.model:SetCamPos(basePos + Vector(35, 35, 65))
            elseif pos == "legs" then
                self.model:SetLookAt(basePos + Vector(0, 0, 15))
                self.model:SetCamPos(basePos + Vector(40, 40, 20))
            elseif pos == "boots" or pos == "shoes" then
                self.model:SetLookAt(basePos + Vector(0, 0, 4))
                self.model:SetCamPos(basePos + Vector(30, 30, 10))
            else
                self.model:SetLookAt(basePos + Vector(0, 0, 40))
                self.model:SetCamPos(basePos + Vector(55, 55, 45))
            end

            local accBone = item.GetMeta and item:GetMeta("acc_bone")
            local accPos = item.GetMeta and item:GetMeta("acc_pos") or Vector(0, 0, 0)
            local accAng = item.GetMeta and item:GetMeta("acc_ang") or Angle(0, 0, 0)
            local accScale = item.GetMeta and item:GetMeta("acc_scale") or 1

            self.model.LayoutEntity = function(pnl, ent)
                if pnl.bDragging then
                    local x, y = gui.MousePos()
                    pnl.aYaw = pnl.aYaw + (x - pnl.xLast)
                    pnl.xLast = x
                end
                ent:SetAngles(Angle(0, pnl.aYaw or 0, 0))

                if IsValid(pnl.PreviewAcc) then
                    ent:SetupBones()

                    if isBonemerge then
                        pnl.PreviewAcc:SetParent(ent)
                        pnl.PreviewAcc:AddEffects(EF_BONEMERGE)
                    end
                    local boneId = ent:LookupBone(accBone or "ValveBiped.Bip01_Head1")
                    if boneId then
                        local mPos, mAng = ent:GetBonePosition(boneId)
                        local wPos, wAng = LocalToWorld(accPos, accAng, mPos, mAng)
                        pnl.PreviewAcc:SetPos(wPos)
                        pnl.PreviewAcc:SetAngles(wAng)
                    else
                        pnl.PreviewAcc:SetPos(ent:GetPos() + Vector(0, 0, 65))
                        pnl.PreviewAcc:SetAngles(ent:GetAngles())
                    end

                    pnl.PreviewAcc:SetModelScale(accScale)
                end
            end

            self.model.PostDrawModel = function(pnl, ent)
                if IsValid(pnl.PreviewAcc) then
                    pnl.PreviewAcc:DrawModel()
                end
            end
        end
    else
        self.model:SetModel(iconStr)
        self.chkHide:SetVisible(false)

        if isWepSkin then
            local skin = item:GetMeta("skin")
            if skin then self.model.Entity:SetSkin(skin) end
            local submat = item:GetMeta("submaterial") or item:GetMeta("submaterials")
            if type(submat) == "table" then
                for k, v in pairs(submat) do self.model.Entity:SetSubMaterial(k, v) end
            elseif type(submat) == "string" then
                self.model.Entity:SetSubMaterial(0, submat)
            end
        end

        if IsValid(self.model.Entity) then
            local mn, mx = self.model.Entity:GetRenderBounds()
            local center = (mn + mx) / 2
            local dist = center:Distance(mx)
            self.model:SetLookAt(center)
            self.model:SetCamPos(center + Vector(dist * 1.2, dist * 1.2, dist * 0.5))
        end

        self.model.LayoutEntity = function(pnl, ent)
            if pnl.bDragging then
                local x, y = gui.MousePos()
                pnl.aYaw = pnl.aYaw + (x - pnl.xLast)
                pnl.xLast = x
            end
            ent:SetAngles(Angle(0, pnl.aYaw or 0, 0))
        end
    end

    self.model.OnMousePressed = function(pnl, mc)
        if mc == MOUSE_LEFT then
            pnl.bDragging = true
            pnl.xLast = gui.MousePos()
        end
    end
    self.model.OnMouseReleased = function(pnl, mc)
        if mc == MOUSE_LEFT then pnl.bDragging = false end
    end
    self.model.OnCursorExited = function(pnl) pnl.bDragging = false end
end

function PANEL:OnRemove()
    if IsValid(self.model) and IsValid(self.model.PreviewAcc) then self.model.PreviewAcc:Remove() end
end

function PANEL:Close()
    if self.closing then return end
    self.closing = true
    self.curTw = hg.tween.new(0.3, self.state, { alpha = 0, yOff = SH(30) }, "inCubic")
    timer.Simple(0.3, function() if IsValid(self) then self:Remove() end end)
end

function PANEL:Think()
    if self.curTw then self.curTw:update(FrameTime()) end
    self:SetAlpha(self.state.alpha)
    self:SetPos(ScrW() / 2 - self:GetWide() / 2, ScrH() / 2 - self:GetTall() / 2 + self.state.yOff)
end

function PANEL:Paint(w, h)
    RNDX.DrawShadows(12, 0, 0, w, h, ColorAlpha(color_black, 255), 30, 40)
    if hg and hg.DrawBlur then hg.DrawBlur(self, (self.state.alpha / 255) * 8) end
    RNDX.Draw(12, 0, 0, w, h, zcity.store.colors.background)
    RNDX.DrawOutlined(12, 0, 0, w, h, zcity.store.colors.outline, 1)
end
vgui.Register("ZCity_ItemPreview", PANEL, "EditablePanel")

local PANEL = {}
function PANEL:Init()
    self:SetText("")
    self.state = { hover = 0, descAlpha = 0, iconAlpha = 255 }
    self.isHovering = false
    self.descLines = {}
    self.introState = { alpha = 0, yOff = SH(30) }
    self.introStarted = false
    self.spawnTime = SysTime()
end

function PANEL:SetItem(item)
    self.item = item
    local desc = item.description or (item.Description and item:Description())
    if desc then self.descLines = vulcan.util.WrapText(desc, SW(200), zcity.store.fonts.itemDesc) end
    local iconStr, kind

    if type(item.Icon) == "function" then iconStr, kind = item:Icon()
    else iconStr = type(item.icon) == "table" and item.icon.icon or item.icon kind = item.mode end

    if iconStr then
        if type(iconStr) == "string" and vulcan.util.IsURL(iconStr) then
            if vulcan and vulcan.webicon then self.webIcon = vulcan.webicon.Create(iconStr, "smooth mips") end
        elseif kind == "model" or (type(iconStr) == "string" and string.match(iconStr, "%.mdl$")) then
            SetupZCityItemModel(self, item, iconStr)
        else
            if type(iconStr) == "IMaterial" then self.matIcon = iconStr
            elseif type(iconStr) == "string" then self.matIcon = Material(iconStr, "smooth noclamp") end
        end
    end
end

function PANEL:OnCursorEntered()
    self.isHovering = true
    self:MoveToFront()
end
function PANEL:OnCursorExited() self.isHovering = false end
function PANEL:OnRemove()
    if IsValid(self.model) and IsValid(self.model.Accessory) then self.model.Accessory:Remove() end
end

function PANEL:DoClick()
    local isBonemerge = self.item.GetMeta and self.item:GetMeta("bonemerge")
    local isAccessory = self.item.GetMeta and self.item:GetMeta("accessory")
    local isBodygroupItem = self.item.GetMeta and self.item:GetMeta("is_bodygroup")
    local isWepSkin = self.item.GetMeta and (self.item:GetMeta("skin") or self.item:GetMeta("submaterial") or self.item:GetMeta("submaterials"))

    if isBonemerge or isAccessory or isWepSkin or isBodygroupItem then
        if IsValid(_G.ZCity_ActivePreview) then
            _G.ZCity_ActivePreview:Close()
        end

        _G.ZCity_ActivePreview = vgui.Create("ZCity_ItemPreview")
        _G.ZCity_ActivePreview:SetItem(self.item)
        return
    end

    local price = self.item.price or (self.item.Price and self.item:Price()) or 0
    if LocalPlayer():IGSFunds() < price then
        zcity.store.AddNotify("ОШИБКА ОПЛАТЫ", "На вашем балансе недостаточно средств.", "error")
        return
    end

    local uid = self.item.uid or (self.item.UID and self.item:UID())
    if uid then
        if IGS and IGS.Purchase then
            IGS.Purchase(uid, function(err, invID)
                if err then zcity.store.AddNotify("ОШИБКА ПОКУПКИ", tostring(err), "error")
                else zcity.store.AddNotify("УСПЕШНАЯ ПОКУПКА", "Вы успешно приобрели товар.", "success") end
            end)
        else RunConsoleCommand("igs", "buy", uid) end
    end
end

function PANEL:Think()
    if not self.introStarted then
        self.spawnTime = SysTime() + ((self.spawnIndex or 0) * 0.03)
        self.introStarted = true
    elseif not self.introTw and SysTime() >= self.spawnTime then
        self.introTw = hg.tween.new(0.6, self.introState, { alpha = 255, yOff = 0 }, "outQuint")
    end

    if self.introTw then self.introTw:update(FrameTime()) end
    self.state.hover = math.Approach(self.state.hover, self.isHovering and 255 or 0, FrameTime() * 1000)
    self.state.iconAlpha = math.Approach(self.state.iconAlpha, self.isHovering and 50 or 255, FrameTime() * 1300)
    self.state.descAlpha = math.Approach(self.state.descAlpha, self.isHovering and 255 or 0, FrameTime() * 1000)
    self:SetAlpha(self.introState.alpha)
end

function PANEL:Paint(w, h)
    if not self.item then return end
    local y = self.introState.yOff
    local a = self.state.hover
    local gx, gy = self:LocalToScreen(0, 0)
    local sx, sy = math.floor(gx), math.floor(gy + y)
    local ex, ey = math.floor(gx + w), math.floor(gy + h)
    
    render.SetScissorRect(sx, sy, ex, ey, true)
    if a > 0 then RNDX.Draw(8, 0, y, w, h, ColorAlpha(zcity.store.colors.primary, a * 0.15)) end
    RNDX.Draw(8, 0, y, w, h, zcity.store.colors.dark)
    if a > 0 then RNDX.Draw(8, 0, y, w, h, ColorAlpha(zcity.store.colors.primary, a * 0.1)) end
    RNDX.DrawOutlined(8, 0, y, w, h, zcity.store.colors.outline, 1)
    if a > 0 then RNDX.DrawOutlined(8, 0, y, w, h, ColorAlpha(zcity.store.colors.primaryHover, a), 2) end
    render.SetScissorRect(0, 0, 0, 0, false)
    
    local name = self.item.name or (self.item.Name and self.item:Name()) or ""
    draw.SimpleText(name, zcity.store.fonts.itemTitle, w / 2, y + SH(20), zcity.store.colors.textMain, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    
    local iSize = SH(80)
    local iY = y + SH(60)
    if self.state.iconAlpha > 0 then
        surface.SetAlphaMultiplier(self.state.iconAlpha / 255)
        surface.SetDrawColor(255, 255, 255)
        if self.webIcon and vulcan and vulcan.webicon then
            vulcan.webicon.Draw(self.webIcon, w / 2 - iSize / 2, iY, iSize, iSize)
        elseif self.matIcon then
            surface.SetMaterial(self.matIcon)
            surface.DrawTexturedRect(w / 2 - iSize / 2, iY, iSize, iSize)
        end
        surface.SetAlphaMultiplier(1)
    end

    if self.model then
        self.model:SetPos(0, iY - SH(20))
        self.model:SetSize(w, iSize + SH(40))
    end

    if self.state.descAlpha > 0 and self.descLines then
        local dy = y + SH(60)
        for _, line in ipairs(self.descLines) do
            draw.SimpleText(line, zcity.store.fonts.itemDesc, w / 2, dy, ColorAlpha(zcity.store.colors.textSub, self.state.descAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            dy = dy + SH(16)
        end
    end

    local price = self.item.price or (self.item.Price and self.item:Price()) or 0
    local priceStr = string.Comma(price)
    surface.SetFont(zcity.store.fonts.price)
    local pw = surface.GetTextSize(priceStr)
    local coinSize = SH(20)
    local gap = SW(6)
    local totW = pw + coinSize + gap
    local sxPos = (w - totW) / 2
    local syPos = y + h - SH(25)
    
    surface.SetDrawColor(color_white)
    surface.SetMaterial(zcity.store.materials.coin)
    surface.DrawTexturedRect(sxPos, syPos - coinSize / 2, coinSize, coinSize)
    draw.SimpleText(priceStr, zcity.store.fonts.price, sxPos + coinSize + gap, syPos, zcity.store.colors.primary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    
    local isTop = false
    if self.item.toptag or (self.item.GetMeta and self.item:GetMeta("toptag")) then isTop = true end

    if isTop then
        surface.SetFont(zcity.store.fonts.tag)
        local tw, th = surface.GetTextSize("ХИТ")
        local pad = SW(6)
        RNDX.Draw(8, 0, y, tw + pad * 2, th + pad, zcity.store.colors.primary, RNDX.NO_TR + RNDX.NO_BL + RNDX.NO_BR)
        draw.SimpleText("ХИТ", zcity.store.fonts.tag, pad, y + pad / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end
vgui.Register("ZCity_Item", PANEL, "DButton")

local PANEL = {}
function PANEL:Init()
    self:SetText("")
    self.state = { hover = 0, descAlpha = 0, iconAlpha = 255 }
    self.isHovering = false
    self.descLines = {}
    self.introState = { alpha = 0, yOff = SH(30) }
    self.introStarted = false
    self.spawnTime = SysTime()
end

function PANEL:SetItem(item, dbID)
    self.item = item
    self.dbID = dbID
    local desc = item.description or (item.Description and item:Description())
    if desc then self.descLines = vulcan.util.WrapText(desc, SW(200), zcity.store.fonts.itemDesc) end
    local iconStr, kind

    if type(item.Icon) == "function" then iconStr, kind = item:Icon()
    else iconStr = type(item.icon) == "table" and item.icon.icon or item.icon kind = item.mode end

    if iconStr then
        if type(iconStr) == "string" and vulcan.util.IsURL(iconStr) then
            if vulcan and vulcan.webicon then self.webIcon = vulcan.webicon.Create(iconStr, "smooth mips") end
        elseif kind == "model" or (type(iconStr) == "string" and string.match(iconStr, "%.mdl$")) then
            SetupZCityItemModel(self, item, iconStr)
        else
            if type(iconStr) == "IMaterial" then self.matIcon = iconStr
            elseif type(iconStr) == "string" then self.matIcon = Material(iconStr, "smooth noclamp") end
        end
    end
end

function PANEL:OnCursorEntered()
    self.isHovering = true
    self:MoveToFront()
end
function PANEL:OnCursorExited() self.isHovering = false end
function PANEL:OnRemove()
    if IsValid(self.model) and IsValid(self.model.Accessory) then self.model.Accessory:Remove() end
end

function PANEL:DoClick()
    IGS.ProcessActivate(self.dbID, function(ok)
        if ok and IsValid(self) then self:Remove() end
    end)
end

function PANEL:Think()
    if not self.introStarted then
        self.spawnTime = SysTime() + ((self.spawnIndex or 0) * 0.03)
        self.introStarted = true
    elseif not self.introTw and SysTime() >= self.spawnTime then
        self.introTw = hg.tween.new(0.6, self.introState, { alpha = 255, yOff = 0 }, "outQuint")
    end

    if self.introTw then self.introTw:update(FrameTime()) end
    self.state.hover = math.Approach(self.state.hover, self.isHovering and 255 or 0, FrameTime() * 1000)
    self.state.iconAlpha = math.Approach(self.state.iconAlpha, self.isHovering and 50 or 255, FrameTime() * 1300)
    self.state.descAlpha = math.Approach(self.state.descAlpha, self.isHovering and 255 or 0, FrameTime() * 1000)
    self:SetAlpha(self.introState.alpha)
end

function PANEL:Paint(w, h)
    if not self.item then return end
    local y = self.introState.yOff
    local a = self.state.hover
    local gx, gy = self:LocalToScreen(0, 0)
    local sx, sy = math.floor(gx), math.floor(gy + y)
    local ex, ey = math.floor(gx + w), math.floor(gy + h)
    
    render.SetScissorRect(sx, sy, ex, ey, true)
    if a > 0 then RNDX.Draw(8, 0, y, w, h, ColorAlpha(zcity.store.colors.primary, a * 0.15)) end
    RNDX.Draw(8, 0, y, w, h, zcity.store.colors.dark)
    if a > 0 then RNDX.Draw(8, 0, y, w, h, ColorAlpha(zcity.store.colors.primary, a * 0.1)) end
    RNDX.DrawOutlined(8, 0, y, w, h, zcity.store.colors.outline, 1)
    if a > 0 then RNDX.DrawOutlined(8, 0, y, w, h, ColorAlpha(zcity.store.colors.primaryHover, a), 2) end
    render.SetScissorRect(0, 0, 0, 0, false)
    
    local name = self.item.name or (self.item.Name and self.item:Name()) or ""
    draw.SimpleText(name, zcity.store.fonts.itemTitle, w / 2, y + SH(20), zcity.store.colors.textMain, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    
    local iSize = SH(80)
    local iY = y + SH(60)
    if self.state.iconAlpha > 0 then
        surface.SetAlphaMultiplier(self.state.iconAlpha / 255)
        surface.SetDrawColor(255, 255, 255)
        if self.webIcon and vulcan and vulcan.webicon then
            vulcan.webicon.Draw(self.webIcon, w / 2 - iSize / 2, iY, iSize, iSize)
        elseif self.matIcon then
            surface.SetMaterial(self.matIcon)
            surface.DrawTexturedRect(w / 2 - iSize / 2, iY, iSize, iSize)
        end
        surface.SetAlphaMultiplier(1)
    end

    if self.model then
        self.model:SetPos(0, iY - SH(20))
        self.model:SetSize(w, iSize + SH(40))
    end

    if self.state.descAlpha > 0 and self.descLines then
        local dy = y + SH(60)
        for _, line in ipairs(self.descLines) do
            draw.SimpleText(line, zcity.store.fonts.itemDesc, w / 2, dy, ColorAlpha(zcity.store.colors.textSub, self.state.descAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            dy = dy + SH(16)
        end
    end

    draw.SimpleText("НЕ АКТИВИРОВАНО", zcity.store.fonts.tag, w - SW(10), y + h - SH(10), zcity.store.colors.error, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    if self.isHovering then
        draw.SimpleText("НАЖМИТЕ ДЛЯ АКТИВАЦИИ", zcity.store.fonts.tag, SW(10), y + h - SH(10), zcity.store.colors.primary, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
end
vgui.Register("ZCity_InvItem", PANEL, "DButton")

local PANEL = {}
function PANEL:Init()
    self.scroll = self:Add("DScrollPanel")
    self.scroll:Dock(FILL)
    self.scroll:DockMargin(SW(30), SH(30), SW(15), SH(30))
    local sbar = self.scroll:GetVBar()
    sbar:SetHideButtons(true)
    sbar:SetWide(SW(15))
    sbar.Paint = function(s, w, h) RNDX.Draw(3, SW(9), 0, w - SW(9), h, ColorAlpha(zcity.store.colors.primary, 40)) end
    sbar.btnGrip.Paint = function(s, w, h)
        local col = s:IsHovered() and zcity.store.colors.primaryHover or zcity.store.colors.primary
        RNDX.Draw(3, SW(9), 0, w - SW(9), h, col)
    end

    self.container = self.scroll:Add("Panel")
    self.container:Dock(TOP)
    self.container:DockPadding(0, 0, SW(15), 0)
    self.container.PerformLayout = function(s, w, h) s:SizeToChildren(false, true) end
    self:Build()
end

function PANEL:CreateSection(titleText, items)
    local title = self.container:Add("DLabel")
    title:Dock(TOP)
    title:SetTall(SH(40))
    title:SetFont(zcity.store.fonts.header)
    title:SetTextColor(zcity.store.colors.textMain)
    title:SetText(titleText)
    title:DockMargin(0, SH(10), 0, SH(15))
    local grid = self.container:Add("ZCity_Grid")
    grid:Dock(TOP)
    grid:SetColumns(4)
    for _, it in ipairs(items) do
        local card = vgui.Create("ZCity_Item")
        card:SetItem(it)
        grid:AddCell(card)
    end
end

function PANEL:Build()
    local allItems = IGS.GetItems()
    local topItems = {}
    local topItemsSet = {}
    local topCatName = nil
    local catGroups = {}
    for _, it in ipairs(allItems) do
        if it.cansee ~= false and (not it.CanSee or it:CanSee()) then
            local meta = it.meta or {}
            if (it.toptag or (it.GetMeta and it:GetMeta("toptag"))) and #topItems < 4 then
                table.insert(topItems, it)
                topItemsSet[it] = true
            end
            if topItemsSet[it] then continue end
            if not topCatName and (it.topcategory or (it.GetMeta and it:GetMeta("topcategory"))) then topCatName = it.category or (it.Category and it:Category()) end
            local cat = it.category or (it.Category and it:Category()) or "Остальное"
            catGroups[cat] = catGroups[cat] or {}
            table.insert(catGroups[cat], it)
        end
    end

    if #topItems > 0 then self:CreateSection("ПОПУЛЯРНЫЕ ТОВАРЫ", topItems) end
    if topCatName and catGroups[topCatName] then
        self:CreateSection("КАТЕГОРИЯ: " .. string.utf8upper(topCatName), catGroups[topCatName])
        catGroups[topCatName] = nil
    end

    for catName, items in pairs(catGroups) do self:CreateSection(string.utf8upper(catName), items) end
end
function PANEL:PerformLayout(w, h)
    if IsValid(self.container) then self.container:SizeToChildren(false, true) end
end
vgui.Register("ZCity_StoreTab", PANEL, "Panel")

local PANEL = {}
function PANEL:Init()
    self.scroll = self:Add("DScrollPanel")
    self.scroll:Dock(FILL)
    self.scroll:DockMargin(SW(30), SH(30), SW(15), SH(30))
    local sbar = self.scroll:GetVBar()
    sbar:SetHideButtons(true)
    sbar:SetWide(SW(15))
    sbar.Paint = function(s, w, h) RNDX.Draw(3, SW(9), 0, w - SW(9), h, ColorAlpha(zcity.store.colors.primary, 40)) end
    sbar.btnGrip.Paint = function(s, w, h)
        local col = s:IsHovered() and zcity.store.colors.primaryHover or zcity.store.colors.primary
        RNDX.Draw(3, SW(9), 0, w - SW(9), h, col)
    end

    self.container = self.scroll:Add("Panel")
    self.container:Dock(TOP)
    self.container:DockPadding(0, 0, SW(15), 0)
    self.container.PerformLayout = function(s, w, h) s:SizeToChildren(false, true) end
    self:Build()

    hook.Add("IGS.PlayerPurchasedItem", self, function()
        if IsValid(self) then self:Build() end
    end)
end

function PANEL:Build()
    if IsValid(self.container) then self.container:Clear() end
    local grid = self.container:Add("ZCity_Grid")
    grid:Dock(TOP)
    grid:SetColumns(4)

    IGS.GetInventory(function(items)
        if not IsValid(self) or not IsValid(grid) then return end
        for _, v in ipairs(items) do
            local card = vgui.Create("ZCity_InvItem")
            card:SetItem(v.item, v.id)
            grid:AddCell(card)
        end
    end)
end
function PANEL:PerformLayout(w, h)
    if IsValid(self.container) then self.container:SizeToChildren(false, true) end
end
vgui.Register("ZCity_InvTab", PANEL, "Panel")

local PANEL = {}
function PANEL:Init()
    self:SetSize(SW(450), SH(480))
    self:SetDrawOnTop(true)
    self:MakePopup()
    self:Center()
    self.state = { alpha = 0, yOff = SH(20) }
    self.twIn = hg.tween.new(0.4, self.state, { alpha = 255, yOff = 0 }, "outQuint")
    self.twOut = hg.tween.new(0.3, self.state, { alpha = 0, yOff = SH(20) }, "outQuint")
    self.curTw = self.twIn
    self.closing = false
    self.wasMousePressed = false

    self.header = self:Add("Panel")
    self.header:Dock(TOP)
    self.header:SetTall(SH(60))
    self.header.Paint = function(s, w, h)
        RNDX.Draw(12, 0, 0, w, h, zcity.store.colors.dark, RNDX.NO_BL + RNDX.NO_BR)
        surface.SetDrawColor(zcity.store.colors.primary)
        surface.DrawRect(0, h - 2, w, 2)
    end

    self.title = self.header:Add("DLabel")
    self.title:SetText("ПОПОЛНЕНИЕ БАЛАНСА")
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
    self.btnClose.Paint = function(s, w, h)
        if s:IsHovered() then s:SetTextColor(zcity.store.colors.primary) else s:SetTextColor(zcity.store.colors.textSub) end
    end
    self.btnClose.DoClick = function() self:Close() end

    self.content = self:Add("Panel")
    self.content:Dock(FILL)
    self.content:DockMargin(SW(20), SH(20), SW(20), SH(20))

    self.entryBg = self.content:Add("Panel")
    self.entryBg:Dock(TOP)
    self.entryBg:SetTall(SH(65))
    self.entry = self.entryBg:Add("DTextEntry")
    self.entry:SetNumeric(true)
    self.entry:SetFont(zcity.store.fonts.title)
    self.entry:SetTextColor(zcity.store.colors.textMain)
    self.entry:SetCursorColor(zcity.store.colors.primary)
    self.entry:SetPaintBackground(false)
    self.entry:Dock(FILL)
    self.entry:DockMargin(SW(15), SH(10), SW(15), SH(10))
    self.entryBg.Paint = function(s, w, h)
        RNDX.Draw(8, 0, 0, w, h, zcity.store.colors.dark)
        local outline = self.entry:IsEditing() and zcity.store.colors.primary or zcity.store.colors.outline
        RNDX.DrawOutlined(8, 0, 0, w, h, outline, 2)
    end

    self.receiveLabel = self.content:Add("Panel")
    self.receiveLabel:Dock(TOP)
    self.receiveLabel:SetTall(SH(40))
    self.receiveLabel.Paint = function(s, w, h)
        local sum = tonumber(self.entry:GetValue()) or 0
        local plyvcoins = string.Comma(sum)
        local text = "ВЫ ПОЛУЧИТЕ:"
        local suffix = "ПЛЫВКОИНОВ"
        surface.SetFont(zcity.store.fonts.btn)
        local tw1 = surface.GetTextSize(text)
        surface.SetFont(zcity.store.fonts.price)
        local tw2 = surface.GetTextSize(plyvcoins)
        surface.SetFont(zcity.store.fonts.btn)
        local tw3 = surface.GetTextSize(suffix)
        local iconSz = SH(20)
        local gap = SW(3)
        local totalW = tw1 + gap + iconSz + gap + tw2 + gap + tw3
        local x = w / 2 - totalW / 2
        local cy = h / 2
        draw.SimpleText(text, zcity.store.fonts.btn, x, cy, zcity.store.colors.textSub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + tw1 + gap
        surface.SetDrawColor(color_white)
        surface.SetMaterial(zcity.store.materials.coin)
        surface.DrawTexturedRect(x, cy - iconSz / 2, iconSz, iconSz)
        x = x + iconSz + gap
        draw.SimpleText(plyvcoins, zcity.store.fonts.price, x, cy, zcity.store.colors.primary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + tw2 + gap
        draw.SimpleText(suffix, zcity.store.fonts.btn, x, cy, zcity.store.colors.textMain, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    self.btnPay = self.content:Add("ZCity_Button")
    self.btnPay:Dock(TOP)
    self.btnPay:SetTall(SH(45))
    self.btnPay:SetLabel("ОПЛАТИТЬ")

    self.toolsContainer = self.content:Add("Panel")
    self.toolsContainer:Dock(TOP)
    self.toolsContainer:SetTall(SH(30))
    self.toolsContainer:DockMargin(0, SH(15), 0, SH(10))
    self.logTitle = self.toolsContainer:Add("DLabel")
    self.logTitle:SetText("ИСТОРИЯ ОПЕРАЦИЙ")
    self.logTitle:SetFont(zcity.store.fonts.btn)
    self.logTitle:SetTextColor(zcity.store.colors.textSub)
    self.logTitle:Dock(LEFT)
    self.logTitle:SizeToContentsX()

    self.logList = self.content:Add("DScrollPanel")
    self.logList:Dock(FILL)
    self.logList.Paint = function(s, w, h)
        RNDX.Draw(6, 0, 0, w, h, zcity.store.colors.dark)
        RNDX.DrawOutlined(6, 0, 0, w, h, zcity.store.colors.outline, 1)
    end

    local minCharge = IGS.GetMinCharge and IGS.GetMinCharge() or 10
    self.entry.OnChange = function(s)
        local sum = tonumber(s:GetValue()) or 0
        self.btnPay:SetLabel("ПОПОЛНИТЬ НА " .. niceSum(sum, 0) .. " РУБ")
    end
    self.entry:SetValue(minCharge)
    self.entry:OnChange()

    self.btnPay.DoClick = function()
        local sum = niceSum(self.entry:GetValue())
        if not sum then
            self:AddLog("Указана некорректная сумма пополнения", false)
            return
        elseif sum < minCharge then
            self:AddLog("Минимальная сумма пополнения: " .. minCharge, false)
            return
        end
        self:AddLog("Запрос цифровой подписи запроса от сервера...")
        IGS.GetPaymentURL(sum, function(url)
            if not IsValid(self) then return end
            self:Remove()
            IGS.OpenURL(url)
            self:AddLog("Подпись получена. Начинаем процесс оплаты")
            timer.Simple(0.7, function() if IsValid(self) then self:AddLog("Счет пополнится моментально или после перезахода") end end)
        end)
    end

    self:AddLog("Открыт диалог пополнения счета", nil)
    timer.Simple(math.random(1, 3), function() if IsValid(self) then self:AddLog("Соединение установлено!", true) end end)
    timer.Simple(math.random(4, 6), function() if IsValid(self) then self:AddLog("Деньги будут зачислены мгновенно и автоматически", nil) end end)

    hook.Add("IGS.PaymentStatusUpdated", self, function(pnl, dat)
        local txt = "Неизвестный статус"
        local state = nil
        if dat.method == "check" then
            txt = "Проверка платежа (" .. dat.paymentType .. ")"
            state = true
        elseif dat.method == "pay" then
            txt = "Успешно зачислено " .. dat.orderSum
            state = true
        elseif dat.method == "error" then
            txt = "Ошибка: " .. dat.errorMessage
            state = false
        end
        pnl:AddLog(txt, state)
    end)
end

function PANEL:AddLog(text, state)
    local col = (state == true) and zcity.store.colors.success or (state == false and zcity.store.colors.error or zcity.store.colors.log)
    local lbl = self.logList:Add("DLabel")
    lbl:Dock(TOP)
    lbl:DockMargin(SW(10), SH(6), SW(10), 0)
    lbl:SetFont(zcity.store.fonts.log)
    lbl:SetTextColor(col)
    lbl:SetText("> " .. os.date("%H:%M:%S") .. " | " .. text)
    lbl:SetWrap(true)
    lbl:SetAutoStretchVertical(true)
    timer.Simple(0, function()
        if IsValid(self.logList) then
            local cv = self.logList:GetCanvas()
            self.logList:GetVBar():AnimateTo(cv:GetTall(), 0.5)
        end
    end)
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
    if input.IsMouseDown(MOUSE_LEFT) then
        if not self.wasMousePressed and not self.closing then
            self.wasMousePressed = true
            local mx, my = gui.MousePos()
            local x, y = self:LocalToScreen(0, 0)
            local w, h = self:GetSize()
            if mx < x or mx > x + w or my < y or my > y + h then self:Close() end
        end
    else
        self.wasMousePressed = input.IsMouseDown(MOUSE_LEFT)
    end
end

function PANEL:Paint(w, h)
    local a = self.state.alpha
    RNDX.DrawShadows(12, 0, 0, w, h, ColorAlpha(color_black, a), 20, 30)
    if hg and hg.DrawBlur then hg.DrawBlur(self, (a / 255) * 8) end
    RNDX.Draw(12, 0, 0, w, h, zcity.store.colors.background)
    RNDX.DrawOutlined(12, 0, 0, w, h, zcity.store.colors.outline, 1)
end
vgui.Register("ZCity_Deposit", PANEL, "EditablePanel")

local PANEL = {}
function PANEL:Init()
    local w, h = SW(1200), SH(800)
    self:SetSize(w, h)
    self:Center()
    self:MakePopup()
    self.state = { alpha = 0, yOff = SH(40) }

    self.twIn = hg.tween.new(0.4, self.state, { alpha = 255, yOff = 0 }, "outCubic")
    self.twOut = hg.tween.new(0.3, self.state, { alpha = 0, yOff = SH(40) }, "inCubic")
    self.curTw = self.twIn
    self.closing = false

    self.header = self:Add("Panel")
    self.header:SetZPos(10)
    self.avatar = self.header:Add("ZCity_Avatar")
    self.avatar:SetPlayer(LocalPlayer(), 64)
    self.btnClose = self.header:Add("DButton")
    self.btnClose:SetText("✕")
    self.btnClose:SetFont(zcity.store.fonts.header)
    self.btnClose:SetTextColor(zcity.store.colors.textSub)
    self.btnClose.Paint = function(s, bw, bh)
        if s:IsHovered() then s:SetTextColor(zcity.store.colors.primary) else s:SetTextColor(zcity.store.colors.textSub) end
    end
    self.btnClose.DoClick = function() self:Close() end
    self.btnDep = self.header:Add("ZCity_Button")
    self.btnDep:SetLabel("ПОПОЛНИТЬ")
    self.btnDep.DoClick = function() if not IsValid(self.depWin) then self.depWin = vgui.Create("ZCity_Deposit") end end

    self.nav = self.header:Add("Panel")

    self.activeTab = "store"

    local function SwitchTab(newTab)
        if self.activeTab == newTab then return end
        self.activeTab = newTab
        
        self.contentHome:SetVisible(newTab == "store")
        self.contentInv:SetVisible(newTab == "inv")
        
        if newTab == "inv" and self.contentInv.Build then self.contentInv:Build() end
        
        local newPanel = newTab == "store" and self.contentHome or self.contentInv
        newPanel.state.alpha = 0
        newPanel.state.yOff = SH(20)
        newPanel.tw = hg.tween.new(0.3, newPanel.state, { alpha = 255, yOff = 0 }, "outCubic")
    end

    self.btnStore = self.nav:Add("DButton")
    self.btnStore:Dock(LEFT)
    self.btnStore:SetWide(SW(120))
    self.btnStore:SetText("МАГАЗИН")
    self.btnStore:SetFont(zcity.store.fonts.header)
    self.btnStore.Paint = function(s, bw, bh)
        if self.activeTab == "store" then s:SetTextColor(zcity.store.colors.primary)
        else s:SetTextColor(s:IsHovered() and zcity.store.colors.primaryHover or zcity.store.colors.textSub) end
    end
    self.btnStore.DoClick = function() SwitchTab("store") end

    self.btnInv = self.nav:Add("DButton")
    self.btnInv:Dock(LEFT)
    self.btnInv:SetWide(SW(150))
    self.btnInv:SetText("ИНВЕНТАРЬ")
    self.btnInv:SetFont(zcity.store.fonts.header)
    self.btnInv.Paint = function(s, bw, bh)
        if self.activeTab == "inv" then s:SetTextColor(zcity.store.colors.primary)
        else s:SetTextColor(s:IsHovered() and zcity.store.colors.primaryHover or zcity.store.colors.textSub) end
    end
    self.btnInv.DoClick = function() SwitchTab("inv") end

    self.btnRefs = self.nav:Add("DButton")
    self.btnRefs:Dock(LEFT)
    self.btnRefs:SetWide(SW(150))
    self.btnRefs:SetText("РЕФЕРАЛЫ")
    self.btnRefs:SetFont(zcity.store.fonts.header)
    self.btnRefs.Paint = function(s, bw, bh)
        if self.activeTab == "inv" then s:SetTextColor(zcity.store.colors.primary)
        else s:SetTextColor(s:IsHovered() and zcity.store.colors.primaryHover or zcity.store.colors.textSub) end
    end
    self.btnRefs.DoClick = function()
        timer.Simple(0.3, function()
            net.Start("ZCity_Referral_Open")
            net.SendToServer()
        end)

        self:Close()
    end

    self.contentHome = self:Add("ZCity_StoreTab")
    self.contentHome.state = { alpha = 255, yOff = 0 }

    self.contentInv = self:Add("ZCity_InvTab")
    self.contentInv.state = { alpha = 0, yOff = SH(20) }
    self.contentInv:SetVisible(false)

    self.contentHome.Think = function(s)
        if s.tw then s.tw:update(FrameTime()) end
        s:SetAlpha(s.state.alpha)
        self:InvalidateLayout()
    end
    self.contentInv.Think = function(s)
        if s.tw then s.tw:update(FrameTime()) end
        s:SetAlpha(s.state.alpha)
        self:InvalidateLayout()
    end

    self.header.Paint = function(s, hw, hh)
        local a = self.state.alpha
        RNDX.Draw(16, 0, 0, hw, hh, ColorAlpha(zcity.store.colors.dark, a), RNDX.NO_BL + RNDX.NO_BR)
        surface.SetDrawColor(ColorAlpha(zcity.store.colors.primary, a))
        surface.DrawRect(0, hh - 2, hw, 2)
        local nx = SW(90)
        draw.SimpleText(LocalPlayer():Name(), zcity.store.fonts.header, nx, hh * 0.35, ColorAlpha(zcity.store.colors.textMain, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local bal = string.Comma(LocalPlayer():IGSFunds() or 0)
        surface.SetFont(zcity.store.fonts.btn)
        local isz = SH(18)
        surface.SetDrawColor(ColorAlpha(color_white, a))
        surface.SetMaterial(zcity.store.materials.coin)
        surface.DrawTexturedRect(nx, hh * 0.7 - isz / 2, isz, isz)
        draw.SimpleText(bal, zcity.store.fonts.btn, nx + isz + SW(6), hh * 0.7, ColorAlpha(zcity.store.colors.textSub, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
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

function PANEL:PerformLayout(w, h)
    local hh = SH(80)
    self.header:SetSize(w, hh)
    self.header:SetPos(0, 0)
    
    local m = SW(20)
    local aS = SH(48)
    self.avatar:SetPos(m, (hh - aS) / 2)
    self.avatar:SetSize(aS, aS)
    self.btnClose:SetSize(SW(40), SW(40))
    self.btnClose:SetPos(w - SW(40) - m, (hh - SW(40)) / 2)
    self.btnDep:SetSize(SW(140), SH(40))
    self.btnDep:SetPos(w - SW(200) - m, (hh - SH(40)) / 2)
    
    if IsValid(self.nav) then
        self.nav:SetSize(SW(400), hh)
        self.nav:SetPos(m + aS + SW(160), 0)
    end
    
    local contentH = h - hh
    if IsValid(self.contentHome) then
        self.contentHome:SetSize(w, contentH)
        self.contentHome:SetPos(0, hh + (self.contentHome.state.yOff or 0))
    end
    if IsValid(self.contentInv) then
        self.contentInv:SetSize(w, contentH)
        self.contentInv:SetPos(0, hh + (self.contentInv.state.yOff or 0))
    end
end

function PANEL:Paint(w, h)
    local a = self.state.alpha
    RNDX.DrawShadows(16, 0, 0, w, h, ColorAlpha(color_black, a), 30, 40)
    if hg and hg.DrawBlur then hg.DrawBlur(self, (a / 255) * 10) end
    RNDX.Draw(16, 0, 0, w, h, ColorAlpha(zcity.store.colors.background, a))
end

function PANEL:PaintOver(w, h)
    local a = self.state.alpha
    RNDX.DrawOutlined(16, 0, 0, w, h, ColorAlpha(zcity.store.colors.primary, a), 2)
end
vgui.Register("ZCity_Main", PANEL, "EditablePanel")

local zcity_store_frame = nil
function IGS.UI()
    if IsValid(zcity_store_frame) then
        zcity_store_frame:Close()
    else
        zcity_store_frame = vgui.Create("ZCity_Main")
    end
end

hook.Add("IGS.UI", "ZCity_IGS_Override", function()
    IGS.UI()
    return false
end)

function IGS.WIN.Deposit(iRealSum)
    if not IsValid(zcity_store_frame) then IGS.UI() end
    timer.Simple(0, function()
        if IsValid(zcity_store_frame) and not IsValid(zcity_store_frame.depWin) then
            local win = vgui.Create("ZCity_Deposit")
            zcity_store_frame.depWin = win
            win.entry:SetValue(math.max(IGS.GetMinCharge() or 10, niceSum(iRealSum, 0)))
            win.entry:OnChange()
        end
    end)
end