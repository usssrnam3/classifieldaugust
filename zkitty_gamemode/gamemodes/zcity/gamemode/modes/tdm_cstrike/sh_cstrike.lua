local MODE = MODE

MODE.base = "tdm"

MODE.PrintName = "Counter-Strike"
MODE.name = "cstrike"

zb.Points.BOMB_ZONE_A = zb.Points.BOMB_ZONE_A or {}
zb.Points.BOMB_ZONE_A.Color = Color(0,50,70)
zb.Points.BOMB_ZONE_A.Name = "BOMB_ZONE_A"

zb.Points.BOMB_ZONE_B = zb.Points.BOMB_ZONE_B or {}
zb.Points.BOMB_ZONE_B.Color = Color(70,50,0)
zb.Points.BOMB_ZONE_B.Name = "BOMB_ZONE_B"

zb.Points.HOSTAGE_DELIVERY_ZONE = zb.Points.HOSTAGE_DELIVERY_ZONE or {}
zb.Points.HOSTAGE_DELIVERY_ZONE.Color = Color(150,150,150)
zb.Points.HOSTAGE_DELIVERY_ZONE.Name = "HOSTAGE_DELIVERY_ZONE"

if not MODE.BuyItems then
	MODE.BuyItems = {}
end

local priority = 1
local function AddItemToBUY(name, type, class, price, category, attachments, ammo, team)
    if not MODE.BuyItems[category] then
        MODE.BuyItems[category] = {}
        MODE.BuyItems[category].Priority = priority
        priority = priority + 1
    end

    MODE.BuyItems[category][name] = {
        Type = type,
        ItemClass = class,
        Price = price,
        Category = category,
        Attachments = attachments or {},
        Amount = ammo,
        TeamBased = team,
    }
end

AddItemToBUY( "IIIA Vest", "Armor", "ent_armor_vest3", 450, "Equipment", {} )
AddItemToBUY( "III Vest", "Armor", "ent_armor_vest4", 650, "Equipment", {} )
AddItemToBUY( "IV Vest", "Armor", "ent_armor_vest1", 1000, "Equipment", {} )
AddItemToBUY( "Tactical Vest", "Armor", "ent_armor_vest23", 550, "Equipment", {} )
AddItemToBUY( "Light Vest", "Armor", "ent_armor_vest11", 400, "Equipment", {} )
AddItemToBUY( "Combat Vest", "Armor", "ent_armor_vest9", 500, "Equipment", {} )
AddItemToBUY( "Heavy Vest", "Armor", "ent_armor_vest21", 750, "Equipment", {} )
AddItemToBUY( "Assault Vest", "Armor", "ent_armor_vest27", 800, "Equipment", {} )
AddItemToBUY( "Recon Vest", "Armor", "ent_armor_vest17", 600, "Equipment", {} )
AddItemToBUY( "Operator Vest", "Armor", "ent_armor_vest14", 700, "Equipment", {} )
AddItemToBUY( "Elite Vest", "Armor", "ent_armor_vest25", 850, "Equipment", {} )
AddItemToBUY( "ACH III Helmet", "Armor", "ent_armor_helmet1", 350, "Equipment", {} )
AddItemToBUY( "Combat Helmet", "Armor", "ent_armor_helmet8", 400, "Equipment", {} )
AddItemToBUY( "Tactical Helmet", "Armor", "ent_armor_helmet12", 450, "Equipment", {} )
AddItemToBUY( "Advanced Helmet", "Armor", "ent_armor_helmet17", 500, "Equipment", {} )
AddItemToBUY( "Ballistic Mask", "Armor", "ent_armor_mask1", 650, "Equipment", {} )
AddItemToBUY( "Tactical Mask", "Armor", "ent_armor_mask5", 700, "Equipment", {} )

AddItemToBUY( "NVG-GPNVG-18", "Armor", "ent_armor_nightvision1", 450, "Equipment", {} )
AddItemToBUY( "Flashlight", "Armor", "hg_flashlight", 250, "Equipment", {} )

AddItemToBUY( "HK-USP", "Weapon", "weapon_hk_usp", 500, "Pistols", {"supressor3", "supressor4"}, nil, 1 )
AddItemToBUY( "Glock-17", "Weapon", "weapon_glock17", 550, "Pistols", {"supressor4", "holo16", "laser3", "laser1"} )
AddItemToBUY( "Glock-18C", "Weapon", "weapon_glock18c", 1400, "Pistols", {"supressor4", "holo16", "laser3", "laser1"} )
AddItemToBUY( "Walter-P22", "Weapon", "weapon_p22", 300, "Pistols", {"supressor4"}, nil, 0 )
AddItemToBUY( "Desert Eagle", "Weapon", "weapon_deagle", 900, "Pistols" )
AddItemToBUY( "MR-96", "Weapon", "weapon_revolver2", 750, "Pistols", {"supressor4"} )
AddItemToBUY( "FNX-45", "Weapon", "weapon_fn45", 700, "Pistols", {"supressor4", "holo16", "laser3", "laser1"}, nil, 1 )
AddItemToBUY( "Colt M45A1", "Weapon", "weapon_m45", 450, "Pistols", {} )
AddItemToBUY( "Colt M1911", "Weapon", "weapon_m1911", 400, "Pistols", {} )
AddItemToBUY( "Browning Hi-Power", "Weapon", "weapon_browninghp", 700, "Pistols", {} )
AddItemToBUY( "Beretta PX4", "Weapon", "weapon_px4beretta", 400, "Pistols", {"supressor4"} )
AddItemToBUY( "PL-15", "Weapon", "weapon_pl15", 500, "Pistols", {"supressor4"}, nil, 1 )
AddItemToBUY( "ČZ 75", "Weapon", "weapon_cz75", 500, "Pistols", {"supressor4"}, nil, 0 )
AddItemToBUY( "Colt King Cobra", "Weapon", "weapon_revolver357", 800, "Pistols", {} )

AddItemToBUY( "MP-443 Grach", "Weapon", "weapon_grach", 750, "Pistols", {"supressor4","supressor6","laser5"}, nil, 1 )
AddItemToBUY( "Makarov", "Weapon", "weapon_makarov", 400, "Pistols", {}, nil, 0 )
AddItemToBUY( "P250", "Weapon", "weapon_p250", 650, "Pistols", {"supressor4","supressor6","laser5"}, nil, 1 )
AddItemToBUY( "P220", "Weapon", "weapon_p220", 700, "Pistols", {"supressor4","supressor6"}, nil, 0 )

AddItemToBUY( "Ruger 10/22", "Weapon", "weapon_ruger", 1000, "Carbines", {} )
AddItemToBUY( "Mini-14", "Weapon", "weapon_mini14", 2200, "Carbines", {} )
AddItemToBUY( "AR-15", "Weapon", "weapon_ar15", 2800, "Carbines", {"holo1","holo2","supressor2","optic8"}, nil, 1 )
AddItemToBUY( "Vepr SOK-94", "Weapon", "weapon_sok94", 2700, "Carbines", {"holo6","optic7","supressor1"}, nil, 0 )
AddItemToBUY( "VPO-136", "Weapon", "weapon_vpo136", 2900, "Carbines", {"holo6","holo1","supressor1","optic7"}, nil, 0 )

AddItemToBUY( "AKM", "Weapon", "weapon_akm", 3200, "Assault", {"holo6","holo1","holo2","supressor1","optic7"}, nil, 0 )
AddItemToBUY( "M4A1", "Weapon", "weapon_m4a1", 2700, "Assault", {"holo1","holo2","supressor2","holo15","optic8"}, nil, 1 )
AddItemToBUY( "HK416", "Weapon", "weapon_hk416", 3000, "Assault", {"holo1","holo2","supressor2","holo15","optic8"}, nil, 1 )
AddItemToBUY( "AK-74", "Weapon", "weapon_ak74", 2400, "Assault", {"holo6","holo1","holo2","supressor1","supressor8","optic7"}, nil, 0 )

AddItemToBUY( "AK-203", "Weapon", "weapon_ak203", 2700, "Assault", {"holo6","holo1","holo2","supressor1","optic7"}, nil, 1 )
AddItemToBUY( "AKS-74U", "Weapon", "weapon_ak74u", 2250, "Assault", {"holo1","holo2","supressor1","holo15"}, nil, 0 )
AddItemToBUY( "AS VAL", "Weapon", "weapon_asval", 3800, "Assault", {"optic4","holo6","supressor1","holo13"}, nil, 0 )
AddItemToBUY( "M16A2", "Weapon", "weapon_m16a2", 2600, "Assault", {"holo1","holo2","supressor2","holo15","optic8"}, nil, 0 )
AddItemToBUY( "Wrecked AKM", "Weapon", "weapon_akmwreked", 1800, "Assault", {"holo6","supressor1"}, nil, 0 )
AddItemToBUY( "SG 552", "Weapon", "weapon_sg552", 3000, "Assault", {"holo1","holo2","optic8","supressor2"}, nil, 1 )

AddItemToBUY( "SCAR-H", "Weapon", "weapon_scarh", 3400, "Assault", {"supressor7","laser5"}, nil, 1 )
AddItemToBUY( "FN-FAL Para", "Weapon", "weapon_fnfalpara", 3300, "Assault", {"supressor7"}, nil, 0 )
AddItemToBUY( "AK-12", "Weapon", "weapon_ak12", 3100, "Assault", {"optic6","optic5","optic9","holo13","holo15","supressor1","supressor8","grip3","laser5"}, nil, 0 )
AddItemToBUY( "AK-Alpha", "Weapon", "weapon_akalpha", 3150, "Assault", {"optic5","holo13","supressor1","supressor8","laser5"}, nil, 0 )
AddItemToBUY( "AK-101", "Weapon", "weapon_ak101", 3200, "Assault", {"supressor2","supressor8"}, nil, 1 )
AddItemToBUY( "FAMAS F1", "Weapon", "weapon_famasf1", 2900, "Assault", {"supressor2","supressor6"}, nil, 1 )
AddItemToBUY( "QBZ-97", "Weapon", "weapon_qbz97", 3050, "Assault", {"supressor2","supressor6","laser5"}, nil, 0 )
AddItemToBUY( "Groza-14A", "Weapon", "weapon_groza14a", 2850, "Assault", {}, nil, 0 )
AddItemToBUY( "Groza-4", "Weapon", "weapon_groza4", 2750, "Assault", {}, nil, 0 )

AddItemToBUY( "MP-5", "Weapon", "weapon_mp5", 1500, "Submachine", {"supressor4"} )
AddItemToBUY( "MP-7", "Weapon", "weapon_mp7", 2300, "Submachine", {"holo1","holo2","supressor2","holo15"} )
AddItemToBUY( "MAC-11", "Weapon", "weapon_mac11", 1600, "Submachine", {"supressor4"}, nil, 0 )
AddItemToBUY( "Uzi", "Weapon", "weapon_uzi", 1300, "Submachine", {}, nil, 0 )
AddItemToBUY( "KRISS Vector", "Weapon", "weapon_vector", 2300, "Submachine", {"holo1", "holo2", "supressor4", "holo15"}, nil, 1 )
AddItemToBUY( "P90", "Weapon", "weapon_p90", 2300, "Submachine", {"holo1", "holo2", "supressor4", "holo15"}, nil, 1 )
AddItemToBUY( "Steyr TMP", "Weapon", "weapon_tmp", 2100, "Submachine", {"holo1", "holo2", "supressor4", "holo15"}, nil, 1 )
AddItemToBUY( "Šcorpion vz. 61", "Weapon", "weapon_skorpion", 1200, "Submachine", {}, nil, 0 )
AddItemToBUY( "PPSH-41", "Weapon", "weapon_ppsh", 1800, "Submachine", {}, nil, 0 )
AddItemToBUY( "MP40", "Weapon", "weapon_mp40", 1600, "Submachine", {}, nil, 0 )

AddItemToBUY( "\"Deer Hunter\" Bow", "Weapon", "weapon_hg_bow", 2000, "Special", {} )

AddItemToBUY( "Remington-870", "Weapon", "weapon_remington870", 1700, "Shotguns", {"holo1","holo2","supressor5","holo15"} )
AddItemToBUY( "SPAS-12", "Weapon", "weapon_spas12", 2200, "Shotguns", {"supressor5"} )
AddItemToBUY( "Sawed-off IZh-43", "Weapon", "weapon_doublebarrel_short", 800, "Shotguns", {}, nil, 0 )
AddItemToBUY( "IZh-43", "Weapon", "weapon_doublebarrel", 1100, "Shotguns", {}, nil, 0 )
AddItemToBUY( "XM-1014", "Weapon", "weapon_xm1014", 2300, "Shotguns", {"holo14", "holo3"} )
AddItemToBUY( "KS-23", "Weapon", "weapon_ks23", 1800, "Shotguns", {}, nil, 1 )
AddItemToBUY( "TOZ-106", "Weapon", "weapon_toz106", 1600, "Shotguns", {"supressor1", "holo6", "holo13", "holo6fur"}, nil, 0 )
AddItemToBUY( "Saiga-12k", "Weapon", "weapon_saiga12", 3500, "Shotguns", {} )
AddItemToBUY( "Mossberg 590A1", "Weapon", "weapon_m590a1", 2300, "Shotguns", {"holo2","supressor5","holo15"} )

AddItemToBUY( "AA-12", "Weapon", "weapon_aa12", 2600, "Shotguns", {}, nil, 1 )
AddItemToBUY( "Ithaca-37", "Weapon", "weapon_ithaca37", 1900, "Shotguns", {"supressor5"}, nil, 0 )
AddItemToBUY( "Mossberg-500", "Weapon", "weapon_moss500", 1750, "Shotguns", {"supressor5"}, nil, 0 )

AddItemToBUY( "M249", "Weapon", "weapon_m249", 5750, "Heavy", {"holo1","holo2","supressor2","holo15"} )
AddItemToBUY( "M60", "Weapon", "weapon_m60", 7000, "Heavy", {} )
AddItemToBUY( "PKM", "Weapon", "weapon_pkm", 7800, "Heavy", {"optic4"} )
AddItemToBUY( "RPK-74", "Weapon", "weapon_rpk", 3700, "Heavy", {"optic4", "holo6", "holo13", "holo14", "holo6fur"} )
AddItemToBUY( "HK21", "Weapon", "weapon_hk21", 6000, "Heavy", {} )
AddItemToBUY( "6P50 Kord", "Weapon", "weapon_kord", 9000, "Heavy", {"optic4", "holo6"} )
AddItemToBUY( "M249 Minimi", "Weapon", "weapon_minimi", 5500, "Heavy", {"supressor2","supressor6","laser5"}, nil, 1 )

AddItemToBUY( "SR-25", "Weapon", "weapon_sr25", 5500, "Marksman/Sniper", {"supressor7","optic6", "optic2", "grip2"} , nil, 1)
AddItemToBUY( "Karabiner 98k", "Weapon", "weapon_kar98", 2100, "Marksman/Sniper", {"optic12"} )
AddItemToBUY( "Mosin-Nagant M91/30", "Weapon", "weapon_mosin", 3000, "Marksman/Sniper", {}, nil, 0)
AddItemToBUY( "SKS", "Weapon", "weapon_sks", 2900, "Marksman/Sniper", {"optic4"}, nil, 0 )
AddItemToBUY( "SVD", "Weapon", "weapon_svd", 5200, "Marksman/Sniper", {"optic4"}, nil, 0 )
AddItemToBUY( "Barrett M98B", "Weapon", "weapon_m98b", 4200, "Marksman/Sniper", {} )

AddItemToBUY( "M24 Remington", "Weapon", "weapon_m24remington", 4100, "Marksman/Sniper", {"supressor7","laser5"}, nil, 1 )
AddItemToBUY( "DSR-50", "Weapon", "weapon_dsr1", 5800, "Marksman/Sniper", {"laser5"}, nil, 0 )
AddItemToBUY( "TKP DBear", "Weapon", "weapon_tkpdbear", 4400, "Marksman/Sniper", {"laser5"}, nil, 0 )
AddItemToBUY( "T-5000", "Weapon", "weapon_t5000", 6200, "Marksman/Sniper", {"laser5"}, nil, 1 )
AddItemToBUY( "Barrett M82", "Weapon", "weapon_barret82", 7500, "Marksman/Sniper", {}, nil, 1 )
AddItemToBUY( "M14 DMR", "Weapon", "weapon_m14dmr", 3800, "Marksman/Sniper", {"supressor7","laser5"}, nil, 0 )
AddItemToBUY( "PSG-1", "Weapon", "weapon_psg1", 4900, "Marksman/Sniper", {"supressor7","laser5"}, nil, 1 )
AddItemToBUY( "CS5", "Weapon", "weapon_cs5", 5100, "Marksman/Sniper", {"laser5"}, nil, 0 )

AddItemToBUY( "IIIA Vest", "Armor", "ent_armor_vest3", 450, "Equipment", {} )
AddItemToBUY( "III Vest", "Armor", "ent_armor_vest4", 650, "Equipment", {} )
AddItemToBUY( "IV Vest", "Armor", "ent_armor_vest1", 1000, "Equipment", {} )
AddItemToBUY( "Tactical Vest", "Armor", "ent_armor_vest23", 550, "Equipment", {} )
AddItemToBUY( "Light Vest", "Armor", "ent_armor_vest11", 400, "Equipment", {} )
AddItemToBUY( "Combat Vest", "Armor", "ent_armor_vest9", 500, "Equipment", {} )
AddItemToBUY( "Heavy Vest", "Armor", "ent_armor_vest21", 750, "Equipment", {} )
AddItemToBUY( "Assault Vest", "Armor", "ent_armor_vest27", 800, "Equipment", {} )
AddItemToBUY( "Recon Vest", "Armor", "ent_armor_vest17", 600, "Equipment", {} )
AddItemToBUY( "Operator Vest", "Armor", "ent_armor_vest14", 700, "Equipment", {} )
AddItemToBUY( "Elite Vest", "Armor", "ent_armor_vest25", 850, "Equipment", {} )
AddItemToBUY( "ACH III Helmet", "Armor", "ent_armor_helmet1", 350, "Equipment", {} )
AddItemToBUY( "Combat Helmet", "Armor", "ent_armor_helmet8", 400, "Equipment", {} )
AddItemToBUY( "Tactical Helmet", "Armor", "ent_armor_helmet12", 450, "Equipment", {} )
AddItemToBUY( "Advanced Helmet", "Armor", "ent_armor_helmet17", 500, "Equipment", {} )
AddItemToBUY( "Ballistic Mask", "Armor", "ent_armor_mask1", 650, "Equipment", {} )
AddItemToBUY( "Tactical Mask", "Armor", "ent_armor_mask5", 700, "Equipment", {} )

AddItemToBUY( "NVG-GPNVG-18", "Armor", "ent_armor_nightvision1", 450, "Equipment", {} )
AddItemToBUY( "Flashlight", "Armor", "hg_flashlight", 250, "Equipment", {} )

AddItemToBUY( "Machete", "Weapon", "weapon_hg_machete", 300, "Melee", {}, nil, 0 )
AddItemToBUY( "Hatchet", "Weapon", "weapon_hatchet", 300, "Melee", {}, nil, 0 )
AddItemToBUY( "Tomahawk", "Weapon", "weapon_tomahawk", 300, "Melee", {}, nil, 1 )
AddItemToBUY( "Police Tonfa", "Weapon", "weapon_hg_tonfa", 100, "Melee", {}, nil, 1 )
AddItemToBUY( "Battering Ram", "Weapon", "weapon_ram", 100, "Melee", {}, nil, 1 )

AddItemToBUY( "Bandage", "Weapon", "weapon_bandage_sh", 200, "Medical", {} )
AddItemToBUY( "Big Bandage", "Weapon", "weapon_bigbandage_sh", 400, "Medical", {} )
AddItemToBUY( "Medkit", "Weapon", "weapon_medkit_sh", 650, "Medical", {} )
AddItemToBUY( "Tourniquet", "Weapon", "weapon_tourniquet", 150, "Medical", {} )
AddItemToBUY( "Painkillers", "Weapon", "weapon_painkillers", 200, "Medical", {} )
AddItemToBUY( "Morphine", "Weapon", "weapon_morphine", 1000, "Medical", {} )
AddItemToBUY( "Fentanyl", "Weapon", "weapon_fentanyl", 2000, "Medical", {} )
AddItemToBUY( "Epipen", "Weapon", "weapon_adrenaline", 800, "Medical", {} )
AddItemToBUY( "Bloodbag", "Weapon", "weapon_bloodbag", 400, "Medical", {} )
AddItemToBUY( "Mannitol", "Weapon", "weapon_mannitol", 300, "Medical", {} )
AddItemToBUY( "Naloxone", "Weapon", "weapon_naloxone", 100, "Medical", {} )
AddItemToBUY( "Decompression needle", "Weapon", "weapon_needle", 50, "Medical", {} )
AddItemToBUY( "Beta-Blocker", "Weapon", "weapon_betablock", 250, "Medical", {} )

AddItemToBUY( "M67", "Weapon", "weapon_hg_grenade_tpik", 500, "Explosive", {}, nil, 1)
AddItemToBUY( "RGD-5", "Weapon", "weapon_hg_rgd_tpik", 450, "Explosive", {}, nil, 0)
AddItemToBUY( "Flashbang", "Weapon", "weapon_hg_flashbang_tpik", 250, "Explosive", {}, nil, 1 )
AddItemToBUY( "Claymore", "Weapon", "weapon_claymore", 2500, "Explosive", {}, 1)
AddItemToBUY( "Molotov Cocktail", "Weapon", "weapon_hg_molotov_tpik", 700, "Explosive", {} )
AddItemToBUY( "Pipe Bomb", "Weapon", "weapon_hg_pipebomb_tpik", 1000, "Explosive", {}, nil, 0 )
AddItemToBUY( "SLAM", "Weapon", "weapon_hg_slam", 2000, "Explosive", {} )
AddItemToBUY( "RPG-7", "Weapon", "weapon_hg_rpg", 9000, "Explosive", {} )

AddItemToBUY( "M67", "Weapon", "weapon_hg_grenade_tpik", 500, "Explosive", {}, nil, 1)
AddItemToBUY( "RGD-5", "Weapon", "weapon_hg_rgd_tpik", 450, "Explosive", {}, nil, 0)
AddItemToBUY( "Flashbang", "Weapon", "weapon_hg_flashbang_tpik", 250, "Explosive", {}, nil, 1 )
AddItemToBUY( "Claymore", "Weapon", "weapon_claymore", 2500, "Explosive", {}, 1)
AddItemToBUY( "Molotov Cocktail", "Weapon", "weapon_hg_molotov_tpik", 700, "Explosive", {} )
AddItemToBUY( "Pipe Bomb", "Weapon", "weapon_hg_pipebomb_tpik", 1000, "Explosive", {}, nil, 0 )
AddItemToBUY( "SLAM", "Weapon", "weapon_hg_slam", 2000, "Explosive", {} )
AddItemToBUY( "RPG-7", "Weapon", "weapon_hg_rpg", 9000, "Explosive", {} )

AddItemToBUY( "12.7x108 (50)", "Ammo", "ent_ammo_12.7x108mm", 230, "Ammo", {}, 50)
AddItemToBUY( "12.7x55mm (20)", "Ammo", "ent_ammo_12.7x55mm", 250, "Ammo", {}, 20)
AddItemToBUY( "7.62x25mm (30)", "Ammo", "ent_ammo_7.62x25mm", 80, "Ammo", {}, 30)
AddItemToBUY( "7.62x39mm (30)", "Ammo", "ent_ammo_7.62x39mm", 100, "Ammo", {}, 30)
AddItemToBUY( "7.62x39mm BP (30)", "Ammo", "ent_ammo_7.62x39mmbp", 300, "Ammo", {}, 30)
AddItemToBUY( "7.62x39mm SP (30)", "Ammo", "ent_ammo_7.62x39mmsp", 150, "Ammo", {}, 30)

AddItemToBUY( "7.62x54mm (20)", "Ammo", "ent_ammo_7.62x54mm", 100, "Ammo", {}, 20)

AddItemToBUY( "7.62x51mm (20)", "Ammo", "ent_ammo_7.62x51mm", 150, "Ammo", {}, 20)
AddItemToBUY( "7.62x51mm M993 (20)", "Ammo", "ent_ammo_7.62x51mmm993", 300, "Ammo", {}, 20)

AddItemToBUY( ".338 Lapua Magnum (20)", "Ammo", "ent_ammo_.338lapuamagnum", 350, "Ammo", {}, 20)
AddItemToBUY( "9.3x64mm Brenneke (20)", "Ammo", "ent_ammo_9.3x64mmbrenneke", 380, "Ammo", {}, 20)
AddItemToBUY( ".50 BMG (10)", "Ammo", "ent_ammo_.50bmg", 400, "Ammo", {}, 10)

AddItemToBUY( "9x18mm (30)", "Ammo", "ent_ammo_9x18mm", 70, "Ammo", {}, 30)
AddItemToBUY( "9x19mm (30)", "Ammo", "ent_ammo_9x19mmparabellum", 75, "Ammo", {}, 30)
AddItemToBUY( "9x19mm Green Tracer (30)", "Ammo", "ent_ammo_9x19mmgreentracer", 100, "Ammo", {}, 30)
AddItemToBUY( "9x19mm QuakeMaker (30)", "Ammo", "ent_ammo_9x19mmqm", 150, "Ammo", {}, 30)
AddItemToBUY( "9x17mm (30)", "Ammo", "ent_ammo_9x17mm", 75, "Ammo", {}, 30)
AddItemToBUY( "7.65x17mm (30)", "Ammo", "ent_ammo_7.65x17mm", 75, "Ammo", {}, 30)

AddItemToBUY( "5.56x45mm (30)", "Ammo", "ent_ammo_5.56x45mm", 100, "Ammo", {}, 30)
AddItemToBUY( "5.56x45mm AP (30)", "Ammo", "ent_ammo_5.56x45mmap", 200, "Ammo", {}, 30)
AddItemToBUY( "5.56x45mm M856 (30)", "Ammo", "ent_ammo_5.56x45mmm856", 150, "Ammo", {}, 30)

AddItemToBUY( "5.45x39mm (30)", "Ammo", "ent_ammo_5.45x39mm", 100, "Ammo", {}, 30)

AddItemToBUY( "4.6x30mm (30)", "Ammo", "ent_ammo_4.6x30mm", 100, "Ammo", {}, 30)

AddItemToBUY( "5.7x28mm (30)", "Ammo", "ent_ammo_5.7x28mm", 100, "Ammo", {}, 30)

AddItemToBUY( "23x75 SH10 (6)", "Ammo", "ent_ammo_23x75sh10", 90, "Ammo", {}, 6)

AddItemToBUY("20/70 Gauge (12)", "Ammo", "ent_ammo_20/70gauge", 150, "Ammo", {}, 12)
AddItemToBUY( "12/70 Gauge (12)", "Ammo", "ent_ammo_12/70gauge", 100, "Ammo", {}, 12)
AddItemToBUY( "12/70 Beanbag (12)", "Ammo", "ent_ammo_12/70beanbag", 25, "Ammo", {}, 12)
AddItemToBUY( "12/70 RIP (12)", "Ammo", "ent_ammo_12/70rip", 250, "Ammo", {}, 12)
AddItemToBUY( "12/70 Slug (12)", "Ammo", "ent_ammo_12/70slug", 150, "Ammo", {}, 12)

AddItemToBUY( ".22 Long Rifle (60)", "Ammo", "ent_ammo_.22longrifle", 50, "Ammo", {}, 60)

AddItemToBUY( ".45 ACP (30)", "Ammo", "ent_ammo_.45acp", 75, "Ammo", {}, 30)
AddItemToBUY( ".45 ACP Hydro-Shock (30)", "Ammo", "ent_ammo_.45acphydroshock", 125, "Ammo", {}, 30)

AddItemToBUY( ".50 Action Express (20)", "Ammo", "ent_ammo_.50actionexpress", 75, "Ammo", {}, 20)
AddItemToBUY( ".50 Action Express Copper (20)", "Ammo", "ent_ammo_.50actionexpresscopper", 100, "Ammo", {}, 20)
AddItemToBUY( ".50 Action Express JHP (20)", "Ammo", "ent_ammo_.50actionexpressjhp", 100, "Ammo", {}, 20)

AddItemToBUY( ".357 Magnum (20)", "Ammo", "ent_ammo_.357magnum", 75, "Ammo", {}, 20)
AddItemToBUY( ".38 Special (20)", "Ammo", "ent_ammo_.38special", 75, "Ammo", {}, 20)
AddItemToBUY( ".40 Smith & Wesson (30)", "Ammo", "ent_ammo_.40sw", 75, "Ammo", {}, 30)
AddItemToBUY( ".44 Remington Magnum (20)", "Ammo", "ent_ammo_.44remingtonmagnum", 75, "Ammo", {}, 20)

AddItemToBUY( "Arrow", "Ammo", "ent_ammo_arrow", 25, "Ammo", {}, 5)
