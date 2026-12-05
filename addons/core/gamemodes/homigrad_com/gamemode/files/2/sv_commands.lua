local function find_player_by_name(name)
	name = string.lower(string.Trim(name or ""))
	if name == "" then return nil end
	for _, ply in ipairs(player.GetAll()) do
		if string.find(string.lower(ply:Nick()), name, 1, true) then
			return ply
		end
	end
	return nil
end

hook.Add("PlayerSay", "gg_admin_chat_commands", function(ply, text)
	if not IsValid(ply) then return end
	local raw = string.Trim(text)
	if not string.StartWith(raw, "!") then return end

	local args = string.Explode(" ", raw)
	local cmd = string.lower(args[1] or "")

	if cmd == "!res" then
		if not ply:IsAdmin() then return "" end
		local target = args[2] and find_player_by_name(table.concat(args, " ", 2)) or ply
		if IsValid(target) then
			target.ForceAdminSpawn = true
			if IsValid(target.FakeRagdoll) then
				target.FakeRagdoll:Remove()
				target.FakeRagdoll = nil
				target:SetNWEntity("FakeRagdoll", NULL)
			end
			target:UnSpectate()
			target:Spawn()
			PrintMessage(HUD_PRINTTALK, ply:Nick() .. " возродил " .. target:Nick())
		else
			ply:ChatPrint("Игрок не найден.")
		end
		return ""
	elseif cmd == "!levelend" then
		if not ply:IsAdmin() then return "" end
		if gg and gg.EndRound then
			gg.EndRound("")
			PrintMessage(HUD_PRINTTALK, ply:Nick() .. " завершил текущий раунд.")
		end
		return ""
	elseif cmd == "!levelnext" then
		if not ply:IsAdmin() then return "" end
		local nextRound = string.lower(string.Trim(args[2] or ""))
		if nextRound == "" or not _G[nextRound] then
			ply:ChatPrint("Режим не найден. Доступные: dm, tdm, hmcd, hunter, riot, event")
			return ""
		end
		gg.RD.n_round = nextRound
		net.Start("rd_data")
			net.WriteTable(gg.RD)
		net.Broadcast()
		PrintMessage(HUD_PRINTTALK, ply:Nick() .. " поставил следующий раунд: " .. nextRound)
		return ""
	end
end)
