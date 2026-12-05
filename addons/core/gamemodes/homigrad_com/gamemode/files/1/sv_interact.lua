hook.Add("PlayerUse", "gg_interact_use", function(ply, ent)
	if not (IsValid(ply) and IsValid(ent) and ply:Alive()) then return end
	if (ply.NextInteractUse or 0) > CurTime() then return end
	ply.NextInteractUse = CurTime() + 0.3

	if ent.Info_Lootbox and gg.Inv and gg.Inv.OpenLootbox then
		gg.Inv.OpenLootbox(ply, ent)
		return false
	end

	if ent:GetClass() == "prop_ragdoll" and ent ~= ply.FakeRagdoll and not IsValid(ply.FakeRagdoll) and ent.InvItems and gg.Inv and gg.Inv.OpenPlayer then
		gg.Inv.OpenPlayer(ply, ent, NULL)
		return false
	end
end)
