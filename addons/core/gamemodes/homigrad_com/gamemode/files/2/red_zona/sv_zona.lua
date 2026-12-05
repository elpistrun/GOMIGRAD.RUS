gg = gg or {}
gg.Zona = gg.Zona or {
	Active = false,
	Center = Vector(0, 0, 0),
	Radius = 3000
}

timer.Create("gg_red_zona_damage", 1, 0, function()
	if not gg.Zona.Active then return end

	local rSqr = gg.Zona.Radius * gg.Zona.Radius
	for _, ply in ipairs(player.GetAll()) do
		if IsValid(ply) and ply:Alive() and ply:Team() ~= 1002 then
			if ply:GetPos():DistToSqr(gg.Zona.Center) > rSqr then
				local dmg = DamageInfo()
				dmg:SetDamage(5)
				dmg:SetDamageType(DMG_RADIATION)
				dmg:SetAttacker(game.GetWorld())
				ply:TakeDamageInfo(dmg)
			end
		end
	end
end)
