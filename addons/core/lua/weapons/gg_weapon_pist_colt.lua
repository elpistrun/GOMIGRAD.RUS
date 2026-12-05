--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_weapon_pist_colt.lua <
    > Callstack:  <
]]

--

SWEP.Base = "gg_base"

SWEP.PrintName = "Colt"
SWEP.Category = "Weapons - Pistols"

SWEP.Spawnable = true 
SWEP.AdminOnly = false

SWEP.HoldType = "rpg"

SWEP.Slot = 1

SWEP.WorldModel = "models/weapons/arccw/c_ur_m1911.mdl"

SWEP.IconPos = { Pos = Vector(27.885, -14, 1.885), Ang = Angle(0, 90, 0), FOV = 30.904 }

--SWEP.GGBodyGroups = "0112252300230"

SWEP.Primary.ClipSize    = 12
SWEP.Primary.DefaultClip = 30
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "AR2"
SWEP.Primary.Delay       = 0.08
SWEP.Primary.Damage      = 25

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.VRecoil = 1

SWEP.ReloadTime = 1.7

SWEP.WorldOffset = {Pos = Vector(3,5,4) , Ang = Angle(0,0,0)}

SWEP.LWorldOffset = { Pos = Vector(-1.154, -4.231, -0.385), Ang = Angle(0, 0, 0) }

SWEP.PricelOffset = { Pos = Vector(-2.335, -3.4, 1.72), Ang = Angle(0.66, 0, 3.6), Speed = 10, FOV = 98.705 }






SWEP.Animations = {
	["draw"] = {seq = "draw", mult = 1, sounds = {}},

    ["fire"] = {
        seq = "fire", 
        mult = 1, 
        sounds = {
            {snd = "weapons/newakm/akmm_fp.wav", timer = 0},
        }
    },
    ["reload"] = {
        seq = "reload", 
        mult = 1,
        sounds = {
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_magout.wav", timer = 0.2, vp = Angle(1.5, -1, -2.5)},
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_magin.wav", timer = 0.8},
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_maghit.wav", timer = 0.87, vp = Angle(-1, 0.8, 2.5)},
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_boltrelease.wav", timer = 1.07},
        }
    },
}
