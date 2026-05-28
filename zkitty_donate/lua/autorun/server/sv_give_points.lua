concommand.Add("igs_give", function(ply, cmd, args)
	if not IsValid(ply) then return end
	
	if not ply:IsSuperAdmin() and not ply:IsAdmin() then
		ply:ChatPrint("Недостаточно прав! Требуется Admin.")
		return
	end
	
	if #args < 2 then
		ply:ChatPrint("Использование: igs_give <ник> <количество>")
		return
	end
	
	local amount = tonumber(args[#args])
	if not amount then
		ply:ChatPrint("Неверное количество поинтов!")
		return
	end
	
	table.remove(args, #args)
	local target_name = table.concat(args, " ")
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
	
	if found_ply.AddIGSFunds then
		found_ply:AddIGSFunds(amount, "Admin give from " .. ply:Nick())
		
		ply:ChatPrint("Вы выдали " .. amount .. " поинтов игроку " .. found_ply:Nick())
		found_ply:ChatPrint("Вам выдали " .. amount .. " поинтов от " .. ply:Nick())
		
		for _, admin in ipairs(player.GetAll()) do
			if admin:IsSuperAdmin() and admin ~= ply then
				admin:ChatPrint("[ADMIN] " .. ply:Nick() .. " выдал " .. amount .. " поинтов игроку " .. found_ply:Nick())
			end
		end
	else
		ply:ChatPrint("Ошибка: система IGS не загружена для этого игрока!")
	end
end)
