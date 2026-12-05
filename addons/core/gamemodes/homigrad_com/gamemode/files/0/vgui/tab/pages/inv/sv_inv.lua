util.AddNetworkString("inv_own_move")
util.AddNetworkString("inv_own_sync")
util.AddNetworkString("inv_lootbox_open")
util.AddNetworkString("inv_lootbox_take")
util.AddNetworkString("inv_lootbox_move")
util.AddNetworkString("inv_lootbox_drop")
util.AddNetworkString("inv_lootbox_put")
util.AddNetworkString("inv_lootbox_sync")
util.AddNetworkString("inv_player_open")
util.AddNetworkString("inv_player_take")
util.AddNetworkString("inv_player_move")
util.AddNetworkString("inv_player_drop")
util.AddNetworkString("inv_player_put")
util.AddNetworkString("inv_player_sync")

gg = gg or {}
gg.Inv = gg.Inv or {}

local function write_loot_items(items)
	local list = {}
	for slotIdx, cls in pairs(items or {}) do
		if isnumber(slotIdx) and isstring(cls) and cls ~= "" then
			list[#list + 1] = { slot = slotIdx, class = cls }
		end
	end
	net.WriteUInt(#list, 8)
	for _, entry in ipairs(list) do
		net.WriteUInt(entry.slot, 8)
		net.WriteString(entry.class)
	end
end

local function write_armor_items(armorList)
	local list = armorList or {}
	net.WriteUInt(#list, 8)
	for _, entry in ipairs(list) do
		net.WriteString(entry.class or "")
		net.WriteString(entry.armorID or "")
	end
end

function gg.Inv.SyncOwnOrder(ply)
	if not IsValid(ply) then return end
	local order = ply.InvWeaponSlotOrder or {}
	local list = {}
	for slotIdx, cls in pairs(order) do
		if isnumber(slotIdx) and slotIdx >= 1 and slotIdx <= 8 and isstring(cls) and cls ~= "" then
			list[#list + 1] = { slot = slotIdx, class = cls }
		end
	end

	net.Start("inv_own_sync")
		net.WriteUInt(#list, 8)
		for _, entry in ipairs(list) do
			net.WriteUInt(entry.slot, 8)
			net.WriteString(entry.class)
		end
	net.Send(ply)
end

net.Receive("inv_own_move", function(_, ply)
	if not IsValid(ply) then return end
	local count = net.ReadUInt(8)
	local newOrder = {}
	for _ = 1, math.min(count, 8) do
		local slotIdx = net.ReadUInt(8)
		local cls = net.ReadString()
		if slotIdx >= 1 and slotIdx <= 8 and cls ~= "" then
			newOrder[slotIdx] = cls
		end
	end
	ply.InvWeaponSlotOrder = newOrder
end)

local function sync_lootbox(ent, recipients)
	if not IsValid(ent) then return end
	local items = ent.LootItems or {}
	local isEmpty = table.IsEmpty(items)

	net.Start("inv_lootbox_sync")
		net.WriteUInt(ent:EntIndex(), 16)
		net.WriteBool(isEmpty)
		if not isEmpty then
			write_loot_items(items)
		end
	if recipients then
		net.Send(recipients)
	else
		net.Broadcast()
	end
end

function gg.Inv.OpenLootbox(ply, ent)
	if not (IsValid(ply) and IsValid(ent)) then return end
	net.Start("inv_lootbox_open")
		net.WriteEntity(ent)
		write_loot_items(ent.LootItems or {})
	net.Send(ply)
end

net.Receive("inv_lootbox_take", function(_, ply)
	local ent = net.ReadEntity()
	local slotIdx = net.ReadUInt(8)
	local targetSlotIdx = net.ReadUInt(8)

	if not (IsValid(ply) and IsValid(ent) and ply:Alive()) then return end
	if ply:GetPos():DistToSqr(ent:GetPos()) > 200 * 200 then return end

	ent.LootItems = ent.LootItems or {}
	local cls = ent.LootItems[slotIdx]
	if not cls or cls == "" then return end

	if string.StartWith(cls, "ent_jack_gmod_ezarmor_") then
		if ply.EZarmor and ply.EZarmor.items then
			local armorInfo = scripted_ents.GetStored(cls)
			local armorName = armorInfo and armorInfo.t and armorInfo.t.ArmorName
			for _, eq in pairs(ply.EZarmor.items) do
				if eq.name == cls or (armorName and eq.name == armorName) then
					sync_lootbox(ent, ply)
					return
				end
			end
		end
		ent.LootItems[slotIdx] = nil
		local armorEnt = ents.Create(cls)
		if IsValid(armorEnt) then
			armorEnt:SetPos(ply:GetPos() + Vector(0, 0, 20))
			armorEnt:Spawn()
			if JMod and JMod.EZ_Equip_Armor then
				JMod.EZ_Equip_Armor(ply, armorEnt)
			else
				armorEnt:Use(ply, ply, USE_ON, 1)
			end
		end
	elseif not ply:HasWeapon(cls) then
		ent.LootItems[slotIdx] = nil
		ply:Give(cls)
	else
		ent.LootItems[slotIdx] = nil
	end
	if targetSlotIdx >= 1 and targetSlotIdx <= 8 then
		ply.InvWeaponSlotOrder = ply.InvWeaponSlotOrder or {}
		ply.InvWeaponSlotOrder[targetSlotIdx] = cls
		gg.Inv.SyncOwnOrder(ply)
	end

	sync_lootbox(ent)
	if table.IsEmpty(ent.LootItems) then
		ent:Remove()
	end
end)

net.Receive("inv_lootbox_move", function(_, ply)
	local ent = net.ReadEntity()
	local fromSlot = net.ReadUInt(8)
	local toSlot = net.ReadUInt(8)

	if not (IsValid(ply) and IsValid(ent) and ply:Alive()) then return end
	if ply:GetPos():DistToSqr(ent:GetPos()) > 200 * 200 then return end

	ent.LootItems = ent.LootItems or {}
	local fromItem = ent.LootItems[fromSlot]
	local toItem = ent.LootItems[toSlot]
	ent.LootItems[toSlot] = fromItem
	ent.LootItems[fromSlot] = toItem

	sync_lootbox(ent)
	if table.IsEmpty(ent.LootItems) then
		ent:Remove()
	end
end)

net.Receive("inv_lootbox_drop", function(_, ply)
	local ent = net.ReadEntity()
	local slotIdx = net.ReadUInt(8)

	if not (IsValid(ply) and IsValid(ent) and ply:Alive()) then return end
	if ply:GetPos():DistToSqr(ent:GetPos()) > 200 * 200 then return end

	ent.LootItems = ent.LootItems or {}
	local cls = ent.LootItems[slotIdx]
	if not cls or cls == "" then return end

	ent.LootItems[slotIdx] = nil
	local dropped = ents.Create(cls)
	if IsValid(dropped) then
		dropped:SetPos(ent:GetPos() + Vector(0, 0, 20))
		dropped:Spawn()
	end

	sync_lootbox(ent)
	if table.IsEmpty(ent.LootItems) then
		ent:Remove()
	end
end)

net.Receive("inv_lootbox_put", function(_, ply)
	local ent = net.ReadEntity()
	local targetSlot = net.ReadUInt(8)
	local cls = net.ReadString()

	if not (IsValid(ply) and IsValid(ent) and ply:Alive()) then return end
	if ply:GetPos():DistToSqr(ent:GetPos()) > 200 * 200 then return end
	if not ply:HasWeapon(cls) then return end

	ent.LootItems = ent.LootItems or {}
	if ent.LootItems[targetSlot] then return end

	ply:StripWeapon(cls)
	ent.LootItems[targetSlot] = cls

	sync_lootbox(ent)
	if table.IsEmpty(ent.LootItems) then
		ent:Remove()
	end
end)

local function sync_player_inv(rag)
	if not IsValid(rag) then return end
	net.Start("inv_player_sync")
		net.WriteUInt(rag:EntIndex(), 16)
		write_loot_items(rag.InvItems or {})
		write_armor_items(rag.ArmorItems or {})
	net.Broadcast()
end

function gg.Inv.OpenPlayer(ply, rag, target)
	if not (IsValid(ply) and IsValid(rag)) then return end
	net.Start("inv_player_open")
		net.WriteEntity(rag)
		net.WriteEntity(target or NULL)
		write_loot_items(rag.InvItems or {})
		write_armor_items(rag.ArmorItems or {})
	net.Send(ply)
end

net.Receive("inv_player_take", function(_, ply)
	local rag = net.ReadEntity()
	local slotIdx = net.ReadUInt(8)
	local cls = net.ReadString()
	local targetSlotIdx = net.ReadUInt(8)
	local armorID = net.ReadString()

	if not (IsValid(ply) and IsValid(rag) and ply:Alive()) then return end
	if ply:GetPos():DistToSqr(rag:GetPos()) > 200 * 200 then return end

	if slotIdx == 0 and armorID ~= "" then
		rag.ArmorItems = rag.ArmorItems or {}
		for i, item in ipairs(rag.ArmorItems) do
			if item.armorID == armorID then
				table.remove(rag.ArmorItems, i)
				break
			end
		end
	else
		rag.InvItems = rag.InvItems or {}
		if rag.InvItems[slotIdx] ~= cls then return end
		rag.InvItems[slotIdx] = nil
		if not ply:HasWeapon(cls) then
			ply:Give(cls)
		end
		if targetSlotIdx >= 1 and targetSlotIdx <= 8 then
			ply.InvWeaponSlotOrder = ply.InvWeaponSlotOrder or {}
			ply.InvWeaponSlotOrder[targetSlotIdx] = cls
			gg.Inv.SyncOwnOrder(ply)
		end
	end

	sync_player_inv(rag)
end)

net.Receive("inv_player_move", function(_, ply)
	local rag = net.ReadEntity()
	local fromSlot = net.ReadUInt(8)
	local toSlot = net.ReadUInt(8)

	if not (IsValid(ply) and IsValid(rag) and ply:Alive()) then return end
	if ply:GetPos():DistToSqr(rag:GetPos()) > 200 * 200 then return end

	rag.InvItems = rag.InvItems or {}
	local fromItem = rag.InvItems[fromSlot]
	local toItem = rag.InvItems[toSlot]
	rag.InvItems[toSlot] = fromItem
	rag.InvItems[fromSlot] = toItem

	sync_player_inv(rag)
end)

net.Receive("inv_player_drop", function(_, ply)
	local rag = net.ReadEntity()
	local slotIdx = net.ReadUInt(8)
	local cls = net.ReadString()
	local armorID = net.ReadString()

	if not (IsValid(ply) and IsValid(rag) and ply:Alive()) then return end
	if ply:GetPos():DistToSqr(rag:GetPos()) > 200 * 200 then return end

	if slotIdx == 0 and armorID ~= "" then
		rag.ArmorItems = rag.ArmorItems or {}
		for i, item in ipairs(rag.ArmorItems) do
			if item.armorID == armorID then
				table.remove(rag.ArmorItems, i)
				break
			end
		end
	else
		rag.InvItems = rag.InvItems or {}
		if rag.InvItems[slotIdx] ~= cls then return end
		rag.InvItems[slotIdx] = nil
	end

	local dropped = ents.Create(cls)
	if IsValid(dropped) then
		dropped:SetPos(rag:GetPos() + Vector(0, 0, 20))
		dropped:Spawn()
	end

	sync_player_inv(rag)
end)

net.Receive("inv_player_put", function(_, ply)
	local rag = net.ReadEntity()
	local targetSlot = net.ReadUInt(8)
	local cls = net.ReadString()

	if not (IsValid(ply) and IsValid(rag) and ply:Alive()) then return end
	if ply:GetPos():DistToSqr(rag:GetPos()) > 200 * 200 then return end
	if not ply:HasWeapon(cls) then return end

	rag.InvItems = rag.InvItems or {}
	if rag.InvItems[targetSlot] then return end

	ply:StripWeapon(cls)
	rag.InvItems[targetSlot] = cls

	sync_player_inv(rag)
end)

local function handle_drop_cmd(ply, cmd, args)
	if not (IsValid(ply) and ply:Alive()) then return end
	local cls = args and args[1]
	local wep = (cls and cls ~= "") and ply:GetWeapon(cls) or ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() == "weapon_hands" then return end

	wep.DropPickupCooldown = CurTime() + 1
	ply:DropWeapon(wep)
	if IsValid(wep) then
		wep:SetPos(ply:GetShootPos() + ply:GetAimVector() * 25)
		local phys = wep:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetVelocity(ply:GetAimVector() * 250)
		end
	end
end

concommand.Add("drop", handle_drop_cmd)
concommand.Add("+drop", handle_drop_cmd)

hook.Add("PlayerCanPickupWeapon", "gg_drop_cooldown", function(ply, wep)
	if IsValid(wep) and (wep.DropPickupCooldown or 0) > CurTime() then
		return false
	end
end)
