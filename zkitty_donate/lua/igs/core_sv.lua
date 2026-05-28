local PLAYER = FindMetaTable("Player")
function PLAYER:AddIGSFunds(amount, note, callback)
	IGS.Transaction(self:SteamID64(),amount,note,function()
		local newbal = self:IGSFunds() + amount
		self:SetIGSVar("igs_balance", newbal)

		if amount > 0 then
			local tt = IGS.TotalTransaction(self) + amount
			self:SetIGSVar("igs_total_transactions", tt)

			self:SetIGSVar("igs_lvl", IGS.LVL.GetByCost( tt ):LVL())
		end

		if callback then
			callback(newbal)
		end
	end)
end

local vipItems = {
	["vip_3days"] = true,
	["vip_14days"] = true,
	["vip_30days"] = true,
	["vip_3months"] = true,
}

local vipProtectedGroups = {
	["admin"] = true,
	["operator"] = true,
	["superadmin"] = true,
}

local vipDbFile = "igs_vip_ranks.txt"

local function vipLoadDB()
	if not file.Exists(vipDbFile, "DATA") then
		file.Write(vipDbFile, "{}")
	end
	return util.JSONToTable(file.Read(vipDbFile, "DATA")) or {}
end

local function isVIPProtected(ply)
	return vipProtectedGroups[ply:GetUserGroup()] == true
end

local function doGiveVIP(ply)
	if not IsValid(ply) then return end
	if ply:GetUserGroup() == "vip" then return end
	if isVIPProtected(ply) then return end
	ULib.ucl.addUser(ply:SteamID(), {}, {}, "vip")
	ULib.ucl.saveData()
	ply:ChatPrint("Вам выдана группа VIP!")
end

-- Восстановление VIP при заходе на сервер
hook.Add("IGS.PlayerPurchasesLoaded", "CheckVIPGroupOnJoin", function(pl, purchases)
	if not purchases then return end
	timer.Simple(3, function()
		if not IsValid(pl) then return end
		if isVIPProtected(pl) then return end
		local hasVIP = false
		for uid in pairs(vipItems) do
			if purchases[uid] then hasVIP = true break end
		end
		if hasVIP then
			local db = vipLoadDB()
			if db[pl:SteamID64()] then
				doGiveVIP(pl)
			end
		end
	end)
end)

-- Дополнительная проверка через ULib хук (срабатывает после загрузки UCL)
hook.Add("ULibPlayerInitialSpawn", "VIP_RestoreAfterULib", function(pl)
	timer.Simple(1, function()
		if not IsValid(pl) then return end
		if isVIPProtected(pl) then return end
		
		local db = vipLoadDB()
		if not db[pl:SteamID64()] then return end
		
		-- Проверяем есть ли активные VIP покупки
		local purchases = pl:GetVar("igs_purchases", {})
		local hasVIP = false
		for uid in pairs(vipItems) do
			if purchases[uid] then hasVIP = true break end
		end
		
		if hasVIP and pl:GetUserGroup() ~= "vip" then
			doGiveVIP(pl)
		end
	end)
end)

hook.Add("IGS.PlayerActivatedItem", "AutoGiveVIPGroup", function(pl, ITEM, iPurchID)
	if not vipItems[ITEM:UID()] then return end
	doGiveVIP(pl)
end)

hook.Add("IGS.PlayerPurchasedItem", "VIP_SaveToDB", function(pl, ITEM)
	if not vipItems[ITEM:UID()] then return end
	local db = vipLoadDB()
	db[pl:SteamID64()] = true
	file.Write(vipDbFile, util.TableToJSON(db))
	doGiveVIP(pl)
end)

hook.Add("IGS.PlayerDonate", "VIP_RestoreOnDonate", function(pl)
	if not IsValid(pl) then return end
	if isVIPProtected(pl) then return end
	local db = vipLoadDB()
	if not db[pl:SteamID64()] then return end
	local purchases = pl:GetVar("igs_purchases", {})
	for uid in pairs(vipItems) do
		if purchases[uid] then
			doGiveVIP(pl)
			return
		end
	end
end)

local function checkVIPExpiry(pl)
	if not IsValid(pl) then return end
	if pl:GetUserGroup() ~= "vip" then return end
	if isVIPProtected(pl) then return end
	local purchases = pl:GetVar("igs_purchases", {})
	local hasVIP = false
	for uid in pairs(vipItems) do
		if purchases[uid] then hasVIP = true break end
	end
	if not hasVIP then
		local db = vipLoadDB()
		db[pl:SteamID64()] = nil
		file.Write(vipDbFile, util.TableToJSON(db))
		ULib.ucl.addUser(pl:SteamID(), {}, {}, "user")
		ULib.ucl.saveData()
		pl:ChatPrint("Ваш VIP истёк.")
	end
end

timer.Create("VIP_ExpiryCheck", 3600, 0, function()
	for _, pl in ipairs(player.GetAll()) do
		checkVIPExpiry(pl)
	end
end)

function IGS.LoadPlayerPurchases(pl,cb)
	IGS.GetPlayerPurchases(pl:SteamID64(), function(dat)
		if #dat == 0 and IsValid(pl) then
			hook.Run("IGS.PlayerPurchasesLoaded",pl)
			pl:SetIGSVar("igs_purchases", {})
			return
		end

		local purchases = {}
		local networked = {}

		for i = 1,#dat do
			local uid = dat[i]["Item"]
			purchases[uid] = (purchases[uid] or 0) + 1

			if IGS.GetItemByUID(uid).networked then
				networked[uid] = (networked[uid] or 0) + 1
			end
		end

		if IsValid(pl) then
			pl:SetVar("igs_purchases",purchases)

			IGS.nw.WaitForPlayer(pl, function()
				pl:SetIGSVar("igs_purchases", networked)
			end)

			hook.Run("IGS.PlayerPurchasesLoaded",pl,purchases)
		end

		if cb then cb(purchases) end
	end)
end

function IGS.GivePurchase(pl, sItemUID)
	local ITEM = IGS.GetItemByUID(sItemUID)

	local purchases = pl:GetVar("igs_purchases",{})
	purchases[sItemUID] = (purchases[sItemUID] or 0) + 1

	pl:SetVar("igs_purchases",purchases)

	if ITEM.networked then
		local tab = pl:GetIGSVar("igs_purchases") or {}
		tab[sItemUID] = (tab[sItemUID] or 0) + 1
		pl:SetIGSVar("igs_purchases", tab)
	end

	ITEM:OnActivate(pl)
	return ITEM
end

function IGS.PlayerActivateItem(pl, sItemUID, fCallback)
	local ITEM = IGS.GetItemByUID(sItemUID)

	IGS.StoreLocalPurchase(pl:SteamID64(), sItemUID, ITEM:Term(), function(iPurchID)
		IGS.GivePurchase(pl, sItemUID)
		hook.Run("IGS.PlayerActivatedItem", pl, ITEM, iPurchID)
		if fCallback then fCallback(iPurchID) end
	end)
end
IGS.PlayerActivatedItem = IGS.PlayerActivateItem

function IGS.PlayerPurchasedItemByUID(pl, item_uid, cb)
	local afterBuy = function(invDbID_or_iPurchID)
		local id = invDbID_or_iPurchID

		local ITEM = IGS.GetItem(item_uid)
		if ITEM then
			ITEM:Buy(pl)
			hook.Run("IGS.PlayerPurchasedItem", pl, ITEM, id)
		end

		hook.Run("IGS.PlayerPurchasedItemUID", pl, item_uid, id)
		if cb then cb(true, id) end
	end

	if IGS.C.Inv_Enabled then
		IGS.AddToInventory(pl, item_uid, afterBuy)
	else
		IGS.PlayerActivateItem(pl, item_uid, afterBuy)
	end
end

function IGS.PlayerPurchasedItem(pl, ITEM, cb)
	IGS.PlayerPurchasedItemByUID(pl, ITEM:UID(), function(_, err_or_id)
		if cb then cb(err_or_id) end
	end)
end

local trans = {
	["COUP_DOESNT_EXIST"] = "Купон не существует!",
	["COUP_EXPIRED"]      = "Срок действия купона истек!",
	["COUP_ACTIVATED"]    = "Купон уже активирован!",
}

local coupons_errors = setmetatable({proxy = {}},{
	__newindex = function(self, sCoupon, sErrorCode)
		self.proxy[sCoupon] = sErrorCode

		timer.Create("IGS.CouponsCacheCleanup",60,1,function()
			table.Empty(self.proxy)
		end)
	end,
	__index = function(self, sCoupon)
		local err_code = self.proxy[sCoupon]
		if err_code then
			return trans[err_code]
		end
	end
})

function IGS.PlayerActivateCoupon(pl, sCoupon, cb)
	cb = cb or function() end

	if coupons_errors[sCoupon] then
		cb(false, coupons_errors[sCoupon])
		return
	end

	IGS.GetCoupon(sCoupon,function(c,expired,used)
		local err_code =
			not c   and "COUP_DOESNT_EXIST" or
			expired and "COUP_EXPIRED" or
			used    and "COUP_ACTIVATED"

		if err_code then
			coupons_errors[sCoupon] = err_code
			cb(false, coupons_errors[sCoupon])
			return
		end

		IGS.DeactivateCoupon(pl:SteamID64(),sCoupon,function(affected)
			coupons_errors[sCoupon] = "COUP_ACTIVATED"

			if not affected then
				cb(false, "Купон уже активирован. Кстати, это очень(!) редкая ошибка. Сообщите администрации, тут должна была вылезти другая")
				return
			end

			IGS.UpdatePlayerName(pl:SteamID64(),pl:Nick())
			pl:AddIGSFunds(c.Value,"C: " .. sCoupon,function()
				cb(true)
			end)
		end)
	end)
end

local function CreateInvStructure(pl)
	pl.igs_inv = {
		MAP  = {},
		LIST = {}
	}
end

local function insertInvData(pl,iId,sItem)
	local d = {
		ID     = iId,
		Item   = sItem,
	}

	pl.igs_inv.MAP[iId] = d
	d.listid = table.insert(pl.igs_inv.LIST,d)
end

function IGS.Inventory(pl,bMap)
	return pl.igs_inv and pl.igs_inv[bMap and "MAP" or "LIST"]
end

local f = function() end

function IGS.AddToInventory(pl,sUid,fOnFinish_)
	IGS.StoreInventoryItem(function(inserted_id)
		if not IGS.Inventory(pl) then
			CreateInvStructure(pl)
		end

		insertInvData(pl,inserted_id,sUid)

		if fOnFinish_ then
			fOnFinish_(inserted_id)
		end
	end, pl:SteamID64(),sUid)
end

function IGS.LoadInventory(pl,cb)
	IGS.FetchInventory(function(d)
		cb = cb or f
		if #d == 0 then cb() return end

		CreateInvStructure(pl)

		for _,v in ipairs(d) do
			insertInvData(pl,v.ID,v.Item)
		end

		cb(pl.igs_inv)
	end, pl:SteamID64())
end

local function GetPlayerInventoryItemLocally(pl, invDbID)
	local inv_map  = IGS.Inventory(pl,"map")
	local inv_list = IGS.Inventory(pl)

	if (not inv_map) then return false end

	local t = inv_map[invDbID]
	if (not t) then return false end

	function t:Delete()
		assert(inv_map[invDbID],"Итем #" .. invDbID .. " не существует (уже удален?)")

		inv_map[invDbID] = nil
		table.remove(inv_list, t.listid)

		for i = t.listid,#inv_list do
			inv_list[i].listid = i
		end
	end

	return t
end

function IGS.DeletePlayerInventoryItemLocally(pl, invDbID)
	local t = GetPlayerInventoryItemLocally(pl, invDbID)
	if (not t) then return false end

	t:Delete()

	return t
end

function IGS.PlayerEjectItem(cb, pl, invDbID)
	cb = cb or f

	local tRemoved = IGS.DeletePlayerInventoryItemLocally(pl, invDbID)
	if (not tRemoved) then
		cb(false)
		return
	end

	IGS.DeleteInventoryItem(function(ok)
		if (not ok) then
			return cb(false)
		end

		local pos = LocalToWorld( Vector(50,0,35),Angle(0,0,0), pl:GetPos(),pl:GetAngles() )
		local ent = IGS.CreateGift(tRemoved.Item, pl, pos)

		cb(ent)
	end, invDbID)
end

function IGS.IsInventoryOverloaded(pl)
	return #(IGS.Inventory(pl) or {}) >= 100
end
