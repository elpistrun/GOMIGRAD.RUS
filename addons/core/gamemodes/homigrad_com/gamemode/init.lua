AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
AddCSLuaFile("include.lua")

include("shared.lua")

if not net.WritePlayer then
	function net.WritePlayer(ply)
		net.WriteEntity(ply)
	end
end

function GM:PlayerInitialSpawn(ply)
	ply:SetTeam(TEAM_SPECTATOR)
	ply:Spectate(OBS_MODE_ROAMING)
	ply:SetNWInt("gg_BaseTime", tonumber(ply:GetPData("gg_playtime", 0)) or 0)
	ply:SetNWInt("gg_JoinTime", math.floor(CurTime()))
end

function GM:PlayerDisconnected(ply)
	local base = ply:GetNWInt("gg_BaseTime", 0)
	local join = ply:GetNWInt("gg_JoinTime", -1)
	if join >= 0 then
		ply:SetPData("gg_playtime", base + math.max(0, math.floor(CurTime() - join)))
	end
end

local defaultModels = {
	"models/player/group01/male_01.mdl",
	"models/player/group01/male_02.mdl",
	"models/player/group01/male_03.mdl",
	"models/player/group01/male_04.mdl",
	"models/player/group01/male_05.mdl",
	"models/player/group01/male_06.mdl",
	"models/player/group01/male_07.mdl",
	"models/player/group01/male_08.mdl",
	"models/player/group01/male_09.mdl",
	"models/player/group01/female_01.mdl",
	"models/player/group01/female_02.mdl",
	"models/player/group01/female_03.mdl",
	"models/player/group01/female_04.mdl",
	"models/player/group01/female_05.mdl",
	"models/player/group01/female_06.mdl"
}

function GM:PlayerSpawn(ply)
	if ply:Team() == TEAM_SPECTATOR and not ply.ForceAdminSpawn then
		ply:Spectate(OBS_MODE_ROAMING)
		return
	end
	ply.ForceAdminSpawn = nil

	ply:UnSpectate()
	ply:SetModel(defaultModels[math.random(#defaultModels)])
	ply:SetupHands()
	ply:Give("weapon_hands")
end

function GM:PlayerSetHandsModel(ply, ent)
	local simplemodel = player_manager.TranslateToPlayerModelName(ply:GetModel())
	local info = player_manager.TranslatePlayerHands(simplemodel)
	if info then
		ent:SetModel(info.model)
		ent:SetSkin(info.skin)
		ent:SetBodyGroups(info.body)
	end
end

function GM:CanPlayerSuicide(ply)
	return false
end
