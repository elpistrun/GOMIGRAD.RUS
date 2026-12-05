dm = dm or {}

function dm.StartRoundSV()
	for _, ply in ipairs(player.GetAll()) do
		if ply:Team() ~= 1002 then
			ply:SetTeam(1)
			ply:Give("gg_weapon_rifle_ak47")
			ply:Give("gg_weapon_pist_glock17")
			ply:Give("gg_melee_kitknife")
		end
	end
end

function dm.CheckRoundEnd()
	local alive = {}
	for _, ply in ipairs(player.GetAll()) do
		if ply:Team() ~= 1002 and ply:Alive() then
			alive[#alive + 1] = ply
		end
	end
	if #alive <= 1 then
		local winner = IsValid(alive[1]) and alive[1]:Nick() or "Никто"
		return true, winner
	end
	return false
end
