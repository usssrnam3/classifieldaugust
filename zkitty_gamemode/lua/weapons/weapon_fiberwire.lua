if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_melee"
SWEP.PrintName = "Fiber Wire"
SWEP.Category = "Weapons - Other"
SWEP.Spawnable = true

SWEP.WorldModel = "models/hmc/weapons/w_fibrewire.mdl"
SWEP.WorldModelReal = "models/hmc/weapons/v_fibrewire.mdl"

SWEP.HoldType = "normal"
SWEP.Primary.Automatic = false
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Ammo = "none"
SWEP.Secondary.Automatic = false
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.Delay = 3
SWEP.BreakDistance = 200
SWEP.SpeedPenaltyWalk = 80
SWEP.SpeedPenaltyRun = 120
SWEP.AnimList = {
    ["idle"] = "idle_1",["deploy"] = "draw",
    ["attack"] = "Swing",
    ["strangle"] = "strangle",
    ["drop"] = "drop",
    ["charge"] = "Idle1_To_Charge",
    ["charge_idle"] = "charge_idle"
}

SWEP.DeploySnd = ""

SWEP.weaponPos = Vector(0, 0, 0)
SWEP.weaponAng = Angle(0, 0, 0)
SWEP.HoldPos = Vector(-5, -2, -2)
SWEP.HoldAng = Angle(0, 0, 0)
SWEP.setlh = true
SWEP.setrh = true
SWEP.TwoHanded = true
SWEP.supportTPIK = true

if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/hmc_fiberwire_h")
	SWEP.IconOverride = "vgui/hmc_fiberwire_h"
	SWEP.BounceWeaponIcon = false
end

local IsValid = IsValid
local CurTime = CurTime
local FrameTime = FrameTime
local timer_Simple = timer.Simple
local Vector = Vector
local Angle = Angle
local math_max = math.max
local util_TraceHull = util.TraceHull
local DamageInfo = DamageInfo
local COLLISION_GROUP_NONE = COLLISION_GROUP_NONE
local COLLISION_GROUP_WEAPON = COLLISION_GROUP_WEAPON
local DMG_CLUB = DMG_CLUB
local vector_origin = Vector(0, 0, 0)

function SWEP:Initialize()
    if self.BaseClass and self.BaseClass.Initialize then self.BaseClass.Initialize(self) end
    self:SetHold(self.HoldType)
    self:SetNW2Float("CatchTime", 0)
end

function SWEP:GetStrangling()
    return (IsValid(self.CaughtPlayer) or IsValid(self.CaughtRagdoll) or self.CatchTime ~= nil) and true or false
end

local function IsFromBehind(owner, target)
    if not IsValid(owner) or not IsValid(target) then return false end
    if target:IsRagdoll() then return true end
    local ownerAim = owner:GetAimVector()
    ownerAim.z = 0
    ownerAim:Normalize()
    local targetAim = target:IsPlayer() and target:GetAimVector() or target:GetForward()
    targetAim.z = 0
    targetAim:Normalize()
    return ownerAim:Dot(targetAim) > 0.15
end

local function GetPhysObjSafe(rag, defaultPhysNum, fallbackBoneName)
    local physId = hg and hg.realPhysNum and hg.realPhysNum(rag, defaultPhysNum)
    if not physId then
        local boneId = rag:LookupBone(fallbackBoneName)
        if boneId then physId = rag:TranslateBoneToPhysBone(boneId) end
    end
    if physId and physId >= 0 then return rag:GetPhysicsObjectNum(physId) end
    return nil
end

function SWEP:CatchSomeone(entTarget, ragdollTarget)
    if CLIENT then return end
    local ply = self:GetOwner()
    self:SetHold("camera")
    self:PlayAnim("strangle", 11, true, nil, false)
    self.CatchTime = CurTime()
    self:SetNW2Float("CatchTime", self.CatchTime)

    entTarget:ConCommand("drop")

    entTarget.Dushat = true
    entTarget.PenisDushilin = ply

    if not IsValid(ragdollTarget) then
        hg.Fake(entTarget, nil, false, true)
    end

    self.CaughtPlayer = entTarget

    local function SecureCatch(rag)
        if IsValid(rag) then
            self.CaughtRagdoll = rag
            rag.IsBeingChoked = true
            for i = 0, rag:GetPhysicsObjectCount() - 1 do
                local phys = rag:GetPhysicsObjectNum(i)
                if IsValid(phys) then phys:SetVelocity(vector_origin) end
            end
            rag:SetAngles(Angle(0, ply:EyeAngles().y, 0))
        end
    end

    local rag = ragdollTarget or entTarget.FakeRagdoll or entTarget:GetNWEntity("FakeRagdoll") or entTarget:GetNWEntity("Ragdoll")
    if IsValid(rag) then
        SecureCatch(rag)
    else
        timer_Simple(0.05, function()
            if not IsValid(self) or not IsValid(entTarget) then return end
            SecureCatch(entTarget.FakeRagdoll or entTarget:GetNWEntity("FakeRagdoll") or entTarget:GetNWEntity("Ragdoll"))
        end)
    end

    if IsValid(ply) and ply.SetWalkSpeed then
        self.OrigWalkSpeed = ply:GetWalkSpeed()
        self.OrigRunSpeed = ply:GetRunSpeed()
        ply:SetWalkSpeed(self.SpeedPenaltyWalk)
        ply:SetRunSpeed(self.SpeedPenaltyRun)
    end
end

function SWEP:PrimaryAttack()
    if not IsFirstTimePredicted() then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or IsValid(self.CaughtRagdoll) or IsValid(self.CaughtPlayer) or self.IsCatching then return end
    if ply.organism and ply.organism.larmamputated and self.TwoHanded then return end
    
    self:SetNextPrimaryFire(CurTime() + self.Delay)
    
    local entChar = hg and hg.GetCurrentCharacter(ply) or ply
    local traceData = {
        start = ply:EyePos(),
        endpos = ply:EyePos() + ply:GetAimVector() * 70,
        filter = {ply, entChar},
        mins = Vector(-10, -10, -10),
        maxs = Vector(10, 10, 10)
    }

    local tr = util_TraceHull(traceData)
    if SERVER and tr.Hit and IsValid(tr.Entity) then
        local target = tr.Entity
        local realTarget = target:IsRagdoll() and (target:GetNWEntity("RagdollOwner") or (hg and hg.RagdollOwner(target)) or target.fakeOwner) or target
        
        if IsValid(realTarget) and realTarget:IsPlayer() and IsFromBehind(ply, target) then
            self.IsCatching = true
            self:PlayAnim("attack", 0.6, false, nil, false)
            self:SetHold("duel")
            
            realTarget.Dushat = true
            realTarget.PenisDushilin = ply
            if realTarget.SetWalkSpeed then
                self.VictimOldWalk = realTarget:GetWalkSpeed()
                self.VictimOldRun = realTarget:GetRunSpeed()
                realTarget:SetWalkSpeed(1)
                realTarget:SetRunSpeed(1)
            end

            timer_Simple(0.35, function()
                if not IsValid(self) or not IsValid(ply) or not IsValid(realTarget) or not realTarget:Alive() then
                    self.IsCatching = false
                    if IsValid(realTarget) then
                        realTarget.Dushat = false
                        realTarget.PenisDushilin = nil
                        if realTarget.SetWalkSpeed and self.VictimOldWalk then
                            realTarget:SetWalkSpeed(self.VictimOldWalk)
                            realTarget:SetRunSpeed(self.VictimOldRun or self.VictimOldWalk)
                        end
                    end
                    self.VictimOldWalk = nil
                    self.VictimOldRun = nil
                    return
                end

                if ply:GetPos():DistToSqr(realTarget:GetPos()) > (85 * 85) then
                    self.IsCatching = false
                    realTarget.Dushat = false
                    realTarget.PenisDushilin = nil
                    if realTarget.SetWalkSpeed and self.VictimOldWalk then
                        realTarget:SetWalkSpeed(self.VictimOldWalk)
                        realTarget:SetRunSpeed(self.VictimOldRun or self.VictimOldWalk)
                    end
                    self.VictimOldWalk = nil
                    self.VictimOldRun = nil
                    return
                end

                self:CatchSomeone(realTarget, target:IsRagdoll() and target or nil)
                self.IsCatching = false
            end)
            return
        end
    end

    self:PlayAnim("attack", 0.6, false, nil, false)
    self:SetHold("duel")
    if SERVER then
        timer_Simple(0.6, function()
            if IsValid(self) and not IsValid(self.CaughtRagdoll) and not IsValid(self.CaughtPlayer) then
                self:SetHold(self.HoldType)
                self:PlayAnim("idle", 1, true, nil, false)
            end
        end)
    end
end

function SWEP:SecondaryAttack(override)
    if SERVER and (IsValid(self.CaughtRagdoll) or IsValid(self.CaughtPlayer)) then
        local function RestoreVictim(victim)
            if not IsValid(victim) then return end
            victim.Dushat = false
            victim.PenisDushilin = nil
            if victim.organism then victim.organism.holdingbreath = false end
            
            if victim.SetWalkSpeed and self.VictimOldWalk then
                victim:SetWalkSpeed(self.VictimOldWalk)
                victim:SetRunSpeed(self.VictimOldRun or self.VictimOldWalk)
            end

            if victim.organism and victim.organism.o2 then
                local hookName = "FiberWire_O2_Restore_" .. victim:EntIndex()
                local recoveredTime = 0
                hook.Add("Think", hookName, function()
                    if not IsValid(victim) or not victim:Alive() or not victim.organism or not victim.organism.o2 then
                        hook.Remove("Think", hookName)
                        return
                    end
                    victim.organism.o2[1] = math.min((victim.organism.o2[1] or 0) + FrameTime() * 0.8, 10)
                    recoveredTime = recoveredTime + FrameTime()
                    if recoveredTime > 15 or victim.organism.o2[1] >= 10 then hook.Remove("Think", hookName) end
                end)
            end
        end

        RestoreVictim(self.CaughtPlayer)
        if IsValid(self.CaughtRagdoll) then
            local ragOwner = self.CaughtRagdoll:GetNWEntity("RagdollOwner") or (hg and hg.RagdollOwner(self.CaughtRagdoll))
            RestoreVictim(ragOwner)
            self.CaughtRagdoll.IsBeingChoked = nil
            self.CaughtRagdoll:SetCollisionGroup(COLLISION_GROUP_NONE)
        end

        self.CaughtRagdoll = nil
        self.CaughtPlayer = nil
        self.CatchTime = nil
        self:SetNW2Float("CatchTime", 0)
        self.VictimOldWalk = nil
        self.VictimOldRun = nil
        
        local ply = self:GetOwner()
        if IsValid(ply) and self.OrigWalkSpeed then
            ply:SetWalkSpeed(self.OrigWalkSpeed)
            ply:SetRunSpeed(self.OrigRunSpeed or self.OrigWalkSpeed * 3)
            self.OrigWalkSpeed = nil
            self.OrigRunSpeed = nil
        end

        self:SetHold(self.HoldType)
        self:PlayAnim("idle", 1, true, nil, false)
    end
end

function SWEP:CanBlock()
    return false
end

function SWEP:Holster(wep)
    if SERVER and (IsValid(self.CaughtRagdoll) or IsValid(self.CaughtPlayer)) then return false end
    self:SetInAttack(false)
    return true
end

function SWEP:OnRemove()
    if SERVER then self:SecondaryAttack() end
end

function SWEP:GetViewModelPosition(pos, ang)
    local catchTime = self:GetNW2Float("CatchTime", 0)
    if catchTime > 0 then
        local t = CurTime() * 12
        local swayRight = math.sin(t) * 0.3
        local swayUp = math.cos(t * 1.5) * 0.3
        local roll = math.sin(t * 0.8) * 0.5
        
        pos = pos + ang:Right() * swayRight + ang:Up() * swayUp
        ang:RotateAroundAxis(ang:Forward(), roll)
        
        pos = pos + ang:Forward() * 2 - ang:Up() * 1
    end
    return pos, ang
end

local shadowParams = {
    secondstoarrive = 0.05,
    maxangular = 150,
    maxangulardamp = 50,
    maxspeed = 350,
    maxspeeddamp = 100,
    dampfactor = 0.8,
    teleportdistance = 0
}

function SWEP:ThinkAdd()
    if CLIENT then return end
    
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    if not IsValid(self.CaughtPlayer) and not IsValid(self.CaughtRagdoll) then return end
    
    if IsValid(self.CaughtPlayer) and not self.CaughtPlayer:Alive() then
        self:SecondaryAttack()
        return
    end

    if self.CatchTime and (CurTime() - self.CatchTime > 9) then
        self:SecondaryAttack()
        return
    end

    if ply.organism then
        ply.organism.stamina[1] = math_max((ply.organism.stamina[1] or 100) - FrameTime() * 8, 0)
        if ply.organism.stamina[1] <= 1 then
            self:SecondaryAttack()
            return
        end
    end

    local rag = self.CaughtRagdoll
    if not IsValid(rag) then
        if IsValid(self.CaughtPlayer) then
            rag = self.CaughtPlayer.FakeRagdoll or self.CaughtPlayer:GetNWEntity("Ragdoll")
            if IsValid(rag) then
                self.CaughtRagdoll = rag
                rag.IsBeingChoked = true
            end
        end
        return
    end

    local ragOwner = self.CaughtPlayer or rag:GetNWEntity("RagdollOwner") or rag.fakeOwner or (hg and hg.RagdollOwner(rag))
    if not IsValid(ragOwner) or not ragOwner:Alive() then
        self:SecondaryAttack()
        return
    end

    rag:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    if (self.DamagKD or 0) < CurTime() then
        self.DamagKD = CurTime() + 0.5
        local dmg = DamageInfo()
        dmg:SetAttacker(ply)
        dmg:SetInflictor(self)
        dmg:SetDamage(5)
        dmg:SetDamageType(DMG_CLUB)
        rag:TakeDamageInfo(dmg)

        if ragOwner.organism then
            ragOwner.organism.holdingbreath = true
            ragOwner.organism.painadd = (ragOwner.organism.painadd or 0) + 1.5
            ragOwner.organism.shock = (ragOwner.organism.shock or 0) + 1.5
            if ragOwner.organism.o2 then ragOwner.organism.o2[1] = math_max((ragOwner.organism.o2[1] or 10) - 2.4, 0) end
        end
    end

    local headPhys = GetPhysObjSafe(rag, 10, "ValveBiped.Bip01_Head1")
    local lHandPhys = GetPhysObjSafe(rag, 5, "ValveBiped.Bip01_L_Hand")
    local rHandPhys = GetPhysObjSafe(rag, 7, "ValveBiped.Bip01_R_Hand")

    if IsValid(headPhys) then
        headPhys:Wake()
        local fwd = ply:GetAimVector()
        fwd.z = 0
        fwd:Normalize()
        local attachPos = ply:EyePos() - Vector(0, 0, 14) + fwd * 8

        if ply:GetPos():DistToSqr(headPhys:GetPos()) > (self.BreakDistance * self.BreakDistance) then
            self:SecondaryAttack()
            return
        end

        local targetAng = ply:EyeAngles()
        targetAng.p = -40
        shadowParams.pos = attachPos
        shadowParams.angle = targetAng
        headPhys:ComputeShadowControl(shadowParams)

        local isConscious = not (ragOwner.organism and ragOwner.organism.otrub)
        if isConscious then
            local neckPos = attachPos - Vector(0, 0, 4)
            if IsValid(lHandPhys) then
                lHandPhys:Wake()
                local lDir = neckPos - lHandPhys:GetPos()
                local lLen = lDir:Length()
                if lLen > 0 then lDir:Normalize() end
                lHandPhys:ApplyForceCenter((lDir * lLen * 30 - lHandPhys:GetVelocity() * 2) * lHandPhys:GetMass())
            end

            if IsValid(rHandPhys) then
                rHandPhys:Wake()
                local rDir = neckPos - rHandPhys:GetPos()
                local rLen = rDir:Length()
                if rLen > 0 then rDir:Normalize() end
                rHandPhys:ApplyForceCenter((rDir * rLen * 30 - rHandPhys:GetVelocity() * 2) * rHandPhys:GetMass())
            end
        end
    end
end

if SERVER then
    hook.Add("HG_MovementCalc_2", "FiberwireSlowMove", function(mul, ply, cmd)
        local wep = IsValid(ply) and ply:GetActiveWeapon() or nil
        if not IsValid(wep) or not wep.GetStrangling then return end
        if wep:GetStrangling() then
            mul[1] = mul[1] * 0.6
        end
    end)

    hook.Add("CanControlFake", "FiberwireStrangleLock", function(ply, rag)
        local r = rag or (ply and (ply.FakeRagdoll or ply:GetNWEntity("FakeRagdoll")))
        if IsValid(r) and r.IsBeingChoked then
            return false
        end
    end)

    hook.Add("Should Fake Up", "FiberwireStrangleLockUp", function(ply)
        local r = ply and (ply.FakeRagdoll or ply:GetNWEntity("FakeRagdoll"))
        if IsValid(r) and r.IsBeingChoked then
            return true
        end
    end)

    hook.Add("StartCommand", "FiberwireNoSprint", function(ply, cmd)
        local wep = IsValid(ply) and ply:GetActiveWeapon() or nil
        if not IsValid(wep) or not wep.GetStrangling then return end
        if wep:GetStrangling() then
            cmd:RemoveKey(IN_SPEED)
        end
    end)
end