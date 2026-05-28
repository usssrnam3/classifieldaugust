local MODE = MODE

MODE.name = "medieval"
MODE.start_time = 20
MODE.buymenu = false

MODE.ROUND_TIME = 300

MODE.Chance = 0.04

function MODE.GuiltCheck(Attacker, Victim, add, harm, amt)
	return 1, true
end

function MODE:CanLaunch()
	return true
end

MODE.ForBigMaps = true

util.AddNetworkString("medieval_start")
function MODE:Intermission()
	game.CleanUpMap()

	for i, ply in player.Iterator() do
		ply:SetupTeam(ply:Team())
	end

	net.Start("medieval_start")
	net.Broadcast()
end

function MODE:CheckAlivePlayers()
	return zb:CheckAliveTeams(true)
end

function MODE:ShouldRoundEnd()
	local endround, winner = zb:CheckWinner(self:CheckAlivePlayers())
	return endround
end

function MODE:RoundStart()
	for k,ply in player.Iterator() do
		ply:Freeze(false)
	end
	
	-- Сразу разрешаем движение
	for k,ply in player.Iterator() do
		if ply:Alive() then
			ply:SetMoveType(MOVETYPE_WALK)
		end
	end
end

function MODE:GetPlySpawn(ply)
end

function MODE:GiveEquipment()
	timer.Simple(0.1,function()
		local medievalWeapons = {
			"weapon_hg_halberd",
			"weapon_hg_shortsword_evil",
			"weapon_dagger",
			"weapon_hg_sword",
			"weapon_hg_warhammer"
		}
		
		for _, ply in player.Iterator() do
			if not ply:Alive() then continue end
			
			local inv = ply:GetNetVar("Inventory")
			inv["Weapons"] = inv["Weapons"] or {}
			ply:SetNetVar("Inventory",inv)

			ply:SetSuppressPickupNotices(true)
			ply.noSound = true

			if ply:Team() == 1 then
				ply:SetPlayerClass("default")
				zb.GiveRole(ply, "White Knight", Color(200,200,200))
				
				ply:SetModel("models/players/an_cc_genericknight_0.mdl")
				ply:SetPlayerColor(Vector(1, 1, 1))
				
				local randomWeapon = medievalWeapons[math.random(#medievalWeapons)]
				ply:Give(randomWeapon)
				
				local p = ply
				timer.Simple(1, function()
					if IsValid(p) then
						p:SetModel("models/players/an_cc_genericknight_0.mdl")
						p:SetPlayerColor(Vector(1, 1, 1))
					end
				end)
			else
				ply:SetPlayerClass("default")
				zb.GiveRole(ply, "Red Knight", Color(190,0,0))
				
				ply:SetModel("models/kerosenn/dark_souls_2/enemies/heide_knight//ds2_heide_knight_pm.mdl")
				ply:SetPlayerColor(Vector(0.8, 0.1, 0.1))
				
				local randomWeapon = medievalWeapons[math.random(#medievalWeapons)]
				ply:Give(randomWeapon)
				
				local p = ply
				timer.Simple(1, function()
					if IsValid(p) then
						p:SetModel("models/kerosenn/dark_souls_2/enemies/heide_knight//ds2_heide_knight_pm.mdl")
						p:SetPlayerColor(Vector(0.8, 0.1, 0.1))
					end
				end)
			end
			
			ply:Give("weapon_medkit_sh")
			ply:Give("weapon_painkillers")
			
			-- Убран weapon_melee (combat knife)
			ply.organism.allowholster = true

			local hands = ply:Give("weapon_hands_sh")
			ply:SelectWeapon("weapon_hands_sh")

			timer.Simple(0.1,function()
				if IsValid(ply) then
					ply.noSound = false
				end
			end)

			ply:SetSuppressPickupNotices(false)
		end
	end)
end

function MODE:RoundThink()
end

function MODE:GetTeamSpawn()
	return zb.TranslatePointsToVectors(zb.GetMapPoints( "HMCD_MEDIEVAL_RED" )), zb.TranslatePointsToVectors(zb.GetMapPoints( "HMCD_MEDIEVAL_WHITE" ))
end

function MODE:CanSpawn()
end

util.AddNetworkString("medieval_roundend")
function MODE:EndRound()
	timer.Simple(2,function()
		net.Start("medieval_roundend")
		net.Broadcast()
	end)
	local endround, winner = zb:CheckWinner(self:CheckAlivePlayers())
	for k,ply in player.Iterator() do
		if ply:Team() == winner then
			ply:GiveExp(math.random(15,30))
			ply:GiveSkill(math.Rand(0.1,0.15))
		else
			ply:GiveSkill(-math.Rand(0.05,0.1))
		end
		ApplyAppearance(ply, nil, nil, nil, true)
		ply:SetPlayerColor(Vector(1, 1, 1))
	end
end

function MODE:PlayerDeath(ply)
end
