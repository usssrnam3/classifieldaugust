if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_melee"
SWEP.PrintName = "Chainsaw"
SWEP.Category = "Weapons - Melee"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.DrawAmmo = false
SWEP.Instructions = "A roaring motor-driven cutter, built to tear through flesh and metal. Rev the motor with R to unleash sustained sawing damage; it consumes gasoline as fuel.\n\nLMB to attack (hold while motor is on to saw).\nR to toggle motor / refuel from gas canisters.\nRMB to shove."

SWEP.WorldModel = "models/weapons/nmrih/melee/chainsaws/w_me_chainsaw.mdl"
SWEP.WorldModelReal = "models/weapons/nmrih/melee/chainsaws/v_chainsaw.mdl"
SWEP.ViewModel = ""
SWEP.HoldType = "shotgun"

SWEP.setlh = true
SWEP.setrh = true
SWEP.TwoHanded = true

SWEP.HoldPos = Vector(-2, -2, -1)
SWEP.HoldAng = Angle(15, 0, 0)
SWEP.weaponPos = Vector(-0.2, 1.8, 0.2)
SWEP.weaponAng = Angle(10, -20, 0)
SWEP.basebone = 39

SWEP.AttackPos = Vector(-3, 8, -20)

SWEP.NoHolster = true

game.AddAmmoType({name = "gasoline"})
if CLIENT then language.Add("gasoline_ammo", "Gasoline") end

SWEP.Primary.ClipSize = 100
SWEP.Primary.DefaultClip = 100
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "gasoline"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

SWEP.DamageType = DMG_CLUB
SWEP.DamagePrimary = 30
SWEP.DamageSecondary = 25

SWEP.PenetrationPrimary = 5
SWEP.PenetrationSecondary = 3

SWEP.StaminaPrimary = 30
SWEP.StaminaSecondary = 20

SWEP.AttackTime = 0.25
SWEP.AnimTime1 = 0.9
SWEP.WaitTime1 = 0.9
SWEP.AttackLen1 = 60

SWEP.Attack2Time = 0.15
SWEP.AnimTime2 = 0.8
SWEP.WaitTime2 = 0.8
SWEP.AttackLen2 = 50

SWEP.AttackTimeLength = 0.15
SWEP.Attack2TimeLength = 0.10
SWEP.AttackRads = 65
SWEP.AttackRads2 = 45
SWEP.SwingAng = -45
SWEP.SwingAng2 = 0

SWEP.SawDamage = 100
SWEP.SawRange = 70
SWEP.SawDamageType = DMG_SLASH
SWEP.SawDamageInterval = 0.1

SWEP.MotorizedToggleTime = 1.5
SWEP.MotorizedAmmoConsumptionIdle = 0.7
SWEP.MotorizedAmmoConsumptionActive = 5.0
SWEP.MotorAttackDelay = 0.6

SWEP.Sound_ChainsawIdle = "Weapon_Chainsaw.IdleLoop"
SWEP.Sound_ChainsawSaw = "Weapon_Chainsaw.SawLoop"
SWEP.Sound_ChainsawStart = "Weapon_Chainsaw.StartupSuccess"
SWEP.Sound_ChainsawStop = "Weapon_Chainsaw.Off"
SWEP.Sound_ChainsawStartFail = "Weapon_Chainsaw.StartupFailed"
SWEP.Sound_ChainsawIdleToSaw = "Weapon_Chainsaw.IdleToSaw"
SWEP.Sound_ChainsawSawToIdle = "Weapon_Chainsaw.SawToIdle"
SWEP.Sound_ChainsawHit = "Weapon_Chainsaw.Hit"
SWEP.Sound_ChainsawHitFlesh = "Weapon_Chainsaw.HitFlesh"
SWEP.Sound_MeleeHit = "Weapon_Melee.HatchetHit"
SWEP.Sound_MeleeHitWall = "Weapon_Melee.HatchetLight"
SWEP.Sound_MeleeSwing = "Weapon_Melee.SwipeSharpHvy"

SWEP.AttackSwing = SWEP.Sound_MeleeSwing
SWEP.AttackHit = SWEP.Sound_MeleeHitWall
SWEP.AttackHitFlesh = SWEP.Sound_MeleeHit
SWEP.Attack2Hit = SWEP.Sound_MeleeHitWall
SWEP.Attack2HitFlesh = SWEP.Sound_MeleeHit

SWEP.AnimList = {
    ["idle"] = "Idle",
    ["idle_motor"] = "IdleOn",
    ["deploy"] = "Draw",
    ["draw"] = "Draw",
    ["toggle_on"] = "TurnOn",
    ["toggle_off"] = "TurnOff",
    ["fire_motor"] = "Attack_On",
    ["fire_motor_start"] = "Idle_To_Attack",
    ["fire_motor_end"] = "Attack_To_Idle",
    ["fire_motor_sustain"] = "Attack_Loop",
    ["attack"] = "Attack_Quick",
    ["attack2"] = "Shove",
    ["bash"] = "Attack_Quick",
    ["bash2"] = "Attack_Quick2",
    ["shove"] = "Shove",
    ["idle_sprint"] = "Sprint",
    ["enter_sprint"] = "SprintOn",
    ["holster"] = "Holster",
}

if CLIENT then
    SWEP.WepSelectIcon = Material("vgui/hud/chainsaw.png")
    SWEP.IconOverride = "vgui/hud/chainsaw.png"
    SWEP.BounceWeaponIcon = false
end

function SWEP:SetupDataTables()
    self.BaseClass.SetupDataTables(self)

    self:NetworkVar("Bool", 9, "MotorOn")
    self:NetworkVar("Bool", 10, "Sawing")
    self:NetworkVar("Float", 11, "MotorLastToggleTime")
    self:NetworkVar("Float", 12, "NextSawDamageTime")
    self:NetworkVar("Float", 13, "NextMotorAttackTime")
end

function SWEP:Initialize()
    self.BaseClass.Initialize(self)
    if SERVER then
        self:SetMotorOn(false)
        self:SetSawing(false)
        self:SetMotorLastToggleTime(0)
        self:SetNextSawDamageTime(0)
        self:SetNextMotorAttackTime(0)
        self.FuelFraction = 0
    end
end

function SWEP:CanBlock()
    return false
end

function SWEP:CanPrimaryAttack()
    if self:GetMotorOn() then return false end
    self.DamageType = DMG_SLASH
    self.AttackHit = "Concrete.ImpactHard"
    self.AttackHitFlesh = "Flesh.ImpactHard"
    return true
end

function SWEP:CanSecondaryAttack()
    if self:GetMotorOn() then return false end
    self.DamageType = DMG_SLASH
    self.Attack2Hit = "Canister.ImpactHard"
    self.Attack2HitFlesh = "Flesh.ImpactHard"
    return true
end

function SWEP:PrimaryAttack()
    local curtime = CurTime()
    if self:GetMotorOn() then
        if curtime < (self:GetNextMotorAttackTime() or 0) then return end

        if not self:GetSawing() then
            self:SetSawing(true)
            self:PlayAnim("fire_motor_start", 0.3, false, nil, false, true)
            self:SetNextSawDamageTime(CurTime() + 0.1)
            self.MotorAnimTransition = CurTime() + 0.3
            self:SetNextMotorAttackTime(curtime + self.MotorAttackDelay)
            local owner = self:GetOwner()
            if IsValid(owner) then owner:EmitSound(self.Sound_ChainsawIdleToSaw) end
        else
            self:PlayAnim("fire_motor", 1, true, nil, false, true)
            self:SetNextMotorAttackTime(curtime + self.MotorAttackDelay)
        end

        self:SetNextPrimaryFire(curtime + self.MotorAttackDelay)
        return
    end
    self.BaseClass.PrimaryAttack(self)
end

function SWEP:SecondaryAttack(override)
    if self:GetMotorOn() then return end
    self.BaseClass.SecondaryAttack(self, override)
end

function SWEP:Reload()
    local curtime = CurTime()
    if curtime < (self:GetMotorLastToggleTime() or 0) + self.MotorizedToggleTime then return end

    local owner = self:GetOwner()
    if not IsValid(owner) or not hg.KeyDown(owner, IN_RELOAD) then return end

    if SERVER then
        if self:TryRefuel(owner) then
            self:SetMotorLastToggleTime(curtime)
            return
        end
    end

    self:SetMotorLastToggleTime(curtime)

    if self:GetMotorOn() then
        self:TurnOffMotor()
    else
        if self:Clip1() > 0 then
            self:SetMotorOn(true)
            self:PlayAnim("toggle_on", 1.5, false, nil, false, true)
            owner:EmitSound(self.Sound_ChainsawStart)
            self:SetSkin(1)
            if CLIENT and IsValid(self:GetWM()) then self:GetWM():SetSkin(1) end
            self.MotorIdleTransition = curtime + 1.5
        else
            owner:EmitSound(self.Sound_ChainsawStartFail)
        end
    end
end

function SWEP:ThinkAdd()
    local curtime = CurTime()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    if self:GetMotorOn() then
        if SERVER then
            self.NextAmmoConsume = self.NextAmmoConsume or curtime
            if curtime >= self.NextAmmoConsume then
                local consumption = self:GetSawing() and (self.MotorizedAmmoConsumptionActive * 0.1) or (self.MotorizedAmmoConsumptionIdle * 0.1)

                self.FuelFraction = (self.FuelFraction or 0) + consumption
                if self.FuelFraction >= 1 then
                    local drop = math.floor(self.FuelFraction)
                    self.FuelFraction = self.FuelFraction - drop

                    if self:Clip1() > 0 then
                        self:SetClip1(math.max(0, self:Clip1() - drop))
                        if self:Clip1() <= 0 then
                            self:OnMotorEmpty()
                        end
                    end
                end

                self.NextAmmoConsume = curtime + 0.1
            end
        end

        if self:GetSawing() then
            if self.MotorAnimTransition and curtime > self.MotorAnimTransition then
                self:PlayAnim("fire_motor", 1, true, nil, false, true)
                self.MotorAnimTransition = nil
            end
            if not hg.KeyDown(owner, IN_ATTACK) then
                self:SetSawing(false)
                self:PlayAnim("fire_motor_end", 0.5, false, nil, false, true)
                owner:EmitSound(self.Sound_ChainsawSawToIdle)
                self.MotorIdleTransition = curtime + 0.5
            elseif curtime >= (self:GetNextSawDamageTime() or 0) then
                self:DoSawDamage()
                self:SetNextSawDamageTime(curtime + self.SawDamageInterval)
            end
        else
            if self.MotorIdleTransition and curtime > self.MotorIdleTransition then
                self:PlayAnim("idle_motor", 1, true, nil, false, true)
                self.MotorIdleTransition = nil
            end
        end

        self:HandleMotorSounds()
    else
        if SERVER and self:Clip1() <= 0 then
            local ammoType = self:GetPrimaryAmmoType()
            local reserveAmmo = owner:GetAmmoCount(ammoType)
            if reserveAmmo > 0 then
                local ammoToAdd = math.min(reserveAmmo, self.ClipSize)
                self:SetClip1(ammoToAdd)
                owner:RemoveAmmo(ammoToAdd, ammoType)
            end
        end
        self:StopMotorSounds()
    end
end

function SWEP:DoSawDamage()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    local damage_per_tick = (self.SawDamage or 100) * (self.SawDamageInterval or 0.1)
    local ent = hg.GetCurrentCharacter(owner) or owner

    owner:LagCompensation(true)

    local ang = owner:EyeAngles()
    local dir = ang:Forward()
    local start = owner:EyePos() + ang:Right() * (self.weaponPos and self.weaponPos.x or 0) + ang:Forward() * (self.weaponPos and self.weaponPos.y or 0) + ang:Up() * (self.weaponPos and self.weaponPos.z or 0)
    local range = self.SawRange or 70

    local offsets = {
        Vector(0, 0, 0),
        ang:Right() * 6,
        ang:Right() * -6,
        ang:Up() * 3,
        ang:Up() * -3,
    }

    local hitEnts = {}

    for _, off in ipairs(offsets) do
        local s = start + off
        local tr = util.TraceHull({
            start = s,
            endpos = s + dir * range,
            filter = {owner, ent, owner.FakeRagdoll},
            mins = Vector(-6, -6, -2),
            maxs = Vector(6, 6, 2),
            mask = MASK_SHOT_HULL
        })

        if tr.Hit and IsValid(tr.Entity) then
            local hitEnt = tr.Entity
            if not hitEnts[hitEnt] then
                hitEnts[hitEnt] = true
                if SERVER then
                    local dmginfo = DamageInfo()
                    dmginfo:SetDamage(damage_per_tick)
                    dmginfo:SetAttacker(owner)
                    dmginfo:SetInflictor(self)
                    dmginfo:SetDamageType(self.SawDamageType or DMG_SLASH)
                    dmginfo:SetDamagePosition(tr.HitPos)
                    dmginfo:SetDamageForce(dir * 1000)
                    if hitEnt.TakeDamageInfo then hitEnt:TakeDamageInfo(dmginfo) end
                    if self.PunchPlayer then self:PunchPlayer(hitEnt, false, tr.Normal, damage_per_tick) end
                    local phys = hitEnt:GetPhysicsObjectNum(tr.PhysicsBone or 0)
                    if IsValid(phys) then phys:ApplyForceOffset(tr.Normal * math.min(damage_per_tick, 25) * 400, tr.HitPos) end
                    if hitEnt:IsPlayer() or hitEnt:IsNPC() or hitEnt:IsRagdoll() then
                        hg.AddForceRag(hitEnt, tr.PhysicsBone or 0, tr.Normal * damage_per_tick * 400, 0.5)
                    end

                if IsValid(hitEnt) and hitEnt.organism and hg and hg.organism then
                    local boneIndex = 0
                    if tr.PhysicsBone then boneIndex = hitEnt:TranslatePhysBoneToBone(tr.PhysicsBone) or 0 end
                    hg.organism.AddWoundManual(hitEnt, damage_per_tick * 1.5, vector_origin, Angle(0, 0, 0), boneIndex, CurTime())
                    local boneName = (isnumber(boneIndex) and hitEnt:GetBoneName(boneIndex)) or ""
                    local limb = (hg.amputeetable and hg.amputeetable[boneName]) or nil
                    if limb and not hitEnt.organism[limb .. "amputated"] then if hitEnt:Health() <= (damage_per_tick * 2) or math.random(1, 20) == 1 then hg.organism.AmputateLimb(hitEnt.organism, limb) end end
                    if hitEnt:Health() <= 0 then
                        if hitEnt.PrecacheGibs then hitEnt:PrecacheGibs() end
                        if hitEnt.GibBreakServer then hitEnt:GibBreakServer(tr.HitNormal * -100) end
                    end
                end
            end

                if self:IsEntSoft(hitEnt) then
                    if math.random(1, 3) == 1 then owner:EmitSound(self.Sound_ChainsawHitFlesh) end
                    local effectdata = EffectData()
                    effectdata:SetOrigin(tr.HitPos)
                    effectdata:SetNormal(tr.HitNormal)
                    util.Effect("BloodImpact", effectdata)
                    if SERVER then util.Decal("Blood", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal, owner) end
                else
                    if math.random(1, 5) == 1 then owner:EmitSound(self.Sound_ChainsawHit) end
                    local effectdata = EffectData()
                    effectdata:SetOrigin(tr.HitPos)
                    effectdata:SetNormal(tr.HitNormal)
                    effectdata:SetMagnitude(1)
                    effectdata:SetScale(1)
                    util.Effect("Sparks", effectdata)
                    if SERVER then util.Decal("ManhackCut", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal) end
                end
            end
        else
            if tr.Hit then
                if math.random(1, 5) == 1 then owner:EmitSound(self.Sound_ChainsawHit) end
                local effectdata = EffectData()
                effectdata:SetOrigin(tr.HitPos)
                effectdata:SetNormal(tr.HitNormal)
                effectdata:SetMagnitude(1)
                effectdata:SetScale(1)
                util.Effect("Sparks", effectdata)
                if SERVER then util.Decal("ManhackCut", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal) end
            end
        end
    end

    owner:LagCompensation(false)
end

function SWEP:TurnOffMotor()
    self:SetMotorOn(false)
    self:SetSawing(false)
    self:PlayAnim("toggle_off", 1, false, nil, false, true)
        if CLIENT and IsValid(self:GetWM()) then self:GetWM():SetSkin(0) end
        self:SetSkin(0)
        self:StopMotorSounds()
    local owner = self:GetOwner()
    if IsValid(owner) then
        owner:EmitSound(self.Sound_ChainsawStop)
    end
end

function SWEP:OnMotorEmpty()
    if not self:GetMotorOn() then return end

    local owner = self:GetOwner()
    if self:GetSawing() then
        self:SetSawing(false)
        self:PlayAnim("fire_motor_end", 0.5, false, nil, false, true)
        if IsValid(owner) then owner:EmitSound(self.Sound_ChainsawSawToIdle) end
    else
        self:PlayAnim("toggle_off", 1, false, nil, false, true)
    end

    self:SetMotorOn(false)
    if CLIENT and IsValid(self:GetWM()) then self:GetWM():SetSkin(0) end
    self:SetSkin(0)
    self:StopMotorSounds()
    if IsValid(owner) then owner:EmitSound(self.Sound_ChainsawStop) end
    self:SetMotorLastToggleTime(CurTime())
end


function SWEP:TryRefuel(owner)
    if not IsValid(owner) then return false end

    local tr = owner:GetEyeTrace()
    local ent = tr.Entity
    if not IsValid(ent) or ent == game.GetWorld() then return false end

    local model = ent:GetModel() or ""

    local isCanister = false
    if string.find(model, "gascan") then
        isCanister = true
    end

    if not isCanister then return false end


    local maxClip = self.ClipSize or self.Primary and self.Primary.ClipSize or 100
    local need = math.max(0, maxClip - (self:Clip1() or 0))
    if need <= 0 then return false end

    local newClip = math.min(maxClip, (self:Clip1() or 0) + 50)
    self:SetClip1(newClip)

    if IsValid(owner) then
        owner:EmitSound("items/ammo_pickup.wav")
    end

    ent:Remove()

    return true
end

function SWEP:HandleMotorSounds()
    if not CLIENT then return end
    local owner = self:GetOwner()
    local wm = (IsValid(self:GetWM()) and self:GetWM()) or nil
    if not IsValid(owner) and not IsValid(wm) then return end

    if not self:GetMotorOn() then
        return
    end

    local want_saw = self:GetSawing()
    local currently_saw = self.SawSoundPlaying

    if want_saw and not currently_saw then
        -- transition from idle to saw
        if IsValid(wm) then
            wm:StopSound(self.Sound_ChainsawIdle)
            wm:StopSound(self.Sound_ChainsawSaw)
            wm:EmitSound(self.Sound_ChainsawSaw, 100, 100, 1, CHAN_STATIC)
        end
        if IsValid(owner) then
            owner:StopSound(self.Sound_ChainsawIdle)
            owner:StopSound(self.Sound_ChainsawSaw)
        end
        self.SawSoundPlaying = true
        self.IdleSoundPlaying = false
    elseif not want_saw and currently_saw then
        -- transition from saw to idle
        if IsValid(wm) then
            wm:StopSound(self.Sound_ChainsawSaw)
            wm:StopSound(self.Sound_ChainsawIdle)
            wm:EmitSound(self.Sound_ChainsawIdle, 100, 100, 1, CHAN_STATIC)
        end
        if IsValid(owner) then
            owner:StopSound(self.Sound_ChainsawSaw)
            owner:StopSound(self.Sound_ChainsawIdle)
        end
        self.SawSoundPlaying = false
        self.IdleSoundPlaying = true
    elseif not want_saw and not currently_saw and not self.IdleSoundPlaying then
        -- first time idle
        if IsValid(wm) then
            wm:EmitSound(self.Sound_ChainsawIdle, 100, 100, 1, CHAN_STATIC)
        elseif IsValid(owner) then
            owner:EmitSound(self.Sound_ChainsawIdle, 100, 100, 1, CHAN_STATIC)
        end
        self.IdleSoundPlaying = true
    end
end

function SWEP:StopMotorSounds()
    if not CLIENT then return end
    local owner = self:GetOwner()
    local wm = (IsValid(self:GetWM()) and self:GetWM()) or nil

    if IsValid(wm) then
        wm:StopSound(self.Sound_ChainsawIdle)
        wm:StopSound(self.Sound_ChainsawSaw)
    end

    if IsValid(owner) then
        owner:StopSound(self.Sound_ChainsawIdle)
        owner:StopSound(self.Sound_ChainsawSaw)
    end

    self.IdleSoundPlaying = false
    self.SawSoundPlaying = false
end

function SWEP:Deploy()
    self:StopMotorSounds()
    self:SetMotorOn(false)
    self:SetSawing(false)
    if CLIENT and IsValid(self:GetWM()) then self:GetWM():SetSkin(0) end
    self:SetSkin(0)

    if SERVER and self:Clip1() <= 0 then
        local owner = self:GetOwner()
        if IsValid(owner) then
            local ammoType = self:GetPrimaryAmmoType()
            local reserveAmmo = owner:GetAmmoCount(ammoType)
            if reserveAmmo > 0 then
                local ammoToAdd = math.min(reserveAmmo, self.ClipSize)
                self:SetClip1(ammoToAdd)
                owner:RemoveAmmo(ammoToAdd, ammoType)
            end
        end
    end

    self:PlayAnim("deploy", 1, false, nil, false, true)
    return self.BaseClass.Deploy(self)
end

function SWEP:Holster(wep)
    self:TurnOffMotor()
    return self.BaseClass.Holster(self, wep)
end

function SWEP:OnRemove()
    self:StopMotorSounds()
    self.BaseClass.OnRemove(self)
end

sound.Add({
    name = "Weapon_Chainsaw.StartupFailed",
    channel = CHAN_WEAPON,
    volume = 1.0,
    level = 60,
    pitch = 100,
    sound = {"weapons/melee/chainsaw/chainsaw_failedstart.wav"}
})

sound.Add({
    name = "Weapon_Chainsaw.StartupSuccess",
    channel = CHAN_WEAPON,
    volume = 1.0,
    level = 60,
    pitch = 100,
    sound = {"weapons/melee/chainsaw/chainsaw_successstart.wav"}
})

sound.Add({
    name = "Weapon_Chainsaw.Off",
    channel = CHAN_WEAPON,
    volume = 1.0,
    level = 60,
    pitch = 100,
    sound = {"weapons/melee/chainsaw/chainsaw_turnoff.wav"}
})

sound.Add({
    name = "Weapon_Chainsaw.IdleToSaw",
    channel = CHAN_WEAPON,
    volume = 1.0,
    level = 60,
    pitch = 100,
    sound = {"weapons/melee/chainsaw/chainsaw_idletosaw.wav"}
})

sound.Add({
    name = "Weapon_Chainsaw.SawToIdle",
    channel = CHAN_WEAPON,
    volume = 1.0,
    level = 60,
    pitch = 100,
    sound = {"weapons/melee/chainsaw/chainsaw_sawtoidle.wav"}
})

sound.Add({
    name = "Weapon_Chainsaw.SawLoop",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 75,
    pitch = 100,
    sound = {"weapons/melee/chainsaw/chainsaw_sawloop.wav"}
})

sound.Add({
    name = "Weapon_Chainsaw.IdleLoop",
    channel = CHAN_STATIC,
    volume = 1.0,
    level = 60,
    pitch = 100,
    sound = {"weapons/melee/chainsaw/chainsaw_idleloop.wav"}
})

sound.Add({
    name = "Weapon_Chainsaw.Hit",
    channel = CHAN_WEAPON,
    volume = 1.0,
    level = 75,
    pitch = 100,
    sound = {
        "weapons/melee/chainsaw/swing_heavy_sharp_01.wav",
        "weapons/melee/chainsaw/swing_heavy_sharp_02.wav",
        "weapons/melee/chainsaw/swing_heavy_sharp_03.wav",
        "weapons/melee/chainsaw/swing_heavy_sharp_04.wav",
        "weapons/melee/hatchet_hit1.wav",
        "weapons/melee/hatchet_hit2.wav",
    }
})

sound.Add({
    name = "Weapon_Chainsaw.HitFlesh",
    channel = CHAN_WEAPON,
    volume = 1.0,
    level = 75,
    pitch = 100,
    sound = {
        "weapons/melee/chainsaw/chainsaw_flesh_hit1.wav",
        "weapons/melee/chainsaw/chainsaw_flesh_hit2.wav",
        "weapons/melee/chainsaw/chainsaw_flesh_hit3.wav",
        "weapons/melee/hatchet_flesh1.wav",
    }
})