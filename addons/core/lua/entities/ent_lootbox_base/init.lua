AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:Initialize()
	local mdl = (self.Info_Lootbox and self.Info_Lootbox.model) or self.Model or "models/Items/item_item_crate.mdl"
	if not util.IsValidModel(mdl) then
		mdl = "models/Items/item_item_crate.mdl"
	end
	self:SetModel(mdl)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)

	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:Wake()
	end

	if not self.LootItems or table.IsEmpty(self.LootItems) then
		local meleePool = {
			"gg_melee_kitknife",
			"gg_melee_crowbar",
			"gg_melee_bayonet",
			"gg_melee_hammer",
			"gg_melee_shovel"
		}
		local armorPool = {
			"ent_jack_gmod_ezarmor_m2",
			"ent_jack_gmod_ezarmor_ttsk",
			"ent_jack_gmod_ezarmor_mmac",
			"ent_jack_gmod_ezarmor_trooper",
			"ent_jack_gmod_ezarmor_ospreyprotec",
			"ent_jack_gmod_ezarmor_mk3chestrig",
			"ent_jack_gmod_ezarmor_commandotan",
			"ent_jack_gmod_ezarmor_bankrobber",
			"ent_jack_gmod_ezarmor_achhcblack",
			"ent_jack_gmod_ezarmor_fastmtblack",
			"ent_jack_gmod_ezarmor_cryeairframe"
		}
		local gunPool = {
			"gg_weapon_pist_glock17",
			"gg_weapon_pist_colt",
			"gg_weapon_pist_berettapx4",
			"gg_weapon_shot_870"
		}
		self.LootItems = {}
		local slotsCfg = (self.Info_Lootbox and self.Info_Lootbox.slots) or {}
		local maxSlots = math.max(6, (tonumber(slotsCfg.x) or 3) * (tonumber(slotsCfg.y) or 2))
		local count = math.random(2, 4)
		for _ = 1, count do
			local slot = math.random(1, maxSlots)
			if not self.LootItems[slot] then
				local roll = math.random(100)
				local cls
				if roll <= 10 then
					cls = gunPool[math.random(#gunPool)]
				elseif roll <= 60 then
					cls = armorPool[math.random(#armorPool)]
				else
					cls = meleePool[math.random(#meleePool)]
				end
				local swep = weapons.Get(cls)
				local sent = scripted_ents.GetStored(cls)
				local pname = (swep and swep.PrintName) or (sent and sent.t and sent.t.PrintName) or ""
				if pname ~= "" and pname ~= "Scripted Weapon" then
					self.LootItems[slot] = cls
				end
			end
		end
	end
end

function ENT:Use(activator, caller)
	if IsValid(activator) and activator:IsPlayer() and gg and gg.Inv and gg.Inv.OpenLootbox then
		gg.Inv.OpenLootbox(activator, self)
	end
end
