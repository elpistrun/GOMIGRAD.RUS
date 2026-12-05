local function get_alive_targets(exclude)
	local targets = {}
	for _, ply in ipairs(player.GetAll()) do
		if ply ~= exclude and ply:Alive() and ply:Team() ~= 1002 then
			targets[#targets + 1] = ply
		end
	end
	return targets
end

hook.Add("KeyPress", "gg_spectate_controls", function(ply, key)
	if not IsValid(ply) or ply:Alive() or IsValid(ply.FakeRagdoll) then return end

	if key == IN_ATTACK or key == IN_ATTACK2 then
		local targets = get_alive_targets(ply)
		if #targets == 0 then
			ply:Spectate(OBS_MODE_ROAMING)
			ply:SpectateEntity(NULL)
			return
		end

		local curIdx = ply.SpecTargetIdx or 1
		curIdx = curIdx + (key == IN_ATTACK and 1 or -1)
		if curIdx > #targets then curIdx = 1 end
		if curIdx < 1 then curIdx = #targets end

		ply.SpecTargetIdx = curIdx
		local target = targets[curIdx]
		if ply:GetObserverMode() == OBS_MODE_ROAMING then
			ply:Spectate(OBS_MODE_CHASE)
		end
		ply:SpectateEntity(target)
	elseif key == IN_RELOAD then
		local mode = ply:GetObserverMode()
		if mode == OBS_MODE_CHASE then
			ply:Spectate(OBS_MODE_ROAMING)
			ply:SpectateEntity(NULL)
		else
			ply:Spectate(OBS_MODE_CHASE)
			local targets = get_alive_targets(ply)
			if #targets > 0 then
				ply.SpecTargetIdx = math.Clamp(ply.SpecTargetIdx or 1, 1, #targets)
				ply:SpectateEntity(targets[ply.SpecTargetIdx])
			end
		end
	end
end)
