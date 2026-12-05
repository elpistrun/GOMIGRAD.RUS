AddCSLuaFile()

SWEP.Base = "gg_base"
SWEP.SupportTPIK = true

SWEP.PrintName = "Desert Eagle"
SWEP.Category = "Weapons - Pistols"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.HoldType = "rpg"
SWEP.Slot = 1

SWEP.WorldModel = "models/weapons/arccw/c_ud_deagle.mdl"
SWEP.ViewModel = "models/weapons/arccw/c_ud_deagle.mdl"

SWEP.IconPos = { Pos = Vector(27.885, -16, 2.885), Ang = Angle(0, 90, 0), FOV = 30.904 }

SWEP.Primary.ClipSize    = 7
SWEP.Primary.DefaultClip = 28
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "357"
SWEP.Primary.Delay       = 0.28
SWEP.Primary.Damage      = 55
SWEP.Primary.Spread      = 0.015

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.ReloadTime = 1.9

SWEP.WorldOffset = { Pos = Vector(3, 0, 4), Ang = Angle(0, 0, 0) }
SWEP.LWorldOffset = { Pos = Vector(-0.385, -6.5, 0.385), Ang = Angle(0, 0, 0) }
SWEP.PricelOffset = { Pos = Vector(-2.55, -3.5, 1.45), Ang = Angle(0, 0, 0), Speed = 10, FOV = 95 }

SWEP.VRecoil = 12

SWEP.Animations = {
	["idle"] = { seq = "idle", mult = 1, sounds = {} },
	["idle_empty"] = { seq = "idle_empty", mult = 1, sounds = {} },
	["draw"] = { seq = "draw", mult = 1, sounds = {} },
	["fire"] = {
		seq = "fire_01",
		mult = 1,
		sounds = {
			{ snd = "", timer = 0 },
		}
	},
	["fire_empty"] = {
		seq = "fire_empty",
		mult = 1,
		sounds = {
			{ snd = "weapons/arccw_ur/deagle/fire-01.ogg", timer = 0 },
		}
	},
	["reload"] = {
		seq = "reload",
		mult = 1,
		sounds = {
			{ snd = "weapons/universal/uni_pistol_draw_01.wav", timer = 0.17, vp = Angle(1.5, -1, -2.5) },
			{ snd = "weapons/tfa_ins2/usp_tactical/magrelease.wav", timer = 0.22 },
			{ snd = "zcitysnd/sound/weapons/m9/handling/m9_magin.wav", timer = 0.7 },
			{ snd = "zcitysnd/sound/weapons/m9/handling/m9_maghit.wav", timer = 0.8, vp = Angle(-2, 0.8, 2.5) },
		}
	},
	["reload_empty"] = {
		seq = "reload_empty",
		mult = 1,
		sounds = {
			{ snd = "weapons/universal/uni_pistol_draw_01.wav", timer = 0.17, vp = Angle(1.5, -1, -2.5) },
			{ snd = "weapons/tfa_ins2/usp_tactical/magrelease.wav", timer = 0.22 },
			{ snd = "zcitysnd/sound/weapons/m9/handling/m9_magin.wav", timer = 0.7 },
			{ snd = "zcitysnd/sound/weapons/m9/handling/m9_maghit.wav", timer = 0.8, vp = Angle(-2, 0.8, 2.5) },
		}
	},
}
