hunter = hunter or {}

function hunter.StartRoundSV()
	local players = {}
	for _, ply in ipairs(player.GetAll()) do
		if ply:Team() ~= 1002 then
			players[#players + 1] = ply
		end
	end
	if #players == 0 then return end

	local hunterIdx = math.random(#players)
	for i, ply in ipairs(players) do
		if i == hunterIdx then
			ply:SetTeam(2)
			ply:Give("gg_weapon_shot_mossberg")
			ply:Give("gg_melee_kiba_axe")
		else
			ply:SetTeam(1)
		end
	end
end

function hunter.CheckRoundEnd()
	local runners, hunters = 0, 0
	for _, ply in ipairs(player.GetAll()) do
		if ply:Alive() and ply:Team() ~= 1002 then
			if ply:Team() == 2 then hunters = hunters + 1
			else runners = runners + 1 end
		end
	end
	if hunters == 0 then return true, "Выжившие" end
	if runners == 0 then return true, "Охотник" end
	return false
end
