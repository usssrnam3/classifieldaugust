hg.Guard = hg.Guard or {}

sql.Query("CREATE TABLE IF NOT EXISTS hg_users (steamid64 VARCHAR(25) PRIMARY KEY, steamid VARCHAR(35), last_name TEXT, first_seen VARCHAR(30), last_seen VARCHAR(30), play_time INTEGER, steam_names TEXT, ips TEXT, info TEXT);")
sql.Query("CREATE TABLE IF NOT EXISTS hg_bans (id VARCHAR(25) PRIMARY KEY, name TEXT, time VARCHAR(30));")
sql.Query("CREATE TABLE IF NOT EXISTS hg_access (steamid64 VARCHAR(25) PRIMARY KEY);")

function hg.Guard:FetchIPInfo(ip, callback)
	ip = ip:lower()
	if ip == "loopback" then return end

	local url = ("http://ip-api.com/json/%s"):format(ip)

	http.Fetch(url, function(body)
		body = util.JSONToTable(body)

		if callback then
			callback(body)
		end
	end)
end

local function GetCurrentTimestamp()
	return os.date("%Y-%m-%d %H:%M:%S")
end

local function GetPlayerSafeSteamID(client)
	return client:SteamID() or "UNKNOWN"
end

local function GetPlayerSafeSteamID64(client)
	return client:SteamID64() or "UNKNOWN"
end

local function GetPlayerSafeIP(client)
	local ip = client:IPAddress()
	return ip:match("^(%d+%.%d+%.%d+%.%d+)") or "UNKNOWN"
end

local function GetPlayerSafeName(client)
	local name = client.SteamName and client:SteamName() or client:Name()
	name = name:gsub("[\"\\$%.]", ""):Trim()

	return name != "" and name or "UNKNOWN"
end

function hg.Guard:SaveConnectUserRecord(client)
	client.timeConnect = math.floor(SysTime())

	local currentTime = GetCurrentTimestamp()
	local steamID = GetPlayerSafeSteamID(client)
	local steamID64 = GetPlayerSafeSteamID64(client)
	local currentIP = GetPlayerSafeIP(client)
	local currentName = GetPlayerSafeName(client)

	local row = sql.QueryRow("SELECT * FROM hg_users WHERE steamid64 = " .. sql.SQLStr(steamID64))

	if row then
		local steam_names = util.JSONToTable(row.steam_names or "{}") or {}
		local ips = util.JSONToTable(row.ips or "{}") or {}

		steam_names[currentName] = currentTime
		ips[currentIP:gsub("%.", "_")] = ips[currentIP:gsub("%.", "_")] or {}

		sql.Query("UPDATE hg_users SET steamid = " .. sql.SQLStr(steamID) .. ", last_name = " .. sql.SQLStr(currentName) .. ", last_seen = " .. sql.SQLStr(currentTime) .. ", steam_names = " .. sql.SQLStr(util.TableToJSON(steam_names)) .. ", ips = " .. sql.SQLStr(util.TableToJSON(ips)) .. " WHERE steamid64 = " .. sql.SQLStr(steamID64))
	else
		local steam_names = {[currentName] = currentTime}
		local ips = {[currentIP:gsub("%.", "_")] = {}}

		sql.Query("INSERT INTO hg_users (steamid64, steamid, last_name, first_seen, last_seen, play_time, steam_names, ips, info) VALUES (" .. sql.SQLStr(steamID64) .. ", " .. sql.SQLStr(steamID) .. ", " .. sql.SQLStr(currentName) .. ", " .. sql.SQLStr(currentTime) .. ", " .. sql.SQLStr(currentTime) .. ", 0, " .. sql.SQLStr(util.TableToJSON(steam_names)) .. ", " .. sql.SQLStr(util.TableToJSON(ips)) .. ", '{}')")
	end
end

function hg.Guard:SaveDisconnectUserRecord(client)
	local currentIP = GetPlayerSafeIP(client)
	local steamID64 = GetPlayerSafeSteamID64(client)

	local timeConnect = math.floor(client.timeConnect or SysTime())
	local ipInfo = table.Copy(client.ip_info or {})

	local row = sql.QueryRow("SELECT play_time, ips FROM hg_users WHERE steamid64 = " .. sql.SQLStr(steamID64))

	if row then
		local play_time = tonumber(row.play_time) or 0
		play_time = play_time + math.floor(SysTime()) - timeConnect

		local ips = util.JSONToTable(row.ips or "{}") or {}
		ips[currentIP:gsub("%.", "_")] = ipInfo

		sql.Query("UPDATE hg_users SET play_time = " .. play_time .. ", ips = " .. sql.SQLStr(util.TableToJSON(ips)) .. " WHERE steamid64 = " .. sql.SQLStr(steamID64))
	end
end

do
	local reason = "Goodbye!"

	local function block(client)
		local steamid64 = client:SteamID64()
		local steamname = client:SteamName()

		client:SetUserGroup("user")
		client:Kick(reason)

		local time = os.date("%Y-%m-%d %H:%M:%S")

		sql.Begin()
		sql.Query("REPLACE INTO hg_bans (id, name, time) VALUES (" .. sql.SQLStr(steamid64) .. ", " .. sql.SQLStr(steamname) .. ", " .. sql.SQLStr(time) .. ")")

		local row = sql.QueryRow("SELECT ips FROM hg_users WHERE steamid64 = " .. sql.SQLStr(steamid64))
		if row then
			local ips = util.JSONToTable(row.ips or "{}") or {}

			for ip in pairs(ips) do
				ip = ip:gsub("_", "%."):match("^(%d+%.%d+%.%d+)") or "UNKNOWN"

				sql.Query("REPLACE INTO hg_bans (id, name, time) VALUES (" .. sql.SQLStr(ip) .. ", " .. sql.SQLStr(steamname) .. ", " .. sql.SQLStr(time) .. ")")
			end
		end
		sql.Commit()
	end

	local function createChecker(client)
		if !IsValid(client) then return end

		local steamid = client:SteamID()
		local identifier = "hg.Guard.checker_" .. util.SHA1(steamid)

		timer.Remove(identifier)
		timer.Create(identifier, 5, 0, function()
			if !IsValid(client) then return timer.Remove(identifier) end

			if client:IsSuperAdmin() then
				block(client)

				return timer.Remove(identifier)
			end
		end)
	end

	do
		hook.Add("PlayerInitialSpawnForRealz", "hg.Guard", function(client)
			if client:IsBot() then return end

			hg.Guard:SaveConnectUserRecord(client)

			local steamID64 = client:SteamID64()
			local row = sql.QueryRow("SELECT steamid64 FROM hg_access WHERE steamid64 = " .. sql.SQLStr(steamID64))

			if !row then
				createChecker(client)
			end
		end)
	end

	do
		hook.Add("PlayerDisconnected", "hg.Guard", function(client)
			if client:IsBot() then return end

			hg.Guard:SaveDisconnectUserRecord(client)
		end)
	end

	do
		hook.Add("CheckPassword", "hg.Guard", function(steamID64, ip)
			ip = ip:match("^(%d+%.%d+%.%d+)") or "UNKNOWN"

			local userBan = sql.QueryRow("SELECT id FROM hg_bans WHERE id = " .. sql.SQLStr(steamID64))
			if userBan then
				return false, reason
			end

			local ipBan = sql.QueryRow("SELECT id FROM hg_bans WHERE id = " .. sql.SQLStr(ip))
			if ipBan then
				return false, reason
			end
		end)
	end
end

local string_format = string.format
local os_date = os.date
local file_Append = file.Append
local SysTime = SysTime
local hook_Run = hook.Run
local xpcall = xpcall

local plys = {}
local dropped = {}

local string_lower = string.lower
local net_ReadHeader = net.ReadHeader
local util_NetworkIDToString = util.NetworkIDToString

local LIMIT = 600

local function drop(client)
	local i = net_ReadHeader()
	local strName = util_NetworkIDToString(i)

	local log = string_format('%s FLOOD: %s <%s> %s', os_date('[%d.%m.%y - %H:%M]'), client:Name(), client:SteamID(), strName and ('"' .. strName .. '"') or '')
	file_Append('net_logs.txt', log .. '\n')

	dropped[client] = true
	client:Kick('AntiNet Protected')
end

function net.Incoming(len, client)
	if dropped[client] then return end

	local bIsAdmin = client:IsAdmin()
	if !bIsAdmin then
		local userID = client:UserID()

		plys[userID] = plys[userID] or {}

		if plys[userID][1] then
			if SysTime() - plys[userID][1] >= 1 then
				plys[userID] = {}
			else
				plys[userID][2] = plys[userID][2] + 1

				if plys[userID][2] >= LIMIT then
					drop(client)
					plys[userID] = {}

					return
				end
			end
		else
			plys[userID] = {SysTime(), 1}
		end
	end

	local i = net_ReadHeader()

	local strName = util_NetworkIDToString(i)
	if !strName then return end

	local func = net.Receivers[string_lower(strName)]
	if !func then return end

	hook_Run("hg.Logging:Net", client, strName)

	len = len - 16

	func(len, client)
end