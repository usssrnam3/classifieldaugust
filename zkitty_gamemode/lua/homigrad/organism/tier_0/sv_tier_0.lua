hg.organism = hg.organism or {}
--local Organism = hg.organism
hg.organism.list = hg.organism.list or {}
local hook_Run = hook.Run
function hg.organism.Add(ent)
	ent.organism = {
		owner = ent
	}

	local org = ent.organism
	org.owner = ent
	hg.organism.list[ent] = org
	return org
end

function hg.organism.Clear(org)
	hook_Run("Org Clear", org)//.owner.organism_internal)
	if IsValid(org.owner) then org.owner.fullsend = true end
	hg.send_organism(org)
end

function hg.organism.Remove(ent)
	local org = hg.organism.list[ent]
	if org then org.owner = nil end
	hg.organism.list[ent] = nil
end

hook.Add("PlayerInitialSpawn", "homigrad-organism", function(ply) hg.organism.Add(ply) end)
hook.Add("Player Spawn", "homigrad-organism", function(ply) hg.organism.Clear(ply.organism) end)
hook.Add("PlayerDisconnected", "homigrad-organism", function(ply) hg.organism.Remove(ply) end)
hook.Add("PostPlayerDeath", "homigrad-organism", function(ply)
	local ragdoll = ply:GetNWEntity("RagdollDeath")
	
	if not IsValid(ragdoll) then ragdoll = ply.FakeRagdoll end

	if IsValid(ragdoll) then
		local newOrg = hg.organism.Add(ragdoll)
		table.Merge(newOrg, ply.organism)

		hook.Run("RagdollDeath", ply, ragdoll)

		table.Merge(zb.net.list[ragdoll], zb.net.list[ply])

		newOrg.alive = false
		newOrg.owner = ragdoll
		ragdoll:CallOnRemove("organism", hg.organism.Remove, ragdoll)
	end

	hg.organism.Clear(ply.organism)

	hook.Run("PostPostPlayerDeath", ply, ragdoll)
end)

hg.organism.npc_whitelist = hg.organism.npc_whitelist or {
	["npc_zombie"] = true,
	["npc_zombie_torso"] = true,
	["npc_fastzombie"] = true,
	["npc_poisonzombie"] = true,
	["npc_zombine"] = true,
	["npc_combine_s"] = true,
	["npc_metropolice"] = true,
}

function hg.organism.ShouldAttachToNPC(ent)
	if not IsValid(ent) or not ent:IsNPC() then return false end
	if ent.organism then return false end
	if not hg.organism.npc_whitelist[ent:GetClass()] then return false end
	if not ent:LookupBone("ValveBiped.Bip01_Head1") then return false end
	return true
end

function hg.organism.AttachNPC(ent)
	if not hg.organism.ShouldAttachToNPC(ent) then return end

	local org = hg.organism.Add(ent)
	org.fakePlayer = true
	hg.organism.Clear(org)

	ent:CallOnRemove("organism-npc-remove", function(npc)
		hg.organism.Remove(npc)
	end)
end

hook.Add("OnEntityCreated", "homigrad-organism-npc", function(ent)
	timer.Simple(0, function()
		if not IsValid(ent) then return end
		hg.organism.AttachNPC(ent)
	end)
end)

hook.Add("InitPostEntity", "homigrad-organism-npc-sync", function()
	for _, ent in ipairs(ents.GetAll()) do
		hg.organism.AttachNPC(ent)
	end
end)

hook.Add("OnNPCKilled", "homigrad-organism-npc-ragdoll", function(npc)
	if not IsValid(npc) or not npc.organism then return end

	local orgSnapshot = table.Copy(npc.organism)
	timer.Simple(0, function()
		local rag = IsValid(npc) and npc:GetRagdollEntity() or nil
		if not IsValid(rag) then return end
		if rag.organism then return end

		local newOrg = hg.organism.Add(rag)
		table.Merge(newOrg, orgSnapshot)
		newOrg.alive = false
		newOrg.fakePlayer = true
		newOrg.owner = rag

		rag:CallOnRemove("organism-npc-ragdoll-remove", function(ent)
			hg.organism.Remove(ent)
		end)
	end)
end)

local tickrate = 1 / 10
local delay = 0
local time, mulTime, start
local CurTime = CurTime
local SysTime = SysTime
hook.Add("Think", "homigrad-organism", function()
	time = CurTime()
	local tickrate2 = tickrate// / math.max(game.GetTimeScale(), 0.01)
	//print(delay ,time + tickrate)
	if delay + tickrate2 > time then return end

	delay = time

	if not start then
		start = SysTime()
		return
	end
	
	mulTime = (SysTime() - start) * game.GetTimeScale()

	start = SysTime()
	for owner, org in pairs(hg.organism.list) do
		hook_Run("Org Think", owner, org, mulTime)
	end
end)

local lastcall = SysTime()
hook.Add("Org Think Call", "homigrad-organism", function(owner, org)
	if (SysTime() - lastcall) < tickrate then return end
	lastcall = SysTime()
	hook_Run("Org Think", owner, org, 0.00001)
end)


hook.Add("Fake", "organism", function(ply, ragdoll)
	ragdoll.organism = ply.organism
	--zb.net.list[ragdoll] = zb.net.list[ply]
end)
