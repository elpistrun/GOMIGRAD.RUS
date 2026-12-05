--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_weapon_pist_glock17.lua <
    > Callstack:  <
]]

SWEP.Base = "gg_base"

SWEP.PrintName = "Glock-17"
SWEP.Category = "Weapons - Pistols"

SWEP.Spawnable = true 
SWEP.AdminOnly = false

SWEP.HoldType = "rpg"

SWEP.Slot = 1

SWEP.WorldModel = "models/weapons/arccw/c_ud_glock.mdl"

SWEP.IconPos = { Pos = Vector(27.885, -16, 2.885), Ang = Angle(0, 90, 0), FOV = 30.904 }

--SWEP.GGBodyGroups = "0112252300230"

SWEP.Primary.ClipSize    = 12
SWEP.Primary.DefaultClip = 30
SWEP.Primary.Automatic   = true
SWEP.Primary.Ammo        = "AR2"
SWEP.Primary.Delay       = 0.08
SWEP.Primary.Damage      = 25

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.ReloadTime = 1.7

SWEP.WorldOffset = {Pos = Vector(3,0,4) , Ang = Angle(0,0,0)}

SWEP.LWorldOffset = { Pos = Vector(-0.385, -9.615, 0.385), Ang = Angle(0, 0, 0) }


SWEP.PricelOffset = { Pos = Vector(-2.312, -5.769, 2.6), Ang = Angle(0, 0, 0), Speed = 10, FOV = 100.397 }


SWEP.VRecoil = 1




SWEP.Animations = {
	["draw"] = {seq = "draw", mult = 1, sounds = {}},

    ["fire"] = {
        seq = "fire", 
        mult = 1, 
        sounds = {
            {snd = "zcitysnd/sound/weapons/firearms/hndg_glock17/glock_fire_01.wav", timer = 0},
        }
    },
    ["reload"] = {
        seq = "reload", 
        mult = 1,
        sounds = {
            {snd = "weapons/universal/uni_pistol_draw_01.wav", timer = 0.17, vp = Angle(1.5, -1, -2.5)},
            {snd = "weapons/tfa_ins2/usp_tactical/magrelease.wav", timer = 0.22},
            {snd = "weapons/universal/uni_crawl_l_03.wav", timer = 0.45},
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_magin.wav", timer = 0.7},
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_maghit.wav", timer = 0.8, vp = Angle(-2, 0.8, 2.5)},
        }
    },
}
