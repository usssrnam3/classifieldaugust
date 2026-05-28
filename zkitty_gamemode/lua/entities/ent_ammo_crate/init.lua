AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

include("shared.lua")

function ENT:Initialize()
    self:SetModel(self.Model)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)

    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:Wake() end

    self:SetNWInt("AmmoLeft", self.MaxAmmo)
end

function ENT:Use(activator, caller)
    if not IsValid(activator) or not activator:IsPlayer() then return end

    local ammoLeft = self:GetNWInt("AmmoLeft", 0)
    if ammoLeft <= 0 then return end

    local wep = activator:GetActiveWeapon()
    if not IsValid(wep) then return end

    local ammoType = wep:GetPrimaryAmmoType()
    if not ammoType or ammoType <= 0 then
        ammoType = wep:GetSecondaryAmmoType()
    end
    if not ammoType or ammoType <= 0 then return end

    local give = math.min(20, ammoLeft)
    activator:GiveAmmo(give, ammoType)

    local newLeft = ammoLeft - give
    self:SetNWInt("AmmoLeft", newLeft)

    self:EmitSound("zel/chisti.wav")

    if newLeft <= 0 then
        self:EmitSound("physics/wood/wood_crate_break1.wav")
        self:Remove()
    end
end
