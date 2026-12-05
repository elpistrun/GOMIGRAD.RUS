--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_base/shared.lua <
    > Callstack: addons/core/lua/weapons/gg_base/cl_init.lua:1 <
]]

-- CHAN_AUTO - перезарядки , CHAN_STATIC - выстрелы

/*


  ▄████  ▒█████   ███▄ ▄███▓ ██▓  ▄████  ██▀███   ▄▄▄      ▓█████▄ 
 ██▒ ▀█▒▒██▒  ██▒▓██▒▀█▀ ██▒▓██▒ ██▒ ▀█▒▓██ ▒ ██▒▒████▄    ▒██▀ ██▌
▒██░▄▄▄░▒██░  ██▒▓██    ▓██░▒██▒▒██░▄▄▄░▓██ ░▄█ ▒▒██  ▀█▄  ░██   █▌
░▓█  ██▓▒██   ██░▒██    ▒██ ░██░░▓█  ██▓▒██▀▀█▄  ░██▄▄▄▄██ ░▓█▄   ▌
░▒▓███▀▒░ ████▓▒░▒██▒   ░██▒░██░░▒▓███▀▒░██▓ ▒██▒ ▓█   ▓██▒░▒████▓ 
 ░▒   ▒ ░ ▒░▒░▒░ ░ ▒░   ░  ░░▓   ░▒   ▒ ░ ▒▓ ░▒▓░ ▒▒   ▓▒█░ ▒▒▓  ▒ 
  ░   ░   ░ ▒ ▒░ ░  ░      ░ ▒ ░  ░   ░   ░▒ ░ ▒░  ▒   ▒▒ ░ ░ ▒  ▒ 
░ ░   ░ ░ ░ ░ ▒  ░      ░    ▒ ░░ ░   ░   ░░   ░   ░   ▒    ░ ░  ░ 
      ░     ░ ░         ░    ░        ░    ░           ░  ░   ░    
                                                            ░      
*/

SWEP.Base = "weapon_base"

SWEP.SupportTPIK = true

SWEP.PrintName = "База оружий"
SWEP.Category = "Weapons - Secondary"

SWEP.Spawnable = false
SWEP.AdminOnly = false

SWEP.HoldType = "rpg"

SWEP.Slot = 2

SWEP.WorldModel = "models/weapons/arccw/c_ur_ak.mdl"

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

SWEP.VRecoil = 5

SWEP.ReloadTime = 2.6

SWEP.WorldOffset = {Pos = Vector(3,0,4) , Ang = Angle(0,0,0)}

SWEP.LWorldOffset = {Pos = Vector(0,-9,-2) , Ang = Angle(0,0,0)}

SWEP.PricelOffset = { Pos = Vector(-2.85, -6.09, 1.4), Ang = Angle(0, 0, 0) , Speed = 2}


--[[SWEP.Animations = {
	["draw"] = {seq = "draw", mult = 1, sounds = {}},

    ["fire"] = {
        seq = "fire", 
        mult = 1, 
        sounds = {
            {snd = "weapons/ak74/ak74_fp.wav", timer = 0},
        }
    },
    ["reload"] = {
        seq = "reload", 
        mult = 1,
        sounds = {
            {snd = "weapons/ak74/ak74_magout.wav", timer = 0.5},
            {snd = "weapons/ak74/ak74_magin.wav", timer = 1.2},
        }
    },
}--]]
