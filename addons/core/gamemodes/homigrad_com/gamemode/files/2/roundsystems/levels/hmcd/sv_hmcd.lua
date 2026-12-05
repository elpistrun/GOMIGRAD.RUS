hmcd = hmcd or {}

function hmcd.StartRoundSV()
	local players = {}
	for _, ply in ipairs(player.GetAll()) do
		if ply:Team() ~= 1002 then
			players[#players + 1] = ply
		end
	end
	if #players == 0 then return end

	local traitorIdx = math.random(#players)
	local gunIdx = (#players >= 3) and ((traitorIdx % #players) + 1) or 0

	for i, ply in ipairs(players) do
		if i == traitorIdx then
			ply:SetTeam(2)
			ply:Give("gg_melee_kitknife")
			ply:Give("gg_weapon_pist_colt")
		elseif i == gunIdx then
			ply:SetTeam(3)
			ply:Give("gg_weapon_shot_870")
		else
			ply:SetTeam(1)
		end
	end
end

function hmcd.CheckRoundEnd()
	local innocents, traitors = 0, 0
	for _, ply in ipairs(player.GetAll()) do
		if ply:Alive() and ply:Team() ~= 1002 then
			if ply:Team() == 2 then traitors = traitors + 1
			else innocents = innocents + 1 end
		end
	end
	if traitors == 0 then return true, "Невиновный" end
	if innocents == 0 then return true, "Трейтор" end
	return false
end
