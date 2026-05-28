local vipDesc = [[Даёт вам привелегию, а вместе с ней много плюшек и фич! А именно - уникальные изменения ролей трейтора. Уникальные предметы. Удушка на шею. Повышенный шанс становления трейтором. Роль в Discord сервере (по запросу)
]]

local vipProtected = {admin = true, operator = true, superadmin = true}
local vipDbFile = "igs_vip_ranks.txt"
local function vipLoadDB()
    if not file.Exists(vipDbFile, "DATA") then file.Write(vipDbFile, "{}") end
    return util.JSONToTable(file.Read(vipDbFile, "DATA")) or {}
end
local function giveVIPGroup(ply)
    if not SERVER then return end
    if not IsValid(ply) then return end
    if ply:GetUserGroup() == "vip" then return end
    if vipProtected[ply:GetUserGroup()] then return end
    local db = vipLoadDB()
    db[ply:SteamID64()] = true
    file.Write(vipDbFile, util.TableToJSON(db))
    ULib.ucl.addUser(ply:SteamID(), {}, {}, "vip")
    ULib.ucl.saveData()
    ply:ChatPrint("Вам выдана группа VIP!")
end

IGS("VIP 3 дня", "vip_3days")
    :SetTerm(3) :SetPrice(150) :SetCategory("Привилегии")
    :SetIcon("https://imgur.com/ZxBsdyZ.png", "url")
    :SetDescription(vipDesc) :SetStackable(true) :SetNetworked(true)
    :SetOnBuy(giveVIPGroup)

IGS("VIP 14 дней", "vip_14days")
    :SetTerm(14) :SetPrice(300) :SetCategory("Привилегии")
    :SetDescription(vipDesc) :SetIcon("https://imgur.com/ZxBsdyZ.png", "url")
    :SetMeta("toptag", true) :SetStackable(true) :SetNetworked(true)
    :SetOnBuy(giveVIPGroup)

IGS("VIP 30 дней", "vip_30days")
    :SetTerm(30) :SetPrice(500) :SetCategory("Привилегии")
    :SetDescription(vipDesc) :SetIcon("https://imgur.com/ZxBsdyZ.png", "url")
    :SetMeta("toptag", true) :SetStackable(true) :SetNetworked(true)
    :SetOnBuy(giveVIPGroup)

IGS("VIP 3 месяца", "vip_3months")
    :SetTerm(90) :SetPrice(1000) :SetCategory("Привилегии")
    :SetDescription(vipDesc) :SetIcon("https://imgur.com/ZxBsdyZ.png", "url")
    :SetStackable(true) :SetNetworked(true)
    :SetOnBuy(giveVIPGroup)

local govorilkaDesc = [[Даёт вам озвучку голоса при написании сообщений в чат, не правда ли удобно чтобы дать вашему персонажу голос или дать своему отдохнуть?
Можно выключить или переключить тип голоса в настройках]]

IGS("Говорилка на 14 дней", "govorilka14days")
    :SetPrice(99) :SetTerm(14) :SetDescription(govorilkaDesc)
    :SetIcon("https://imgur.com/ryUosQ1.png", "url")
    :SetCategory('Плюшки') :SetStackable(false) :SetNetworked(true)

IGS("Говорилка на 30 дней", "govorilka30days")
    :SetPrice(199) :SetTerm(30) :SetDescription(govorilkaDesc)
    :SetIcon("https://imgur.com/ryUosQ1.png", "url")
    :SetCategory('Плюшки') :SetStackable(false) :SetNetworked(true)

IGS("Говорилка навсегда", "govorilkaperm")
    :SetPrice(499) :SetTerm(0) :SetDescription(govorilkaDesc)
    :SetIcon("https://imgur.com/ryUosQ1.png", "url")
    :SetCategory('Плюшки') :SetStackable(false) :SetNetworked(true)

local knife_skins = {
    [1] = "Дамасская сталь", [2] = "Кровавая паутина", [3] = "Градиент",
    [4] = "Ночь", [5] = "Зуб тигра", [6] = "Ультрафиолет",
    [7] = "Ламинат", [8] = "Ржавчина", [9] = "Автотроника", [10] = "Легенды"
}

local knife_skin_prices = {
    [1] = 149,
    [2] = 249,
    [3] = 299,
    [4] = 119,
    [5] = 229,
    [6] = 129,
    [7] = 109,
    [8] = 99,
    [9] = 249,
    [10] = 299,
}

for skin_id, skin_name in ipairs(knife_skins) do
    IGS("Нож Buck | " .. skin_name, "skin_buck_" .. skin_id):SetPrice(knife_skin_prices[skin_id]):SetPerma()
        :SetCategory("Скины на оружие")
        :SetIcon("models/zcity/weapons/custom_knife/buck.mdl", "model")
        :SetMeta("skin", skin_id) :SetNetworked(true)
end

local modeSelectDesc = [[Позволяет выбрать любой режим для следующего раунда! После покупки откройте инвентарь и выберите желаемый режим. Исключение: режим "event" недоступен для выбора.]]

IGS("Следующий режим", "mode_selector")
    :SetPrice(69) :SetTerm(0) :SetDescription(modeSelectDesc)
    :SetIcon("https://imgur.com/a/mode_icon.png", "url")
    :SetCategory('Донат') :SetStackable(true)
    :SetOnBuy(function(ply)
        if SERVER then
            ply:ChatPrint("Вы купили 'Следующий режим' за 100 pts! Откройте инвентарь (F4) чтобы выбрать режим.")
        end
    end)
    :SetOnActivate(function(ply)
        if SERVER then
            if zb and zb.SendModesInfoToClient then zb.SendModesInfoToClient(ply) end
            timer.Simple(0.1, function()
                if IsValid(ply) then
                    net.Start("IGS_OpenAdminModeMenu") net.Send(ply)
                end
            end)
        end
    end)

IGS("Инвалидная коляска", "wheelchair_spawn")
    :SetPrice(19) :SetTerm(0)
    :SetDescription("Спавнит инвалидную коляску прямо перед вами. Просто потому что можно.")
    :SetIcon("https://i.imgur.com/a6pdZY4.png", "url")
    :SetCategory('Плюшки') :SetStackable(true)
    :SetOnActivate(function(ply)
        if SERVER and IsValid(ply) then
            local pos = ply:GetPos() + ply:GetForward() * 80 + Vector(0, 0, 5)
            local chair = ents.Create("drivable_wheelchair")
            if IsValid(chair) then
                chair:SetPos(pos)
                chair:SetAngles(ply:GetAngles())
                chair:Spawn()
                chair:Activate()
            end
        end
    end)

IGS("Меллстрой (подписка)", "sub_mellstroy")
    :SetPrice(999) :SetTerm(30) :SetDescription("Скин Меллстроя на 30 дней. Можно надевать и снимать через инвентарь.")
    :SetIcon("models/mellstroy/mellstroy.mdl", "model")
    :SetCategory('Скины') :SetStackable(true) :SetNetworked(true)

IGS("Хачина (подписка)", "sub_hachi")
    :SetPrice(899) :SetTerm(30) :SetDescription("Скин Хачины на 30 дней. Можно надевать и снимать через инвентарь.")
    :SetIcon("models/dejtriyev/armen_06/male_06.mdl", "model")
    :SetCategory('Скины') :SetStackable(true) :SetNetworked(true)

IGS("Валтер Вайт (подписка)", "sub_walter")
    :SetPrice(899) :SetTerm(30) :SetDescription("Скин Валтера Вайта на 30 дней. Можно надевать и снимать через инвентарь.")
    :SetIcon("models/walterwhite/Playermodels/walterwhitechem.mdl", "model")
    :SetCategory('Скины') :SetStackable(true) :SetNetworked(true)

IGS("Батюшка (подписка)", "sub_priest")
    :SetPrice(499) :SetTerm(30) :SetDescription("Скин Батюшки на 30 дней. Можно надевать и снимать через инвентарь.")
    :SetIcon("models/wassim/priest/6orthodoxpriest.mdl", "model")
    :SetCategory('Скины') :SetStackable(true) :SetNetworked(true)

IGS("Антон Чигур (подписка)", "sub_chigurh")
    :SetPrice(899) :SetTerm(30) :SetDescription("Скин Антона Чигура на 30 дней. Можно надевать и снимать через инвентарь.")
    :SetIcon("models/Anton Chigurh/Anton Chigurh.mdl", "model")
    :SetCategory('Скины') :SetStackable(true) :SetNetworked(true)