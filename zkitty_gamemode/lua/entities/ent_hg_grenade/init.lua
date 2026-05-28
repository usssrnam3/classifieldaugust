AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:InitAdd()
end

ENT.LegacyInDoorSound = false

function ENT:Initialize()
	self:SetModel(self.Model)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(USE_TOGGLE)
	self:DrawShadow(true)
	self:InitAdd()
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	timer.Simple(0.1,function()
		if not IsValid(self) then return end
		self:SetCollisionGroup(COLLISION_GROUP_NONE)
	end)
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetMass(5)
		phys:Wake()
		phys:EnableMotion(true)
	end
	self.CreateTime = CurTime()
end

function ENT:Use(ply)
	if self:IsPlayerHolding() then return end

	ply:PickupObject(self)
	self.owner = ply
end

function ENT:Think()
	if CLIENT then return end
	self:NextThink(CurTime())

	if self.AddThink then
		self:AddThink()
	end

	if (CurTime() - ( self.CreateTime or 0 )) >= 90 and self.owner ~= nil then
		self:SetOwner(nil)
		self.owner = nil
		self.shouldBoom = true
	end

	if not self.timer then
		if IsValid(self.ent) or self.ent == Entity(0) then
			local ent,lpos,origlen = self.ent,self.lpos,self.origlen
			
			local wpos = ent:LocalToWorld(lpos)

			if wpos:Distance(self:GetPos()) > origlen + 20 then
				self:Arm(CurTime() - self.timeToBoom + 1)
			end

			local tr = {}
			tr.start = self:GetPos()
			tr.endpos = wpos
			tr.filter = {self,self.ent2,self.ent}
			local trace = util.TraceLine(tr)
			if IsValid(trace.Entity) then
				self:Arm(CurTime() - self.timeToBoom + 1,trace.Entity:GetVelocity())
			end
		end
		if not IsValid(self.cons2) then
			self:Arm(CurTime() - self.timeToBoom + 1,0)
		end
		return true
	end

	if (CurTime() - self.timer) < self.timeToBoom then hg.EmitAISound(self:GetPos(), 256, 2, 8) end
	if (CurTime() - self.timer) > self.timeToBoom and not self.Exploded then self:Explode() end
	
	return true
end

local clr = Color(50, 40, 0)
local function createSpoon(self)
	local entasd = ents.Create("ent_hg_spoon")
	entasd:SetModel(self.spoon)
	entasd:SetPos(self:GetPos())
	entasd:SetAngles(self:GetAngles())
	entasd:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	entasd:Spawn()

	if self.spoon == "models/codww2/equipment/mk,ii hand grenade spoon.mdl" then
		entasd:SetMaterial("models/shiny")
		entasd:SetColor(clr)
	end

	entasd:EmitSound("weapons/m67/m67_spooneject.wav",65)
	hg.EmitAISound(self:GetPos(), 256, 5, 8)

	return entasd
end

function ENT:Arm(time,vel)
	local vel = vel or Vector(0,0,0)
	time = time or CurTime()
	if not self.NotSpoon then
		createSpoon(self)
	end
	self.timer = time
	if self.lpos then
		local wpos = self.ent:LocalToWorld(self.lpos)
		
		if IsValid(self.cons2) then
			self.cons2:Remove()
		end

		timer.Simple(0.1,function()
			if wpos and IsValid(self) then
				self:GetPhysicsObject():SetVelocity((wpos - self:GetPos()):GetNormalized())
			end
		end)

		if IsValid(self.cons) then
			self.cons:Remove()
		end
		if IsValid(self.ent2) then
			self.ent2:Remove()
		end
		self.ent = nil
		self.lpos = nil
	end
end

local vecCone = Vector(0, 0, 0)

function ENT:PoopBomb()
	return math.random(1, 100) == 1
end

local bit_band = bit.band
local util_PointContents = util.PointContents
local util_TraceLine = util.TraceLine
local util_BlastDamage = util.BlastDamage
local util_Effect = util.Effect
local util_ScreenShake = util.ScreenShake
local ents_FindInSphere = ents.FindInSphere
local math_random = math.random
local math_abs = math.abs
local math_Clamp = math.Clamp
local Vector = Vector
local Angle = Angle
local EffectData = EffectData
local RecipientFilter = RecipientFilter
local DamageInfo = DamageInfo
local IsValid = IsValid
local SafeRemoveEntity = SafeRemoveEntity
local EmitSound = EmitSound
local ParticleEffect = ParticleEffect

local entMeta = FindMetaTable("Entity")
local EntWorldSpaceCenter = entMeta.WorldSpaceCenter
local EntWaterLevel = entMeta.WaterLevel
local EntEntIndex = entMeta.EntIndex
local EntEmitSound = entMeta.EmitSound
local EntGetPhysicsObject = entMeta.GetPhysicsObject
local EntIsPlayer = entMeta.IsPlayer
local EntTakeDamageInfo = entMeta.TakeDamageInfo
local EntGetPos = entMeta.GetPos
local EntOBBCenter = entMeta.OBBCenter

local physMeta = FindMetaTable("PhysObj")
local PhysApplyForceCenter = physMeta.ApplyForceCenter

local vecMeta = FindMetaTable("Vector")
local VecLength = vecMeta.Length
local VecDiv = vecMeta.Div
local VecAdd = vecMeta.Add
local VecMul = vecMeta.Mul
local VecNormalize = vecMeta.Normalize
local VecSet = vecMeta.Set

local gravityVector = Vector(0, 0, -600)

local function HasBit(val, bit_flag)
	return bit_band(val, bit_flag) == bit_flag
end

function ENT:Explode()
	local pos = EntWorldSpaceCenter(self)
	if HasBit(util_PointContents(pos), 32) then return SafeRemoveEntity(self) end

	local owner = IsValid(self.owner) and self.owner or Entity(0)
	if self:PoopBomb() or (not self.shouldBoom and not IsValid(self.owner)) then
		EntEmitSound(self, "weapons/p99/slideback.wav", 75)
		self.Exploded = true
		return
	end

	self.owner = owner
	self.Exploded = true

	local inWater = EntWaterLevel(self) > 0
	local entIndex = EntEntIndex(self)

	local rec = RecipientFilter()
	rec:AddPVS(pos)

	hg.EmitAISound(pos, 512, 16, 1)

	local indoors = false
	local hits = 0

	local trData = {
		start = Vector(),
		endpos = Vector(),
		mask = MASK_SOLID_BRUSHONLY,
		filter = self
	}

	VecSet(trData.start, pos)

	local trCheckDirs = {
		Vector(0,0,1000),
		Vector(500, 500, 500),
		Vector(-500, 500, 500),
		Vector(0, -700, 500)
	}

	for i = 1, 4 do
		VecSet(trData.endpos, pos)
		VecAdd(trData.endpos, trCheckDirs[i])

		local tr = util_TraceLine(trData)

		if tr.Hit and not tr.HitSky then
			hits = hits + 1
		end
	end

	indoors = (hits / 4) >= 0.5

	if not inWater then
		ParticleEffect("pcf_jack_airsplode_small3", pos, Angle(90, 0, 0))
	else
		local effectdata = EffectData()
		effectdata:SetOrigin(pos)
		effectdata:SetScale(self.BlastDis / 2.5)
		effectdata:SetNormal(-FindMetaTable("Angle").Forward(self:GetAngles()))
		util_Effect("eff_jack_genericboom", effectdata, true, rec)
	end

	local sndMain = self.Sound[math_random(#self.Sound)]
	local sndFar = self.SoundFar[math_random(#self.SoundFar)]
	local sndWater = self.SoundWater[math_random(#self.SoundWater)]
	local sndBass = self.SoundBass

	if inWater then
		EntEmitSound(self, sndWater, 140, 85, 1, CHAN_WEAPON)
		EntEmitSound(self, sndBass[math_random(#sndBass)], 150, 70, 0.8, CHAN_AUTO)
	else
		EntEmitSound(self, sndMain, 145, 85, 1, CHAN_WEAPON)
		EntEmitSound(self, sndFar, 140, 85, 0.9, CHAN_WEAPON)

		timer.Simple(0.05, function() 
			if IsValid(self) then EntEmitSound(self, sndBass[math_random(#sndBass)], 150, 70, 0.95, CHAN_AUTO) end
		end)
		timer.Simple(0.1, function() 
			if IsValid(self) then EntEmitSound(self, sndBass[math_random(#sndBass)], 155, 60, 0.9, CHAN_BODY) end
		end)
	end

	EmitSound(sndMain, pos, entIndex + 100, CHAN_STATIC, 1, 140, 0, math_random(75, 85))

	if indoors and self.LegacyInDoorSound then
		local debrisSnds = self.DebrisSounds
		for i = 1, 3 do
			local ds = debrisSnds[math_random(#debrisSnds)]
			timer.Simple(i * 0.15, function()
				if IsValid(self) then EntEmitSound(self, ds, 90, math_random(95, 105), 1, CHAN_AUTO) end
			end)
		end
		EmitSound(debrisSnds[math_random(#debrisSnds)], pos, entIndex, CHAN_AUTO, 1, 80)
	end

	local blastDisRaw = self.BlastDis / 0.01905
	util_BlastDamage(self, owner, pos, blastDisRaw, 35)

	local disorientation_dis = 6 / 0.01905  
	for _, enta in ipairs(ents_FindInSphere(pos, disorientation_dis)) do
		if enta == self or not IsValid(enta) then continue end

		local isPlayer = EntIsPlayer(enta)
		local hasOrg = enta.organism ~= nil
		if not isPlayer and not hasOrg and not IsValid(EntGetPhysicsObject(enta)) then continue end

		local entPos = isPlayer and (EntGetPos(enta) + EntOBBCenter(enta)) or EntGetPos(enta)
		local force = entPos - pos
		local len = VecLength(force)
		if len == 0 then len = 1 end

		local tr = hg.ExplosionTrace(pos, entPos, {self})
		local frac = math_Clamp((disorientation_dis - len) / disorientation_dis, 0.1, 1)  

		if hasOrg and (tr.Entity == enta or tr.MatType == MAT_GLASS) then
			local orgOwner = enta.organism.owner
			if IsValid(orgOwner) and EntIsPlayer(orgOwner) then
				hg.ExplosionDisorientation(enta, 5 * frac, 6 * frac)
				hg.RunZManipAnim(orgOwner, "shieldexplosion")
			end
		end

		if len <= blastDisRaw and tr.Entity == enta then
			local physics_frac = math_Clamp((blastDisRaw - len) / blastDisRaw, 0.5, 1)  
			VecDiv(force, len)
			VecMul(force, physics_frac * 50000)

			if isPlayer then
				hg.AddForceRag(enta, 0, force * 0.5, 0.5)
				hg.AddForceRag(enta, 1, force * 0.5, 0.5)
				hg.LightStunPlayer(enta)
			end

			local phys = EntGetPhysicsObject(enta)
			if IsValid(phys) then PhysApplyForceCenter(phys, force) end
		end
	end

	local Poof = EffectData()
	Poof:SetOrigin(pos)
	Poof:SetScale(1.2)
	util_Effect("eff_jack_hmcd_shrapnel", Poof, true, rec)
	util_ScreenShake(pos, 35, 200, 1, 1000, false, rec)

	local fragCount = self.Fragmentation or 0

	if fragCount > 0 then
		local baseVelocity = 1800
		local drag = 0.85
		local stepTime = 0.05

		task.NewThread("Shrapnel_" .. entIndex, 0, function(thread)
			local dmgInfo = DamageInfo()
			dmgInfo:SetDamageType(DMG_BUCKSHOT)
			dmgInfo:SetAttacker(owner)
			dmgInfo:SetInflictor(self)

			local vecDir = Vector()
			local vecPos = Vector()
			local vecVel = Vector()
			local threadTrData = { start = Vector(), endpos = Vector(), mask = MASK_SHOT, filter = self }

			for i = 1, fragCount do
				thread:limit(0.001)

				local dirX, dirY, dirZ = math_random() * 2 - 1, math_random() * 2 - 1, math_random() * 2 - 1
				if dirZ > 0 then dirZ = math_abs(dirZ - 0.5) else dirZ = -math_abs(dirZ + 0.5) end

				VecSet(vecDir, Vector(dirX, dirY, dirZ))
				VecNormalize(vecDir)

				VecSet(vecPos, pos)
				VecSet(vecVel, vecDir)
				VecMul(vecVel, baseVelocity)

				for step = 1, 25 do
					VecSet(threadTrData.start, vecPos)
					VecSet(threadTrData.endpos, vecPos)
					VecAdd(threadTrData.endpos, vecVel * stepTime)

					local tr = util_TraceLine(threadTrData)

					if tr.Hit then
						if not tr.HitSky and IsValid(tr.Entity) then
							dmgInfo:SetDamage(40 * (VecLength(vecVel) / baseVelocity))
							dmgInfo:SetDamagePosition(tr.HitPos)
							dmgInfo:SetDamageForce(vecVel * 0.1)
							EntTakeDamageInfo(tr.Entity, dmgInfo)
						end

						break
					end

					VecSet(vecPos, threadTrData.endpos)
					VecAdd(vecVel, gravityVector * stepTime)
					VecMul(vecVel, drag)
				end
			end

			if IsValid(self) then
				if self.ExplodeAdd then self:ExplodeAdd() end
				SafeRemoveEntity(self)
			end
		end)
	else
		if self.ExplodeAdd then self:ExplodeAdd() end
		SafeRemoveEntity(self)
	end
end

--;; Салат если ты подумаешь что это чатговноти то это послание вам - FUCK YOU!
local vec10 = Vector(0, 0, 10)
function ENT:PlaySndExplosion(snd, server, chan, vol, pitch, entity, tripleaffirmative)
	if SERVER and not server then return end
	
	vol = vol or 1.2 
	pitch = pitch or 85 
	chan = chan or CHAN_WEAPON
	local rand = math.random(-5, 5)

	EmitSound(snd, self:GetPos(), (entity or self:EntIndex()), chan, vol, 140, nil, pitch + rand)

	if not string.find(snd:lower(), "water") then
		timer.Simple(0.05, function()
			if IsValid(self) then
				EmitSound(self.SoundBass[math.random(#self.SoundBass)], self:GetPos(), (entity or self:EntIndex()) + 50, CHAN_AUTO, vol * 0.8, 140, nil, 70)
			end
		end)
	end

	if tripleaffirmative then
		EmitSound(snd, self:GetPos() - vec10, (entity or self:EntIndex()) + 1, chan, vol, 140, nil, pitch + rand - 5)
		EmitSound(snd, self:GetPos() + vec10, (entity or self:EntIndex()) + 2, chan, vol * 0.9, 140, nil, pitch + rand + 5)

		timer.Simple(0.1, function()
			if IsValid(self) then
				EmitSound(self.SoundBass[math.random(#self.SoundBass)], self:GetPos(), (entity or self:EntIndex()) + 3, CHAN_BODY, vol * 0.7, 140, nil, 60)
			end
		end)
	end
end

-- дека это че
--[[function ENT:PlaySndExplosion(snd, server, chan, vol, pitch, entity, tripleaffirmative)
	if SERVER and not server then return end
	
	vol = vol or 1
	pitch = pitch or 100
	chan = chan or CHAN_WEAPON
	local rand = math.random(-5, 5)
	
	EmitSound(snd, self:GetPos(), (entity or self:EntIndex()), chan, vol, 75, nil, pitch + rand)
	
	if tripleaffirmative then
		EmitSound(snd, self:GetPos() - Vector(0, 0, 10), (entity or self:EntIndex()) + 1, chan, vol, 75, nil, pitch + rand - 2)
		EmitSound(snd, self:GetPos() + Vector(0, 0, 10), (entity or self:EntIndex()) + 2, chan, vol * 0.9, 75, nil, pitch + rand + 2)
	end
end]] -- омнипроджект кодинг возвращение

function ENT:PlaySndDebris(snd, vol, pitch)
	vol = vol or 1
	pitch = pitch or 100

	local indoors = not util.TraceLine({start = self:GetPos(), endpos = self:GetPos() + Vector(0,0,500), filter = self}).HitSky

	if indoors then
		self:EmitSound(snd, 75, pitch, vol)
		EmitSound(snd, self:GetPos(), self:EntIndex(), CHAN_AUTO, vol, 80, nil, pitch)
	end
end

function ENT:PhysicsCollide(phys, deltaTime)
	if phys.Speed > 20 then self:EmitSound("physics/metal/metal_grenade_impact_hard" .. math.random(3) .. ".wav", 65, math.random(95, 105)) end
end