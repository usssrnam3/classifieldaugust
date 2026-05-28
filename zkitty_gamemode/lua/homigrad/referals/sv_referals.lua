util.AddNetworkString("ZCity_Referral_Open")
util.AddNetworkString("ZCity_Referral_Use")
sql.Query("CREATE TABLE IF NOT EXISTS zcity_referrals (SteamID64 VARCHAR(20) PRIMARY KEY, Promo VARCHAR(20), InvitedCount INTEGER, History TEXT)")
sql.Query("CREATE TABLE IF NOT EXISTS zcity_referral_users (SteamID64 VARCHAR(20) PRIMARY KEY, UsedPromo VARCHAR(20))")
local chars = {'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'K', 'L', 'M', 'N', 'O', 'P'}
local function GeneratePromo(ply)
    local id = tostring(ply:AccountID())
    local r = ''
    for i = 1, #id do
        local v = tonumber(id:sub(i, i)) + 1
        r = r .. (chars[v] or 'X')
    end
    return r
end

local function GetReferralData(ply)
    local sid = ply:SteamID64()
    local data = sql.QueryRow("SELECT * FROM zcity_referrals WHERE SteamID64 = " .. sql.SQLStr(sid))
    if not data then
        local promo = GeneratePromo(ply)
        sql.Query("INSERT INTO zcity_referrals (SteamID64, Promo, InvitedCount, History) VALUES (" .. sql.SQLStr(sid) .. ", " .. sql.SQLStr(promo) .. ", 0, '[]')")
        return {
            Promo = promo,
            InvitedCount = 0,
            History = {}
        }
    end
    return {
        Promo = data.Promo,
        InvitedCount = tonumber(data.InvitedCount) or 0,
        History = util.JSONToTable(data.History or "[]") or {}
    }
end

local function HasUsedPromo(ply)
    local sid = ply:SteamID64()
    local data = sql.QueryRow("SELECT UsedPromo FROM zcity_referral_users WHERE SteamID64 = " .. sql.SQLStr(sid))
    return data and data.UsedPromo or false
end

local function OpenMenu(ply)
    local data = GetReferralData(ply)
    local used = HasUsedPromo(ply)
    net.Start("ZCity_Referral_Open")
    net.WriteString(data.Promo)
    net.WriteUInt(data.InvitedCount, 32)
    net.WriteString(util.TableToJSON(data.History))
    net.WriteBool(used ~= false)
    net.Send(ply)
end

util.AddNetworkString("ZCity_Referral_Open")
net.Receive("ZCity_Referral_Open", function(len, ply)
    OpenMenu(ply)
end)

net.Receive("ZCity_Referral_Use", function(len, ply)
    local code = net.ReadString()
    if not code or code == "" then return end
    if HasUsedPromo(ply) then
        ply:SendLua([[chat.AddText("Вы уже использовали промокод!")]])
        return
    end

    local myData = GetReferralData(ply)
    if myData.Promo == code then
        ply:SendLua([[chat.AddText("Вы не можете использовать свой собственный промокод!")]])
        return
    end

    local ownerData = sql.QueryRow("SELECT * FROM zcity_referrals WHERE Promo = " .. sql.SQLStr(code))
    if not ownerData then
        ply:SendLua([[chat.AddText("Такого промокода не существует!")]])
        return
    end

    local ownerSid = ownerData.SteamID64
    local count = (tonumber(ownerData.InvitedCount) or 0) + 1
    local history = util.JSONToTable(ownerData.History or "[]") or {}
    table.insert(history, 1, {
        name = ply:Name(),
        sid = ply:SteamID64(),
        time = os.time()
    })

    sql.Query("UPDATE zcity_referrals SET InvitedCount = " .. count .. ", History = " .. sql.SQLStr(util.TableToJSON(history)) .. " WHERE SteamID64 = " .. sql.SQLStr(ownerSid))
    sql.Query("INSERT INTO zcity_referral_users (SteamID64, UsedPromo) VALUES (" .. sql.SQLStr(ply:SteamID64()) .. ", " .. sql.SQLStr(code) .. ")")
    if ply.addMoney then ply:addMoney(hg.refferal.config.reward_user) end
    if IGS and IGS.StoreInventoryItem then IGS.StoreInventoryItem(function() end, ply:SteamID64(), hg.refferal.config.vip_item_uid) end
    ply:SendLua([[chat.AddText("Вы успешно активировали промокод!")]])
    local ownerPly = player.GetBySteamID64(ownerSid)
    if IsValid(ownerPly) then
        if ownerPly.addMoney then ownerPly:addMoney(hg.refferal.config.reward_owner) end
        ownerPly:SendLua([[chat.AddText("Ваш промокод кто-то использовал!")]])
        if count % hg.refferal.config.milestone_step == 0 then
            if ownerPly.addMoney then ownerPly:addMoney(hg.refferal.config.reward_milestone) end
            ownerPly:SendLua([[chat.AddText("БОНУС", "Вы получили бонус за ]] .. count .. [[ приглашений!", "success")]])
        end

        OpenMenu(ownerPly)
    end

    OpenMenu(ply)
end)