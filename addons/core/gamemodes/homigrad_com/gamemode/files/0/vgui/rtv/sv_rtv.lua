util.AddNetworkString("RTV_StartVote")
util.AddNetworkString("RTV_CastVote")
util.AddNetworkString("RTV_UpdateVotes")
util.AddNetworkString("RTV_EndVote")

RTV = RTV or {}
RTV.VotingActive = false
RTV.Maps = {}
RTV.PlayerVotes = {}
RTV.VotedPlayers = {}

local function get_rtv_maps()
	local allMaps = file.Find("maps/*.bsp", "GAME")
	local current = game.GetMap()
	local pool = {}
	for _, m in ipairs(allMaps) do
		local name = string.StripExtension(m)
		if name ~= current then
			pool[#pool + 1] = name
		end
	end

	local selected = {}
	for i = 1, math.min(6, #pool) do
		local idx = math.random(#pool)
		selected[#selected + 1] = table.remove(pool, idx)
	end
	return selected
end

local function broadcast_votes()
	local totalOptions = #RTV.Maps + 2
	local buckets = {}
	for i = 1, totalOptions do
		buckets[i] = {}
	end

	for ply, idx in pairs(RTV.PlayerVotes) do
		if IsValid(ply) and buckets[idx] then
			buckets[idx][#buckets[idx] + 1] = ply
		end
	end

	net.Start("RTV_UpdateVotes")
		net.WriteUInt(totalOptions, 8)
		for i = 1, totalOptions do
			local list = buckets[i]
			net.WriteUInt(#list, 16)
			for _, ply in ipairs(list) do
				net.WriteEntity(ply)
				net.WriteBool(false)
			end
		end
	net.Broadcast()
end

function RTV.StartVote(duration)
	if RTV.VotingActive then return end
	duration = duration or 20
	RTV.VotingActive = true
	RTV.Maps = get_rtv_maps()
	RTV.PlayerVotes = {}

	net.Start("RTV_StartVote")
		net.WriteFloat(duration)
		net.WriteUInt(#RTV.Maps, 8)
		for _, m in ipairs(RTV.Maps) do
			net.WriteString(m)
		end
	net.Broadcast()

	timer.Create("RTV_VoteTimer", duration, 1, function()
		RTV.EndVote()
	end)
end

function RTV.EndVote()
	if not RTV.VotingActive then return end
	RTV.VotingActive = false

	local totalOptions = #RTV.Maps + 2
	local counts = {}
	for i = 1, totalOptions do counts[i] = 0 end

	for ply, idx in pairs(RTV.PlayerVotes) do
		if IsValid(ply) and counts[idx] then
			counts[idx] = counts[idx] + 1
		end
	end

	local bestIdx = #RTV.Maps + 1
	local bestCount = -1
	for i = 1, totalOptions do
		if counts[i] > bestCount then
			bestCount = counts[i]
			bestIdx = i
		end
	end

	local winnerMap = game.GetMap()
	if bestIdx <= #RTV.Maps then
		winnerMap = RTV.Maps[bestIdx]
	elseif bestIdx == #RTV.Maps + 2 and #RTV.Maps > 0 then
		winnerMap = RTV.Maps[math.random(#RTV.Maps)]
	end

	net.Start("RTV_EndVote")
		net.WriteUInt(bestIdx, 8)
		net.WriteString(winnerMap)
	net.Broadcast()

	if winnerMap ~= game.GetMap() then
		timer.Simple(RTV.ChangeDelay or 5, function()
			RunConsoleCommand("changelevel", winnerMap)
		end)
	end
end

net.Receive("RTV_CastVote", function(_, ply)
	if not (RTV.VotingActive and IsValid(ply)) then return end
	local idx = net.ReadUInt(8)
	local totalOptions = #RTV.Maps + 2
	if idx < 1 or idx > totalOptions then return end

	RTV.PlayerVotes[ply] = idx
	broadcast_votes()
end)

hook.Add("PlayerSay", "RTV_ChatCommand", function(ply, text)
	local lower = string.lower(string.Trim(text))
	if lower == "!rtv" or lower == "/rtv" or lower == "rtv" then
		if RTV.VotingActive then return "" end
		RTV.VotedPlayers[ply] = true
		local count = 0
		for p in pairs(RTV.VotedPlayers) do
			if IsValid(p) then count = count + 1 end
		end
		local needed = math.max(1, math.ceil(#player.GetAll() * 0.6))
		PrintMessage(HUD_PRINTTALK, ply:Nick() .. " проголосовал за смену карты (" .. count .. "/" .. needed .. ")")
		if count >= needed then
			RTV.StartVote(20)
		end
		return ""
	end
end)
