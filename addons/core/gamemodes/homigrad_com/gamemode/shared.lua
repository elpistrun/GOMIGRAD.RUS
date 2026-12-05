--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/shared.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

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

AddCSLuaFile()

DeriveGamemode("sandbox")

GM.Name = "Original Gomigrad (hooked)"
GM.Author = "Asyan (fixed by elpistrun/moz4urka)"

gg = gg or {}

if not net.WritePlayer then
	function net.WritePlayer(ply)
		net.WriteEntity(ply)
	end
end

if not net.ReadPlayer then
	function net.ReadPlayer()
		return net.ReadEntity()
	end
end

if CLIENT and language and not language.FormatPhrase then
	function language.FormatPhrase(key, ...)
		return string.format(language.GetPhrase(key), ...)
	end
end

include("include.lua")

IncludeDir("homigrad_com/gamemode/files")

function GM:PlayerDeathThink(ply) return false end
function GM:PlayerDeathSound(ply) return true end
function GM:HUDDrawTargetID() return false end

if CLIENT then
  hook.Add("DrawDeathNotice", "nodn", function()
      return 0,0
  end)

  hook.Add("Initialize", "nodn", function()
    GM = GM or GAMEMODE
    function GM:AddDeathNotice()
      return
    end
  end)
end
