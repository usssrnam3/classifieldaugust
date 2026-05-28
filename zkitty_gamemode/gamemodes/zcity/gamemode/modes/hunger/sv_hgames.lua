local MODE = MODE

local deathmatch_nozone = ConVarExists("deathmatch_nozone") and GetConVar("deathmatch_nozone") or CreateConVar("deathmatch_nozone", 0, FCVAR_REPLICATED, "Allows to disable deathmatch mode zone.", 0, 1)

MODE.name = "hgames"
MODE.PrintName = "Hunger Games"

MODE.LootSpawn = true
MODE.LootOnTime = true
MODE.LootDivTime = 200 -- change maybe, review

MODE.GuiltDisabled = true
MODE.randomSpawns = true

MODE.ForBigMaps = true
MODE.Chance = 0.1

MODE.LootTable = {
	{15, {
		{8,"weapon_smallconsumable"},
		{8,"weapon_bigconsumable"},
		{8,"weapon_tourniquet"},
		{8,"weapon_bandage_sh"},
		{6,"weapon_painkillers"},
		{5,"weapon_bloodbag"},
		{3,"hg_flashlight"},
		{3,"weapon_bigbandage_sh"},
		{2,"weapon_medkit_sh"},

		{0.2,"weapon_morphine"},
		{0.2,"weapon_mannitol"},
		{0.5,"weapon_naloxone"},
		{0.1,"weapon_fentanyl"},
		{0.9,"weapon_betablock"},
		{0.5,"weapon_adrenaline"},

		{3,"ent_armor_mask2"},
		{5, "ent_armor_helmet2"},
	}},
	{20,{
		{2,"weapon_pocketknife"},

		{0.9,"weapon_hg_axe"},
		{0.5,"weapon_hg_machete"},
		{0.4,"weapon_hg_sledgehammer"},
		{0.43, "weapon_chainsaw"},
	}},
	{20,{
		{10,"*sight*"},
		{7,"*barrel*"},

		{7,"ent_armor_helmet7"},
		{5,"ent_armor_vest7"},
		{8, "ent_armor_helmet2"},
	}},
	{20,{
		{6,"*sight*"},
		{5,"*barrel*"},

		{3,"weapon_mp-80"},
		{3,"weapon_makarov"},
		{3,"weapon_ruger"},
		{2,"weapon_tokarev"},
		{4,"weapon_revolver2"},
		{5,"weapon_px4beretta"},
		{7,"weapon_grach"},
		{5,"weapon_m1911"},
		{5,"weapon_m9beretta"},
		{5,"weapon_fn45"},
	}},
	{20, {
		{3,"weapon_hk_usp"},
		{3,"weapon_glock17"},
		{3,"weapon_cz75"},
		{3,"weapon_px4beretta"},

		{8,"weapon_deagle"},
		{8,"weapon_colt9mm"},

		{3,"weapon_doublebarrel_short"},
		{3,"weapon_doublebarrel"},
		{3, "weapon_flintlock"},
	}},
	{25,{
		{5,"ent_armor_vest3"},
		{5,"ent_armor_helmet1"},
		{2,"ent_armor_vest4"},
		{2, "ent_armor_helmet5"},
	}},
	{25, {
		{4,"weapon_remington870"},

		{4,"weapon_hg_molotov_tpik"},
		{4,"weapon_hg_pipebomb_tpik"},

		{7,"weapon_mini14"},
		{7,"weapon_kar98"},
		{7,"weapon_ar_pistol"},
		{6,"weapon_draco"},
		{5,"weapon_mp5"},
		{5,"weapon_m3greasegun"},
		{5,"weapon_m16a2"},
		{5,"weapon_xm1014"},
		{5,"weapon_saiga12"},
		{3,"weapon_svd"},
		{3,"weapon_spas12"},
		{3,"weapon_hk416"},
		{1,"weapon_m249"},

		{5,"weapon_mp18"},
		{5,"weapon_mp7"},
		{5,"weapon_sks"},
		{5,"weapon_ar15"},
		{5,"weapon_ac556"},

		{4,"weapon_vpo136"},
		{5,"weapon_musket"},
		{4,"weapon_vpo136"},
		{3,"weapon_sr25"},
	}},
}
-- MODE.MapSize = mapsize

util.AddNetworkString("hgames_start")
util.AddNetworkString("hgames_end")

function MODE:CanLaunch()
    return true
end

function MODE:Intermission()
	game.CleanUpMap()

	local poses = {}
	for k, ply in player.Iterator() do
		if ply:Team() == TEAM_SPECTATOR then
			continue
		end
		
		ApplyAppearance(ply)
		ply:SetupTeam(0)
		table.insert(poses, ply:GetPos())
	end

	local centerpoint = Vector(0, 0, 0)
	for i, pos in ipairs(poses) do
		centerpoint:Add(pos)
	end
	centerpoint:Div(#poses)

	local dist = 0
	for i, pos in ipairs(poses) do
		local dist2 = pos:Distance(centerpoint)
		if dist < dist2 then
			dist = dist2
		end
	end

	zonepoint = centerpoint
	zonedistance = dist
	
	net.Start("hgames_start")
		net.WriteVector(zonepoint)
		net.WriteFloat(zonedistance)
		net.WriteFloat(zb.ROUND_START or CurTime())
	net.Broadcast()
end

function MODE:CheckAlivePlayers()
	local AlivePlyTbl = {
	}
	for _, ply in player.Iterator() do
		if not ply:Alive() then continue end
		if ply.organism and ply.organism.incapacitated then continue end
		AlivePlyTbl[#AlivePlyTbl + 1] = ply
	end
	return AlivePlyTbl
end

function MODE:ShouldRoundEnd()
	return (#zb:CheckAlive(true) <= 1)
end

local function MakeDissolver(ent, position, dissolveType)
    local Dissolver = ents.Create("env_entity_dissolver")
    timer.Simple(5, function()
        if IsValid(Dissolver) then Dissolver:Remove() end
    end)
	if !IsValid(Dissolver) then return end
    Dissolver.Target = "dissolve"..ent:EntIndex()
    Dissolver:SetKeyValue("dissolvetype", dissolveType)
    Dissolver:SetKeyValue("magnitude", 0)
    Dissolver:SetPos(position)
    Dissolver:SetPhysicsAttacker(ent)
    Dissolver:Spawn()
    ent:SetName(Dissolver.Target)
	ent:Fire("Open")
    Dissolver:Fire("Dissolve", Dissolver.Target, 0)
    Dissolver:Fire("Kill", "", 0.1)
    return Dissolver
end

function MODE:RoundStart()

	for _, ply in player.Iterator() do
		if not ply:Alive() then continue end
		ply:SetSuppressPickupNotices(true)
		ply.noSound = true
		ply:Give("weapon_hands_sh")

		local inv = ply:GetNetVar("Inventory")
		inv["Weapons"]["hg_sling"] = true
		ply:SetNetVar("Inventory", inv)
		
		ply:Give("weapon_bandage_sh")
		ply:Give("weapon_tourniquet")

		ply:SelectWeapon("weapon_hands_sh")

		if ply.organism then ply.organism.recoilmul = 0.5 end

		timer.Simple(0.1, function() ply.noSound = false end)
		ply:SetSuppressPickupNotices(false)
		zb.GiveRole(ply, "Выживший", Color(190,15,15))
		ply:SetNetVar("CurPluv", "pluvboss")
	end
end

local cooldown = CurTime()
hook.Add("Think","bober",function(ply)
	local rnd = CurrentRound()
	if not rnd or rnd.name != "hgames" then return end
	if (zb.ROUND_START or CurTime()) + 20 > CurTime() then return end
	if cooldown > CurTime() then return end
	if deathmatch_nozone:GetBool() then return end
	cooldown = CurTime() + 0.5

	local pos = zonepoint
	local radius = MODE.GetZoneRadius()
	
	if not radius then return end
	
	local radiussqr = radius * radius
	
	for i, ent in ents.Iterator() do
		if pos:DistToSqr(ent:GetPos()) > radiussqr then
			if ent:IsPlayer() then
				if ent:Alive() then
					hg.Fake(ent, nil, nil, true)
				end
				
				continue
			end

			if hgIsDoor(ent) then
				if !ent:GetNoDraw() then
					hgBlastThatDoor(ent)
				end

				continue
			end
			
			if string.find(ent:GetClass(), "prop_") and !hg.expItems[ent:GetModel()] then
				MakeDissolver(ent, ent:GetPos(), 0)
			end
		end
	end
end)

function MODE:GiveWeapons()
end

function MODE:GiveEquipment()
end

function MODE:RoundThink()
end

function MODE:PlayerDeath(ply)
	if zb.ROUND_STATE == 1 then
		ply:GiveSkill(-0.1)
	end
end

function MODE:CanSpawn()
end

function MODE:EndRound()
	local playersharm = {}
	for ply, tbl in pairs(zb.HarmDone) do
		for attacker, harm in pairs(tbl) do
			playersharm[attacker] = (playersharm[attacker] or 0) + harm
		end
	end

	local most_violent_player
	local curharm = 0
	for ply, harm in pairs(playersharm) do
		if harm > curharm then
			most_violent_player = ply
			curharm = harm
		end
	end

	timer.Simple(2,function()
		net.Start("hgames_end")
		local ent = zb:CheckAlive(true)[1]
		
		if IsValid(ent) then
			ent:GiveExp(math.random(150,200))
			ent:GiveSkill(math.Rand(0.2,0.3))
		end

		if IsValid(most_violent_player) then
			most_violent_player:GiveExp(math.random(150,200))
			most_violent_player:GiveSkill(math.Rand(0.2,0.3))
		end

		net.WriteEntity(IsValid(ent) and ent:Alive() and ent or NULL)
		net.WriteEntity(IsValid(most_violent_player) and most_violent_player or NULL)
		net.Broadcast()
	end)
end