zb = zb or {}--АЛО КОТЛЫ ГЕНЕРАЛЬСКИЕ ГДЕ МОНЕТЫЫЫЫЫЫ
include("shared.lua")
include("loader.lua")
if not ConVarExists("hg_newspectate") then
CreateClientConVar("hg_newspectate", "1", true, false, "Enables smooth spectator camera transitions", 0, 1)
end
function CurrentRound()
return zb.modes[zb.CROUND]
end
zb.ROUND_STATE = 0
local vecZero = Vector(0.2, 0.2, 0.2)
local vecFull = Vector(1, 1, 1)
spect,prevspect,viewmode = nil,nil,1
local hullscale = Vector(0,0,0)
net.Receive("ZB_SpectatePlayer", function(len)
spect = net.ReadEntity()
prevspect = net.ReadEntity()
viewmode = net.ReadInt(4)
timer.Simple(0.1,function()
	LocalPlayer():SetHull(-hullscale,hullscale)
	LocalPlayer():SetHullDuck(-hullscale,hullscale)
	if viewmode == 3 then
		LocalPlayer():SetMoveType(MOVETYPE_NOCLIP)
	end
end)
end)
zb.ROUND_TIME = zb.ROUND_TIME or 400
zb.ROUND_START = zb.ROUND_START or CurTime()
zb.ROUND_BEGIN = zb.ROUND_BEGIN or CurTime() + 5
net.Receive("updtime",function()
local time = net.ReadFloat()
local time2 = net.ReadFloat()
local time3 = net.ReadFloat()
zb.ROUND_TIME = time
zb.ROUND_START = time2
zb.ROUND_BEGIN = time3
end)
local blur = Material("pp/blurscreen")
local blur2 = Material("effects/shaders/zb_blur" )
local blursettings = {}
local hg_potatopc
hg = hg or {}
function hg.DrawBlur(panel, amount, passes, alpha)
if is3d2d then return end
amount = amount or 5
hg_potatopc = hg_potatopc or hg.ConVars.potatopc
if(hg_potatopc:GetBool())then
	surface.SetDrawColor(0, 0, 0, alpha or (amount * 20))
	surface.DrawRect(0, 0, panel:GetWide(), panel:GetTall())
else
	surface.SetMaterial(blur)
	surface.SetDrawColor(0, 0, 0, alpha or 125)
	surface.DrawRect(0, 0, panel:GetWide(), panel:GetTall())
	local x, y = panel:LocalToScreen(0, 0)
	if blursettings and blursettings[1] == amount and blursettings[2] == passes then
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(x * -1, y * -1, ScrW(), ScrH())
		return
	end
	blursettings = {amount, passes}
	for i = -(passes or 0.2), 1, 0.2 do
		blur:SetFloat("$blur", i * amount)
		blur:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(x * -1, y * -1, ScrW(), ScrH())
	end
end
end
BlurBackground = BlurBackground or hg.DrawBlur
local keydownattack
local keydownattack2
local keydownreload
hook.Add("HUDPaint","FUCKINGSAMENAMEUSEDINHOOKFUCKME",function()
if LocalPlayer():Alive() then return end
local spect = LocalPlayer():GetNWEntity("spect")
if not IsValid(spect) then return end
if viewmode == 3 then return end
surface.SetFont("HomigradFont")
surface.SetTextColor(255, 255, 255, 255)
local txt = "Spectating player: "..spect:Name()
local w, h = surface.GetTextSize(txt)
surface.SetTextPos(ScrW() / 2 - w / 2, ScrH() / 8 * 7)
surface.DrawText(txt)
local usergroup = ""
if ULib and ULib.ucl then
	local groups = ULib.ucl.query(spect, true)
	if groups and #groups > 0 then
		local highestGroup = groups[1]
		local localGroups = ULib.ucl.query(LocalPlayer(), true)
		local localHighest = localGroups and localGroups[1] or "user"
		if highestGroup == "vip" then
			usergroup = " [VIP]"
		elseif localHighest == "operator" or localHighest == "admin" or localHighest == "superadmin" then
			if highestGroup == "operator" or highestGroup == "admin" or highestGroup == "superadmin" then
				usergroup = " ["..highestGroup.."]"
			end
		end
	end
end
local txt2 = "In-game name: "..spect:GetPlayerName()..usergroup
local w2, h2 = surface.GetTextSize(txt2)
surface.SetTextPos(ScrW() / 2 - w2 / 2, ScrH() / 8 * 7 + h)
surface.DrawText(txt2)
end)
hook.Add("HG_CalcView", "zzzzzzzUwU", function(ply, pos, angles, fov)
if not lply:Alive() then
if lply:KeyDown(IN_ATTACK) then
if not keydownattack then
keydownattack = true
net.Start("ZB_ChooseSpecPly")
net.WriteInt(IN_ATTACK,32)
net.SendToServer()
end
else
keydownattack = false
end
	if lply:KeyDown(IN_ATTACK2) then
		if not keydownattack2 then
			keydownattack2 = true
			net.Start("ZB_ChooseSpecPly")
			net.WriteInt(IN_ATTACK2,32)
			net.SendToServer()
		end
	else
		keydownattack2 = false
	end
	if lply:KeyDown(IN_RELOAD) then
		if not keydownreload then
			keydownreload = true
			net.Start("ZB_ChooseSpecPly")
			net.WriteInt(IN_RELOAD,32)
			net.SendToServer()
		end
	else
		keydownreload = false
	end
	local spect = lply:GetNWEntity("spect",spect)
	if not IsValid(spect) then return end
	local viewmode = lply:GetNWInt("viewmode",viewmode)
	if viewmode == 3 then
		if lply:GetMoveType()!=MOVETYPE_NOCLIP then
			lply:SetMoveType(MOVETYPE_NOCLIP)
		end
		lply:SetObserverMode(OBS_MODE_ROAMING)
		return
	else
		lply:SetPos(spect:GetPos())
	end
	local ent = hg.GetCurrentCharacter(spect)
	if not IsValid(ent) then return end
	local headBone = ent:LookupBone("ValveBiped.Bip01_Head1") or ent:LookupBone("ValveBiped.Bip01_Spine1") or 1
	local bon = ent:GetBoneMatrix(headBone)
	if not bon then
		local eyePos = ent:EyePos()
		if eyePos and eyePos ~= vector_origin then
			pos = eyePos
			ang = ent:EyeAngles()
		else
			pos = ent:GetPos() + Vector(0, 0, 64)
			ang = ent:GetAngles()
		end
	else
		pos, ang = bon:GetTranslation(), bon:GetAngles()
	end
	local eyePos, eyeAng = lply:EyePos(), lply:EyeAngles()
	local tr = {}
	tr.start = pos
	tr.endpos = pos + eyeAng:Forward() * -120
	tr.filter = {ent, lply, spect}
	tr.mins = Vector(-4, -4, -4)
	tr.maxs = Vector(4, 4, 4)
	tr = util.TraceHull(tr)
	if viewmode == 2 then
		pos = tr.HitPos + eyeAng:Forward() * 8
		ang = eyeAng
	elseif viewmode == 1 then
		if ent ~= spect and IsValid(ent) then
			local eyeAtt = ent:GetAttachment(ent:LookupAttachment("eyes"))
			if eyeAtt then
				ang = eyeAtt.Ang
			else
				ang = spect:EyeAngles()
			end
		else
			ang = spect:EyeAngles()
		end
		pos = pos + spect:EyeAngles():Forward() * 8
	else
		pos = eyePos
		ang = eyeAng
	end
	ang[3] = 0
	local view
	local hg_newspectate = GetConVar("hg_newspectate")
	if hg_newspectate and hg_newspectate:GetBool() then
		if not lply.spectLastPos then
			lply.spectLastPos = pos
			lply.spectLastAng = ang
		end
		local lerpFactor = FrameTime() * 10
		lply.spectLastPos = LerpVector(lerpFactor, lply.spectLastPos, pos)
		lply.spectLastAng = LerpAngle(lerpFactor, lply.spectLastAng, ang)
		view = {
			origin = lply.spectLastPos,
			angles = lply.spectLastAng,
			fov = fov,
		}
	else
		view = {
			origin = pos,
			angles = ang,
			fov = fov,
		}
	end
	return view
else
	lply.spectLastPos = nil
	lply.spectLastAng = nil
	lply:SetObserverMode(OBS_MODE_NONE)
end
end)
zb.fade = zb.fade or 0
hook.Add("RenderScreenspaceEffects", "huyhuyUwU", function()--СУКА САЛАТ САМАЯ ТУПАЯ НЕ СМЕШНАЯ ФУНКЦИЯ Я ЗАРЕЖУ ТВОЮ СЕМЬЮ
if zb.fade > 0 then
zb.fade = math.Approach(zb.fade, 0, FrameTime() * 1)
	surface.SetDrawColor(0, 0, 0, 255 * math.min(zb.fade, 1))
	surface.DrawRect(-1, -1, ScrW() + 1, ScrH() + 1 )
end
end)
zb.ROUND_STATE = 0
net.Receive("RoundInfo", function()
local rnd = net.ReadString()
hook.Run("RoundInfoCalled", rnd)
if zb.CROUND ~= rnd then
	if hg.DynaMusic then
		hg.DynaMusic:Stop()
	end
end
zb.CROUND = rnd
zb.ROUND_STATE = net.ReadInt(4)
if zb.ROUND_STATE == 0 then
	zb.fade = 7
end
if zb.CROUND ~= "" then
	if CurrentRound() then
		if zb.ROUND_STATE == 3 then
			if CurrentRound().EndRound then
				CurrentRound():EndRound()
			end
		elseif zb.ROUND_STATE == 1 then
			if CurrentRound().RoundStart then
				CurrentRound():RoundStart()
			end
		end
	end
end
end)
if IsValid(scoreBoardMenu) then
scoreBoardMenu:Remove()
scoreBoardMenu = nil
end
hook.Add("Player Disconnected","retrymenu",function(data)
if IsValid(scoreBoardMenu) then
scoreBoardMenu:Remove()
scoreBoardMenu = nil
end
end)
local hg_font = ConVarExists("hg_font") and GetConVar("hg_font") or CreateClientConVar("hg_font", "Bahnschrift", true, false, "Change UI text font")
local font = function()
local usefont = "Bahnschrift"
if hg_font:GetString() != "" then
usefont = hg_font:GetString()
end
return usefont
end
surface.CreateFont("ZB_InterfaceSmall", {
font = font(),
size = ScreenScale(6),
weight = 600,
antialias = true
})
surface.CreateFont("ZB_InterfaceMedium", {
font = font(),
size = ScreenScale(7),
weight = 600,
antialias = true
})
surface.CreateFont("ZB_InterfaceMediumLarge", {
font = font(),
size = 20,
weight = 600,
antialias = true
})
surface.CreateFont("ZB_InterfaceLarge", {
font = font(),
size = 28,
weight = 800,
antialias = true
})
surface.CreateFont("ZB_InterfaceTitle", {
font = font(),
size = 34,
weight = 800,
antialias = true
})
hg.playerInfo = hg.playerInfo or {}
local function addToPlayerInfo(ply, muted, volume)
hg.playerInfo[ply:SteamID()] = {muted and true or false, volume}
local json = util.TableToJSON(hg.playerInfo)
file.Write("zcity_muted.txt", json)
if file.Exists("zcity_muted.txt", "DATA") then
	local json = file.Read("zcity_muted.txt", "DATA")
	if json then
		hg.playerInfo = util.JSONToTable(json)
	end
end
end
gameevent.Listen("player_connect")
hook.Add("player_connect", "zcityhuy", function(data)
local ply = Player(data.userid)
if IsValid(ply) and ply.SetMuted and hg.playerInfo and hg.playerInfo[data.networkid] then
ply:SetMuted(hg.playerInfo[data.networkid][1])
ply:SetVoiceVolumeScale(hg.playerInfo[data.networkid][2])
end
end)
hook.Add("InitPostEntity", "furryhuy", function()
if file.Exists("zcity_muted.txt", "DATA") then
local json = file.Read("zcity_muted.txt", "DATA")
if json then hg.playerInfo = util.JSONToTable(json) end
if hg.playerInfo then
for i, ply in player.Iterator() do
if not istable(hg.playerInfo[ply:SteamID()]) then
local muted = hg.playerInfo[ply:SteamID()]
hg.playerInfo[ply:SteamID()] = {}
hg.playerInfo[ply:SteamID()][1] = muted
hg.playerInfo[ply:SteamID()][2] = 1
end
			if hg.playerInfo[ply:SteamID()] then
				ply:SetMuted(hg.playerInfo[ply:SteamID()][1])
				ply:SetVoiceVolumeScale(hg.playerInfo[ply:SteamID()][2])
			end
		end
	end
end
end)
hg.muteall = false
hg.mutespect = false
local function OpenPlayerSoundSettings(selfa, ply)
local Menu = DermaMenu()
if not hg.playerInfo[ply:SteamID()] or not istable(hg.playerInfo[ply:SteamID()]) then addToPlayerInfo(ply, false, 1) end
local mute = Menu:AddOption( "Mute", function(self)
	if hg.muteall || hg.mutespect then return end
	self:SetChecked(not ply:IsMuted())
	ply:SetMuted( not ply:IsMuted() )
	selfa:SetImage(not ply:IsMuted() && "icon16/sound.png" || "icon16/sound_mute.png")
	addToPlayerInfo(ply, ply:IsMuted(), hg.playerInfo[ply:SteamID()][2])
end )
mute:SetIsCheckable( true )
mute:SetChecked( ply:IsMuted() )
local volumeSlider = vgui.Create("DSlider", Menu)
volumeSlider:SetLockY( 0.5 )
volumeSlider:SetTrapInside( true )
volumeSlider:SetSlideX(hg.playerInfo[ply:SteamID()][2])
volumeSlider.OnValueChanged = function(self, x, y)
	if not IsValid(ply) then return end
	if hg.muteall or (hg.mutespect && !ply:Alive()) then return end
	hg.playerInfo[ply:SteamID()][2] = x
	ply:SetVoiceVolumeScale(hg.playerInfo[ply:SteamID()][2])
	addToPlayerInfo(ply, ply:IsMuted(), hg.playerInfo[ply:SteamID()][2])
end
function volumeSlider:Paint(w,h)
	draw.RoundedBox( 0, 0, 0, w, h, Color( 0, 0, 0 ) )
	draw.RoundedBox( 0, 0, 0, w*self:GetSlideX(), h, Color( 180, 20, 20 ) )
	draw.DrawText( ( math.Round( 100*self:GetSlideX(), 0 ) ).."%", "DermaDefault", w/2, h/4, color_white, TEXT_ALIGN_CENTER )
end
function volumeSlider.Knob.Paint(self) end
Menu:AddPanel(volumeSlider)
Menu:Open()
end
hook.Add("Player Getup", "nomorespect", function(ply)
if not hg.mutespect then return end
ply:SetVoiceVolumeScale(!hg.muteall and (hg.playerInfo[ply:SteamID()] and hg.playerInfo[ply:SteamID()][2] or 1) or 0)
end)
hook.Add("Player_Death", "fixSpectatorVoiceMute", function(ply)
if not hg.mutespect then return end
ply:SetVoiceVolumeScale(0)
end)
hook.Add("Player_Death", "fixSpectatorVoiceEffect", function(ply)
if eightbit and eightbit.EnableEffect and ply.UserID then
eightbit.EnableEffect(ply:UserID(), 0)
end
end)
local colorBG_Scoreboard = Color(22, 12, 12, 245)
local colorHover = Color(180, 20, 20, 25)
local colorText = Color(245, 245, 245, 255)
local colorSubText = Color(160, 160, 160, 255)
local colorLine = Color(180, 20, 20, 50)
local colorAccent = Color(180, 20, 20, 255)
local function PaintMinimalButton(self, w, h)
if self:IsHovered() then
draw.RoundedBox(2, 0, 0, w, h, colorHover)
surface.SetDrawColor(colorAccent)
else
surface.SetDrawColor(colorLine)
end
surface.DrawOutlinedRect(0, 0, w, h, 1)
draw.SimpleText(self.LabelText or "", "ZB_InterfaceMedium", w / 2, h / 2, colorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
return true
end
function GM:ScoreboardShow()
    if IsValid(scoreBoardMenu) then
        scoreBoardMenu:Remove()
        scoreBoardMenu = nil
    end
    scoreBoardMenu = vgui.Create("EditablePanel")
    local w, h = ScrW() * 0.75, ScrH() * 0.8
    scoreBoardMenu:SetSize(w, h)
    scoreBoardMenu:Center()
    scoreBoardMenu:MakePopup()
    scoreBoardMenu:SetKeyboardInputEnabled(false)
    local particles = {}
    for i = 1, 60 do
        table.insert(particles, {
            x = math.random(0, w),
            y = math.random(0, h),
            vx = math.Rand(-0.4, 0.4),
            vy = math.Rand(-0.4, 0.4),
            size = math.random(2, 4)
        })
    end
    scoreBoardMenu.Paint = function(self, pw, ph)
        BlurBackground(self, 5, 5, 150)
        draw.RoundedBox(6, 0, 0, pw, ph, colorBG_Scoreboard)
        for i, p in ipairs(particles) do
            p.x = p.x + p.vx
            p.y = p.y + p.vy
            if p.x <= 0 or p.x >= pw then p.vx = -p.vx end
            if p.y <= 0 or p.y >= ph then p.vy = -p.vy end
            surface.SetDrawColor(180, 20, 20, 100)
            surface.DrawRect(p.x - p.size/2, p.y - p.size/2, p.size, p.size)
            for j = i + 1, #particles do
                local p2 = particles[j]
                local dist = math.Dist(p.x, p.y, p2.x, p2.y)
                if dist < 120 then
                    surface.SetDrawColor(180, 20, 20, 150 * (1 - dist / 120))
                    surface.DrawLine(p.x, p.y, p2.x, p2.y)
                end
            end
        end
        surface.SetDrawColor(colorLine)
        surface.DrawLine(30, 60, pw - 30, 60)
        surface.SetFont("ZB_InterfaceTitle")
        local zWidth = surface.GetTextSize("Z")
        draw.SimpleText("Z", "ZB_InterfaceTitle", 30, 30, colorAccent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("-City: Classified", "ZB_InterfaceTitle", 30 + zWidth, 30, colorText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local tick = math.Round(1 / engine.ServerFrameTime())
        local server2Status = "Сервер #2: Получение данных..."
        if hg.server2Info then
            if hg.server2Info.status == "online" then
                server2Status = "Сервер #2: Classified:August [" .. hg.server2Info.players .. "/" .. hg.server2Info.maxplayers .. "]"
            elseif hg.server2Info.status == "offline" then
                server2Status = "Сервер #2: Не в сети"
            end
        end
        draw.SimpleText("SV Tick: " .. tick .. "  |  ZC Version: " .. hg.Version, "ZB_InterfaceSmall", pw - 30, 20, colorSubText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(server2Status, "ZB_InterfaceSmall", pw - 30, 40, colorSubText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText("PLAYERS", "ZB_InterfaceMediumLarge", pw * 0.25, 75, colorSubText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("SPECTATORS", "ZB_InterfaceMediumLarge", pw * 0.65, 75, colorSubText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.DrawLine(pw / 2, 65, pw / 2, ph - 45)
        surface.DrawLine(30, ph - 45, pw - 30, ph - 45)
    end
    local Footer = vgui.Create("Panel", scoreBoardMenu)
    Footer:SetSize(w, 45)
    Footer:SetPos(0, h - 45)
    Footer.Paint = function(self, pw, ph)
        draw.SimpleText("Map: " .. game.GetMap(), "ZB_InterfaceSmall", pw - 30, ph / 2, colorSubText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    local btnHeight = 22
    local bindsBtn = vgui.Create("DButton", Footer)
    bindsBtn:SetSize(80, 20)
    bindsBtn:SetPos(30, Footer:GetTall() / 2 - 10)
    bindsBtn:SetText("")
    bindsBtn.LabelText = "Бинды"
    bindsBtn.Paint = PaintMinimalButton
    bindsBtn.DoClick = function()
        if IsValid(hg_BindsWindow) then hg_BindsWindow:Remove() end
        hg_BindsWindow = vgui.Create("DFrame")
        hg_BindsWindow:SetSize(ScrW() * 0.6, ScrH() * 0.6)
        hg_BindsWindow:Center()
        hg_BindsWindow:SetTitle("")
        hg_BindsWindow:MakePopup()
        hg_BindsWindow.Paint = function(self, bw, bh)
            BlurBackground(self, 5, 5, 150)
            draw.RoundedBox(6, 0, 0, bw, bh, colorBG_Scoreboard)
            surface.SetDrawColor(colorLine)
            surface.DrawOutlinedRect(0, 0, bw, bh, 1)
            draw.SimpleText("Список команд и биндов", "ZB_InterfaceLarge", 15, 20, colorText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            surface.DrawLine(15, 40, bw - 15, 40)
        end
        local scroll = vgui.Create("DScrollPanel", hg_BindsWindow)
        scroll:SetPos(15, 50)
        scroll:SetSize(hg_BindsWindow:GetWide() - 30, hg_BindsWindow:GetTall() - 65)
        local bindsList = {
            {"bind \"кнопка\" \"hg_hand_gesture\"", "Рандомная эмоция руками (работает в фэйке)"},
            {"bind \"кнопка\" \"hg_hand_gesture .\"", "fuckyou, thumb_up, point (вписать вместо точки)"},
            {"bind \"кнопка\" \"hg_change_posture 2\"", "Забиндить на конкретную позу"},
            {"bind \"кнопка\" \"hg_change_posture\"", "Пролистать через все позы (показывает в консоли)"},
            {"bind \"кнопка\" \"fake\"", "Регдоллинг"},
            {"bind \"кнопка\" \"drop\"", "Выбросить текущее оружие"},
            {"bind \"кнопка\" \"+hmcd_holdbreath\"", "Задержать дыхание"},
            {"bind \"кнопка\" \"hmcd_togglelaser\"", "Вкл/выкл лазер (также работает на шокере)"},
            {"bind \"кнопка\" \"hg_kick\"", "Пинок"},
            {"bind \"кнопка\" \"+hg_zoom\"", "Приближение камеры"},
            {"bind \"кнопка\" \"suicide\"", "Суицид"},
            {"bind \"кнопка\" \"+alt1\"", "Наклон влево"},
            {"bind \"кнопка\" \"+alt2\"", "Наклон вправо"},
            {"bind \"кнопка\" \"+speed\"", "Взять левой рукой (в регдолле) / Бег"},
            {"bind \"кнопка\" \"+walk\"", "Взять правой рукой (в регдолле) / Медленный шаг"},
            {"bind \"кнопка\" \"+altlook\"", "Осмотреться без поворота тела"}
        }
        for i, b in ipairs(bindsList) do
            local p = vgui.Create("DPanel", scroll)
            p:Dock(TOP)
            p:DockMargin(0, 0, 0, 5)
            p:SetTall(30)
            p.Paint = function(self, pw, ph)
                draw.RoundedBox(2, 0, 0, pw, ph, Color(255, 255, 255, 3))
                draw.SimpleText(b[1], "ZB_InterfaceMediumLarge", 15, ph/2, colorAccent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText("—  " .. b[2], "ZB_InterfaceMediumLarge", pw * 0.4, ph/2, colorText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end
    local muteSpecBtn = vgui.Create("DButton", scoreBoardMenu)
    muteSpecBtn:SetSize(85, btnHeight)
    muteSpecBtn:SetPos(w - 85 - 30, 65)
    muteSpecBtn:SetText("")
    muteSpecBtn.LabelText = hg.mutespect and "Unmute Specs" or "Mute Specs"
    muteSpecBtn.Paint = PaintMinimalButton
    muteSpecBtn.DoClick = function()
        hg.mutespect = not hg.mutespect
        muteSpecBtn.LabelText = hg.mutespect and "Unmute Specs" or "Mute Specs"
        for _, ply in player.Iterator() do
            if ply:Alive() then continue end
            if hg.mutespect then
                ply:SetVoiceVolumeScale(0)
            else
                ply:SetVoiceVolumeScale(not hg.muteall and (hg.playerInfo[ply:SteamID()] and hg.playerInfo[ply:SteamID()][2] or 1) or 0)
            end
        end
    end
    local muteAllBtn = vgui.Create("DButton", scoreBoardMenu)
    muteAllBtn:SetSize(75, btnHeight)
    muteAllBtn:SetPos(w - 85 - 75 - 40, 65)
    muteAllBtn:SetText("")
    muteAllBtn.LabelText = hg.muteall and "Unmute All" or "Mute All"
    muteAllBtn.Paint = PaintMinimalButton
    muteAllBtn.DoClick = function()
        hg.muteall = not hg.muteall
        muteAllBtn.LabelText = hg.muteall and "Unmute All" or "Mute All"
        for _, ply in player.Iterator() do
            if hg.muteall then
                ply:SetVoiceVolumeScale(0)
            else
                ply:SetVoiceVolumeScale((not hg.mutespect or ply:Alive()) and (hg.playerInfo[ply:SteamID()] and hg.playerInfo[ply:SteamID()][2] or 1) or 0)
            end
        end
    end
    local joinBtn = vgui.Create("DButton", scoreBoardMenu)
    joinBtn:SetSize(80, btnHeight)
    joinBtn:SetPos(30, 65)
    joinBtn:SetText("")
    joinBtn.LabelText = LocalPlayer():Team() == TEAM_SPECTATOR and "Join Game" or "Spectate"
    joinBtn.Paint = PaintMinimalButton
    joinBtn.DoClick = function()
        net.Start("ZB_SpecMode")
        net.WriteBool(LocalPlayer():Team() ~= TEAM_SPECTATOR)
        net.SendToServer()
        scoreBoardMenu:Remove()
        scoreBoardMenu = nil
    end
    local function CreatePlayerRow(parent, ply, isSpectator)
        local row = vgui.Create("DButton", parent)
        row:SetTall(28)
        row:Dock(TOP)
        row:DockMargin(15, 4, 15, 0)
        row:SetText("")
        local ava = vgui.Create("AvatarImage", row)
        ava:SetSize(20, 20)
        ava:SetPos(4, 4)
        ava:SetPlayer(ply, 32)
        local soundButton = vgui.Create("DImageButton", row)
        soundButton:SetSize(14, 14)
        soundButton:Dock(RIGHT)
        soundButton:DockMargin(0, 7, 10, 7)
        soundButton:SetImage(not ply:IsMuted() and "icon16/sound.png" or "icon16/sound_mute.png")
        soundButton.DoClick = function(selfBtn)
            OpenPlayerSoundSettings(selfBtn, ply)
        end
        ply.soundButton = soundButton
        row.Paint = function(self, rw, rh)
            if not IsValid(ply) then return end
            if self:IsHovered() then
                draw.RoundedBox(2, 0, 0, rw, rh, colorHover)
            end
            local nameColor = isSpectator and colorSubText or colorText
            local nameText = ply:Name() or "Unknown"
            local userGroup = ply:GetUserGroup()
            local localUserGroup = LocalPlayer():GetUserGroup()
            local showGroup = false
            local groupText = ""
            local groupColor = Color(255, 215, 0)
            if userGroup == "vip" then
                showGroup = true
                groupText = "VIP "
                groupColor = Color(255, 215, 0)
            elseif localUserGroup == "operator" or localUserGroup == "admin" or localUserGroup == "superadmin" then
                if userGroup == "operator" or userGroup == "admin" or userGroup == "superadmin" then
                    showGroup = true
                    groupText = string.upper(userGroup) .. " "
                    local groupColors = {
                        ["operator"] = Color(100, 200, 255),
                        ["admin"] = Color(255, 100, 100),
                        ["superadmin"] = Color(255, 50, 50)
                    }
                    groupColor = groupColors[userGroup] or Color(100, 255, 100)
                end
            end
            if showGroup then
                draw.SimpleText(groupText, "ZB_InterfaceMediumLarge", 34, rh / 2, groupColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local groupWidth = surface.GetTextSize(groupText)
                draw.SimpleText(nameText, "ZB_InterfaceMediumLarge", 34 + groupWidth, rh / 2, nameColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(nameText, "ZB_InterfaceMediumLarge", 34, rh / 2, nameColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            draw.SimpleText(ply:Ping() .. " ms", "ZB_InterfaceMedium", rw - 35, rh / 2, colorSubText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        row.DoClick = function()
            if ply:IsBot() then return end
            gui.OpenURL("https://steamcommunity.com/profiles/" .. ply:SteamID64())
        end
        row.DoRightClick = function()
            local Menu = DermaMenu()
            Menu:AddOption("Account", function() zb.Experience.AccountMenu(ply) end):SetIcon("icon16/user.png")
            Menu:AddOption("Copy SteamID", function() SetClipboardText(ply:SteamID()) end):SetIcon("icon16/page_copy.png")
            if LocalPlayer():IsAdmin() then
                Menu:AddSpacer()
                Menu:AddOption("Забанить игрока", function()
                    Derma_StringRequest(
                        "Бан игрока",
                        "Напишите причину бана:",
                        "",
                        function(text)
                            RunConsoleCommand("ulx", "ban", ply:Nick(), "0", text)
                        end,
                        function(text) end
                    )
                end):SetIcon("icon16/cancel.png")
                Menu:AddOption("Кикнуть игрока", function()
                    Derma_StringRequest(
                        "Кик игрока",
                        "Напишите причину кика:",
                        "",
                        function(text)
                            RunConsoleCommand("ulx", "kick", ply:Nick(), text)
                        end,
                        function(text) end
                    )
                end):SetIcon("icon16/door_out.png")
                local isMuted = ply.ulx_muted_toggled
                local muteText = isMuted and "Размутить игрока" or "Замутить игрока"
                local muteIcon = isMuted and "icon16/sound.png" or "icon16/sound_mute.png"
                Menu:AddOption(muteText, function()
                    if isMuted then
                        RunConsoleCommand("ulx", "unmute", ply:Nick())
                        ply.ulx_muted_toggled = false
                    else
                        RunConsoleCommand("ulx", "mute", ply:Nick())
                        ply.ulx_muted_toggled = true
                    end
                end):SetIcon(muteIcon)
            end
            local ug = LocalPlayer():GetUserGroup()
            if LocalPlayer():IsAdmin() or ug == "admin" or ug == "superadmin" then
                Menu:AddSpacer()
                local currentKarma = math.Round(ply:GetNetVar("Karma", 100))
                Menu:AddOption("Выдать карму (сейчас: " .. currentKarma .. ")", function()
                    Derma_StringRequest(
                        "Выдать карму",
                        "Введите количество кармы для " .. ply:Nick() .. " (текущая: " .. currentKarma .. "):",
                        tostring(currentKarma),
                        function(text)
                            local amount = tonumber(text)
                            if not amount then
                                chat.AddText(Color(255, 100, 100), "Введите число!")
                                return
                            end
                            RunConsoleCommand("hg_setkarma_uid", tostring(ply:UserID()), tostring(amount))
                        end,
                        function() end
                    )
                end):SetIcon("icon16/star.png")
            end
            Menu:Open()
        end
    end
    local ScrollPlayers = vgui.Create("DScrollPanel", scoreBoardMenu)
    ScrollPlayers:SetPos(0, 100)
    ScrollPlayers:SetSize(w / 2, h - 150)
    local ScrollSpectators = vgui.Create("DScrollPanel", scoreBoardMenu)
    ScrollSpectators:SetPos(w / 2, 100)
    ScrollSpectators:SetSize(w / 2, h - 150)
    ScrollPlayers.Paint = function() end
    ScrollSpectators.Paint = function() end
    local disappearance = lply:GetNetVar("disappearance", nil)
    for _, ply in player.Iterator() do
        if CurrentRound().name == "fear" and not ply:Alive() then continue end
        if disappearance and ply ~= lply then continue end
        if ply:Team() == TEAM_SPECTATOR then
            CreatePlayerRow(ScrollSpectators, ply, true)
        else
            CreatePlayerRow(ScrollPlayers, ply, false)
        end
    end
    return true
end
function GM:ScoreboardHide()
if IsValid(scoreBoardMenu) then
scoreBoardMenu:Remove()
scoreBoardMenu = nil
end
end
local AdminShowVoiceChat = CreateClientConVar("zb_admin_show_voicechat","0",false,false,"Show voicechat panels for admins",0,1)
hook.Add("PlayerStartVoice", "showVoicePanels", function(ply)
if !IsValid(ply) then return end
if LocalPlayer():IsAdmin() and AdminShowVoiceChat:GetBool() then return end
local other_alive = (ply:Alive() and LocalPlayer() != ply) or (ply.organism and (ply.organism.otrub or (ply.organism.brain and ply.organism.brain > 0.05)))
return other_alive or nil
end)
if CLIENT then
net.Receive("PunishLightningEffect", function()
local target = net.ReadEntity()
if not IsValid(target) then return end
local dlight = DynamicLight(target:EntIndex())
if dlight then
dlight.pos = target:GetPos()
dlight.r = 126
dlight.g = 139
dlight.b = 212
dlight.brightness = 1
dlight.Decay = 1000
dlight.Size = 500
dlight.DieTime = CurTime() + 1
end
end)
end
local lightningMaterial = Material("sprites/lgtning")
net.Receive("AnotherLightningEffect", function()
local target = net.ReadEntity()
if not IsValid(target) then return end
local points = {}
for i = 1, 27 do
points[i] = target:GetPos() + Vector(0, 0, i * 50) + Vector(math.Rand(-20,20),math.Rand(-20,20),math.Rand(-20,20))
end
hook.Add( "PreDrawTranslucentRenderables", "LightningExample", function(isDrawingDepth, isDrawingSkybox)
if isDrawingDepth or isDrawingSkybox then return end
local uv = math.Rand(0, 1)
render.OverrideBlend( true, BLEND_SRC_COLOR, BLEND_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD )
render.SetMaterial(lightningMaterial)
render.StartBeam(27)
for i = 1, 27 do
render.AddBeam(points[i], 20, uv * i, Color(255,255,255,255))
end
render.EndBeam()
render.OverrideBlend( false )
end )
timer.Simple(0.1, function()
hook.Remove("PreDrawTranslucentRenderables", "LightningExample")
end)
end)
function GM:AddHint( name, delay )
return false
end
local snakeGameOpen = false
concommand.Add("zb_snake", function()
if snakeGameOpen then
print("[Snake Game] Игра уже запущена!")
return
end
local frame = vgui.Create("DFrame")
frame:SetTitle("Snake Game")
frame:SetSize(400, 400)
frame:Center()
frame:MakePopup()
frame:SetDeleteOnClose(true)
snakeGameOpen = true
local gridSize = 20
local gridWidth = 19
local gridHeight = 19
local snakePanel = vgui.Create("DPanel", frame)
snakePanel:SetSize(380, 380)
snakePanel:SetPos(10, 10)
frame:SetDraggable(true)
frame:ShowCloseButton(true)
local snake = {
    {x = 10, y = 10},
}
local snakeDirection = "RIGHT"
local food = nil
local score = 0
local gameRunning = true
local function spawnFood()
    local validPosition = false
    while not validPosition do
        local newFood = {
            x = math.random(0, gridWidth - 1),
            y = math.random(0, gridHeight - 1)
        }
        validPosition = true
        for _, segment in ipairs(snake) do
            if segment.x == newFood.x and segment.y == newFood.y then
                validPosition = false
                break
            end
        end
        if validPosition then
            food = newFood
        end
    end
end
local function drawSnake()
    surface.SetDrawColor(0, 255, 0, 255)
    for _, segment in ipairs(snake) do
        surface.DrawRect(segment.x * gridSize, segment.y * gridSize, gridSize - 1, gridSize - 1)
    end
end
local function drawFood()
    if food then
        surface.SetDrawColor(255, 0, 0, 255)
        surface.DrawRect(food.x * gridSize, food.y * gridSize, gridSize - 1, gridSize - 1)
    end
end
local function moveSnake()
    if not gameRunning then return end
    local head = table.Copy(snake[1])
    if snakeDirection == "UP" then
        head.y = head.y - 1
    elseif snakeDirection == "DOWN" then
        head.y = head.y + 1
    elseif snakeDirection == "LEFT" then
        head.x = head.x - 1
    elseif snakeDirection == "RIGHT" then
        head.x = head.x + 1
    end
    if head.x < 0 or head.x >= gridWidth or head.y < 0 or head.y >= gridHeight then
        gameRunning = false
    end
    for _, segment in ipairs(snake) do
        if segment.x == head.x and segment.y == head.y then
            gameRunning = false
        end
    end
    table.insert(snake, 1, head)
    if food and head.x == food.x and head.y == food.y then
        score = score + 1
        spawnFood()
    else
        table.remove(snake)
    end
end
local function resetGame()
    snake = {{x = 10, y = 10}}
    snakeDirection = "RIGHT"
    score = 0
    gameRunning = true
    spawnFood()
end
function snakePanel:Paint(w, h)
    surface.SetDrawColor(50, 50, 50, 255)
    surface.DrawRect(0, 0, w, h)
    if gameRunning then
        drawSnake()
        drawFood()
    else
        draw.SimpleText("Game Over! Press R to restart", "DermaDefault", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    draw.SimpleText("Score: " .. score, "DermaDefault", 10, 10, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end
function frame:OnKeyCodePressed(key)
    if key == KEY_W and snakeDirection ~= "DOWN" then
        snakeDirection = "UP"
    elseif key == KEY_S and snakeDirection ~= "UP" then
        snakeDirection = "DOWN"
    elseif key == KEY_A and snakeDirection ~= "RIGHT" then
        snakeDirection = "LEFT"
    elseif key == KEY_D and snakeDirection ~= "LEFT" then
        snakeDirection = "RIGHT"
    elseif key == KEY_R then
        resetGame()
    end
end
timer.Create("SnakeGameTimer", 0.2, 0, function()
    if not IsValid(frame) then
        timer.Remove("SnakeGameTimer")
        snakeGameOpen = false
        return
    end
    if gameRunning then
        moveSnake()
    end
    snakePanel:InvalidateLayout(true)
end)
frame.OnClose = function()
    timer.Remove("SnakeGameTimer")
    snakeGameOpen = false
    print("[Snake Game] Игра закрыта.")
end
resetGame()
end)
hook.Add("Player Spawn", "GuiltKnown",function(ply)
if ply == LocalPlayer() then
system.FlashWindow()
end
end)
hg.Skins = hg.Skins or {}
hg.Cases = hg.Cases or {}
hg.PlayerInventory = hg.PlayerInventory or {}
local RARITY_COLORS = {
    ["Обычный"] = Color(150, 150, 150, 255),
    ["Необычный"] = Color(80, 120, 255, 255),
    ["Редкий"] = Color(180, 50, 255, 255),
    ["Легендарный"] = Color(255, 180, 0, 255)
}
function hg.GetMaterialFromURL(url, callback)
    local cacheDir = "hg_cache"
    if not file.Exists(cacheDir, "DATA") then
        file.CreateDir(cacheDir)
    end
    local fileName = util.CRC(url) .. ".png"
    local filePath = cacheDir .. "/" .. fileName
    local matPath = "data/" .. filePath
    if file.Exists(filePath, "DATA") then
        local mat = Material(matPath)
        if mat and not mat:IsError() then
            if isfunction(callback) then
                callback(mat)
            end
            return
        end
    end
    http.Fetch(url, function(body, len, headers, code)
        if code == 200 and body and body ~= "" then
            file.Write(filePath, body)
            local mat = Material(matPath)
            if mat and not mat:IsError() then
                if isfunction(callback) then
                    callback(mat)
                end
            end
        else
             print("[hg.GetMaterialFromURL] Failed to download: " .. url)
        end
    end, function(err)
        print("[hg.GetMaterialFromURL] Error: " .. err)
    end)
end
function hg.DefineSkins()
    hg.Skins = {
        ["combine_soldier"] = { name = "Солдат Альянса", model = "models/player/combine_soldier.mdl", rarity = "Обычный" },
        ["combine_prisonguard"] = { name = "Охранник тюрьмы", model = "models/player/combine_soldier_prisonguard.mdl", rarity = "Необычный" },
        ["combine_shotgunner"] = { name = "Шотганнер", model = "models/player/combine_shotgunner.mdl", rarity = "Необычный" },
        ["combine_elite"] = { name = "Элитный Солдат", model = "models/police.mdl", rarity = "Редкий" },
        ["citizen_male_01"] = { name = "Гражданин 01", model = "models/player/group01/male_01.mdl", rarity = "Обычный" },
        ["citizen_male_02"] = { name = "Гражданин 02", model = "models/player/group01/male_02.mdl", rarity = "Обычный" },
        ["citizen_female_01"] = { name = "Гражданка 01", model = "models/player/group01/female_01.mdl", rarity = "Обычный" },
        ["citizen_refugee"] = { name = "Беженец", model = "models/player/refugee.mdl", rarity = "Редкий" },
        ["gman"] = { name = "G-Man", model = "models/player/gman_high.mdl", rarity = "Легендарный" },
    }
end
function hg.DefineCases()
    hg.Cases["skin_case"] = {
        name = "Кейс со скинами",
        img = "https://github.com/bebebe3/papochka-ahh/blob/main/55751580b1a3fcf9772078d1790a4a67.jpg?raw=true",
        contents = table.GetKeys(hg.Skins)
    }
end
function hg.SavePlayerInventory()
    file.Write("hg_player_inventory.txt", util.TableToJSON(hg.PlayerInventory))
end
function hg.LoadPlayerInventory()
    if file.Exists("hg_player_inventory.txt", "DATA") then
        local data = file.Read("hg_player_inventory.txt", "DATA")
        if data and data ~= "" then
            local success, decoded = pcall(util.JSONToTable, data)
            if success and type(decoded) == "table" then
                hg.PlayerInventory = decoded
            else
                hg.PlayerInventory = {}
            end
        end
    end
end
function hg.AddItemToInventory(skinID)
    hg.PlayerInventory[skinID] = (hg.PlayerInventory[skinID] or 0) + 1
    hg.SavePlayerInventory()
end
hook.Add("InitPostEntity", "hg_LoadCaseSystemData", function()
    hg.DefineSkins()
    hg.DefineCases()
    hg.LoadPlayerInventory()
end)
function hg.OpenCaseAnimation(caseID)
    if IsValid(hg.CaseHubFrame) then hg.CaseHubFrame:Close() end
    local caseData = hg.Cases[caseID]
    if not caseData then return end
    local ROULETTE_ITEMS = 80
    local WIN_INDEX = ROULETTE_ITEMS - 7
    local ITEM_WIDTH, ITEM_HEIGHT = 160, 200
    local ITEM_MARGIN = 10
    local TOTAL_ITEM_WIDTH = ITEM_WIDTH + ITEM_MARGIN
    local rouletteList = {}
    for i = 1, ROULETTE_ITEMS do
        local skinID = table.Random(caseData.contents)
        rouletteList[i] = skinID
    end
    local wonSkinID = table.Random(caseData.contents)
    rouletteList[WIN_INDEX] = wonSkinID
    hg.AddItemToInventory(wonSkinID)
    local wonSkinData = hg.Skins[wonSkinID]
    local bgPanel = vgui.Create("DPanel")
    bgPanel:SetSize(ScrW(), ScrH())
    bgPanel:SetPos(0, 0)
    bgPanel:MakePopup()
    bgPanel.Paint = function(self, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 150))
    end
    local w, h = ScrW() * 0.8, 400
    local spinFrame = vgui.Create("DFrame", bgPanel)
    spinFrame:SetSize(w, h)
    spinFrame:Center()
    spinFrame:SetTitle("")
    spinFrame:ShowCloseButton(false)
    spinFrame.Paint = function(self, fw, fh)
        local pointerY = (fh - ITEM_HEIGHT) / 2 - 20
        surface.SetDrawColor(colorAccent)
        draw.RoundedBox(0, fw/2 - 2, 0, 4, fh, colorLine)
        surface.SetDrawColor(colorAccent)
        surface.DrawTriangle(fw/2 - 12, pointerY, fw/2, pointerY + 12, fw/2 + 12, pointerY)
        surface.DrawTriangle(fw/2 - 12, fh - pointerY, fw/2, fh - pointerY - 12, fw/2 + 12, fh - pointerY)
    end
    spinFrame.OnClose = function()
        if IsValid(bgPanel) then bgPanel:Remove() end
    end
    local reel = vgui.Create("DPanel", spinFrame)
    reel:SetSize(ROULETTE_ITEMS * TOTAL_ITEM_WIDTH, ITEM_HEIGHT)
    reel:SetPos(0, (h - ITEM_HEIGHT) / 2)
    reel.Paint = function() end
    reel.lastItemIndex = 0
    reel.Think = function(self)
        if not self.isSpinning then return end
        local currentPos = self:GetX()
        local centerOffset = (spinFrame:GetWide() / 2) - (ITEM_WIDTH / 2)
        local index = math.floor(-(currentPos - centerOffset) / TOTAL_ITEM_WIDTH) + 1
        if index ~= self.lastItemIndex and index > 0 and index <= ROULETTE_ITEMS then
            surface.PlaySound("ui/buttonrollover.wav")
            self.lastItemIndex = index
        end
    end
    for i, skinID in ipairs(rouletteList) do
        local skinData = hg.Skins[skinID]
        if not skinData then continue end
        local itemCard = vgui.Create("DPanel", reel)
        itemCard:SetSize(ITEM_WIDTH, ITEM_HEIGHT)
        itemCard:SetPos((i - 1) * TOTAL_ITEM_WIDTH, 0)
        local rarityColor = RARITY_COLORS[skinData.rarity] or color_white
        itemCard.Paint = function(self, iw, ih)
            draw.RoundedBox(4, 0, 0, iw, ih, Color(40, 40, 40, 200))
            surface.SetDrawColor(rarityColor)
            surface.DrawOutlinedRect(1, 1, iw-2, ih-2, 2)
            draw.RoundedBox(4, 0, ih - 30, iw, 30, Color(30, 30, 30, 220))
            draw.SimpleText(skinData.name, "ZB_InterfaceSmall", iw / 2, ih - 15, colorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        local model = vgui.Create("DModelPanel", itemCard)
        model:SetSize(ITEM_WIDTH - 20, ITEM_HEIGHT - 40)
        model:SetPos(10, 5)
        model:SetModel(skinData.model)
        model.LayoutEntity = function(ent) ent:SetAngles(Angle(0, -135, 0)) end
        model:SetCamPos(Vector(50, 50, 25))
        model:SetLookAt(Vector(0, 0, 25))
    end
    local targetX = (w / 2) - ((WIN_INDEX - 1) * TOTAL_ITEM_WIDTH) - (ITEM_WIDTH / 2) + math.Rand(-ITEM_WIDTH * 0.3, ITEM_WIDTH * 0.3)
    reel.isSpinning = true
    reel:MoveTo(targetX, reel:GetY(), 7, 0, EASE_OUT_CUBIC, function()
        reel.isSpinning = false
        surface.PlaySound("items/item_pickup.wav")
        local winningCard = reel:GetChild(WIN_INDEX - 1)
        if IsValid(winningCard) then
            winningCard:SetSize(ITEM_WIDTH * 1.1, ITEM_HEIGHT * 1.1)
            winningCard:Center()
            winningCard:MoveTo(winningCard:GetX(), winningCard:GetY() - 10, 0.1, 0, EASE_OUT_BACK, function()
                winningCard:SizeTo(ITEM_WIDTH, ITEM_HEIGHT, 0.2, 0, -1)
                winningCard:MoveTo(winningCard:GetX(), winningCard:GetY() + 10, 0.2, 0, -1)
            end)
        end
        timer.Simple(2.5, function()
            if IsValid(spinFrame) then spinFrame:Close() end
        end)
    end)
end
function hg.OpenCaseAndInventoryMenu()
    if IsValid(hg.CaseHubFrame) then
        hg.CaseHubFrame:Remove()
    end
    local w, h = 800, 600
    hg.CaseHubFrame = vgui.Create("DFrame")
    hg.CaseHubFrame:SetSize(w, h)
    hg.CaseHubFrame:Center()
    hg.CaseHubFrame:SetTitle("")
    hg.CaseHubFrame:MakePopup()
    hg.CaseHubFrame:ShowCloseButton(true)
    hg.CaseHubFrame.Paint = function(self, fw, fh)
        BlurBackground(self, 5, 5, 150)
        draw.RoundedBox(6, 0, 0, fw, fh, colorBG_Scoreboard)
        draw.SimpleText("Кейсы и Инвентарь", "ZB_InterfaceTitle", 20, 20, colorText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(colorLine)
        surface.DrawLine(20, 50, fw - 20, 50)
    end
    local sheet = vgui.Create("DPropertySheet", hg.CaseHubFrame)
    sheet:SetPos(10, 60)
    sheet:SetSize(w - 20, h - 70)
    local casesPanel = vgui.Create("DScrollPanel", sheet)
    sheet:AddSheet("Кейсы", casesPanel, "icon16/box.png")
    for caseID, caseData in pairs(hg.Cases) do
        local caseCard = vgui.Create("DPanel", casesPanel)
        caseCard:SetSize(200, 280)
        caseCard:SetPos(20, 20)
        caseCard.Paint = function(self, cw, ch)
            draw.RoundedBox(4, 0, 0, cw, ch, Color(40, 40, 40, 200))
        end
        local caseImage = vgui.Create("DImage", caseCard)
        caseImage:SetSize(180, 180)
        caseImage:SetPos(10, 10)
        hg.GetMaterialFromURL(caseData.img, function(mat)
            if IsValid(caseImage) then caseImage:SetMaterial(mat) end
        end)
        local caseName = vgui.Create("DLabel", caseCard)
        caseName:SetFont("ZB_InterfaceMediumLarge")
        caseName:SetText(caseData.name)
        caseName:SetPos(100, 200)
        caseName:SizeToContents()
        caseName:SetPos(100 - caseName:GetWide() / 2, 205)
        caseName:SetColor(colorText)
        local openBtn = vgui.Create("DButton", caseCard)
        openBtn:SetSize(120, 30)
        openBtn:SetPos(40, 240)
        openBtn:SetText("")
        openBtn.LabelText = "Открыть"
        openBtn.Paint = PaintMinimalButton
        openBtn.DoClick = function()
            hg.OpenCaseAnimation(caseID)
        end
    end
    local inventoryPanel = vgui.Create("DPanel", sheet)
    sheet:AddSheet("Инвентарь", inventoryPanel, "icon16/briefcase.png")
    local scroll = vgui.Create("DScrollPanel", inventoryPanel)
    scroll:Dock(FILL)
    local icons = vgui.Create("DIconLayout", scroll)
    icons:Dock(FILL)
    icons:SetSpaceX(10)
    icons:SetSpaceY(10)
    icons:DockMargin(10, 10, 10, 10)
    local function PopulateInventory()
        icons:Clear()
        if table.Count(hg.PlayerInventory) == 0 then
            local noItemsLabel = vgui.Create("DLabel", icons)
            noItemsLabel:SetText("Ваш инвентарь пуст.")
            noItemsLabel:SetFont("ZB_InterfaceLarge")
            noItemsLabel:SetColor(colorSubText)
            noItemsLabel:SizeToContents()
            noItemsLabel:SetPos(inventoryPanel:GetWide() / 2 - noItemsLabel:GetWide()/2, inventoryPanel:GetTall() / 2 - noItemsLabel:GetTall()/2)
            return
        end
        local sortedInventory = {}
        for id, _ in pairs(hg.PlayerInventory) do table.insert(sortedInventory, id) end
        table.sort(sortedInventory)
        for _, skinID in ipairs(sortedInventory) do
            local count = hg.PlayerInventory[skinID]
            local skinData = hg.Skins[skinID]
            if not skinData then continue end
            local itemCard = vgui.Create("DPanel", icons)
            itemCard:SetSize(150, 200)
            local rarityColor = RARITY_COLORS[skinData.rarity] or color_white
            itemCard.Paint = function(self, iw, ih)
                draw.RoundedBox(4, 0, 0, iw, ih, Color(40, 40, 40, 200))
                surface.SetDrawColor(rarityColor)
                surface.DrawOutlinedRect(0, 0, iw, ih, 2)
                draw.RoundedBox(4, 0, ih - 20, iw, 20, Color(30,30,30,220))
                draw.SimpleText(skinData.name, "ZB_InterfaceSmall", iw / 2, ih - 10, colorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            local model = vgui.Create("DModelPanel", itemCard)
            model:SetSize(130, 160)
            model:SetPos(10, 5)
            model:SetModel(skinData.model)
            model.LayoutEntity = function(ent, Mdl) Mdl:SetAngles(Angle(0, -135, 0)) end
            if count > 1 then
                local countLabel = vgui.Create("DLabel", itemCard)
                countLabel:SetFont("DermaDefaultBold")
                countLabel:SetText("x" .. count)
                countLabel:SetColor(color_white)
                countLabel:SizeToContents()
                countLabel:SetPos(itemCard:GetWide() - 5 - countLabel:GetWide(), 5)
            end
        end
    end
    sheet.OnActiveTabChanged = function(s, old, new)
        if new == inventoryPanel then
            PopulateInventory()
        end
    end
    PopulateInventory()
end
if file.Exists("zcity/gamemode/libraries/sh_weapons.lua", "LUA") then
	include("libraries/sh_weapons.lua")
end
if file.Exists("zcity/gamemode/libraries/cl_draw.lua", "LUA") then
	include("libraries/cl_draw.lua")
end
if file.Exists("zcity/gamemode/libraries/cl_hud.lua", "LUA") then
	include("libraries/cl_hud.lua")
end
if file.Exists("zcity/gamemode/modes/tdm/cl_tdm.lua", "LUA") then
	include("modes/tdm/cl_tdm.lua")
end
if file.Exists("zcity/gamemode/modes/dm/cl_dm.lua", "LUA") then
	include("modes/dm/cl_dm.lua")
end
function zb.InitializeClient()
    if zb.modes and zb.currentMode then
        local mode = zb.modes[zb.currentMode]
        if mode and mode.ClientInitialize then
            mode:ClientInitialize()
        end
    end
end
hook.Add("InitPostEntity", "InitializeZBClient", function()
    zb.InitializeClient()
end)
net.Receive("ShowIntroScreen", function()
end)