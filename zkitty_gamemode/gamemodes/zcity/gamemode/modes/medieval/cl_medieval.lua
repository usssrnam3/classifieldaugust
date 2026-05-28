MODE.name = "medieval"

local MODE = MODE
local medievalMusic = nil

net.Receive("medieval_start",function()
    surface.PlaySound("csgo_round.wav")
	zb.RemoveFade()
	
	if IsValid(medievalMusic) then
		medievalMusic:Stop()
		medievalMusic = nil
	end
	
	sound.PlayURL("https://uwupad.me/uploads/music/92260.mp3", "mono noblock", function(station, errID, err)
		if IsValid(station) then
			station:EnableLooping(true)
			station:SetVolume(1.0)
			station:Play()
			
			medievalMusic = station
			print("[Medieval] Music loaded successfully")
		else
			print("[Medieval] Failed to load music: ", errID, err)
		end
	end)
end)

local teams = {
	[0] = {
		objective = "Уничтожьте черных рыцарей!",
		name = "Красный Рыцарь",
		color1 = Color(190,0,0),
		color2 = Color(190,0,0)
	},
	[1] = {
		objective = "Уничтожьте красных рыцарей!",
		name = "Черный рыцарь",
		color1 = Color(109, 70, 70),
		color2 = Color(109, 70, 70)
	},
}

hook.Add( "StartCommand", "MEDIEVAL_DisallowMoveOrShoting", function( ply, mv )
	-- Убрали блокировку движения
end)

function MODE:RenderScreenspaceEffects()
    local StartTime = zb.ROUND_START or CurTime()
	if StartTime + 7.5 < CurTime() then return end
    local fade = math.Clamp(StartTime + 7.5 - CurTime(),0,1)

    surface.SetDrawColor(0,0,0,255 * fade)
    surface.DrawRect(-1,-1,ScrW() + 1,ScrH() + 1)
end

function MODE:HUDPaint()
    local StartTime = zb.ROUND_START or CurTime()
	self:AddHudPaint()
	
	-- Показываем только таймер раунда
	local time = string.FormattedTime( math.max(StartTime + (zb.ROUND_TIME or 300) - CurTime(), 0), "%02i:%02i:%02i" )
	draw.SimpleText( time, "ZB_HomicideMedium", sw * 0.5, sh * 0.95, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if StartTime + 20 < CurTime() then return end
	 
	if not lply:Alive() then return end
	zb.RemoveFade()
    local fade = math.Clamp(StartTime + 8 - CurTime(),0,1)
	local team_ = lply:Team()
    draw.SimpleText("ZBattle | "..(self.PrintName or "Medieval Battle"), "ZB_HomicideMediumLarge", sw * 0.5, sh * 0.1, Color(0,162,255, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    local Rolename = teams[team_].name
    local ColorRole = teams[team_].color1
    ColorRole.a = 255 * fade
    draw.SimpleText("Твоя роль: "..Rolename , "ZB_HomicideMediumLarge", sw * 0.5, sh * 0.5, ColorRole, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local Objective = teams[team_].objective
    local ColorObj = teams[team_].color2
    ColorObj.a = 255 * fade
    draw.SimpleText( Objective, "ZB_HomicideMedium", sw * 0.5, sh * 0.9, ColorObj, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if hg.PluvTown.Active then
		surface.SetMaterial(hg.PluvTown.PluvMadness)
		surface.SetDrawColor(255, 255, 255, math.random(175, 255) * fade / 2)
		surface.DrawTexturedRect(sw * 0.25, sh * 0.44 - ScreenScale(15), sw / 2, ScreenScale(30))

		draw.SimpleText("ГДЕ-ТО В Z-GORODOK", "ZB_ScrappersLarge", sw / 2, sh * 0.44 - ScreenScale(2), Color(0, 0, 0, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function MODE:AddHudPaint()
end

local CreateEndMenu

net.Receive("medieval_roundend",function()
	if IsValid(medievalMusic) then
		medievalMusic:Stop()
		medievalMusic = nil
	end
	
    CreateEndMenu()
end)

local colGray = Color(85,85,85,255)
local colRed = Color(130,10,10)
local colRedUp = Color(160,30,30)

local colWhite = Color(200,200,200)
local colWhiteUp = Color(220,220,220)

local col = Color(255,255,255,255)

local colSpect1 = Color(75,75,75,255)
local colSpect2 = Color(255,255,255)

local colorBG = Color(55,55,55,255)
local colorBGBlacky = Color(40,40,40,255)

local blurMat = Material("pp/blurscreen")
local Dynamic = 0

BlurBackground = BlurBackground or hg.DrawBlur

if IsValid(medievalEndMenu) then
    medievalEndMenu:Remove()
    medievalEndMenu = nil
end

CreateEndMenu = function()
	if IsValid(medievalEndMenu) then
		medievalEndMenu:Remove()
		medievalEndMenu = nil
	end
	Dynamic = 0
	medievalEndMenu = vgui.Create("ZFrame")

    surface.PlaySound("ambient/alarms/warningbell1.wav")

	local sizeX,sizeY = ScrW() / 2.5 ,ScrH() / 1.2
	local posX,posY = ScrW() / 1.3 - sizeX / 2,ScrH() / 2 - sizeY / 2

	medievalEndMenu:SetPos(posX,posY)
	medievalEndMenu:SetSize(sizeX,sizeY)
	medievalEndMenu:MakePopup()
	medievalEndMenu:SetKeyboardInputEnabled(false)
	medievalEndMenu:ShowCloseButton(false)

	local closebutton = vgui.Create("DButton",medievalEndMenu)
	closebutton:SetPos(5,5)
	closebutton:SetSize(ScrW() / 20,ScrH() / 30)
	closebutton:SetText("")
	
	closebutton.DoClick = function()
		if IsValid(medievalEndMenu) then
			medievalEndMenu:Close()
			medievalEndMenu = nil
		end
	end

	closebutton.Paint = function(self,w,h)
		surface.SetDrawColor( 122, 122, 122, 255)
        surface.DrawOutlinedRect( 0, 0, w, h, 2.5 )
		surface.SetFont( "ZB_InterfaceMedium" )
		surface.SetTextColor(col.r,col.g,col.b,col.a)
		local lengthX, lengthY = surface.GetTextSize("Закрыть")
		surface.SetTextPos( lengthX - lengthX/1.1, 4)
		surface.DrawText("Закрыть")
	end

    medievalEndMenu.Paint = function(self,w,h)
		BlurBackground(self)

		surface.SetFont( "ZB_InterfaceMediumLarge" )
		surface.SetTextColor(col.r,col.g,col.b,col.a)
		local lengthX, lengthY = surface.GetTextSize("Игроки:")
		surface.SetTextPos(w / 2 - lengthX/2,20)
		surface.DrawText("Игроки:")

		surface.SetDrawColor( 255, 0, 0, 128)
        surface.DrawOutlinedRect( 0, 0, w, h, 2.5 )
	end
	
	local DScrollPanel = vgui.Create("DScrollPanel", medievalEndMenu)
	DScrollPanel:SetPos(10, 80)
	DScrollPanel:SetSize(sizeX - 20, sizeY - 90)
	function DScrollPanel:Paint( w, h )
		BlurBackground(self)

		surface.SetDrawColor( 255, 0, 0, 128)
        surface.DrawOutlinedRect( 0, 0, w, h, 2.5 )
	end

	for i, ply in player.Iterator() do
		if ply:Team() == TEAM_SPECTATOR then continue end
		local but = vgui.Create("DButton",DScrollPanel)
		but:SetSize(100,50)
		but:Dock(TOP)
		but:DockMargin( 8, 6, 8, -1 )
		but:SetText("")
		but.Paint = function(self,w,h)
			local col1 = colGray
			local col2 = colSpect1
			
			if ply:Alive() then
				if ply:Team() == 0 then
					col1 = colRed
					col2 = colRedUp
				else
					col1 = colWhite
					col2 = colWhiteUp
				end
			end
			
			surface.SetDrawColor(col1.r,col1.g,col1.b,col1.a)
			surface.DrawRect(0,0,w,h)
			surface.SetDrawColor(col2.r,col2.g,col2.b,col2.a)
			surface.DrawRect(0,h/2,w,h/2)

            local col = ply:GetPlayerColor():ToColor()
			surface.SetFont( "ZB_InterfaceMediumLarge" )
			local lengthX, lengthY = surface.GetTextSize( ply:GetPlayerName() or "Вышел..." )
			
			surface.SetTextColor(0,0,0,255)
			surface.SetTextPos(w / 2 + 1,h/2 - lengthY/2 + 1)
			surface.DrawText(ply:GetPlayerName() or "Вышел...")

			surface.SetTextColor(col.r,col.g,col.b,col.a)
			surface.SetTextPos(w / 2,h/2 - lengthY/2)
			surface.DrawText(ply:GetPlayerName() or "Вышел...")

            
			local col = colSpect2
			surface.SetFont( "ZB_InterfaceMediumLarge" )
			surface.SetTextColor(col.r,col.g,col.b,col.a)
			local lengthX, lengthY = surface.GetTextSize( ply:GetPlayerName() or "Вышел..." )
			surface.SetTextPos(15,h/2 - lengthY/2)
			surface.DrawText((ply:Name() .. (not ply:Alive() and " - погиб" or "")) or "Вышел...")

			surface.SetFont( "ZB_InterfaceMediumLarge" )
			surface.SetTextColor(col.r,col.g,col.b,col.a)
			local lengthX, lengthY = surface.GetTextSize( ply:Frags() or "Вышел..." )
			surface.SetTextPos(w - lengthX -15,h/2 - lengthY/2)
			surface.DrawText(ply:Frags() or "Вышел...")
		end

		function but:DoClick()
			if ply:IsBot() then chat.AddText(Color(255,0,0), "Это бот") return end
			gui.OpenURL("https://steamcommunity.com/profiles/"..ply:SteamID64())
		end

		DScrollPanel:AddItem(but)
	end

	return true
end

function MODE:RoundStart()
    if IsValid(medievalEndMenu) then
        medievalEndMenu:Remove()
        medievalEndMenu = nil
    end
end

hook.Add("Think", "medieval_music_keeper", function()
	local rnd = CurrentRound()
	if not rnd or rnd.name ~= "medieval" then
		if IsValid(medievalMusic) then
			medievalMusic:Stop()
			medievalMusic = nil
		end
		return
	end
	
	if IsValid(medievalMusic) and not medievalMusic:IsPlaying() then
		medievalMusic:Play()
	end
end)

hook.Add("PostPlayerDraw", "medieval_team_esp", function(ply)
	local rnd = CurrentRound()
	if not rnd or rnd.name ~= "medieval" then return end
	if ply == LocalPlayer() then return end
	if not IsValid(lply) or not lply:Alive() then return end
	if not ply:Alive() then return end
	
	if ply:GetNWBool("Fake", false) then return end
	
end)
