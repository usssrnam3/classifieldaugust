local hg = hg or {}

if CLIENT then
	print("Concussion module loaded.")
end

local concussion_smooth = 0
local concussion_sound = nil
local concussion_color_tab = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0
}

local function clear_concussion_effects(ply, instant)
	concussion_smooth = 0

	if IsValid(ply) and ply.hg_concussion_dsp then
		ply:SetDSP(0, false)
		ply.hg_concussion_dsp = nil
	end

	if concussion_sound then
		if instant then
			concussion_sound:Stop()
		else
			concussion_sound:FadeOut(1.4)
		end
		concussion_sound = nil
	end
end

hook.Add("HG_OrganismClientReset", "hg_concussion_reset", function(ply)
	if ply ~= LocalPlayer() then return end
	clear_concussion_effects(ply, true)
end)

hook.Add("RenderScreenspaceEffects", "hg_concussion_effects", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then 
		clear_concussion_effects(ply, true)
		return 
	end

	local org = ply.organism
	if not org then 
		clear_concussion_effects(ply, true)
		return 
	end

	local concussion = org.concussion or 0
	
	-- Strong head hits should punch in fast, then fade away smoothly.
	local smoothSpeed = concussion > concussion_smooth and 8 or 1.4
	concussion_smooth = math.Approach(concussion_smooth, concussion, FrameTime() * smoothSpeed)

	-- Handle end of concussion or otrub
	if (concussion <= 0 and concussion_smooth <= 0.01) or org.otrub then 
		clear_concussion_effects(ply, false)
		return 
	end
	
	-- Sound Logic (Shellshock)
	if concussion_smooth > 0 then
		if not concussion_sound then
			-- Pick one of the 3 sounds randomly
			local soundPath = "shellshock/" .. math.random(1, 3) .. ".mp3"
			concussion_sound = CreateSound(ply, soundPath)
			concussion_sound:Play()
		end

		if concussion_sound then
			-- Volume scales with intensity (0 to 1)
			-- Using 0.1 fade time for smooth volume changes
			local vol = math.Clamp(concussion_smooth / 5, 0, 1) -- Max volume at 5 concussion
			concussion_sound:ChangeVolume(vol, 0.1)
		end
	end

	-- Sound muffling (DSP) when concussion > 1
	if concussion_smooth > 1 then
		if ply.hg_concussion_dsp != 14 then
			ply:SetDSP(14, false)
			ply.hg_concussion_dsp = 14
		end
	else
		if ply.hg_concussion_dsp == 14 then
			ply:SetDSP(0, false)
			ply.hg_concussion_dsp = nil
		end
	end

	if concussion_smooth <= 0.35 then return end

	-- Visual Effects
	local intensity = math.Clamp((concussion_smooth - 0.35) / 4.5, 0, 1)
	local pulse = math.ease.InOutSine((math.sin(CurTime() * (2.4 + intensity * 3.2)) + 1) * 0.5)
	local horizontal_blur = 8 + (intensity * 18)

	local darken = 0.04 * intensity
	local multiply = 0.85 * intensity + pulse * 0.2
	local color_mul = 0.18
	
	DrawBloom(darken, multiply, horizontal_blur, 0, 1, color_mul, 134/255, 210/255, 240/255)

	concussion_color_tab["$pp_colour_brightness"] = -0.01 - intensity * 0.055
	concussion_color_tab["$pp_colour_contrast"] = 1 - intensity * 0.08
	concussion_color_tab["$pp_colour_colour"] = 1 - intensity * 0.42
	concussion_color_tab["$pp_colour_addr"] = 0.008 * pulse * intensity
	DrawColorModify(concussion_color_tab)

end)
