util.AddNetworkString("gg_DeathScreen_Info")
util.AddNetworkString("headshot_effect")
util.AddNetworkString("body_effect")

hook.Add("ScalePlayerDamage", "gg_damage_effects", function(ply, hitgroup, dmginfo)
	if not IsValid(ply) then return end

	if hitgroup == HITGROUP_HEAD then
		dmginfo:ScaleDamage(2.0)
		if dmginfo:IsBulletDamage() then
			net.Start("headshot_effect")
				net.WriteVector(dmginfo:GetDamagePosition())
			net.Broadcast()
		end
	elseif hitgroup == HITGROUP_CHEST or hitgroup == HITGROUP_STOMACH then
		if dmginfo:IsBulletDamage() then
			dmginfo:ScaleDamage(0.6)
		end
	elseif hitgroup == HITGROUP_LEFTARM or hitgroup == HITGROUP_RIGHTARM or hitgroup == HITGROUP_LEFTLEG or hitgroup == HITGROUP_RIGHTLEG then
		if dmginfo:IsBulletDamage() then
			dmginfo:ScaleDamage(0.4)
		end
	end
end)

hook.Add("PlayerDeath", "gg_death_screen_info", function(victim, inflictor, attacker)
	if not IsValid(victim) then return end

	net.Start("gg_DeathScreen_Info")
	if victim == attacker or not IsValid(attacker) then
		net.WriteUInt(0, 2)
	elseif attacker:IsPlayer() then
		net.WriteUInt(1, 2)
		net.WriteString(attacker:Nick())
		local wepName = IsValid(inflictor) and (inflictor.PrintName or inflictor:GetClass()) or "оружия"
		net.WriteString(wepName)
	else
		net.WriteUInt(2, 2)
	end
	net.Send(victim)
end)
