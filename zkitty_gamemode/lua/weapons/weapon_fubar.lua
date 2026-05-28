if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_melee"
SWEP.PrintName = "Fubar"
SWEP.Instructions = "A heavy two-handed blunt weapon.\n\nLMB for a heavy swing.\nRMB for a slower crushing overhead."
SWEP.Category = "Weapons - Melee"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.WorldModel = "models/weapons/nmrih/fubar.mdl"
SWEP.WorldModelReal = "models/weapons/nmrih/melee/fubar/v_me_fubar.mdl"

SWEP.ViewModel = ""

SWEP.NoHolster = true

SWEP.HoldType = "melee"

SWEP.weight = 8
SWEP.HoldPos = Vector(-11,3,0)
SWEP.HoldAng = Angle(0,-6,0)

SWEP.AttackTime = 0.6
SWEP.AnimTime1 = 1.6
SWEP.WaitTime1 = 1.8
SWEP.ViewPunch1 = Angle(4,4,0)

SWEP.Attack2Time = 0.93
SWEP.AnimTime2 = 3.2
SWEP.WaitTime2 = 3.0
SWEP.ViewPunch2 = Angle(8,0,-8)

SWEP.attack_ang = Angle(0,0,0)
SWEP.sprint_ang = Angle(15,0,0)

SWEP.basebone = 94

SWEP.weaponPos = Vector(0,0,-35)
SWEP.weaponAng = Angle(90,90,0)

SWEP.DamageType = DMG_CLUB
SWEP.DamagePrimary = 130
SWEP.DamageSecondary = 90

SWEP.BreakBoneMul = 8

SWEP.PenetrationPrimary = 45
SWEP.PenetrationSecondary = 15

SWEP.MaxPenLen = 35

SWEP.PenetrationSizePrimary = 6
SWEP.PenetrationSizeSecondary = 4

SWEP.StaminaPrimary = 43
SWEP.StaminaSecondary = 65

SWEP.AttackLen1 = 60
SWEP.AttackLen2 = 45

SWEP.AnimList = {
    ["idle"] = "Idle",
    ["deploy"] = "Draw",
    ["holster"] = "Holster",
    ["attack"] = "Attack_Quick",
    ["attack2"] = "Attack_Charge_End",
    ["attack_charge_begin"] = "Attack_Charge_Begin",
    ["attack_charge_idle"] = "Attack_Charge_Idle",
    ["attack_charge_end"] = "Attack_Charge_End",
    ["sprint"] = "Sprint",
    ["walk"] = "Walk",
}

if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hud/me_fubar")
	SWEP.IconOverride = "vgui/hud/me_fubar"
	SWEP.BounceWeaponIcon = false
end

SWEP.setlh = true
SWEP.setrh = true
SWEP.TwoHanded = true

SWEP.AttackHit = "Concrete.ImpactHard"
SWEP.Attack2Hit = "Concrete.ImpactHard"
SWEP.AttackHitFlesh = "snd_jack_hmcd_axehit.wav"
SWEP.Attack2HitFlesh = "snd_jack_hmcd_axehit.wav"
SWEP.DeploySnd = "physics/wood/wood_plank_impact_soft2.wav"

SWEP.AttackPos = Vector(0,0,0)

SWEP.NoHolster = true

SWEP.AttackTimeLength = 0.2
SWEP.Attack2TimeLength = 0.2

SWEP.AttackRads = 1.5
SWEP.AttackRads2 = 1

SWEP.SwingAng = -60
SWEP.SwingAng2 = 0

SWEP.MinSensivity = 0.85

function SWEP:CanSecondaryAttack()
    local owner = self:GetOwner()
    if CLIENT and owner ~= LocalPlayer() then return false end
    local org = owner.organism
    if org and org.stamina and org.stamina[1] < self.StaminaSecondary then return false end
    return true
end

function SWEP:CanPrimaryAttack()
    return true
end