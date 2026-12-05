--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_weapon_rifle_ak47.lua <
    > Callstack:  <
]]

SWEP.Base = "gg_base"

SWEP.PrintName = "AK-47"
SWEP.Category = "Weapons - Secondary"

SWEP.Spawnable = true 
SWEP.AdminOnly = false

SWEP.HoldType = "rpg"

SWEP.WorldModel = "models/weapons/arccw/c_ur_ak.mdl"

SWEP.IconPos = { Pos = Vector(56.731, -17.269, 0), Ang = Angle(0, 90, 0), FOV = 38.609 }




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

SWEP.PricelOffset = { Pos = Vector(-2.75, -5.44, 0.7), Ang = Angle(0.462, 0.18, 4.154), Speed = 10, FOV = 89.679 }

SWEP.VRecoil = 1




SWEP.Animations = {
	["draw"] = {seq = "draw", mult = 1, sounds = {}},

    ["fire"] = {
        seq = "fire", 
        mult = 1, 
        sounds = {
            {snd = "weapons/ak74/ak74_fp.wav", timer = 0},
        }
    },
    ["reload"] = {
        seq = "reload_empty", 
        mult = 1,
        sounds = {
            {snd = "weapons/ak74/ak74_magout.wav",      timer = 0.5, vp = Angle(1.5, -1, -2.5)},
            {snd = "weapons/ak74/ak74_magin.wav",       timer = 1.2, vp = Angle(-2, 0.8, 2.5)},
            {snd = "weapons/ak74/ak74_boltback.wav",    timer = 1.8, vp = Angle(1.2, -1.2, -2)},
            {snd = "weapons/ak74/ak74_boltrelease.wav", timer = 2,   vp = Angle(-1.5, 0.8, 1.8)},
        },
        -- viewpunch = {
        --     {timer = 0.15, vp = Angle(0.5, 0.5, -1)},
        -- }
    },
}
