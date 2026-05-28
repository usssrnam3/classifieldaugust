local maxdistmeters_plys = 200
local maxdist_plys = maxdistmeters_plys / 0.01905
local maxdistsqr_plys = maxdist_plys * maxdist_plys

local isSpectating = false
local LineMat = Material("cable/new_cable_lit")
local linesToDraw = {}

local hg_admin_esp = CreateClientConVar("hg_admin_esp", "0", true, false, "Toggle Admin ESP", 0, 1)

hook.Add("Initialize", "FSpectate_Init", function()
    surface.CreateFont("UiBold", {
        size = 16,
        weight = 800,
        antialias = true,
        shadow = false,
        font = "Verdana"
    })
end)

local function lookingLines()
    if not linesToDraw[0] then return end

    render.SetMaterial(LineMat)
    cam.Start3D(EyePos(), EyeAngles())
        for i = 0, #linesToDraw, 3 do
            if linesToDraw[i] and linesToDraw[i+1] and linesToDraw[i+2] then
                render.DrawLine(linesToDraw[i], linesToDraw[i + 1], linesToDraw[i + 2])
            end
        end
    cam.End3D()
end

local function specThink()
    local pls = player.GetAll()
    local lastPly = 0
    local skip = 0

    for i = 1, #pls do
        local p = pls[i]

        if not IsValid(p) or p == LocalPlayer() or not p:Alive() then
            skip = skip + 3
            continue
        end

        local tr = p:GetEyeTrace()
        local sp = p:EyePos()
        local pos = (i - 1) * 3 - skip

        local lineColor = color_white
        local pClass = p.PlayerClassName or ""

        if p.isTraitor then
            lineColor = Color(255, 0, 0)
        elseif p.isGunner then
            lineColor = Color(255, 150, 0)
        elseif p.isPolice or pClass == "police" or pClass == "swat" or pClass == "nationalguard" then
            lineColor = Color(0, 150, 255)
        end

        linesToDraw[pos] = tr.HitPos
        linesToDraw[pos + 1] = sp
        linesToDraw[pos + 2] = lineColor
        lastPly = i
    end

    for i = #linesToDraw, lastPly * 3 + 3, -1 do linesToDraw[i] = nil end
end

local uiForeground = Color(240, 240, 255, 255)
local uiBackground = Color(20, 20, 20, 120)

local function drawHelp()
    local pls = player.GetAll()

    for i = 1, #pls do
        local ply = pls[i]
        if not IsValid(ply) or ply == LocalPlayer() or not ply:Alive() then continue end
        if LocalPlayer():GetPos():DistToSqr(ply:GetPos()) > maxdistsqr_plys then continue end

        local pos = ply:GetShootPos():ToScreen()
        if not pos.visible then continue end

        -- пупупу, все равно эта инфа онли на сервере и на конце раунда, ну бля мыма чо
        local x, y = pos.x, pos.y
        local pClass = ply.PlayerClassName or "none"
        local roleStr = "Innocent"
        local nameColor = Color(0, 255, 0, 255)

        if ply.isTraitor then
            roleStr = ply.MainTraitor and "Main Traitor" or "Traitor"
            nameColor = Color(255, 0, 0, 255)
        elseif ply.isGunner then
            roleStr = "Gunner"
            nameColor = Color(255, 150, 0, 255)
        elseif ply.isPolice or pClass == "police" or pClass == "swat" or pClass == "nationalguard" then
            roleStr = "Law Enforcement"
            nameColor = Color(0, 150, 255, 255)
        end

        if ply.Profession and ply.Profession ~= "" then
            roleStr = roleStr .. " (" .. ply.Profession .. ")"
        end

        draw.RoundedBox(2, x, y - 6, 12, 12, nameColor)
        draw.WordBox(2, x, y - 86, ply:Nick(), "BudgetLabel", uiBackground, uiForeground)
        draw.WordBox(2, x, y - 66, "Class: " .. pClass .. " | Role: " .. roleStr, "BudgetLabel", uiBackground, nameColor)
        draw.WordBox(2, x, y - 46, "HP: " .. ply:Health() .. "/" .. ply:GetMaxHealth(), "BudgetLabel", uiBackground, Color(0, 255, 0))
        draw.WordBox(2, x, y - 26, ply:SteamID(), "BudgetLabel", uiBackground, uiForeground)
    end
end

hook.Add("Think", "FSpectate_AdminObserver", function()
    local ply = LocalPlayer()

    if not IsValid(ply) then return end

    if not ply:IsAdmin() then
        if isSpectating then
            isSpectating = false
            hook.Remove("Think", "FSpectate")
            hook.Remove("HUDPaint", "FSpectate")
            hook.Remove("RenderScreenspaceEffects", "FSpectate")
        end

        return
    end

    local shouldSpectate = ply:GetMoveType() == MOVETYPE_NOCLIP and hg_admin_esp:GetBool() and not ply:Alive()

    if shouldSpectate and not isSpectating then
        isSpectating = true
        hook.Add("Think", "FSpectate", specThink)
        hook.Add("HUDPaint", "FSpectate", drawHelp)
        hook.Add("RenderScreenspaceEffects", "FSpectate", lookingLines)
    elseif not shouldSpectate and isSpectating then
        isSpectating = false
        hook.Remove("Think", "FSpectate")
        hook.Remove("HUDPaint", "FSpectate")
        hook.Remove("RenderScreenspaceEffects", "FSpectate")
    end
end)