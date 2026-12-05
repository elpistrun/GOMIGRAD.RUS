--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_weapon_rifle_ar12.lua <
    > Callstack:  <
]]

SWEP.Base = "gg_base"

SWEP.PrintName = "AR-15"
SWEP.Category = "Weapons - Secondary"

SWEP.Spawnable = true 
SWEP.AdminOnly = false

SWEP.HoldType = "rpg"

SWEP.WorldModel = "models/weapons/arccw/c_ud_m16.mdl"

SWEP.IconPos = { Pos = Vector(77.885, -16, 2), Ang = Angle(0, 90, 0), FOV = 21 }

SWEP.GGBodyGroups = "0112252300230"

SWEP.Primary.ClipSize    = 30
SWEP.Primary.DefaultClip = 90
SWEP.Primary.Automatic   = true
SWEP.Primary.Ammo        = "AR2"
SWEP.Primary.Delay       = 0.08
SWEP.Primary.Damage      = 25

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.ReloadTime = 2.6

SWEP.WorldOffset = {Pos = Vector(3,0,4) , Ang = Angle(0,0,0)}

SWEP.LWorldOffset = {Pos = Vector(0,-9,-2) , Ang = Angle(0,0,0)}

SWEP.PricelOffset = { Pos = Vector(-2.81, -6.09, 1.3), Ang = Angle(0, 0, 0), Speed = 10, FOV = 92.782 }

SWEP.VRecoil = 1



SWEP.Animations = {
	["draw"] = {seq = "draw", mult = 1, sounds = {}},

    ["fire"] = {
        seq = "fire", 
        mult = 1, 
        sounds = {
            {snd = "rifle_win1892/win1892_fire_01.wav", timer = 0},
        }
    },
    ["reload"] = {
        seq = "reload_empty", 
        mult = 1,
        sounds = {
            {snd = "weapons/m4a1/m4a1_magout.wav", timer = 0.3, vp = Angle(1.5, -1, -2.5)},
            {snd = "weapons/m4a1/m4a1_magain.wav", timer = 1.2, vp = Angle(-2, 0.8, 2.5)},
            {snd = "weapons/m4a1/m4a1_hit.wav", timer = 1.6,   vp = Angle(-1.5, 0.8, 1.8)},
        }
    },
}
