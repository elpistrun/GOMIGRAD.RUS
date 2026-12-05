--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_melee_policebat.lua <
    > Callstack:  <
]]

SWEP.Base = "gg_melee_base"

SWEP.PrintName = "Police bat"
SWEP.Category = "Weapons - Melee"
SWEP.Instructions = ""

SWEP.Spawnable= true
SWEP.AdminSpawnable= true
SWEP.AdminOnly = false

SWEP.ViewModelFOV = 60
SWEP.WorldModel = "models/weapons/arc9/darsu_eft/w_melee_taran.mdl"
SWEP.WorldModelReal = "models/weapons/arc9/darsu_eft/c_melee_taran.mdl"

SWEP.IconPos = { Pos = Vector(77.885, -10.346, -12.808), Ang = Angle(-45.154, 93.462, 0), FOV = 17 }

SWEP.WorldOffset = {Pos = Vector(3,0,4) , Ang = Angle(0,0,0)}
SWEP.LWorldOffset = {Pos = Vector(0,-6,-2) , Ang = Angle(0,0,0)}

SWEP.ViewModelFlip = false

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Slot = 0
SWEP.SlotPos = 2

SWEP.UseHands = true

---SWEP.HoldType = "knife"

SWEP.FiresUnderwater = false

SWEP.DrawCrosshair = false

SWEP.DrawAmmo = true

SWEP.Primary.Damage = 20
SWEP.Primary.Ammo = "none"
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Recoil = 0.5
SWEP.Primary.Delay = 1.1
SWEP.Primary.Force = 20

SWEP.Secondary.ClipSize = 0
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.ShouldDecal = false
SWEP.HoldTypeWep = "rpg"
SWEP.DamageType = DMG_CLUB

SWEP.Animations = {
	["draw"] = {
		seq = "draw",
		mult = 1,
		vp = Angle(0, 0, 0),
		sounds = {
			{snd = "weapons/darsu_eft/melee/hammer_charge2.ogg", timer = 0, vp = Angle(0, 0, 0)},
		}
	},

	["fire1"] = {
		seq = "fire1",
		mult = 1,
		vp = Angle(2, -3, -1),
		sounds = {
			{cloud = "weapons/darsu_eft/melee/taran_swing_01.ogg", timer = 0, vp = Angle(0, 0, 0)},
			hit_snd = {
				{"weapons/darsu_eft/melee/hammer_hit_wall1.ogg", timer = 0, vp = Angle(0, 0, 0)},
				{"weapons/darsu_eft/melee/hammer_hit_wall2.ogg", timer = 0, vp = Angle(0, 0, 0)},
			},
			flesh_snd = {
				{"weapons/darsu_eft/melee/hammer_hit_body1.ogg", timer = 0, vp = Angle(0, 0, 0)},
				{"weapons/darsu_eft/melee/hammer_hit_body2.ogg", timer = 0, vp = Angle(0, 0, 0)},
				{"weapons/darsu_eft/melee/body1.ogg", timer = 0, vp = Angle(0, 0, 0)},
			},
		}
	},

	["fire2"] = {
		seq = "fire2",
		mult = 1,
		vp = Angle(2, 3, 1),
		sounds = {
			{cloud = "weapons/darsu_eft/melee/taran_swing_02.ogg", timer = 0, vp = Angle(0, 0, 0)},
			hit_snd = {
				{"weapons/darsu_eft/melee/hammer_hit_wall1.ogg", timer = 0, vp = Angle(0, 0, 0)},
				{"weapons/darsu_eft/melee/hammer_hit_wall2.ogg", timer = 0, vp = Angle(0, 0, 0)},
			},
			flesh_snd = {
				{"weapons/darsu_eft/melee/hammer_hit_body1.ogg", timer = 0, vp = Angle(0, 0, 0)},
				{"weapons/darsu_eft/melee/hammer_hit_body2.ogg", timer = 0, vp = Angle(0, 0, 0)},
				{"weapons/darsu_eft/melee/body2.ogg", timer = 0, vp = Angle(0, 0, 0)},
			},
		}
	},
}

