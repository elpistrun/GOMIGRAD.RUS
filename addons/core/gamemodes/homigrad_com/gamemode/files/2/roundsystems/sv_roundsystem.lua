util.AddNetworkString("rd_data")
util.AddNetworkString("loading_round")
util.AddNetworkString("sync_roles")
util.AddNetworkString("winner_send")
util.AddNetworkString("gg_team_select")

gg = gg or {}
gg.RD = gg.RD or {
	state = 0,
	timer = 0,
	c_round = "dm",
	n_round = "dm",
	winner = ""
}

local function sync_rd_data(ply)
	net.Start("rd_data")
		net.WriteTable(gg.RD)
	if IsValid(ply) then
		net.Send(ply)
	else
		net.Broadcast()
	end
end

hook.Add("PlayerInitialSpawn", "gg_rd_sync_join", function(ply)
	timer.Simple(1, function()
		if IsValid(ply) then
			sync_rd_data(ply)
		end
	end)
end)

net.Receive("gg_team_select", function(_, ply)
	if not IsValid(ply) then return end
	local teamID = net.ReadUInt(16)
	if teamID ~= 1 and teamID ~= 1002 then return end

	ply:SetTeam(teamID)
	if teamID == 1002 then
		ply:KillSilent()
		ply:Spectate(OBS_MODE_ROAMING)
	else
		if gg.RD.state == 0 then
			ply:Spawn()
		end
	end
end)

local function get_active_players()
	local list = {}
	for _, ply in ipairs(player.GetAll()) do
		if ply:Team() ~= 1002 then
			list[#list + 1] = ply
		end
	end
	return list
end

local function pick_next_round()
	local rounds = {"dm", "tdm", "hmcd", "hunter", "riot", "event"}
	local available = {}
	for _, r in ipairs(rounds) do
		if _G[r] then
			available[#available + 1] = r
		end
	end
	if #available == 0 then return "dm" end
	return available[math.random(#available)]
end

function gg.StartRound(roundName)
	roundName = roundName or gg.RD.n_round or "dm"
	gg.RD.c_round = roundName
	gg.RD.n_round = pick_next_round()
	gg.RD.state = 1
	gg.RD.timer = 300
	gg.RD.winner = ""

	game.CleanUpMap(false, {"player"})

	for _, ply in ipairs(get_active_players()) do
		ply:UnSpectate()
		ply:StripWeapons()
		ply.InvWeaponSlotOrder = {}
		if gg.Inv and gg.Inv.SyncOwnOrder then
			gg.Inv.SyncOwnOrder(ply)
		end
		ply:Spawn()
	end

	local roundData = _G[roundName]
	if roundData and isfunction(roundData.StartRoundSV) then
		roundData.StartRoundSV()
	end

	sync_rd_data()
	net.Start("sync_roles")
	net.Broadcast()
end

function gg.EndRound(winnerName)
	gg.RD.state = 2
	gg.RD.winner = winnerName or ""
	gg.RD.timer = 8

	local roundData = _G[gg.RD.c_round]
	if roundData and isfunction(roundData.EndRoundSV) then
		roundData.EndRoundSV()
	end

	sync_rd_data()
	net.Start("winner_send")
	net.Broadcast()

	timer.Simple(4, function()
		gg.RD.n_round = pick_next_round()
		sync_rd_data()
		net.Start("loading_round")
		net.Broadcast()
	end)

	timer.Simple(8, function()
		if #get_active_players() >= 2 then
			gg.StartRound(gg.RD.n_round)
		else
			gg.RD.state = 0
			sync_rd_data()
		end
	end)
end

timer.Create("gg_round_think", 1, 0, function()
	local active = get_active_players()
	if gg.RD.state == 0 then
		if #active >= 2 then
			gg.StartRound(gg.RD.n_round)
		end
	elseif gg.RD.state == 1 then
		gg.RD.timer = math.max(0, (gg.RD.timer or 0) - 1)
		if gg.RD.timer <= 0 then
			gg.EndRound("")
			return
		end

		local roundData = _G[gg.RD.c_round]
		if roundData and isfunction(roundData.CheckRoundEnd) then
			local shouldEnd, winner = roundData.CheckRoundEnd()
			if shouldEnd then
				gg.EndRound(winner)
			end
		end
	end
end)
