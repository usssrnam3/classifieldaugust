local min, max, Clamp, Approach = math.min, math.max, math.Clamp, math.Approach

hg.organism.module.psychophysiology = {}
local module = hg.organism.module.psychophysiology

module[1] = function(org)
	org.panic = 0
	org.psychostress = 0
	org.nextpanicphrase = 0
	org.nextpanicshake = 0
	org.nextnearpanicphrase = 0
	org.nextwitnesspanicphrase = 0
end

local panic_phrases = {
	"My hands are shaking...",
	"I can't focus, not now...",
	"I'm panicking...",
	"I need to calm down...",
	"I can't think straight..."
}

local near_miss_phrases = {
	"Shit! That was close...",
	"Bullets are flying past me!",
	"I almost got hit...",
	"Too close, too close..."
}

local witness_kill_phrases = {
	"Oh god... they killed him...",
	"I just saw that happen...",
	"This is getting out of control...",
	"I need to get out of here..."
}

module[2] = function(owner, org, timeValue)
	if not org.alive then
		org.panic = 0
		org.psychostress = 0
		return
	end

	if org.otrub then
		org.panic = Approach(org.panic, 0, timeValue * 2)
		org.psychostress = Approach(org.psychostress, 0, timeValue)
		return
	end

	local o2 = org.o2 and org.o2[1] or 30
	local bloodStress = Clamp((3000 - org.blood) / 1200, 0, 1.3)
	local oxygenStress = Clamp((12 - o2) / 12, 0, 1.4)
	local painStress = Clamp((org.pain - 45) / 40, 0, 1.2)
	local shockStress = Clamp((org.shock - 20) / 45, 0, 1.0)
	local bleedStress = Clamp(org.bleed / 4, 0, 1.0)
	local brainStress = Clamp((org.brain - 0.1) / 0.4, 0, 1.0)

	local sedative = Clamp((org.analgesia * 0.35) + (org.tranquilizer * 0.5) + (org.painkiller * 0.15), 0, 1.5)
	local targetStress = max(0, bloodStress + oxygenStress + painStress + shockStress + bleedStress + brainStress - sedative)

	org.psychostress = Approach(org.psychostress, targetStress, (targetStress > org.psychostress and timeValue * 0.6 or timeValue * 0.3))

	local targetPanic = Clamp(org.psychostress / 2.2, 0, 1.5)
	org.panic = Approach(org.panic, targetPanic, (targetPanic > org.panic and timeValue * 0.35 or timeValue * 0.2))

	if org.panic > 0.2 then
		org.fearadd = min((org.fearadd or 0) + timeValue * 0.25 * org.panic, 3)
	end

	if org.panic > 0.65 then
		local sev = org.panic - 0.55
		org.disorientation = min((org.disorientation or 0) + timeValue * 0.9 * sev, 10)
		org.immobilization = min((org.immobilization or 0) + timeValue * 0.75 * sev, 70)
	end

	if org.panic > 1 and (org.nextpanicshake or 0) < CurTime() then
		org.nextpanicshake = CurTime() + math.Rand(3.5, 7)
		owner:ViewPunch(AngleRand(-0.35, 0.35))
	end

	if org.isPly and org.panic > 0.75 and (org.nextpanicphrase or 0) < CurTime() then
		org.nextpanicphrase = CurTime() + math.random(22, 38)
		owner:Notify(panic_phrases[math.random(#panic_phrases)], 8, "panic_state", 0)
	end
end

local function get_panic_org(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end
	if not ply.organism then return nil end
	if not ply:Alive() then return nil end
	local org = ply.organism
	if not org.alive or org.otrub then return nil end
	return org
end

local function add_panic_event(org, panicAdd, stressAdd, fearAdd)
	if not org then return end
	org.panic = Clamp((org.panic or 0) + (panicAdd or 0), 0, 1.5)
	org.psychostress = Clamp((org.psychostress or 0) + (stressAdd or 0), 0, 2.2)
	org.fearadd = min((org.fearadd or 0) + (fearAdd or 0), 3)
end

local function is_opposite_team(a, b)
	if not IsValid(a) or not IsValid(b) then return false end
	if not a:IsPlayer() or not b:IsPlayer() then return false end
	return a:Team() ~= b:Team()
end

hook.Add("HG_BulletNearMiss", "hg_psychophysiology_near_miss", function(target, attacker, distance)
	if not IsValid(target) or target == attacker then return end

	local org = get_panic_org(target)
	if not org then return end

	local dist = tonumber(distance) or 120
	local distMul = 1 - Clamp((dist - 18) / 90, 0, 1)
	local panicAdd = 0.04 + 0.11 * distMul
	local stressAdd = 0.08 + 0.22 * distMul
	local fearAdd = 0.04 + 0.12 * distMul

	add_panic_event(org, panicAdd, stressAdd, fearAdd)

	if org.isPly and (org.nextnearpanicphrase or 0) < CurTime() then
		org.nextnearpanicphrase = CurTime() + math.random(9, 15)
		target:Notify(near_miss_phrases[math.random(#near_miss_phrases)], 5, "panic_near_miss", 0)
	end
end)

hook.Add("PlayerDeath", "hg_psychophysiology_witness_kill", function(victim, inflictor, attacker)
	if not IsValid(victim) then return end

	local victimPos = victim:EyePos()
	local now = CurTime()

	for _, observer in ipairs(player.GetAll()) do
		if observer == victim or observer == attacker then continue end
		if is_opposite_team(observer, victim) then continue end
		local org = get_panic_org(observer)
		if not org then continue end
		if (observer._hgNextWitnessPanic or 0) > now then continue end

		local observerChar = hg.GetCurrentCharacter and hg.GetCurrentCharacter(observer) or observer
		local observerPos = IsValid(observerChar) and observerChar:EyePos() or observer:EyePos()
		local dist = observerPos:Distance(victimPos)
		if dist > 1200 then continue end

		local tr = util.TraceLine({
			start = observerPos,
			endpos = victimPos,
			mask = MASK_SHOT,
			filter = {observer, observerChar, victim, attacker}
		})
		if tr.Hit then continue end

		local distMul = 1 - Clamp(dist / 1200, 0, 1)
		local panicAdd = 0.12 + 0.25 * distMul
		local stressAdd = 0.20 + 0.45 * distMul
		local fearAdd = 0.12 + 0.20 * distMul

		observer._hgNextWitnessPanic = now + 0.8
		add_panic_event(org, panicAdd, stressAdd, fearAdd)

		if org.isPly and (org.nextwitnesspanicphrase or 0) < now then
			org.nextwitnesspanicphrase = now + math.random(12, 20)
			observer:Notify(witness_kill_phrases[math.random(#witness_kill_phrases)], 6, "panic_witness_kill", 0)
		end
	end
end)
