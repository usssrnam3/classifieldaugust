SWEP.Base = "homigrad_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "AK-12"
SWEP.Author = "Izhevsk Machine-Building Plant"
SWEP.Instructions = "The AK-12, \"Avtomat Kalashnikova, 2012\" (GRAU index 6P70) is a Russian gas-operated assault rifle chambered in 5.45×39mm designed and manufactured by the Kalashnikov Concern (formerly Izhmash), making it the fifth generation of Kalashnikov rifles."
SWEP.Category = "Weapons - Assault Rifles"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.ViewModel = ""
SWEP.WorldModel = "models/weapons/w_rif_ak47.mdl"
SWEP.WorldModelFake = "models/weapons/tfa_grovez/ak12/v_ak12.mdl"
SWEP.FakePos = Vector(6, -2.80, 6.8)
SWEP.FakeAng = Angle(0, 180, 0)
SWEP.AttachmentPos = Vector(-9,3.3,28)
SWEP.AttachmentAng = Angle(180,0,180)
SWEP.FakeEjectBrassATT = "2"

SWEP.FakeMagDropBone = 76

SWEP.FakeReloadSounds = {
	[0.35] = "weapons/ak74/ak74_magout.wav",
	[0.38] = "weapons/ak74/ak74_magout_rattle.wav",
	[0.8] = "weapons/ak74/ak74_magin.wav",
	[0.85] = "weapons/universal/uni_crawl_l_03.wav",
	[1.00] = "weapons/universal/uni_crawl_l_05.wav",
}
SWEP.FakeViewBobBone = "ValveBiped.Bip01_R_ForeArm"
SWEP.FakeViewBobBaseBone = "Spine"
SWEP.ViewPunchDiv = 15
SWEP.FakeEmptyReloadSounds = {
	[0.36] = "weapons/ak74/ak74_magout.wav",
	[0.38] = "weapons/ak74/ak74_magout_rattle.wav",
	[0.60] = "weapons/ak74/ak74_magin.wav",
	[0.70] = "weapons/universal/uni_crawl_l_05.wav",
	[0.82] = "weapons/ak74/ak74_boltback.wav",
	[0.87] = "weapons/ak74/ak74_boltrelease.wav",
}
SWEP.MagModel = "models/weapons/arc9/darsu_eft/mods/mag_ak_magpul_pmag_30_ak_akm_gen_m3_762x39_30.mdl"
SWEP.lmagpos = Vector(0,0,0)
SWEP.lmagang = Angle(0,0,0)
SWEP.lmagpos2 = Vector(0,-0.0,-0)
SWEP.lmagang2 = Angle(-0,90,0)
if CLIENT then

	local vector_full = Vector(1, 1, 1)

	SWEP.FakeReloadEvents = {
		[0.15] = function(self,timeMul)
			if self:Clip1() < 1 then
			self:GetOwner():PullLHTowards("ValveBiped.Bip01_Spine2", 0.67 * timeMul)
			end
		end,
		[0.25] = function(self,timeMul)
			if self:Clip1() < 1 then
			self:GetWM():ManipulateBoneScale(86, vector_full)
			end
		end,
		[0.40] = function(self,timeMul)
			if self:Clip1() < 1 then
				hg.CreateMag( self, Vector(25,0,0) ) 
				self:GetWM():ManipulateBoneScale(76, vector_origin)
				self:GetWM():ManipulateBoneScale(77, vector_origin)
				self:GetWM():ManipulateBoneScale(78, vector_origin)
			end
		end,
			[0.98] = function(self,timeMul)
			if self:Clip1() < 1 then
			self:GetWM():ManipulateBoneScale(76, vector_full)
			self:GetWM():ManipulateBoneScale(77, vector_full)
			self:GetWM():ManipulateBoneScale(78, vector_full)
			self:GetWM():ManipulateBoneScale(86, vector_origin)
			end
		end,
		[0.97] = function(self,timeMul)
			if self:Clip1() < 1 then
			self:GetWM():ManipulateBoneScale(86, vector_origin)
			end
		end
	}
end

SWEP.AnimList = {
	["idle"] = "base_idle",
	["reload"] = "base_reload",
	["reload_empty"] = "base_reloadempty",
}



SWEP.weaponInvCategory = 1
SWEP.CustomEjectAngle = Angle(0, 0, 0)
SWEP.Primary.ClipSize = 30
SWEP.Primary.DefaultClip = 30
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "5.45x39 mm"

SWEP.CustomShell = "545x39"

SWEP.ScrappersSlot = "Primary"
SWEP.Primary.Cone = 0
SWEP.Primary.Damage = 35
SWEP.Primary.Spread = 0
SWEP.Primary.Force = 35
SWEP.Primary.Sound = {"weapons/ak74/ak74_tp.wav", 85, 90, 100}
SWEP.Primary.SoundFP = {"weapons/ak74/ak74_fp.wav", 85, 90, 100}

SWEP.SupressedSound = {"weapons/ak74/ak74_suppressed_tp.wav", 65, 90, 100}
SWEP.SupressedSoundFP = {"weapons/ak74/ak74_suppressed_fp.wav", 65, 90, 100}

SWEP.DistSound = "weapons/ak74/ak74_dist.wav"
SWEP.Primary.SoundEmpty = {"zcitysnd/sound/weapons/ak74/handling/ak74_empty.wav", 75, 100, 105, CHAN_WEAPON, 2}
SWEP.Primary.Wait = 0.075
SWEP.ReloadTime = 5.5
SWEP.ReloadSoundes = {
	"none",
	"none",
	"weapons/tfa_ins2/akp/ak47/ak47_magout.wav",
	"none",
	"weapons/tfa_ins2/akp/ak47/ak47_magin.wav",
	"weapons/tfa_ins2/akp/aks74u/aks_boltback.wav",
	"weapons/tfa_ins2/akp/aks74u/aks_boltrelease.wav",
	"none",
	"none"
}

SWEP.PPSMuzzleEffect = "pcf_jack_mf_mrifle1" -- shared in sh_effects.lua

SWEP.LocalMuzzlePos = Vector(-21.0,-0.3,3.1)
SWEP.LocalMuzzleAng = Angle(1.4,179.85,0)
SWEP.WeaponEyeAngles = Angle(0,0,0)

SWEP.HoldType = "rpg"
SWEP.ZoomPos = Vector(0, 0.2868, 5.7746)
SWEP.RHandPos = Vector(-10, -1, 4)
SWEP.LHandPos = Vector(7, -2, -2)
SWEP.Penetration = 11
function SWEP:ModelCreated(model)
	if CLIENT and self:GetWM() and not isbool(self:GetWM()) then
		self:GetWM():ManipulateBoneScale(86, vector_origin)
	end
end
SWEP.Spray = {}
for i = 1, 30 do
	SWEP.Spray[i] = Angle(-0.01 - math.cos(i) * 0.02, math.cos(i * i) * 0.02, 0) * 0.5
end

SWEP.WepSelectIcon2 = Material("vgui/inventory/weapon_ak12u")
SWEP.IconOverride = "vgui/inventory/weapon_ak12u"

SWEP.Ergonomics = 1.0
SWEP.WorldPos = Vector(3, -1, -0.5)
SWEP.WorldAng = Angle(0, 180, 0)
SWEP.UseCustomWorldModel = true
SWEP.attPos = Vector(-4, -4, 28)
SWEP.attAng = Angle(0, -180, -180)
SWEP.lengthSub = 25
SWEP.handsAng = Angle(1, -1.5, 0)

SWEP.availableAttachments = {
	sight = {
		[1] = {"optic6", Vector(-1.5,-3,0), {}},
		[2] = {"optic5", Vector(-0,-3,0), {}},
		[3] = {"optic9", Vector(-0.5,-0.54,0), {}},
		[4] = {"holo13", Vector(-0.5,0.15,0), {}},
		[5] = {"holo15", Vector(-0.5,-1.6	,0), {}},

		["mountType"] = {"picatinny"},
		["mount"] = {["picatinny"] = Vector(-21.8, -2.3, -0.08)},
		["mountAngle"] = {picatinny = Angle(0, 1.5, 180.00)},
	},
	barrel = {
		[1] = {"supressor1", Vector(0,0,0), {}},
		[2] = {"supressor8", Vector(0.2,-0.65,-0.2), {}},
		["mount"] = Vector(-7.0,0.0,0.1),
		["mountAngle"] = Angle(0, 1.5, 0),
	},
	grip = {
		[1] = {"grip3", Vector(-1,0.35,0), {}},
		["mount"] = { ["picatinny"] = Vector(1.0,1.7,0.00) },
		["mountAngle"] = {picatinny = Angle(0, 1.5, 180.00)},
		["mountType"] = {"picatinny"}
	},
	underbarrel = {
		[1] = {"laser5", Vector(0,0.2,0), {}},

		["mount"] = {["ak12"] = Vector(0,0,0),["picatinny_small"] = Vector(-1.4, -1.6, -0.25),["picatinny"] = Vector(1.5,-2.4,-0.9)},
		["mountAngle"] = {["ak12"] = Angle(0, 0, 0),["picatinny_small"] = Angle(0.85, 1.5, 0),["picatinny"] = Angle(-0.55, 1.4, -90)},
		["mountType"] = {"picatinny_small","picatinny","ak12"},
		["removehuy"] = {
			["picatinny"] = {
			},
			["picatinny_small"] = {
			},
			["ak12"] = {
			},
		}
	},
}

SWEP.weight = 3

--local to head
SWEP.RHPos = Vector(3,-6,3.5)
SWEP.RHAng = Angle(0,-12,90)
--local to rh
SWEP.LHPos = Vector(14,1.5,-3.6)
SWEP.LHAng = Angle(-110,-180,0)

local finger1 = Angle(25,0, 40)

SWEP.ShootAnimMul = 3
function SWEP:DrawPost()
	local wep = self:GetWeaponEntity()
	local vec = Vector(0,0,0)
	if CLIENT and IsValid(wep) then
		self.shooanim = LerpFT(0.4,self.shooanim or 0,self.ReloadSlideOffset)
		vec[1] = 0*self.shooanim
		vec[2] = 2.3*self.shooanim
		vec[3] = 0*self.shooanim
		wep:ManipulateBonePosition(79,vec,false)
	end
end

local lfang2 = Angle(0, -15, -1)
local lfang1 = Angle(-5, -5, -5)
local lfang0 = Angle(-12, -15, 20)
local vec_zero = Vector(0,0,0)
local ang_zero = Angle(0,0,0)
function SWEP:AnimHoldPost()

end

-- RELOAD ANIM AKM
SWEP.ReloadAnimLH = {
	Vector(0,0,0),
	Vector(-1.5,1.5,-7),
	Vector(-1.5,1.5,-7),
	Vector(-1.5,1.5,-7),
	Vector(-6,7,-9),
	Vector(-15,7,-15),
	Vector(-15,6,-15),
	Vector(-13,5,-5),
	Vector(-1.5,1.5,-7),
	Vector(-1.5,1.5,-7),
	Vector(-1.5,1.5,-7),
	"fastreload",
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
}

SWEP.ReloadAnimRH = {
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,0),
	Vector(0,0,1),
	Vector(8,1,2),
	Vector(9,4,-4),
	Vector(9,5,-4),
	Vector(8,5,-4),
	Vector(1,5,-3),
	Vector(1,5,-2),
	Vector(0,4,-1),
	Vector(0,5,0),
	"reloadend",
	Vector(-2,2,1),
	Vector(0,0,0),
}

SWEP.ReloadSlideAnim = {
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	3,
	3,
	0,
	0,
	0,
	0
}


SWEP.ReloadAnimLHAng = {
	Angle(0,0,0),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-70,0,110),
	Angle(-50,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-90,0,110),
	Angle(-60,0,95),
	Angle(0,0,60),
	Angle(0,0,30),
	Angle(0,0,2),
	Angle(0,0,0),
}

SWEP.ReloadAnimRHAng = {
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(0,0,0),
	Angle(15,0,-50),
	Angle(15,0,-50),
	Angle(15,0,-50),
	Angle(0,0,0),
}

SWEP.ReloadAnimWepAng = {
	Angle(0,0,0),
	Angle(-15,15,-17),
	Angle(-14,14,-22),
	Angle(-10,15,-24),
	Angle(12,14,-23),
	Angle(11,15,-20),
	Angle(12,14,-19),
	Angle(11,14,-20),
	Angle(7,17,-22),
	Angle(0,14,-21),
	Angle(0,15,-22),
	Angle(0,24,-23),
	Angle(0,25,-22),
	Angle(-15,24,-25),
	Angle(-15,25,-23),
	Angle(5,0,2),
	Angle(0,0,0),
}

-- Inspect Assault

SWEP.InspectAnimLH = {
	Vector(0,0,0)
}
SWEP.InspectAnimLHAng = {
	Angle(0,0,0)
}
SWEP.InspectAnimRH = {
	Vector(0,0,0)
}
SWEP.InspectAnimRHAng = {
	Angle(0,0,0)
}
SWEP.InspectAnimWepAng = {
	Angle(0,0,0),
	Angle(15,15,15),
	Angle(15,15,24),
	Angle(15,15,24),
	Angle(15,15,24),
	Angle(15,7,24),
	Angle(10,3,-5),
	Angle(2,3,-15),
	Angle(0,4,-22),
	Angle(0,3,-45),
	Angle(0,3,-45),
	Angle(0,-2,-2),
	Angle(0,0,0)
}