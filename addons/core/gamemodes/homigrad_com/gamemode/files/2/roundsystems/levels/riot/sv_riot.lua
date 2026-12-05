riot = riot or {}

function riot.StartRoundSV()
	local players = {}
	for _, ply in ipairs(player.GetAll()) do
		if ply:Team() ~= 1002 then
			players[#players + 1] = ply
		end
	end

	for i, ply in ipairs(players) do
		if i % 2 == 1 then
			ply:SetTeam(1)
			ply:Give("gg_melee_policebat")
			ply:Give("gg_weapon_pist_glock17")
		else
			ply:SetTeam(2)
			ply:Give("gg_melee_crowbar")
		end
	end
end

function riot.CheckRoundEnd()
	local police, rioters = 0, 0
	for _, ply in ipairs(player.GetAll()) do
		if ply:Alive() and ply:Team() ~= 1002 then
			if ply:Team() == 1 then police = police + 1
			elseif ply:Team() == 2 then rioters = rioters + 1 end
		end
	end
	if police == 0 and rioters > 0 then return true, "Бунтующие" end
	if rioters == 0 and police > 0 then return true, "Полиция" end
	return false
end
