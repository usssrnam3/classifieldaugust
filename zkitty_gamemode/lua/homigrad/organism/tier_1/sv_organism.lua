--local Organism = hg.organism
hg.organism.module = hg.organism.module or {}
local module = hg.organism.module
hg.organism.lastindex = hg.organism.lastindex or 1000000

local hg_laststand_chance = ConVarExists("hg_laststand_chance") and GetConVar("hg_laststand_chance") or CreateConVar("hg_laststand_chance", "0.14", FCVAR_ARCHIVE + FCVAR_REPLICATED, "Chance to trigger Last Stand when player falls unconscious", 0, 1)
local hg_laststand_drone_time = ConVarExists("hg_laststand_drone_time") and GetConVar("hg_laststand_drone_time") or CreateConVar("hg_laststand_drone_time", "18", FCVAR_ARCHIVE + FCVAR_REPLICATED, "How long Last Stand drone phase lasts before player gets up", 0, 60)
local hg_laststand_active_time = ConVarExists("hg_laststand_active_time") and GetConVar("hg_laststand_active_time") or CreateConVar("hg_laststand_active_time", "60", FCVAR_ARCHIVE + FCVAR_REPLICATED, "How long Last Stand active phase lasts", 1, 180)
local hg_laststand_drone_sound = "laststanddrone.ogg"
local hg_laststand_active_sound = "laststand.mp3"

util.PrecacheSound(hg_laststand_drone_sound)
util.PrecacheSound(hg_laststand_active_sound)

local function beginLastStand(ply, org, token)
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
	if not org or org.laststandToken ~= token or org.laststandActive then return end

	org.laststandPending = false
	org.laststandActive = true
	org.laststandExpire = CurTime() + hg_laststand_active_time:GetFloat()
	org.needotrub = false
	org.otrub = false
	org.needfake = false
	org.fake = false
	org.consciousness = math.max(org.consciousness or 0, 0.8)
	org.adrenaline = math.max(org.adrenaline or 0, 4)
	org.noradrenaline = 0
	org.heartstop = false
	org.lungsfunction = true
	org.shock = math.min(org.shock or 0, 20)
	org.painadd = math.max((org.painadd or 0) - 20, 0)
	ply.fullsend = true

	if IsValid(ply.FakeRagdoll) then
		hg.FakeUp(ply, true, true)
	end

	ply:StopSound(hg_laststand_drone_sound)
	local ent = hg.GetCurrentCharacter(ply)
	if not IsValid(ent) then ent = ply end
	ent:EmitSound(hg_laststand_active_sound, 80, 100, 1, CHAN_AUTO)

	timer.Simple(hg_laststand_active_time:GetFloat(), function()
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if not ply:Alive() then return end
		local currentOrg = ply.organism
		if not currentOrg or currentOrg.laststandToken ~= token or not currentOrg.laststandActive then return end

		currentOrg.laststandActive = false
		currentOrg.laststandPending = false
		currentOrg.alive = false
		ply:Kill()
	end)
end
hook.Add("Org Clear", "Main", function(org)
	org.alive = true
	org.otrub = false
	org.entindex = IsValid(org.owner) and org.owner:EntIndex() or hg.organism.lastindex + 1
	module.pulse[1](org)
	module.blood[1](org)
	module.pain[1](org)
	module.stamina[1](org)
	module.lungs[1](org)
	module.liver[1](org)
	module.metabolism[1](org)
	module.concussion[1](org)
	module.random_events[1](org)
	module.psychophysiology[1](org)
	module.trauma_combo[1](org)
	module.medical_system[1](org)
	org.brain = 0
	org.lefteye = 0
	org.righteye = 0
	org.throat = 0
	org.kidneysL = 0
	org.kidneysR = 0
	org.major_vessels = 0
	org.consciousness = 1
	org.disorientation = 0
	org.jaw = 0
	org.teeth_broken = 0
	org.spine1 = 0
	org.spine2 = 0
	org.spine3 = 0
	org.chest = 0
	org.pelvis = 0
	org.skull = 0
	org.stomach = 0
	org.intestines = 0

	org.thiamine = 0

	org.lleg = 0
	org.rleg = 0
	org.larm = 0
	org.rarm = 0
	org.lwrist = 0
	org.rwrist = 0
	org.lwristfracture = false
	org.rwristfracture = false
	org.llegdislocation = false
	org.rlegdislocation = false
	org.rarmdislocation = false
	org.larmdislocation = false
	org.jawdislocation = false
	org.llegstabilized = false
	org.rlegstabilized = false
	org.rarmstabilized = false
	org.larmstabilized = false
	org.jawstabilized = false

	org.llegamputated = false
	org.rlegamputated = false
	org.rarmamputated = false
	org.larmamputated = false
	org.rhandamputated = false
	org.lhandamputated = false
	org.headamputated = false

	org.furryinfected = false

	org.health = 100
	org.canmove = true
	org.recoilmul = 1
	org.legstrength = 1
	org.meleespeed = 1
	org.temperature = 36.7
	org.superfighter = false
	org.CantCheckPulse = nil
	org.HEV = nil
	org.bleedingmul = 1
	org.neckslitSoundName = nil
	org.neckslitSoundEnt = nil

	--\\ info for rp addition
	org.last_heartbeat = CurTime()
	org.bulletwounds = 0
	org.stabwounds = 0
	org.slashwounds = 0
	org.bruises = 0
	org.burns = 0
	org.explosionwounds = 0

	org.fear = 0
	org.fearadd = 0
	--//

	org.assimilated = 0
	org.berserk = 0
	org.noradrenaline = 0

	if IsValid(org.owner) then
		if org.owner:IsPlayer() and org.owner:Alive() then
			org.owner:SetHealth(100)
			org.owner:SetNetVar("wounds",{})
			org.owner:SetNetVar("arterialwounds",{})
		end

		org.owner:SetNetVar("zableval_masku", false)
	end

	org.allowholster = false
	
	org.just_damaged_bone = nil
	org.LodgedEntities = nil
	
	org.dmgstack = {}
	org.laststandPending = false
	org.laststandActive = false
	org.laststandUsed = false
	org.laststandToken = 0
	org.laststandExpire = 0
end)

hook.Add("Should Fake Up", "organism", function(ply)
	local org = ply.organism
	if org.otrub or org.fake or org.spine1 >= hg.organism.fake_spine1 or org.spine2 >= hg.organism.fake_spine2 or org.spine3 >= hg.organism.fake_spine3 or (org.lleg == 1 and org.rleg == 1) and org.berserk <= 0.3 or (org.blood < 2900) or org.consciousness <= 0.4 then
		return false
	end
end)

util.AddNetworkString("organism_send")
util.AddNetworkString("organism_sendply")
local CurTime = CurTime
local nullTbl = {}
local hg_developer = ConVarExists("hg_developer") and GetConVar("hg_developer") or CreateConVar("hg_developer",0,FCVAR_SERVER_CAN_EXECUTE,"Toggle developer mode (enables damage traces)",0,1)
local function send_organism(org, ply)
	if not IsValid(org.owner) then return end
	local sendtable = {}

	sendtable.alive = org.alive
	sendtable.otrub = org.otrub
	sendtable.owner = org.owner
	sendtable.stamina = org.stamina
	sendtable.immobilization = org.immobilization
	sendtable.adrenaline = org.adrenaline
	sendtable.adrenalineAdd = org.adrenalineAdd
	sendtable.analgesia = org.analgesia
	sendtable.lleg = org.lleg
	sendtable.rleg = org.rleg
	sendtable.rarm = org.rarm
	sendtable.larm = org.larm
	sendtable.lwrist = org.lwrist
	sendtable.rwrist = org.rwrist
	sendtable.lwristfracture = org.lwristfracture
	sendtable.rwristfracture = org.rwristfracture
	sendtable.pelvis = org.pelvis
	sendtable.disorientation = org.disorientation
	sendtable.brain = org.brain
	sendtable.lefteye = org.lefteye
	sendtable.righteye = org.righteye
	sendtable.throat = org.throat
	sendtable.kidneysL = org.kidneysL
	sendtable.kidneysR = org.kidneysR
	sendtable.major_vessels = org.major_vessels
	sendtable.teeth_broken = org.teeth_broken
	sendtable.o2 = org.o2
	sendtable.CO = org.CO
	sendtable.blood = org.blood
	sendtable.bloodtype = org.bloodtype
	sendtable.bleed = org.bleed
	sendtable.hurt = org.hurt
	sendtable.pain = org.pain
	sendtable.shock = org.shock
	sendtable.pulse = org.pulse
	sendtable.heartbeat = org.heartbeat
	sendtable.heartbeatTarget = org.heartbeatTarget
	sendtable.respiration = org.respiration
	sendtable.respirationTarget = org.respirationTarget
	sendtable.circulationStress = org.circulationStress
	sendtable.timeValue = org.timeValue
	sendtable.holdingbreath = org.holdingbreath
	sendtable.arteria = org.arteria
	sendtable.recoilmul = org.recoilmul
	sendtable.meleespeed = org.meleespeed
	sendtable.temperature = org.temperature
	sendtable.canmove = org.canmove
	sendtable.fear = org.fear
	sendtable.llegdislocation = org.llegdislocation
	sendtable.rlegdislocation = org.rlegdislocation
	sendtable.rarmdislocation = org.rarmdislocation
	sendtable.larmdislocation = org.larmdislocation
	sendtable.jawdislocation = org.jawdislocation
	sendtable.llegamputated = org.llegamputated
	sendtable.rlegamputated = org.rlegamputated
	sendtable.rarmamputated = org.rarmamputated
	sendtable.larmamputated = org.larmamputated
	sendtable.rhandamputated = org.rhandamputated
	sendtable.lhandamputated = org.lhandamputated
	sendtable.headamputated = org.headamputated
	sendtable.lungsfunction = org.lungsfunction
	sendtable.consciousness = org.consciousness
	sendtable.concussion = org.concussion
	sendtable.assimilated = org.assimilated
	sendtable.berserk = org.berserk
	sendtable.noradrenaline = org.noradrenaline
	sendtable.LodgedEntities = org.LodgedEntities
	sendtable.CantCheckPulse = org.CantCheckPulse

	sendtable.critical = org.critical
	sendtable.incapacitated = org.incapacitated
	sendtable.berserkActive2 = org.berserkActive2
	sendtable.noradrenalineActive = org.noradrenalineActive

	sendtable.superfighter = org.superfighter
	sendtable.panic = org.panic
	sendtable.psychostress = org.psychostress
	sendtable.combo_hemohypoxia = org.combo_hemohypoxia
	sendtable.combo_painhypovolemia = org.combo_painhypovolemia
	sendtable.rehab_otrub = org.rehab_otrub
	sendtable.medical_infection = org.medical_infection
	sendtable.medical_errors = org.medical_errors

	net.Start("organism_send")
	net.WriteTable(not hg_developer:GetBool() and sendtable or org)
	net.WriteBool(org.owner.fullsend)
	net.WriteBool(false)
	net.WriteBool(true)
	net.WriteBool(false)
	if IsValid(ply) and ply:IsPlayer() then
		net.Send(ply)
	else
		net.Broadcast()
	end
	if org.owner == ply or not IsValid(ply) or not ply:IsPlayer() then
		org.owner.fullsend = nil
	end
end

local function send_bareinfo(org)
	if not IsValid(org.owner) then return end
	local sendtable = {}

	sendtable.alive = org.alive
	sendtable.otrub = org.otrub
	sendtable.owner = org.owner
	sendtable.bloodtype = org.bloodtype
	sendtable.pulse = org.pulse
	sendtable.blood = org.blood
	sendtable.heartbeat = org.heartbeat
	sendtable.analgesia = org.analgesia
	sendtable.o2 = org.o2
	sendtable.lefteye = org.lefteye
	sendtable.righteye = org.righteye
	sendtable.throat = org.throat
	sendtable.kidneysL = org.kidneysL
	sendtable.kidneysR = org.kidneysR
	sendtable.major_vessels = org.major_vessels
	sendtable.teeth_broken = org.teeth_broken
	sendtable.timeValue = org.timeValue
	sendtable.superfighter = org.superfighter
	sendtable.lungsfunction = org.lungsfunction
	sendtable.lleg = org.lleg
	sendtable.rleg = org.rleg
	sendtable.rarm = org.rarm
	sendtable.larm = org.larm
	sendtable.lwrist = org.lwrist
	sendtable.rwrist = org.rwrist
	sendtable.lwristfracture = org.lwristfracture
	sendtable.rwristfracture = org.rwristfracture
	sendtable.llegdislocation = org.llegdislocation
	sendtable.rlegdislocation = org.rlegdislocation
	sendtable.rarmdislocation = org.rarmdislocation
	sendtable.larmdislocation = org.larmdislocation
	sendtable.jawdislocation = org.jawdislocation
	sendtable.llegamputated = org.llegamputated
	sendtable.rlegamputated = org.rlegamputated
	sendtable.rarmamputated = org.rarmamputated
	sendtable.larmamputated = org.larmamputated
	sendtable.rhandamputated = org.rhandamputated
	sendtable.lhandamputated = org.lhandamputated
	sendtable.headamputated = org.headamputated
	sendtable.LodgedEntities = org.LodgedEntities
	sendtable.berserkActive2 = org.berserkActive2
	sendtable.CantCheckPulse = org.CantCheckPulse
	sendtable.noradrenalineActive = org.noradrenalineActive
	sendtable.panic = org.panic
	sendtable.combo_hemohypoxia = org.combo_hemohypoxia
	sendtable.combo_painhypovolemia = org.combo_painhypovolemia
	sendtable.rehab_otrub = org.rehab_otrub

	local rf = RecipientFilter()
	--rf:AddAllPlayers()
	rf:AddPVS(org.owner:GetPos())
	if org.owner:IsPlayer() then rf:RemovePlayer(org.owner) end

	net.Start("organism_send")
	net.WriteTable(not hg_developer:GetBool() and sendtable or org)
	net.WriteBool(org.owner.fullsend)
	net.WriteBool(true)
	net.WriteBool(false)
	net.WriteBool(false)
	net.Send(rf)
end

hg.send_organism = send_organism
hg.send_bareinfo = send_bareinfo

local META = FindMetaTable("Player")
function META:IsBerserk()
	if !IsValid(self) then return false end
	if self:IsPlayer() and not self:Alive() then return false end

	local org = self.organism
	return org.berserkActive2 or false
end

function META:IsStimulated()
	if !IsValid(self) then return false end
	if self:IsPlayer() and not self:Alive() then return false end

	local org = self.organism
	return org.noradrenalineActive or false
end

local META2 = FindMetaTable("Entity")
function META2:IsBerserk()
	return false
end

function META2:IsStimulated()
	return false
end

local numerical = {
	"One.",
	"Two.",
	"Three.",
	"Four.",
	"Five.",
	"Six.",
	"Seven.",
	"Eight.",
	"Nine.",
	"Ten.",
	"Eleven.",
	"Twelve.",
	"Thirteen.",
	"Fourteen.",
	"Fifteen.",
	"Sixteen.",
	"Seventeen.",
	"Eighteen.",
	"Nineteen.",
	"Twenty."
}

hook.Add("HomigradDamage", "Berserk", function(ply, dmgInfo, hitgroup, ent)
	local attacker, victim = dmgInfo:GetAttacker(), ply
	if !attacker or !IsValid(attacker) or (IsValid(attacker) and !attacker:IsPlayer()) then
		attacker = ply:GetPhysicsAttacker()
	end

	if not IsValid(attacker) or not attacker:IsPlayer() then return end
	if not IsValid(victim) or not victim:IsPlayer() then return end
	if attacker == victim then return end
	if !attacker:IsBerserk() then return end

	timer.Simple(0, function()
		if IsValid(attacker) and IsValid(victim) and not victim:Alive() then
			attacker.BerserkKills = (attacker.BerserkKills or 0) + 1
			attacker:NotifyBerserk(numerical[attacker.BerserkKills] or (attacker.BerserkKills .. "."))

			attacker.organism.berserk = attacker.organism.berserk + 0.5
		end
	end)
end)

hook.Add("Org Think", "Main", function(owner, org, timeValue)
	if not IsValid(owner) then
		hg.organism.list[owner] = nil
		return
	end

	if owner:IsPlayer() and not owner:Alive() then return end

	local isPly = owner:IsPlayer()

	org.isPly = isPly

	if isPly or org.fakePlayer then
		if not org.fakePlayer then
			org.alive = owner:Alive()
		end
	else
		org.alive = false
	end

	org.needotrub = false
	org.needfake = false
	if isPly then
		org.ownerFake = org.FakeRagdoll and true
	else
		org.ownerFake = false
	end

	org.timeValue = timeValue
	org.incapacitated = false
	org.critical = false

	if isPly then
		module.stamina[2](owner, org, timeValue)
	end

	if isPly or org.fakePlayer then
		module.lungs[2](owner, org, timeValue)
	end

	if isPly then
		module.liver[2](owner, org, timeValue)
	end

	--module.blood[3](owner,org,timeValue)--arteria
	module.blood[2](owner, org, timeValue)
	local neckslit = false
	if org.arterialwounds then
		for i, wound in pairs(org.arterialwounds) do
			if wound[7] == "arteria" and wound[1] > 0 then
				neckslit = true
				break
			end
		end
	end
	org.neckslit = neckslit

	if isPly then
		module.pain[2](owner, org, timeValue)
		module.metabolism[2](owner, org, timeValue)
		module.concussion[2](owner, org, timeValue)
		module.random_events[2](owner, org, timeValue)
		module.psychophysiology[2](owner, org, timeValue)
		module.trauma_combo[2](owner, org, timeValue)
		module.medical_system[2](owner, org, timeValue)
	end
	module.pulse[2](owner, org, timeValue)

	if org.owner.PlayerClassName == "furry" then
		org.assimilated = 0
	end

	if org.owner.PlayerClassName != "furry" and org.furryinfected then
		org.assimilated = math.Approach(org.assimilated, 1, timeValue / 30 * org.pulse / 70)

		if org.assimilated == 1 then
			hg.Furrify(org.owner)

			org.furryinfected = false
		end
	else
		if (org.lightstun - CurTime()) <= 0 then
			org.assimilated = math.Approach(org.assimilated, 0, (timeValue / 60 * org.pulse / 70) * 6)
		end
	end

	if org.assimilated == 1 then
		org.assimilated = 0
		org.owner:SetPlayerClass("furry")
	end

	org.berserk = math.Approach(org.berserk, 0, timeValue / 60)
	org.noradrenaline = math.Approach(org.noradrenaline, 0, timeValue / 45)

	if org.berserk > 0 and !org.berserkActive then
		org.berserkActive = true

		owner.lastBerserkLaughSoundCD = CurTime() + 5

		timer.Simple(3.95, function()
			org.berserkActive2 = true
		end)
	elseif org.berserk <= 0 then
		org.berserkActive = false
		org.berserkActive2 = false
		owner.BerserkKills = nil
	end

	if org.noradrenaline > 0 and !org.noradrenalineActive then
		org.noradrenalineActive = true
	elseif org.noradrenaline <= 0 then
		org.noradrenalineActive = false
	end

	if (org.llegamputated or org.rlegamputated) and org.berserk <= 0.3 then
		org.needfake = true
	end

	if (org.rarmamputated or org.rhandamputated) and (org.larmamputated or org.lhandamputated) and owner:IsPlayer() then
		local hands = owner:GetWeapon("weapon_hands_sh")
		if owner:GetActiveWeapon() != hands then
			owner:SetActiveWeapon(hands)
		end
	end

	if isPly then
		local aimed = false

		local entities = ents.FindInCone(owner:EyePos(), owner:GetAimVector(), 128, math.cos(math.rad(90)))
		for i, ent in ipairs(entities) do
			if !ent:IsPlayer() then continue end
			if ent == owner then continue end

			if ishgweapon(ent:GetActiveWeapon()) and ent:GetAimVector():Dot((ent:EyePos() - owner:EyePos()):GetNormalized()) < -0.95 then
				aimed = true
			end
		end

		if aimed then
			owner.aimed_at = owner.aimed_at or 0
			owner.aimed_at = math.Approach(owner.aimed_at, 1, timeValue / 5)
			org.fearadd = org.fearadd + timeValue * 2
		else
			owner.aimed_at = owner.aimed_at or 0
			owner.aimed_at = math.Approach(owner.aimed_at, 0, timeValue / 5)
		end
	end

	if org.otrub then
		org.uncon_timer = org.uncon_timer or 0
		org.uncon_timer = org.uncon_timer + timeValue
	else
		org.uncon_timer = 0
	end

	local just_went_uncon = not org.otrub and org.needotrub
	local just_woke_up = not org.needotrub and org.otrub and (org.uncon_timer or 0) > 6
	if isPly and just_went_uncon then hook.Run("HG_OnOtrub", owner); hook.Run("PlayerDropWeapon", owner) end
	if isPly and just_woke_up then hook.Run("HG_OnWakeOtrub", owner) end

	if org.laststandActive then
		org.needotrub = false
		org.needfake = false
		org.otrub = false
		org.fake = false
		org.consciousness = math.max(org.consciousness or 0, 0.75)
		org.adrenaline = math.max(org.adrenaline or 0, 4)
		org.noradrenaline = 0
		org.heartstop = false
		org.lungsfunction = true
		org.shock = math.min(org.shock or 0, 25)
		org.immobilization = math.min(org.immobilization or 0, 10)

		if (org.laststandExpire or 0) <= CurTime() then
			org.laststandActive = false
			org.alive = false
			if isPly and owner:Alive() then
				owner:Kill()
			end
		end

		if isPly and IsValid(owner.FakeRagdoll) then
			hg.FakeUp(owner, true, true)
		end
	end

	org.canmove = (org.spine2 < hg.organism.fake_spine2 and org.spine3 < hg.organism.fake_spine3) and not org.otrub
	org.canmovehead = (org.spine3 < hg.organism.fake_spine3) and not org.otrub
	
	if not org.laststandActive then
		if not (org.canmove and org.canmovehead and (org.stun - CurTime()) < 0) then org.needfake = true end
		if (org.blood < 2700) then org.needfake = true end
		if org.neckslit and not org.otrub then org.needfake = true end
	end

	local just_went_uncon = not org.otrub and org.needotrub

	if org.posturing then //-- the decerebrate one
		local ent = hg.GetCurrentCharacter(org.owner)

		local rleg = ent:GetPhysicsObjectNum(ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_R_Foot")))
		local lleg = ent:GetPhysicsObjectNum(ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_L_Foot")))
		local rarm = ent:GetPhysicsObjectNum(ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_R_Hand")))
		local larm = ent:GetPhysicsObjectNum(ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_L_Hand")))

		local down = -ent:GetBoneMatrix(ent:LookupBone("ValveBiped.Bip01_Spine")):GetAngles():Forward()
		if IsValid(rleg) and IsValid(rarm) and IsValid(larm) and IsValid(lleg)then
			rleg:ApplyForceCenter(down * 500)
			lleg:ApplyForceCenter(down * 500)
			rarm:ApplyForceCenter(down * 500)
			larm:ApplyForceCenter(down * 500)
		end
	end

	if org.brain < 0.4 then
		local naturalHeal = org.thiamine > 0 and timeValue / 480 or timeValue / 1800
		-- full heal in ~30 minutes (really fast tho) -- Ну не идет столько раунд даже в каких-нибудь скраперсах ну какой даун это придумал
		-- 8 minutes with thiamine -- ДАЖЕ СТОЛЬКО НЕ ВСЕГДА ДЛИТСЯ

		org.thiamine = math.Approach(org.thiamine, 0, timeValue / 240)
		-- you'd need to give 1 thiamine each 4 minutes

		if org.liver < 1 then org.liver = math.Approach(org.liver, 0, naturalHeal) end
		if org.heart < 1 then org.heart = math.Approach(org.heart, 0, naturalHeal) end
		if org.stomach < 1 then org.stomach = math.Approach(org.stomach, 0, naturalHeal) end
		if org.intestines < 1 then org.intestines = math.Approach(org.intestines, 0, naturalHeal) end
		if org.kidneysL < 1 then org.kidneysL = math.Approach(org.kidneysL, 0, naturalHeal) end
		if org.kidneysR < 1 then org.kidneysR = math.Approach(org.kidneysR, 0, naturalHeal) end
		if org.throat < 1 then org.throat = math.Approach(org.throat, 0, naturalHeal) end
		if org.major_vessels < 1 then org.major_vessels = math.Approach(org.major_vessels, 0, naturalHeal * 0.5) end
		if org.lefteye < 1 then org.lefteye = math.Approach(org.lefteye, 0, naturalHeal * 0.25) end
		if org.righteye < 1 then org.righteye = math.Approach(org.righteye, 0, naturalHeal * 0.25) end
		if org.lungsR[1] < 1 then org.lungsR[1] = math.Approach(org.lungsR[1], 0, naturalHeal) end
		if org.lungsL[1] < 1 then org.lungsL[1] = math.Approach(org.lungsL[1], 0, naturalHeal) end
	end

	if org.otrub and isPly and org.owner:Alive() then
		//org.owner:ScreenFade(SCREENFADE.PURGE, color_black, 0.5, 0)
		//org.owner:ConCommand("soundfade 100 99999")
	end

	if not org.otrub and isPly and org.owner:Alive() then
		--org.owner:ConCommand("soundfade 0 1")
	end

	if just_went_uncon then
		org.owner.fullsend = true
	end

	if (not org.laststandActive) and org.brain > 0.05 then
		if math.random(600) < org.brain * 20 then
			org.needfake = true
		end
	end

	if org.neckslitSoundName and (org.otrub or org.needotrub) then
		if IsValid(org.neckslitSoundEnt) then
			org.neckslitSoundEnt:StopSound(org.neckslitSoundName)
		end
		if IsValid(owner) then
			owner:StopSound(org.neckslitSoundName)
		end
		org.neckslitSoundName = nil
		org.neckslitSoundEnt = nil
	end

	org.otrub = org.needotrub
	org.fake = org.needfake
	if org.laststandActive then
		org.otrub = false
		org.fake = false
	end

	if owner:IsPlayer() and (org.healthRegen or 0) < CurTime() then
		org.healthRegen = CurTime() + 30
		owner:SetHealth(math.min(owner:GetMaxHealth(), owner:Health() + math.max(1.5 - org.hurt, 0)))
	end

	org.health = owner:Health()
	local rag = owner:IsPlayer() and owner.FakeRagdoll or owner
	if IsValid(rag) and rag:IsRagdoll() and (not owner.lastFake or owner.lastFake == 0) then rag:SetCollisionGroup((rag:GetVelocity():LengthSqr() > (200*200)) and COLLISION_GROUP_NONE or COLLISION_GROUP_WEAPON) end
	if isPly then
		if org.otrub or org.fake then hg.Fake(owner,nil,true) end
		if not org.alive and owner:Alive() then owner:Kill() end
	end

	if not org.otrub and isPly then
		local mul = hg.likely_to_phrase(owner)

		if not org.likely_phrase then org.likely_phrase = 0 end

		org.likely_phrase = math.max(org.likely_phrase + math.Rand(0, mul) / 100, 0)
		//print(org.likely_phrase)
		if org.likely_phrase >= 1 and !hg.GetCurrentCharacter(owner):IsOnFire() then
			org.likely_phrase = 0

			org.monologue_cd = org.monologue_cd or 0

			local str = ""
			if org.monologue_cd <= CurTime() and math.random(6) == 1 then
				str = hg.get_status_monologue(owner)
				if str != "" then
					org.monologue_cd = CurTime() + math.Rand(22, 45)
				end
			end

			if str == "" then
				str = hg.get_status_message(owner)
			end

			if str != "" then
				local likely = hg.likely_to_phrase(owner)
				local phraseClr = Color(255, math.Clamp(1 / likely * 255, 0, 255), math.Clamp(1 / likely * 255, 0, 255), 255)
				-- (msg, delay, msgKey, showTime, func, clr)
				owner:Notify(str, 1, "phrase", 1, nil, phraseClr)
			end
		end
	end

	if !org.alive then org.otrub = true end

	if !org.alive then
		org.lungsfunction = false
		org.heartstop = true
	end

	time = CurTime()

	if IsValid(owner) then
		org.sendPlyTime = org.sendPlyTime or CurTime()
		if (org.sendPlyTime > time) and !just_went_uncon then return end
		org.sendPlyTime = CurTime() + 1 + (not isPly and 2 or 0)
		send_bareinfo(org)

		if isPly and owner:Alive() then
			send_organism(org, owner)
		end
	end
end)

hook.Add("Org Think", "regenerationberserk", function(owner, org, timeValue)
	if not owner:IsPlayer() or not owner:Alive() then return end
	if !owner:IsBerserk() then return end
	//if org.heartstop then return end

	org.blood = math.Approach(org.blood, 5000, timeValue * 60)

	for i, wound in pairs(org.wounds) do
		wound[1] = math.max(wound[1] - timeValue * 10,0)
	end

	for i, wound in pairs(org.arterialwounds) do
		wound[1] = math.max(wound[1] - timeValue * 10,0)
	end

	org.internalBleed = math.max(org.internalBleed - timeValue * 10, 0)

	local regen = timeValue / 120 * org.berserk

	org.lleg = math.max(org.lleg - regen, 0)
	org.rleg = math.max(org.rleg - regen, 0)
	org.rarm = math.max(org.rarm - regen, 0)
	org.larm = math.max(org.larm - regen, 0)
	org.chest = math.max(org.chest - regen, 0)
	org.pelvis = math.max(org.pelvis - regen, 0)
	org.spine1 = math.max(org.spine1 - regen, 0)
	org.spine2 = math.max(org.spine2 - regen, 0)
	org.spine3 = math.max(org.spine3 - regen, 0)
	org.skull = math.max(org.skull - regen, 0)

	org.liver = math.max(org.liver - regen, 0)
	org.intestines = math.max(org.intestines - regen, 0)
	org.heart = math.max(org.heart - regen, 0)
	org.stomach = math.max(org.stomach - regen, 0)
	org.lungsR[1] = math.max(org.lungsR[1] - regen, 0)
	org.lungsL[1] = math.max(org.lungsL[1] - regen, 0)
	org.lungsR[2] = math.max(org.lungsR[2] - regen, 0)
	org.lungsL[2] = math.max(org.lungsL[2] - regen, 0)
	org.brain = math.max(org.brain - regen, 0)

	org.hungry = 0

	org.pain = math.Approach(org.pain, 0, timeValue * 10)
	org.painadd = math.Approach(org.painadd, 0, timeValue * 10)
	org.avgpain = math.Approach(org.avgpain, 0, timeValue * 10)
	org.shock = math.Approach(org.shock, 0, timeValue * 10)
	org.immobilization = math.Approach(org.shock, 0, timeValue * 10)
	org.disorientation = math.Approach(org.disorientation, 0, timeValue * 10)

	org.lungsfunction = true
	org.heartstop = false

	owner:SetRunSpeed(math.min(500, 400 + (25 * org.berserk)))
end)

hook.Add("Org Think", "regenerationnoradrenaline", function(owner, org, timeValue)
	if not owner:IsPlayer() or not owner:Alive() then return end
	if org.noradrenaline <= 0 then return end
	
	local regen = timeValue / 60 * org.noradrenaline

	org.lungsR[1] = math.max(org.lungsR[1] - regen, 0)
	org.lungsL[1] = math.max(org.lungsL[1] - regen, 0)
	org.lungsR[2] = math.max(org.lungsR[2] - regen, 0)
	org.lungsL[2] = math.max(org.lungsL[2] - regen, 0)

	org.hungry = 0

	org.pain = math.Approach(org.pain, 0, regen * 10)
	org.painadd = math.Approach(org.painadd, 0, regen * 10)
	org.avgpain = math.Approach(org.avgpain, 0, regen * 10)
	org.shock = math.Approach(org.shock, 0, regen * 10)
	org.immobilization = math.Approach(org.immobilization, 0, regen * 10)
	org.disorientation = math.Approach(org.disorientation, 0, regen * 10)
	org.adrenaline = math.Approach(org.adrenaline, 5, regen * 100)
	org.analgesia = math.Approach(org.analgesia, 1, regen * 10)

	if org.noradrenaline > 2 then
		org.brain = math.Approach(org.brain, 0.3, timeValue / 60)
	end

	org.pulse = math.Approach(org.pulse, 70, regen * 10)
	org.heartbeat = math.Approach(org.heartbeat, 220, regen * 10)

	org.lungsfunction = true
	org.heartstop = false
end)

concommand.Add("hg_organism_setvalue", function(ply, cmd, args)
	if not ply:IsAdmin() then return end

	if not args[3] then
		if isbool(ply.organism[args[1]]) then
			ply.organism[args[1]] = tonumber(args[2]) != 0
		else
			ply.organism[args[1]] = tonumber(args[2])
		end
	end

	if args[3] then
		for i,pl in pairs(player.GetListByName(args[3])) do
			if isbool(pl.organism[args[1]]) then
				pl.organism[args[1]] = tonumber(args[2]) != 0
			else
				pl.organism[args[1]] = tonumber(args[2])
			end
		end
	end
end)

concommand.Add("hg_organism_setvalue2", function(ply, cmd, args)
	if not ply:IsAdmin() then return end

	ply.organism[args[1]][tonumber(args[2])] = tonumber(args[3])
end)

concommand.Add("hg_setpain", function(ply, cmd, args)
	if ply ~= Entity(0) and not ply:IsAdmin() then return end

	local painValue = tonumber(args[1])
	if not painValue then return end
	painValue = math.Clamp(painValue, 0, 150)

	local function applyPain(target)
		if not IsValid(target) or not target.organism then return end
		local org = target.organism
		org.avgpain = painValue
		org.pain = painValue
		org.painadd = 0
		target.fullsend = true
		send_organism(org, target)
	end

	if args[2] then
		for _, pl in pairs(player.GetListByName(args[2])) do
			applyPain(pl)
		end
	else
		if IsValid(ply) and ply ~= Entity(0) then
			applyPain(ply)
		end
	end
end)

concommand.Add("hg_organism_eye", function(ply, cmd, args)
	if ply ~= Entity(0) and not ply:IsAdmin() then return end

	local side = string.lower(tostring(args[1] or ""))
	local organKey = (side == "left" or side == "l") and "lefteye" or ((side == "right" or side == "r") and "righteye" or nil)
	if not organKey then return end

	local target = ply
	if args[2] then
		for _, pl in pairs(player.GetListByName(args[2])) do
			target = pl
			break
		end
	end

	if not IsValid(target) or not target.organism then return end

	local dmgInfo = DamageInfo()
	dmgInfo:SetDamage(1)
	dmgInfo:SetDamageType(DMG_BULLET)
	dmgInfo:SetAttacker((ply ~= Entity(0) and IsValid(ply)) and ply or target)
	dmgInfo:SetInflictor((ply ~= Entity(0) and IsValid(ply)) and ply or target)
	dmgInfo:SetDamagePosition(target:EyePos())
	dmgInfo:SetDamageForce(target:EyeAngles():Forward() * 1000)

	hg.organism.input_list[organKey](target.organism, nil, 1, dmgInfo)
	target.fullsend = true
	send_organism(target.organism, target)
end)

concommand.Add("hg_organism_clear", function(ply, cmd, args)
	if not ply:IsAdmin() then return end

	if not args[1] then
		hg.organism.Clear(ply.organism)
	end

	if args[1] then
		for i,pl in pairs(player.GetListByName(args[1])) do
			hg.organism.Clear(pl.organism)
		end
	end
end)

hook.Add("SetupMove", "hg-speed", function(ply, mv) end) --mv:SetMaxClientSpeed(100) --mv:SetMaxSpeed(100)

hook.Add("StartCommand","hg_lol",function(ply,cmd)
	if ply.organism.otrub and ply:Alive() then
		cmd:ClearMovement()
	end
end)

hook.Add("PlayerDeath","next-respawn-full",function(ply)
	ply.fullsend = true
	ply:StopSound(hg_laststand_drone_sound)
	ply:StopSound(hg_laststand_active_sound)
end)

hook.Add("HG_OnWakeOtrub", "afterOtrub", function( owner )
	owner.organism.after_otrub = true
	local str = math.random(3) == 1 and hg.get_status_monologue(owner) or hg.get_status_message(owner)
	if str == "" then
		str = hg.get_status_message(owner)
	end
	owner.organism.after_otrub = nil
	//print(str)
	-- (msg, delay, msgKey, showTime, func, clr)
	timer.Simple(0.1,function()
		if not IsValid(owner) then return end
		owner:Notify(str, 1, "wake", 1, nil, Color(255, math.Clamp(1 / hg.likely_to_phrase(owner) * 255, 0, 255), math.Clamp(1 / hg.likely_to_phrase(owner) * 255, 0, 255)) )
	end)

	owner.organism.fearadd = owner.organism.fearadd + 5

	owner:SendLua("system.FlashWindow()")
end)

hook.Add("HG_OnOtrub", "fearful", function( plya )// ЧЕ
	local ent = hg.GetCurrentCharacter(plya)
	for i,ply in ipairs(ents.FindInSphere(ent:GetPos(),256)) do
		if not ply:IsPlayer() or not ply.organism or plya == ply then continue end

		local tr = {}
		tr.start = ply:GetPos()
		tr.endpos = ent:GetPos()
		tr.filter = {ply,ent}
		if not util.TraceLine(tr).Hit then
			ply.organism.adrenalineAdd = ply.organism.adrenalineAdd + 0.3
			ply.organism.fearadd = ply.organism.fearadd + 0.3
		end
	end
end)

hook.Add("HG_OnOtrub", "organism-laststand-roll", function(ply)
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
	local org = ply.organism
	if not org then return end
	if org.laststandActive or org.laststandPending or org.laststandUsed then return end

	if math.Rand(0, 1) > hg_laststand_chance:GetFloat() then return end

	org.laststandUsed = true
	org.laststandPending = true
	org.laststandToken = (org.laststandToken or 0) + 1
	local token = org.laststandToken

	local ent = hg.GetCurrentCharacter(ply)
	if not IsValid(ent) then ent = ply end
	ply:EmitSound(hg_laststand_drone_sound, 78, 100, 1, CHAN_STATIC)
	timer.Simple(0, function()
		if not IsValid(ply) then return end
		local ent2 = hg.GetCurrentCharacter(ply)
		if not IsValid(ent2) then ent2 = ply end
		ent2:EmitSound(hg_laststand_drone_sound, 78, 100, 1, CHAN_STATIC)
	end)

	timer.Simple(hg_laststand_drone_time:GetFloat(), function()
		if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
		local currentOrg = ply.organism
		if not currentOrg or currentOrg.laststandToken ~= token or not currentOrg.laststandPending then return end
		if not currentOrg.otrub and not currentOrg.needotrub then
			currentOrg.laststandPending = false
			return
		end

		beginLastStand(ply, currentOrg, token)
	end)
end)

local unlucky_dislocations = {
	"Why can't I fix this goddamn dislocation...",
	"Please... why is it so hard.",
	"Just go back in place already...",
	"This is irritating",
	"I should try again",
}

local finally_fixed = {
	"Finally.",
	"That was harder than I thought",
	"One dislocation away.",
}

local function get_observe_target_key(target)
	if not IsValid(target) then return nil end
	return target:EntIndex()
end

function hg.MarkAfflictionObserved(observer, target, limb)
	if not IsValid(observer) or not IsValid(target) or not limb then return end

	local targetKey = get_observe_target_key(target)
	if not targetKey then return end

	observer.hgObservedAfflictions = observer.hgObservedAfflictions or {}
	observer.hgObservedAfflictions[targetKey] = observer.hgObservedAfflictions[targetKey] or {}
	observer.hgObservedAfflictions[targetKey][limb] = CurTime()
end

local function fixlimb(org, key, fixer)
	local profession = string.lower(tostring(fixer.Profession or ""))
	local medRoleBonus = 0
	if profession == "doctor" then medRoleBonus = 100 end
	if profession == "surgeon" then medRoleBonus = 120 end
	if profession == "medic" then medRoleBonus = 70 end
	if profession == "paramedic" then medRoleBonus = 75 end
	local isLimb = (key == "lleg" or key == "rleg" or key == "larm" or key == "rarm")
	local fullyStabilized = isLimb and org[key.."stabilized"]
	local threshold = (97 + (fixer != org.owner and (fixer.organism and fixer.organism.pain or 0) or 0) - (org.analgesia * 50 + org.painkiller * 15) - (fixer != org.owner and 30 or 0) - (fixer.tries or 0) * 10 - medRoleBonus - (org.owner == fixer and (IsValid(org.owner.FakeRagdoll) or (org.owner.Crouching and org.owner:Crouching())) and 10 or 0))
	local successChance = math.Clamp(100 - threshold, 5, 95)

	if fullyStabilized then
		-- Properly stabilized arm/leg should reduce with high reliability.
		successChance = math.max(successChance, 90)
	end

	if math.random(100) <= successChance then
		org[key.."dislocation"] = false
		org[key.."dislocation_since"] = nil
		org[key.."stabilized"] = false
		org.painadd = org.painadd + (fullyStabilized and (2 * math.random(1, 2)) or (5 * math.random(1, 3)))
		org.fearadd = org.fearadd + (fullyStabilized and 0.05 or 0.1)

		org.owner:EmitSound("physics/flesh/flesh_impact_hard6.wav", 65)

		if fixer == org.owner and (fixer.tries or 0) > 3 and math.random(3) == 1 then
			fixer:Notify(finally_fixed[math.random(#finally_fixed)], 1, "dislocations_unlucky", 1, nil, Color(255, 255, 255, 255))
		end

		fixer.tries = 0
	else
		fixer.tries = (fixer.tries or 0) + 1
		org.painadd = org.painadd + (fullyStabilized and (6 * math.random(1, 2)) or (15 * math.random(1, 3)))

		org.fearadd = org.fearadd + (fullyStabilized and 0.12 or 0.3)

		org.owner:EmitSound("physics/body/body_medium_impact_soft"..math.random(7)..".wav", 65)
		
		if fixer.Profession != "doctor" and (not fullyStabilized) and math.random(5) == 1 then
			local dmgInfo = DamageInfo()
			dmgInfo:SetDamage(50)
			dmgInfo:SetDamageType(DMG_CLUB)
			hg.organism.input_list[key.."down"](org.owner.organism, 1, 6, dmgInfo, 0, vector_up)
		end

		if fixer == org.owner and fixer.tries > 3 and math.random(3) == 1 then
			fixer:Notify(unlucky_dislocations[math.random(#unlucky_dislocations)], 1, "dislocations_unlucky", 1, nil, Color(255, 255, 255, 255))
		end
	end
end

local function can_fix_dislocation(org, key, fixer)
	if key == "lleg" or key == "rleg" then return true end
	if org[key.."stabilized"] then return true end
	if IsValid(fixer) then
		local limbName = ({
			lleg = "left leg",
			rleg = "right leg",
			larm = "left arm",
			rarm = "right arm",
			jaw = "jaw",
		})[key] or "injury"
		fixer:Notify("Stabilize the " .. limbName .. " with a bandage before reduction.", 2, "need_stabilization", 0, nil, Color(255, 210, 210))
	end
	return false
end

concommand.Add("hg_fixdislocation", function(ply, cmd, args)
	local fixer = ply

	if math.Round(tonumber(args[2])) == 1 then
		ply = hg.eyeTrace(fixer).Entity
	end

	if !IsValid(ply) or !ply.organism then return end

	ply = ply.organism.owner

	local org = ply.organism
	if !fixer:Alive() or !org or fixer.organism.otrub then return end
	if (fixer.tried_fixing_limb or 0) > CurTime() then return end
	if !fixer.organism.canmove or !fixer.organism.canmovehead or fixer.organism.pain > 60 then return end
	fixer.tried_fixing_limb = CurTime() + fixer.organism.pain / 30

	if math.Round(tonumber(args[1])) == 1 then
		if org.llegdislocation then
			if can_fix_dislocation(org, "lleg", fixer) then
				fixlimb(org, "lleg", fixer)
			end
		elseif org.rlegdislocation then
			if can_fix_dislocation(org, "rleg", fixer) then
				fixlimb(org, "rleg", fixer)
			end
		end
	elseif math.Round(tonumber(args[1])) == 2 then
		if org.larmdislocation then
			if can_fix_dislocation(org, "larm", fixer) then
				fixlimb(org, "larm", fixer)
			end
		elseif org.rarmdislocation then
			if can_fix_dislocation(org, "rarm", fixer) then
				fixlimb(org, "rarm", fixer)
			end
		end
	elseif math.Round(tonumber(args[1])) == 3 then
		if org.jawdislocation then
			if can_fix_dislocation(org, "jaw", fixer) then
				fixlimb(org, "jaw", fixer)
			end
		end
	end
end)

hook.Add("OnEntityWaterLevelChanged", "ClearBlood", function(ent, old, new)
	if new >= 2 then
		if ent:IsOnFire() then ent:Extinguish() end
		ent:RemoveAllDecals()
	end
end)
