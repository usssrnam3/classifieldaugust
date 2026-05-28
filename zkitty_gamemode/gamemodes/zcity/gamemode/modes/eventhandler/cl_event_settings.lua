TOOL.Category = "Администратор"
TOOL.Name = "Event Handler"
TOOL.ClientConVar = {}

if CLIENT then

local COL_BG      = Color(0, 0, 0, 255)
local COL_BORDER  = Color(50, 50, 50, 255)
local COL_ACCENT  = Color(220, 220, 220, 255)
local COL_BTN     = Color(18, 18, 18, 255)
local COL_BTN_HOV = Color(35, 35, 35, 255)
local COL_WHITE   = Color(255, 255, 255, 255)
local COL_GRAY    = Color(100, 100, 100, 255)
local COL_GREEN   = Color(80, 200, 100, 255)

local function OpenEventHandler()
    if IsValid(EventHandlerFrame) then EventHandlerFrame:Remove() end

    local W, H = 400, 220
    EventHandlerFrame = vgui.Create("DFrame")
    EventHandlerFrame:SetTitle("")
    EventHandlerFrame:SetSize(W, H)
    EventHandlerFrame:Center()
    EventHandlerFrame:MakePopup()
    EventHandlerFrame:ShowCloseButton(false)

    EventHandlerFrame.Paint = function(s, w, h)
        draw.RoundedBox(0, 0, 0, w, h, COL_BG)
        surface.SetDrawColor(COL_BORDER)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        -- Заголовок
        surface.SetDrawColor(COL_BORDER)
        surface.DrawRect(0, 0, w, 40)
        draw.SimpleText("EVENT HANDLER", "DermaDefaultBold", 16, 20, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- Кнопка закрыть
    local closeBtn = vgui.Create("DButton", EventHandlerFrame)
    closeBtn:SetPos(W - 36, 8)
    closeBtn:SetSize(24, 24)
    closeBtn:SetText("✕")
    closeBtn:SetTextColor(COL_GRAY)
    closeBtn.Paint = function(s, w, h)
        if s:IsHovered() then
            draw.RoundedBox(2, 0, 0, w, h, Color(40, 40, 40))
        end
    end
    closeBtn.DoClick = function() EventHandlerFrame:Remove() end

    -- Секция патронов
    local y = 56

    draw.SimpleText("ДАТЬ ВСЕМ ПАТРОНЫ", "DermaDefaultBold", 20, y, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- Лейбл "Количество"
    local lbl = vgui.Create("DLabel", EventHandlerFrame)
    lbl:SetPos(20, y + 28)
    lbl:SetText("Количество:")
    lbl:SetTextColor(COL_GRAY)
    lbl:SizeToContents()

    -- Поле ввода числа
    local ammoEntry = vgui.Create("DTextEntry", EventHandlerFrame)
    ammoEntry:SetPos(110, y + 24)
    ammoEntry:SetSize(100, 28)
    ammoEntry:SetValue("100")
    ammoEntry:SetNumeric(true)
    ammoEntry.Paint = function(s, w, h)
        draw.RoundedBox(2, 0, 0, w, h, Color(12, 12, 12))
        surface.SetDrawColor(COL_BORDER)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        s:DrawTextEntryText(COL_WHITE, COL_GREEN, COL_WHITE)
    end

    -- Кнопка ОК
    local okBtn = vgui.Create("DButton", EventHandlerFrame)
    okBtn:SetPos(20, y + 70)
    okBtn:SetSize(W - 40, 36)
    okBtn:SetText("")
    okBtn.Paint = function(s, w, h)
        draw.RoundedBox(3, 0, 0, w, h, s:IsHovered() and COL_BTN_HOV or COL_BTN)
        surface.SetDrawColor(COL_BORDER)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("ВЫДАТЬ ВСЕМ", "DermaDefaultBold", w/2, h/2, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    okBtn.DoClick = function()
        local amount = tonumber(ammoEntry:GetValue())
        if not amount or amount <= 0 then
            notification.AddLegacy("Введите корректное число!", NOTIFY_ERROR, 3)
            return
        end
        net.Start("EH_GiveAmmo")
            net.WriteUInt(math.floor(amount), 16)
        net.SendToServer()
        notification.AddLegacy("Патроны выданы: " .. amount, NOTIFY_GENERIC, 3)
        EventHandlerFrame:Remove()
    end
end

concommand.Add("event_handler", function()
    OpenEventHandler()
end)

function TOOL:BuildCPanel(panel)
    panel:AddControl("Header", {Description = "Event Handler"})
    local btn = panel:Add("DButton")
    btn:SetText("Открыть Event Handler")
    btn:SetTall(40)
    btn:Dock(TOP)
    btn:DockMargin(4, 4, 4, 4)
    btn.DoClick = function()
        OpenEventHandler()
    end
end

end -- CLIENT

if SERVER then

util.AddNetworkString("EH_GiveAmmo")

local function GiveAmmoAll(ply, amount)
    local names = {}
    for _, p in ipairs(player.GetAll()) do
        for _, wep in ipairs(p:GetWeapons()) do
            local a1 = wep:GetPrimaryAmmoType()
            if a1 and a1 > 0 then p:GiveAmmo(amount, a1) end
            local a2 = wep:GetSecondaryAmmoType()
            if a2 and a2 > 0 then p:GiveAmmo(amount, a2) end
        end
        table.insert(names, p:Nick())
    end
    -- Сообщение в чат через ulx-стиль
    local msg = ply:Nick() .. " выдал " .. amount .. " патронов: " .. table.concat(names, ", ")
    for _, p in ipairs(player.GetAll()) do
        p:ChatPrint(msg)
    end
end

-- Команда !giveammo <число>
hook.Add("PlayerSay", "EH_GiveAmmoCommand", function(ply, text)
    if not ply:IsAdmin() then return end
    local amount = text:match("^!giveammo%s+(%d+)$")
    if not amount then return end
    amount = tonumber(amount)
    if not amount or amount <= 0 then return end
    GiveAmmoAll(ply, amount)
    return ""
end)

net.Receive("EH_GiveAmmo", function(len, ply)
    if not ply:IsAdmin() then return end
    local amount = net.ReadUInt(16)
    GiveAmmoAll(ply, amount)
end)

end -- SERVER
