include("shared.lua")

surface.CreateFont("AmmoCrateFont", {
    font = "Arial",
    size = 28,
    weight = 800,
    antialias = true,
    shadow = true,
})

surface.CreateFont("AmmoCrateSmall", {
    font = "Arial",
    size = 20,
    weight = 600,
    antialias = true,
    shadow = true,
})

function ENT:Draw()
    self:DrawModel()

    local ammoLeft = self:GetNWInt("AmmoLeft", 0)
    local dist = LocalPlayer():GetPos():Distance(self:GetPos())
    if dist > 300 then return end

    local pos = self:GetPos() + self:GetUp() * 35
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    local col = ammoLeft > 100 and Color(80, 220, 100)
             or ammoLeft > 50  and Color(220, 200, 50)
             or Color(220, 60, 60)

    cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.08)
        surface.SetDrawColor(0, 0, 0, 160)
        surface.DrawRect(-110, -30, 220, 60)
        surface.SetDrawColor(180, 30, 30, 255)
        surface.DrawOutlinedRect(-110, -30, 220, 60, 2)

        draw.SimpleText(tostring(ammoLeft), "AmmoCrateFont", 0, -8, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("[ E ] AMMO", "AmmoCrateSmall", 0, 16, Color(200, 200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end
