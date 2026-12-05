--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_weapon_pist_revolver357.lua <
    > Callstack:  <
]]

--

SWEP.Base = "gg_base"

SWEP.PrintName = "Revolver"
SWEP.Category = "Weapons - Pistols"

SWEP.Spawnable = true 
SWEP.AdminOnly = false

SWEP.HoldType = "rpg"

SWEP.Slot = 1

SWEP.WorldModel = "models/weapons/w_357.mdl"
SWEP.WorldModelReal = "models/weapons/zcw/c_357.mdl"

SWEP.IconPos = { Pos = Vector(27.885, -24, 1.885), Ang = Angle(0, 90, 0), FOV = 35.904 }

--SWEP.GGBodyGroups = "0112252300230"

SWEP.Primary.ClipSize    = 8
SWEP.Primary.DefaultClip = 32
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "AR2"
SWEP.Primary.Delay       = 0.4
SWEP.Primary.Damage      = 25

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.VRecoil = 30

SWEP.ReloadTime = 1.7

SWEP.WorldOffset = {Pos = Vector(3,0,4) , Ang = Angle(0,0,0)}

SWEP.LWorldOffset = { Pos = Vector(-1.154, -11.154, -0.385), Ang = Angle(0, 0, 0) }



SWEP.PricelOffset = { Pos = Vector(-3.2, -7.308, 1.154), Ang = Angle(-0.462, 0, 0), Speed = 10 , FOV = 99}





SWEP.Animations = {
	["draw"] = {seq = "draw", mult = 1, sounds = {}},

    ["fire"] = {
        seq = "fire", 
        mult = 1, 
        sounds = {
            {snd = "homigrad/weapons/pistols/deagle-1.wav", timer = 0},
        }
    },
    ["reload"] = {
        seq = "reload", 
        mult = 1.8,
        sounds = {
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_magout.wav", timer = 0.2, vp = Angle(1.5, -1, -2.5)},
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_magin.wav", timer = 0.8},
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_maghit.wav", timer = 0.87},
            {snd = "zcitysnd/sound/weapons/m9/handling/m9_boltrelease.wav", timer = 1.4, vp = Angle(-2, 0.8, 2.5)},
        }
    },
}
