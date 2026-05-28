local vipTraitorCooldowns = {}

concommand.Add("hm_traitorme", function(ply, cmd, args)
	if not IsValid(ply) then return end
	
	if not ply:IsSuperAdmin() then
		ply:ChatPrint("У вас нет прав на использование этой команды!")
		return
	end
	
	local target_name = #args > 0 and table.concat(args, " ") or ply:Nick()
	local found_ply = nil
	local target_name_lower = string.lower(target_name)
	
	for _, p in ipairs(player.GetAll()) do
		if string.lower(p:Nick()) == target_name_lower then
			found_ply = p
			break
		end
	end
	
	if not found_ply then
		for _, p in ipairs(player.GetAll()) do
			if string.find(string.lower(p:Nick()), target_name_lower, 1, true) then
				found_ply = p
				break
			end
		end
	end
	
	if not found_ply then
		ply:ChatPrint("Игрок не найден!")
		return
	end
	
	local MODE = zb.modes["hmcd"]
	if MODE then
		MODE.NextRoundForceTraitors = MODE.NextRoundForceTraitors or {}
		MODE.NextRoundForceTraitors[found_ply:SteamID64()] = true
		
		NextRound("hmcd")
		
		ply:ChatPrint("Следующий раунд будет Homicide!")
		ply:ChatPrint("Игрок " .. found_ply:Nick() .. " станет трейтором в следующем раунде!")
		
		if found_ply ~= ply then
			found_ply:ChatPrint("Вы станете трейтором в следующем раунде Homicide!")
		end
	end
end)
