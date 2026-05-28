if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_melee"
SWEP.PrintName = "Buck 120 General"
SWEP.Instructions = "Large hunting knife, has a blood drain, which allows you to make stabs with strong bleeding. Used in the movie Scream as the killer's primary weapon.\n\nLMB to attack.\nR + LMB to change attack mode.\nRMB to block."
SWEP.Category = "Weapons - Melee"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.WorldModel = "models/weapons/combatknife/tactical_knife_iw7_wm.mdl"
SWEP.WorldModelReal = "models/weapons/gleb/c_knife_t.mdl"
SWEP.WorldModelExchange = "models/zcity/weapons/custom_knife/buck.mdl"
SWEP.DontChangeDropped = true
SWEP.modelscale = 1.2
SWEP.modelscale2 = 1

SWEP.SuicidePos = Vector(16, -1, -3)
SWEP.SuicideAng = Angle(-40, 180, 0)
SWEP.SuicideCutVec = Vector(1, -5, 4)
SWEP.SuicideCutAng = Angle(10, 0, 0)
SWEP.SuicideTime = 0.5
SWEP.CanSuicide = true
SWEP.SuicidePunchAng = Angle(-5, -15, 0)

SWEP.BleedMultiplier = 1.5
SWEP.PainMultiplier = 1.8

SWEP.DamagePrimary = 20
SWEP.DamageSecondary = 10

SWEP.setlh = false
SWEP.setrh = true
SWEP.TwoHanded = false

SWEP.basebone = 76

SWEP.HoldPos = Vector(-2,-5,-5)
SWEP.HoldAng = Angle(-15,20,-10)

SWEP.AttackPos = Vector(0,0,0)
SWEP.AttackingPos = Vector(0,0,0)

SWEP.weaponPos = Vector(-1,0,0)
SWEP.weaponAng = Angle(90,-90,0)

SWEP.HoldType = "knife"

--SWEP.InstantPainMul = 0.25

--models/weapons/gleb/c_knife_t.mdl
if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/icons/ico_buck120.png")
	SWEP.IconOverride = "vgui/icons/ico_buck120.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.BreakBoneMul = 0.5
SWEP.ImmobilizationMul = 0.45
SWEP.StaminaMul = 0.5
SWEP.HadBackBonus = true

SWEP.attack_ang = Angle(0,0,0)
function SWEP:Initialize()
    self.attackanim = 0
    self.sprintanim = 0
    self.animtime = 0
    self.animspeed = 1
    self.reverseanim = false
    self.Initialzed = true
    self:PlayAnim("idle",10,true)

    self:SetHold(self.HoldType)

    self:InitAdd()
end

SWEP.AttackTime = 0.2
SWEP.AnimTime1 = 0.7
SWEP.WaitTime1 = 0.35

SWEP.AnimTime2 = 0.7
SWEP.WaitTime2 = 0.4

SWEP.AnimList = {
    ["idle"] = "idle",
    ["deploy"] = "draw",
    ["attack"] = "stab_miss",
    ["attack2"] = "midslash1",
}

function SWEP:Reload()
    if SERVER then
        if self:GetOwner():KeyPressed(IN_ATTACK) then
            self:SetNetVar("mode", not self:GetNetVar("mode"))
            self:GetOwner():ChatPrint("Changed mode to "..(self:GetNetVar("mode") and "slash." or "stab."))
        end
    end
end

function SWEP:CanPrimaryAttack()
    if self:GetOwner():KeyDown(IN_RELOAD) then return end
    if not self:GetNetVar("mode") then
        return true
    else
        self.allowsec = true
        self:SecondaryAttack(true)
        self.allowsec = nil
        return false
    end
end

function SWEP:CustomBlockAnim(addPosLerp, addAngLerp)
    addPosLerp.z = addPosLerp.z + (self:GetBlocking() and -4 or 0)
    addPosLerp.x = addPosLerp.x + (self:GetBlocking() and 15 or 0)
    addPosLerp.y = addPosLerp.y + (self:GetBlocking() and -7 or 0)
    addAngLerp.r = addAngLerp.r + (self:GetBlocking() and 60 or 0)
    addAngLerp.y = addAngLerp.y + (self:GetBlocking() and 90 or 0)
	addAngLerp.x = addAngLerp.x + (self:GetBlocking() and -60 or 0)
    
    return true
end

function SWEP:CanSecondaryAttack()
    return self.allowsec and true or false
end

CreateClientConVar("hg_buck_skin", "0", true, true, "1 - Дамасская сталь, 2 - Кровавая паутина, 3 - Градиент, 4 - Ночь, 5 - Зуб тигра, 6 - Ультрафиолет, 7 - Ламинат, 8 - Ржавчина, 9 - Автотроника, 10 - Легенды", 0, 10)

function SWEP:Equip(owner)
    if IsValid(owner) and owner:IsPlayer() then
        local targetSkin = math.floor(math.Clamp(owner:GetInfoNum("hg_buck_skin", 0), 0, 10))

        -- Проверяем наличие покупки через IGS систему
        if targetSkin > 0 then
            local skinId = "skin_buck_" .. targetSkin
            local hasSkin = false
            
            -- Проверяем через HasPurchase (IGS система)
            if owner.HasPurchase and owner:HasPurchase(skinId) then
                hasSkin = true
            end
            
            -- Проверяем через инвентарь IGS
            if not hasSkin and IGS then
                local inv = IGS.Inventory(owner, "map")
                if inv then
                    for _, v in pairs(inv) do
                        if v.Item == skinId then
                            hasSkin = true
                            -- Добавляем в PlayerPurchases если есть в инвентаре
                            if SERVER and IGS.PlayerPurchases then
                                IGS.PlayerPurchases(owner)[skinId] = true
                            end
                            break
                        end
                    end
                end
            end
            
            if not hasSkin then
                targetSkin = 0
            end
        end

        self:SetSkin(targetSkin)
        self.CurrentSkin = targetSkin
        self.SkinApplied = true
        
        -- Принудительно обновляем скин на клиенте
        if SERVER then
            timer.Simple(0.1, function()
                if IsValid(self) then
                    self:SetSkin(targetSkin)
                end
            end)
        end
    end
end

if CLIENT then
    function SWEP:DrawWorldModel2()
        self.BaseClass.DrawWorldModel2(self)

        local skin = self:GetSkin()

        if IsValid(self.worldModel) and self.worldModel:GetSkin() ~= skin then
            self.worldModel:SetSkin(skin)
        end

        if IsValid(self.worldModel2) and self.worldModel2:GetSkin() ~= skin then
            self.worldModel2:SetSkin(skin)
        end
    end
    
    function SWEP:PreDrawViewModel(vm, weapon, ply)
        local skin = self:GetSkin()
        if vm:GetSkin() ~= skin then
            vm:SetSkin(skin)
        end
    end
    
    function SWEP:Think()
        if self.BaseClass.Think then
            self.BaseClass.Think(self)
        end
        
        -- Постоянно проверяем и применяем скин
        if IsValid(self:GetOwner()) and self:GetOwner():IsPlayer() then
            local targetSkin = math.floor(math.Clamp(self:GetOwner():GetInfoNum("hg_buck_skin", 0), 0, 10))
            
            if targetSkin ~= self.CurrentSkin then
                self.CurrentSkin = targetSkin
                self:SetSkin(targetSkin)
            end
        end
    end
end

SWEP.AttackTimeLength = 0.15
SWEP.Attack2TimeLength = 0.1

SWEP.AttackRads = 35
SWEP.AttackRads2 = 65

SWEP.SwingAng = -90
SWEP.SwingAng2 = 0

SWEP.MultiDmg1 = false
SWEP.MultiDmg2 = true