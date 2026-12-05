tdm = tdm or {}

function tdm.StartRoundSV()
	local players = {}
	for _, ply in ipairs(player.GetAll()) do
		if ply:Team() ~= 1002 then
			players[#players + 1] = ply
		end
	end

	for i, ply in ipairs(players) do
		local t = (i % 2 == 1) and 1 or 2
		ply:SetTeam(t)
		ply:Give("gg_weapon_rifle_hk416")
		ply:Give("gg_weapon_pist_glock17")
		ply:Give("gg_melee_bayonet")
	end
end

function tdm.CheckRoundEnd()
	local alive1, alive2 = 0, 0
	for _, ply in ipairs(player.GetAll()) do
		if ply:Alive() then
			if ply:Team() == 1 then alive1 = alive1 + 1
			elseif ply:Team() == 2 then alive2 = alive2 + 1 end
		end
	end
	if alive1 == 0 and alive2 > 0 then return true, "Красные" end
	if alive2 == 0 and alive1 > 0 then return true, "Синие" end
	if alive1 == 0 and alive2 == 0 then return true, "Ничья" end
	return false
end
