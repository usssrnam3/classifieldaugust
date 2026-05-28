if SERVER then AddCSLuaFile() end

local ENTITY = FindMetaTable("Entity")
local IsValid = IsValid
local CurTime = CurTime
local SysTime = SysTime
local math_min = math.min
local math_max = math.max
local math_Clamp = math.Clamp
local math_random = math.random
local math_Round = math.Round
local math_ceil = math.ceil
local math_abs = math.abs
local table_Random = table.Random
local util_BlastDamage = util.BlastDamage
local util_ScreenShake = util.ScreenShake
local util_QuickTrace = util.QuickTrace
local util_Effect = util.Effect
local ents_FindInSphere = ents.FindInSphere
local SafeRemoveEntity = SafeRemoveEntity
local vector_up = vector_up

local GetPos = ENTITY.GetPos
local GetAngles = ENTITY.GetAngles
local GetModel = ENTITY.GetModel
local GetPhysicsObject = ENTITY.GetPhysicsObject
local GetPhysicsObjectCount = ENTITY.GetPhysicsObjectCount
local GetPhysicsObjectNum = ENTITY.GetPhysicsObjectNum
local OBBCenter = ENTITY.OBBCenter
local EmitSound = ENTITY.EmitSound
local WaterLevel = ENTITY.WaterLevel
local GetMaterialType = ENTITY.GetMaterialType
local GetOwner = ENTITY.GetOwner

local net_Start = net.Start
local net_WriteTable = net.WriteTable
local net_WriteBool = net.WriteBool
local net_WriteString = net.WriteString
local net_WriteVector = net.WriteVector
local net_WriteEntity = net.WriteEntity
local net_Send = net.Send
local net_Broadcast = net.Broadcast

SWEP.Base = "weapon_base"
SWEP.PrintName = "Improvised Explosive Device"
SWEP.Instructions = "A handmade C4 explosive put in a small cardboard box. The detonator is an old nokia phone. Put the bomb in different objects for shrapnel or fire. LMB to place in an object, RMB to simply place the bomb. LMB to activate it after it's put."
SWEP.Category = "Weapons - Explosive"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Wait = 1
SWEP.Primary.Next = 0
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.HoldType = "normal"

if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/wep_jack_hmcd_ied")
	SWEP.IconOverride = "vgui/wep_jack_hmcd_ied"
	SWEP.BounceWeaponIcon = false
end

SWEP.Weight = 0
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Slot = 4
SWEP.SlotPos = 1
SWEP.WorkWithFake = true
SWEP.offsetVec = Vector(3, -3, 0)
SWEP.offsetAng = Angle(0, 0, 0)
SWEP.ModelScale = 0.4
SWEP.traceLen = 5
SWEP.ViewModel = ""

SWEP.BlastDis = 12
SWEP.BlastDamage = 350
SWEP.KABOOM = false

SWEP.SoundFar = {"iedins/ied_detonate_dist_01.wav", "ied/ied_detonate_dist_02.wav", "ied/ied_detonate_dist_03.wav"}
SWEP.Sound = {"ied/ied_detonate_01.wav", "ied/ied_detonate_02.wav", "ied/ied_detonate_03.wav"}
SWEP.SoundWater = "iedins/water/ied_water_detonate_01.wav"

local FireEnts = {["models/props_c17/oildrum001_explosive.mdl"] = true,["models/props_junk/gascan001a.mdl"] = true,["models/props_junk/propane_tank001a.mdl"] = true,["models/props_c17/canister02a.mdl"] = true,["models/props_c17/canister_propane01a.mdl"] = true,["models/props_junk/PropaneCanister001a.mdl"] = true
}

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Planted")
	if SERVER then
		self:SetPlanted(false)
	end
end

function SWEP:DrawWorldModel()
	if not IsValid(GetOwner(self)) then
		self:DrawWorldModel2()
	end
end

function SWEP:DrawWorldModel2()
	self.model = IsValid(self.model) and self.model or ClientsideModel(self.WorldModel)
	local WorldModel = self.model
	local owner = GetOwner(self)
	
	WorldModel:SetNoDraw(true)
	WorldModel:SetModelScale(self.ModelScale or 1)
	
	if IsValid(owner) then
		local renderGuy = hg.GetCurrentCharacter(owner)
		local boneid = renderGuy:LookupBone("ValveBiped.Bip01_R_Hand")
		if not boneid then return end
		
		local matrix = renderGuy:GetBoneMatrix(boneid)
		if not matrix then return end
		
		local newPos, newAng = LocalToWorld(self.offsetVec, self.offsetAng, matrix:GetTranslation(), matrix:GetAngles())

		WorldModel:SetPos(newPos)
		WorldModel:SetAngles(newAng)
		WorldModel:SetupBones()
	else
		WorldModel:SetPos(GetPos(self))
		WorldModel:SetAngles(GetAngles(self))
	end

	WorldModel:DrawModel()
end

function SWEP:SetHold(value)
	self:SetWeaponHoldType(value)
	self:SetHoldType(value)
	self.holdtype = value
end

function SWEP:Think()
	self:SetHold(self.HoldType)
end

function SWEP:GetEyeTrace()
	return hg.eyeTrace(GetOwner(self))
end

if CLIENT then
	local colWhite = Color(255, 255, 255, 255)
	local colblue = Color(40, 40, 160)
	local colred = Color(160, 40, 40)
	local colblack = Color(0, 0, 0)
	local lerpthing = 0
	local surface_SetDrawColor = surface.SetDrawColor
	local surface_DrawRect = surface.DrawRect
	local draw_SimpleText = draw.SimpleText
	local GetViewEntity = GetViewEntity
	local LocalPlayer = LocalPlayer
	
	function SWEP:DrawHUD()
		if GetViewEntity() ~= LocalPlayer() then return end
		if LocalPlayer():InVehicle() then return end
		
		local tr = self:GetEyeTrace()
		if not tr then return end
		
		local toScreen = tr.HitPos:ToScreen()
		local Size = math_max(math_min(1 - tr.Fraction, 1), 0.1)
		local x, y = toScreen.x, toScreen.y
	
		lerpthing = Lerp(0.1, lerpthing, tr.Hit and 1 or 0)
		colWhite.a = 255 * Size * lerpthing
		
		surface_SetDrawColor(colWhite)
		surface_DrawRect(x - 25 * lerpthing * 0.1, y - 2.5, 50 * lerpthing * 0.1, 5)
		surface_DrawRect(x - 2.5, y - 25 * lerpthing * 0.1, 5, 50 * lerpthing * 0.1)

		if IsValid(tr.Entity) and not tr.Entity:IsPlayer() and not tr.Entity:IsRagdoll() and not self:GetPlanted() then
			local min, max = tr.Entity:GetModelBounds()
			local minmaxs = max - min
			local size = minmaxs[1] + minmaxs[2] + minmaxs[3]
			
			if size <= 15 then return end

			if tr.MatType == MAT_METAL then
				draw_SimpleText("It will explode with shrapnel.", "HomigradFont", x + 3, y + 57, colblack, TEXT_ALIGN_CENTER)
				draw_SimpleText("It will explode with shrapnel.", "HomigradFont", x, y + 55, colblue, TEXT_ALIGN_CENTER)
			end

			if FireEnts[GetModel(tr.Entity)] then
				draw_SimpleText("It will explode creating a fire.", "HomigradFont", x + 3, y + 87, colblack, TEXT_ALIGN_CENTER)
				draw_SimpleText("It will explode creating a fire.", "HomigradFont", x, y + 85, colred, TEXT_ALIGN_CENTER)
			end

			draw_SimpleText("Plant into Object.", "HomigradFont", x + 3, y + 27, colblack, TEXT_ALIGN_CENTER)
			draw_SimpleText("Plant into Object.", "HomigradFont", x, y + 25, color_white, TEXT_ALIGN_CENTER)
		elseif self:GetPlanted() then		
			local xrand, yrand = math_random(-1, 1), math_random(-1, 1)
			draw_SimpleText("LMB to explode.", "HomigradFontMedium", x + 2 + xrand, y + 26 + yrand, colblack, TEXT_ALIGN_CENTER)
			draw_SimpleText("LMB to explode.", "HomigradFontMedium", x + xrand, y + 25 + yrand, colred, TEXT_ALIGN_CENTER)
		end
	end
end

function hg.ExplosionDisorientation(enta, tinnitus, disorientation)
	if not IsValid(enta.organism.owner) then return end
	
	enta.organism.owner:AddTinnitus(tinnitus)
	enta.organism.disorientation = enta.organism.disorientation + disorientation

	net_Start("organism_send")
	net_WriteTable({
		disorientation = enta.organism.disorientation,
		shock = enta.organism.shock,
		owner = enta.organism.owner
	})
	net_WriteBool(true)
	net_WriteBool(false)
	net_WriteBool(false)
	net_WriteBool(true)
	net_Send(enta.organism.owner)
end

-- Идеально балансированное применение физики по массе каждой кости в отдельности. Предотвращает разрывы констрейнтов
local function ApplyBalancedForce(ent, forceVector)
	local physCount = GetPhysicsObjectCount(ent)
	
	if physCount > 1 then
		local totalMass = 0
		for i = 0, physCount - 1 do
			local bp = GetPhysicsObjectNum(ent, i)
			if IsValid(bp) then totalMass = totalMass + bp:GetMass() end
		end
		if totalMass == 0 then totalMass = 1 end

		local targetVelocity = forceVector / totalMass

		-- Жесткий лимит скорости на ~1500, чтобы не крашнуть физику (2250000 = 1500^2)
		if targetVelocity:LengthSqr() > 2250000 then
			targetVelocity:Normalize()
			targetVelocity:Mul(1500)
		end

		for i = 0, physCount - 1 do
			local bonePhys = GetPhysicsObjectNum(ent, i)
			if IsValid(bonePhys) then
				-- Умножение скорости на массу кости дает абсолютно ровное ускорение всех частей тела
				bonePhys:ApplyForceCenter(targetVelocity * bonePhys:GetMass())
			end
		end
	else
		local phys = GetPhysicsObject(ent)
		if IsValid(phys) then
			local mass = phys:GetMass()
			if mass == 0 then mass = 1 end
			local targetVelocity = forceVector / mass
			
			if targetVelocity:LengthSqr() > 6250000 then
				targetVelocity:Normalize()
				targetVelocity:Mul(2500)
			end
			
			phys:ApplyForceCenter(targetVelocity * mass)
		end
	end
end

local function ExplodeTheItem(self, ent)
	if not IsValid(ent) then 
		if IsValid(self) then SafeRemoveEntity(self) end 
		return 
	end

	local EntPos = GetPos(ent) + OBBCenter(ent)
	self.KABOOM = true
	local BlastDamage = self.BlastDamage
	local BlastDis = self.BlastDis
	local owner = GetOwner(self)
	local attacker = IsValid(owner) and owner or self

	EmitSound(ent, "nokia.mp3", 55, 100, 1, CHAN_AUTO)

	timer.Simple(0.4, function()
		if not IsValid(ent) then return end
		
		timer.Simple(0.1, function()
			if not IsValid(ent) then return end
			
			net_Start("projectileFarSound")
				net_WriteString(table_Random(self.Sound))
				net_WriteString(table_Random(self.SoundFar))
				net_WriteVector(EntPos)
				net_WriteEntity(ent)
				net_WriteBool(WaterLevel(ent) > 0)
				net_WriteString(self.SoundWater)
			net_Broadcast()

			if WaterLevel(self) == 0 then
				ParticleEffect("pcf_jack_groundsplode_medium", GetPos(ent), -vector_up:Angle())
			else
				local effectdata = EffectData()
				effectdata:SetOrigin(GetPos(ent))
				effectdata:SetScale(3)
				effectdata:SetNormal(-GetAngles(ent):Forward())
				util_Effect("eff_jack_genericboom", effectdata)
			end
			hg.ExplosionEffect(EntPos, BlastDis / 0.2, 80)

			if GetMaterialType(ent) == MAT_METAL then
				local Poof = EffectData()
				Poof:SetOrigin(EntPos)
				Poof:SetScale(1)
				util_Effect("eff_jack_hmcd_shrapnel", Poof, true, true)
			end
		end)

		timer.Simple(0.2, function()
			if not IsValid(ent) then 
				if IsValid(self) then SafeRemoveEntity(self) end 
				return 
			end
			
			util_BlastDamage(self, attacker, EntPos, BlastDis / 0.01905, BlastDamage * 0.1)
			
			local dis = BlastDis / 0.01905
			local disorientation_dis = 10 / 0.01905  
			
			for _, enta in ipairs(ents_FindInSphere(EntPos, disorientation_dis)) do
				if not IsValid(enta) then continue end
				
				local tracePos = enta:IsPlayer() and (GetPos(enta) + OBBCenter(enta)) or GetPos(enta)
				local tr = hg.ExplosionTrace(EntPos, tracePos, {ent})

				local forceDir = GetPos(enta) - EntPos
				local len = forceDir:Length()
				if len == 0 then len = 1 end
				forceDir:Div(len)
				
				local frac = math_Clamp((disorientation_dis - len) / disorientation_dis, 0.1, 1)  
				local physics_frac = math_Clamp((dis - len) / dis, 0.5, 1)  
				local forceadd = forceDir * physics_frac * 50000  

				if enta.organism then
					local behindwall = tr.Entity ~= enta and tr.MatType ~= MAT_GLASS
					if IsValid(enta.organism.owner) and enta.organism.owner:IsPlayer() and not behindwall then
						hg.ExplosionDisorientation(enta, 5 * frac * 1.5, 6 * frac * 1.5)
						hg.RunZManipAnim(enta.organism.owner, "shieldexplosion")
					end
				end

				if len > dis then continue end
				
				local isBehindWall = (tr.Entity ~= enta)

				if isBehindWall then 					
					if not enta:IsPlayer() then
						local reducedForce = (forceadd / 20) + (vector_up * math_random(500, 550))
						ApplyBalancedForce(enta, reducedForce)
					end
					continue
				end

				if enta:IsPlayer() then
					-- Сниженный множитель специально для регдолла от Homigrad, чтобы не ломать его внутренности
					hg.AddForceRag(enta, 0, forceadd * 0.1, 0.5)
					hg.AddForceRag(enta, 1, forceadd * 0.1, 0.5)
					hg.LightStunPlayer(enta)
					continue
				end

				ApplyBalancedForce(enta, forceadd)
			end

			if hgBlastDoors then
				hgBlastDoors(ent, EntPos, BlastDamage / 400, BlastDis / 8, false)
			end
			util_ScreenShake(EntPos, 45, 225, 2.5, 3000)

			if FireEnts[GetModel(ent)] then
				local Tr = util_QuickTrace(EntPos, -vector_up * 500, {EntPos})
				if CreateVFire then
					local fire = CreateVFire(game.GetWorld(), Tr.HitPos, Tr.HitNormal, 300, ent)
					if IsValid(fire) then
						fire:ChangeLife(300)
					end
				end
			end

			local mat = GetMaterialType(ent)
			if mat == MAT_METAL then
				local mass = IsValid(GetPhysicsObject(ent)) and GetPhysicsObject(ent):GetMass() or 20
				local shrapnelCount = math_Clamp(math_Round(mass * 50), 10, 200)
				local index = ent:EntIndex()
				local bulletsFired = 0
				
				timer.Create("IEDCheck_" .. index, 0, math_ceil(shrapnelCount / 10), function()
					if not IsValid(ent) then timer.Remove("IEDCheck_" .. index); return end
					
					for i = 1, 10 do
						bulletsFired = bulletsFired + 1
						if bulletsFired > shrapnelCount then
							SafeRemoveEntity(ent)
							timer.Remove("IEDCheck_" .. index)
							return
						end

						local dir = VectorRand(-1, 1):GetNormalized()
						dir[3] = dir[3] > 0 and math_abs(dir[3] - 0.5) or -math_abs(dir[3] + 0.5)
						dir:Normalize()

						local Tr = util_QuickTrace(EntPos, dir * 205, ent)

						if Tr.Hit and not Tr.HitSky and not Tr.HitWorld then
							ent:FireLuaBullets({
								Dir = dir,
								Src = EntPos,
								Force = 0.01,
								Damage = BlastDamage,
								AmmoType = "Metal Debris",
								Attacker = attacker,
								Distance = 205,
								DisableLagComp = true,
								Filter = {ent},
								Penetration = 4
							}, true)
						end
					end
				end)
			else
				if not ent:IsRagdoll() and not ent:IsPlayer() and not ent.IsFake then
					SafeRemoveEntity(ent)
				end
			end

			if IsValid(self) then
				SafeRemoveEntity(self)
			end
		end)
	end)
end

function SWEP:CanSecondaryAttack()
	return IsValid(GetOwner(self)) and not hg.GetCurrentCharacter(GetOwner(self)):IsRagdoll()
end

function SWEP:SecondaryAttack(calledFrom)
	if SERVER then
		if not calledFrom and not self:CanSecondaryAttack() then return end
		
		if not self.Planted then
			local Owner = GetOwner(self)
			local Tr = self:GetEyeTrace()

			local bomb = ents.Create("prop_physics")
			bomb:SetModel("models/props_junk/cardboard_jox004a.mdl")
			bomb:SetPos(Tr.HitPos + Tr.HitNormal * 4)
			bomb:SetModelScale(0.4)
			bomb:Spawn()
			bomb:Activate()

			if IsValid(GetPhysicsObject(bomb)) then
				GetPhysicsObject(bomb):SetMass(20)
			end

			self.Planted = true
			self.HaveTheBomb = bomb
			self.WorldModel = "models/saraphines/insurgency explosives/ied/insurgency_ied_phone.mdl"

			net_Start("ied_have_the_bomb")
			net_WriteEntity(self)
			net_Broadcast()

			EmitSound(Owner, "snd_jack_hmcd_bombrig.wav", 60, 100, 1, CHAN_AUTO)
			self.nextattackhuy = CurTime() + 2
			self:SetPlanted(true)
		end
	end
end

function SWEP:Initialize()
	self:SetHold(self.HoldType)
	self.Planted = false
	self.HaveTheBomb = false
	self.WorldModel = "models/props_junk/cardboard_jox004a.mdl"
end

if CLIENT then
	net.Receive("ied_have_the_bomb", function()
		local self = net.ReadEntity()
		if not IsValid(self) then return end

		self.WorldModel = "models/saraphines/insurgency explosives/ied/insurgency_ied_phone.mdl"
		if IsValid(self.model) then
			self.model:Remove()
			self.model = nil
		end
		
		self.model = ClientsideModel(self.WorldModel)
		self.model:SetSkin(1)
		self.offsetVec = Vector(5, 0.5, -15)
		self.offsetAng = Angle(0, 70, 180)
		self.ModelScale = 1
	end)

	function SWEP:PrimaryAttack() end
end

if SERVER then
	util.AddNetworkString("ied_primary_attack")
	util.AddNetworkString("ied_have_the_bomb")
	SWEP.nextattackhuy = 0
	SWEP.PlantedOnSelf = false

	function SWEP:PrimaryAttack()
		self:AttackHuy()
	end
	
	function SWEP:AttackHuy()
		if not (self.Planted or self.HaveTheBomb or self.PlantedOnSelf) then
			local Owner = GetOwner(self)
			local Tr = self:GetEyeTrace()

			if IsValid(Tr.Entity) and IsValid(GetPhysicsObject(Tr.Entity)) and GetPhysicsObject(Tr.Entity):GetMass() < 500 then
				local min, max = Tr.Entity:GetModelBounds()
				local minmaxs = max - min
				local size = minmaxs[1] + minmaxs[2] + minmaxs[3]
				
				if size <= 15 then return end

				local bomb = Tr.Entity
				self.Planted = true
				self.HaveTheBomb = bomb
				bomb.bombowner = self

				self.WorldModel = "models/saraphines/insurgency explosives/ied/insurgency_ied_phone.mdl"

				net_Start("ied_have_the_bomb")
				net_WriteEntity(self)
				net_Broadcast()

				EmitSound(Owner, "snd_jack_hmcd_bombrig.wav", 50, 100, 1, CHAN_AUTO)
				self:SetNextPrimaryFire(CurTime() + 2)
				self.nextattackhuy = CurTime() + 2
				self:SetPlanted(true)
				return
			elseif hg.GetCurrentCharacter(Owner):IsRagdoll() then
				self:SecondaryAttack(true)
				return
			end
		end

		if (self.nextattackhuy or 0) <= CurTime() and (self.Planted or self.HaveTheBomb or self.PlantedOnSelf) and not self.KABOOM then
			if self.PlantedOnSelf then
				ExplodeTheItem(self, GetOwner(self))
			else
				ExplodeTheItem(self, self.HaveTheBomb)
			end
			
			EmitSound(self, "keypad" .. math_random(1, 3) .. ".mp3", 55)
			self.HaveTheBomb = nil
		end
	end
end