--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/tab/pages/inv/cl_inv_vgui.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

local wep_cache = {}

local function get_wep_cache(wepClass)
    if not wepClass or wepClass == "" then return nil end

    if wep_cache[wepClass] then
        return wep_cache[wepClass]
    end

    local swep = weapons.Get(wepClass)
    local wepName = (swep and swep.PrintName) or wepClass
    wepName = language.GetPhrase(wepName)

    local fakeWep = swep or {}
    fakeWep.ClassName = fakeWep.ClassName or wepClass
    fakeWep.GetClass = fakeWep.GetClass or function() return wepClass end
    fakeWep.GetPrintName = fakeWep.GetPrintName or function() return wepName end
    fakeWep.IsValid = fakeWep.IsValid or function() return true end

    local data = {
        class = wepClass,
        name = wepName,
        wep = fakeWep,
    }

    wep_cache[wepClass] = data
    return data
end

local function setup_slot_visuals(slot, slotsSize, dragMgr)
    slot.SlotSize = slotsSize
    slot.ItemClass = nil
    slot.IsArmor = false
    slot.ArmorID = nil
    slot.ArmorInfo = nil
    slot.ArmorColor = nil
    slot.ArmorDur = nil
    slot.ArmorChrg = nil
    slot.ArmorTgl = false
    slot.WepData = nil
    slot.WepName = ""
    slot.ModelPanel = nil

    slot.Paint = function(self, w, h)
        local hidden = dragMgr and dragMgr:IsSlotHidden(self)
        local showArmor = self.IsArmor and self.ItemClass ~= nil and self.ArmorInfo ~= nil and not hidden

        if showArmor then
            local mdlPanel = gg.Inv.EnsureArmorIcon(self, self.ArmorInfo, self.ArmorColor, self.SlotSize or w)
            if IsValid(mdlPanel) then
                local visible = IsValid(mdlPanel:GetEntity())
                if mdlPanel:IsVisible() ~= visible then
                    mdlPanel:SetVisible(visible)
                end
            end
        elseif IsValid(self.ModelPanel) and self.ModelPanel:IsVisible() then
            self.ModelPanel:SetVisible(false)
        end

        gg.Inv.DrawSlotBase(self, w, h, not hidden and self.ItemClass or nil)

        if hidden or not self.ItemClass then return end

        if not self.IsArmor and self.WepData then
            local wep = self.WepData
            local scrX, scrY = self:LocalToScreen(0, -15)
            if NDrawWeaponSelection then
                NDrawWeaponSelection(wep, scrX, scrY, w, h, 255)
            elseif DrawWeaponSelection then
                DrawWeaponSelection(wep, scrX, scrY, w, h, 255)
            elseif wep.DrawWeaponSelection then
                wep:DrawWeaponSelection(scrX, scrY, w, h, 255)
            end
        end
    end

    slot.PaintOver = function(self, w, h)
        if dragMgr and dragMgr:IsSlotHidden(self) then return end

        if self.IsArmor and self.ArmorInfo then
            gg.Inv.DrawArmorBars(w, h, self.ArmorInfo, self.ArmorDur, self.ArmorChrg)
        end

        if self.WepName and self.WepName != "" then
            draw.SimpleText(self.WepName, "GG.6", w / 2, h - 5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        end
    end
end

local function apply_slot_item(slot, itemClass, armorMeta)
    if not IsValid(slot) then return end

    if itemClass and itemClass ~= "" then
        local armorName, armorInfo = gg.Inv.GetArmorInfo(itemClass)

        if armorInfo then
            local isMetaTbl = istable(armorMeta) and not IsColor(armorMeta)
            local armorColor = isMetaTbl and armorMeta.col or (IsColor(armorMeta) and armorMeta or nil)
            local armorDur = (isMetaTbl and armorMeta.dur ~= nil) and armorMeta.dur or armorInfo.dur
            local armorChrg = (isMetaTbl and istable(armorMeta.chrg)) and armorMeta.chrg or (istable(armorInfo.chrg) and table.Copy(armorInfo.chrg) or nil)

            slot.ItemClass = itemClass
            slot.IsArmor = true
            slot.ArmorID = isMetaTbl and armorMeta.id or nil
            slot.ArmorInfo = armorInfo
            slot.ArmorColor = armorColor
            slot.ArmorDur = armorDur
            slot.ArmorChrg = armorChrg
            slot.ArmorTgl = isMetaTbl and armorMeta.tgl or false
            slot.WepData = nil
            slot.WepName = language.GetPhrase(armorName or itemClass)

            gg.Inv.EnsureArmorIcon(slot, armorInfo, armorColor, slot.SlotSize or slot:GetWide())
        else
            local data = get_wep_cache(itemClass)
            slot.ItemClass = itemClass
            slot.IsArmor = false
            slot.ArmorID = nil
            slot.ArmorInfo = nil
            slot.ArmorColor = nil
            slot.ArmorDur = nil
            slot.ArmorChrg = nil
            slot.ArmorTgl = false
            slot.WepData = data and data.wep or nil
            slot.WepName = data and data.name or itemClass

            if IsValid(slot.ModelPanel) then
                slot.ModelPanel:SetVisible(false)
            end
        end
    else
        slot.ItemClass = nil
        slot.IsArmor = false
        slot.ArmorID = nil
        slot.ArmorInfo = nil
        slot.ArmorColor = nil
        slot.ArmorDur = nil
        slot.ArmorChrg = nil
        slot.ArmorTgl = false
        slot.WepData = nil
        slot.WepName = ""

        if IsValid(slot.ModelPanel) then
            slot.ModelPanel:SetVisible(false)
        end
    end
end

local function get_vgui_slot_item(slot)
    if not (IsValid(slot) and slot.ItemClass) then return nil end
    return {
        class = slot.ItemClass,
        name = slot.WepName or "",
        wep = slot.WepData,
        isArmor = slot.IsArmor,
        armorID = slot.ArmorID,
        armorInfo = slot.ArmorInfo,
        armorColor = slot.ArmorColor,
        armorDur = slot.ArmorDur,
        armorChrg = slot.ArmorChrg,
        armorTgl = slot.ArmorTgl,
    }
end

local function read_loot_items()
    local items = {}
    local count = net.ReadUInt(8)

    for _ = 1, count do
        local slotIndex = net.ReadUInt(8)
        local itemClass = net.ReadString()
        items[slotIndex] = itemClass
    end

    return items
end

local function read_armor_items()
    local items = {}
    local count = net.ReadUInt(8)

    for _ = 1, count do
        local slotIndex = net.ReadUInt(8)
        local armorID = net.ReadString()
        local itemClass = net.ReadString()
        local r = net.ReadUInt(8)
        local g = net.ReadUInt(8)
        local b = net.ReadUInt(8)
        local dur = net.ReadFloat()
        local tgl = net.ReadBool()

        local chrgCount = net.ReadUInt(4)
        local chrg = nil
        if chrgCount > 0 then
            chrg = {}
            for _ = 1, chrgCount do
                local res = net.ReadString()
                local amt = net.ReadFloat()
                chrg[res] = amt
            end
        end

        items[slotIndex] = {
            id = armorID,
            class = itemClass,
            col = Color(r, g, b),
            dur = dur,
            tgl = tgl,
            chrg = chrg,
        }
    end

    return items
end

local function apply_loot_to_frame(frame, lootItems)
    if not (IsValid(frame) and frame.Slots) then return end

    for slotIndex, slot in pairs(frame.Slots) do
        apply_slot_item(slot, lootItems[slotIndex])
    end
end

local function receive_from_main(dragMgr, ent, slots, itemsTbl, targetSlot, item, curX, curY, drag, noDuplicate)
    if not (IsValid(ent) and IsValid(targetSlot) and item and item.class) then return false end
    if LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > 200 * 200 then return false end

    local targetIdx = targetSlot.SlotIndex
    if not (targetIdx and slots[targetIdx]) then return false end

    if noDuplicate then
        for _, cls in pairs(itemsTbl) do
            if cls == item.class then
                return false
            end
        end
    end

    local existingClass = itemsTbl[targetIdx]
    if existingClass then
        local freeIdx = nil
        for i = 1, #slots do
            if i ~= targetIdx and not itemsTbl[i] then
                freeIdx = i
                break
            end
        end

        if not freeIdx then return false end

        local freeSlot = slots[freeIdx]
        local existingItem = get_vgui_slot_item(targetSlot)

        itemsTbl[freeIdx] = existingClass
        apply_slot_item(freeSlot, existingClass)

        if existingItem and IsValid(freeSlot) then
            local ox, oy = dragMgr:GetSlotCenter(targetSlot)
            dragMgr:SpawnSettling(existingItem, ox, oy, -(drag and drag.wobbleDir or 1) * 8, 1.05, 1.05, freeSlot, false)
        end
    end

    itemsTbl[targetIdx] = item.class
    apply_slot_item(targetSlot, item.class)

    local settleItem = get_vgui_slot_item(targetSlot) or item
    dragMgr:SpawnSettling(settleItem, curX, curY, drag and drag.ang or 0, drag and drag.sx or 1, drag and drag.sy or 1, targetSlot, true)

    return true
end

// lootboxes
local active_lootboxframe = nil

net.Receive("inv_lootbox_open", function()
    local ent = net.ReadEntity()
    local lootItems = read_loot_items()
    if not IsValid(ent) then return end

    local inv_panel = gg.OpenMainMenu(2)
    if not IsValid(inv_panel) then return end

    if IsValid(inv_panel.lootbox_frame) then
        inv_panel.lootbox_frame:Remove()
    end

    if IsValid(inv_panel.player_frame) then
        inv_panel.player_frame:Remove()
    end

    local dragMgr = gg.Inv.GetDragManager(inv_panel)

    local info = ent.Info_Lootbox or {}
    local slotsCfg = info.slots or {}
    local cols = math.max(1, tonumber(slotsCfg.x) or 1)
    local rows = math.max(1, tonumber(slotsCfg.y) or 1)

    local slotsSize = 80
    local spacing = 0
    local pad = 10
    local headerH = 30

    local gridW = (slotsSize * cols) + (spacing * (cols - 1))
    local gridH = (slotsSize * rows) + (spacing * (rows - 1))

    local frameW = gridW + pad * 2
    local frameH = headerH + gridH + pad * 2

    local title = ent.PrintName or ent:GetClass()

    local frame = vgui.Create("DFrame", inv_panel)
    frame:SetSize(frameW, frameH)
    frame:SetPos((ScrW() - frameW) / 2, (ScrH() - frameH) / 2)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MoveToFront()

    frame.LootboxEnt = ent
    frame.LootboxEntIndex = ent:EntIndex()
    frame.LootItems = lootItems

    frame.Think = function(self)
        if not IsValid(self.LootboxEnt) then
            self:Remove()
        end
    end

    frame.Paint = function(self, w, h)
        draw.SimpleText(title, "GG.6", w / 2, (headerH + pad) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    frame.Slots = {}

    local function sendLootboxTake(slotIndex, targetSlotIdx)
        if not IsValid(frame.LootboxEnt) then return end
        net.Start("inv_lootbox_take")
            net.WriteEntity(frame.LootboxEnt)
            net.WriteUInt(slotIndex, 8)
            net.WriteUInt(targetSlotIdx or 0, 8)
        net.SendToServer()
    end

    for row = 1, rows do
        for col = 1, cols do
            local slotIndex = (row - 1) * cols + col

            local slots = vgui.Create("DButton", frame)
            slots:SetSize(slotsSize, slotsSize)
            slots:SetPos(
                pad + (col - 1) * (slotsSize + spacing),
                headerH + pad + (row - 1) * (slotsSize + spacing)
            )
            slots:SetText("")

            slots.SlotIndex = slotIndex
            slots.SlotX = col
            slots.SlotY = row

            setup_slot_visuals(slots, slotsSize, dragMgr)
            if dragMgr then
                dragMgr:BindSlot("lootbox", slots)
            end

            frame.Slots[slotIndex] = slots
        end
    end

    if dragMgr then
        dragMgr:RegisterGroup("lootbox", {
            owner = frame,
            slots = frame.Slots,
            canDrag = true,
            getItem = get_vgui_slot_item,
            onClick = function(slot, item)
                if not (slot.ItemClass and IsValid(frame.LootboxEnt)) then return end

                local takeItem = item or get_vgui_slot_item(slot)
                local ok, targetIdx = gg.Inv.QuickTakeExternalItem(inv_panel, slot, takeItem)
                if not ok then return end

                frame.LootItems[slot.SlotIndex] = nil
                apply_slot_item(slot, nil)
                sendLootboxTake(slot.SlotIndex, targetIdx)
            end,
            onMove = function(fromSlot, toSlot, item, otherItem)
                if not IsValid(frame.LootboxEnt) then return false end

                frame.LootItems[fromSlot.SlotIndex] = otherItem and otherItem.class or nil
                frame.LootItems[toSlot.SlotIndex] = item.class
                apply_slot_item(fromSlot, otherItem and otherItem.class or nil)
                apply_slot_item(toSlot, item.class)

                net.Start("inv_lootbox_move")
                    net.WriteEntity(frame.LootboxEnt)
                    net.WriteUInt(fromSlot.SlotIndex, 8)
                    net.WriteUInt(toSlot.SlotIndex, 8)
                net.SendToServer()

                return true
            end,
            onDropTo = function(fromSlot, targetGroupId, targetSlot, item, curX, curY, drag)
                if not IsValid(frame.LootboxEnt) then return false end

                local ok, targetIdx = gg.Inv.AcceptExternalItem(inv_panel, item, targetGroupId, targetSlot, curX, curY, drag)
                if not ok then return false end

                frame.LootItems[fromSlot.SlotIndex] = nil
                apply_slot_item(fromSlot, nil)
                sendLootboxTake(fromSlot.SlotIndex, targetIdx)
                return true
            end,
            onDropOutside = function(fromSlot, item)
                if not (IsValid(frame.LootboxEnt) and item and item.class) then return false end
                if LocalPlayer():GetPos():DistToSqr(frame.LootboxEnt:GetPos()) > 200 * 200 then return false end

                frame.LootItems[fromSlot.SlotIndex] = nil
                apply_slot_item(fromSlot, nil)

                net.Start("inv_lootbox_drop")
                    net.WriteEntity(frame.LootboxEnt)
                    net.WriteUInt(fromSlot.SlotIndex, 8)
                net.SendToServer()

                return true
            end,
            onReceiveFromMain = function(fromSlot, targetSlot, item, curX, curY, drag)
                if not receive_from_main(dragMgr, frame.LootboxEnt, frame.Slots, frame.LootItems, targetSlot, item, curX, curY, drag, false) then
                    return false
                end

                net.Start("inv_lootbox_put")
                    net.WriteEntity(frame.LootboxEnt)
                    net.WriteUInt(targetSlot.SlotIndex, 8)
                    net.WriteString(item.class)
                net.SendToServer()

                return true
            end,
        })
    end

    apply_loot_to_frame(frame, lootItems)

    frame.OnKeyCodePressed = function(self, key)
        if key == KEY_W or key == KEY_A or key == KEY_S or key == KEY_D or key == KEY_TAB then
            self:Remove()
            if gg.CloseMainMenu then gg.CloseMainMenu() end
        end
    end

    local menu = inv_panel:GetParent():GetParent()
    if IsValid(menu) then
        menu:SetKeyboardInputEnabled(true)

        menu._baseKey = menu._baseKey or menu.OnKeyCodePressed
        menu.OnKeyCodePressed = function(self, key)
            if IsValid(frame) and (key == KEY_W or key == KEY_A or key == KEY_S or key == KEY_D or key == KEY_TAB) then
                frame:Remove()
                if gg.CloseMainMenu then gg.CloseMainMenu() end
                return
            end
            if self._baseKey then self._baseKey(self, key) end
        end
    end

    frame.OnRemove = function(self)
        if dragMgr then
            dragMgr:UnregisterGroup("lootbox", self)
        end
        if IsValid(menu) and active_lootboxframe == self then
            menu:SetKeyboardInputEnabled(false)
        end
    end

    inv_panel.lootbox_frame = frame
    active_lootboxframe = frame
end)

net.Receive("inv_lootbox_sync", function()
    local entIndex = net.ReadUInt(16)
    local isEmpty = net.ReadBool()
    local lootItems = not isEmpty and read_loot_items() or {}

    if not IsValid(active_lootboxframe) or active_lootboxframe.LootboxEntIndex != entIndex then return end

    if isEmpty then
        active_lootboxframe:Remove()
        return
    end

    active_lootboxframe.LootItems = lootItems
    apply_loot_to_frame(active_lootboxframe, lootItems)
end)

// done lootboxes

// inv player

local active_playerframe = nil

local function armor_lists_equal(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do
        local ai, bi = a[i], b[i]
        if ai.id ~= bi.id or ai.class ~= bi.class or ai.tgl ~= bi.tgl then return false end
        if math.abs((ai.dur or 0) - (bi.dur or 0)) > 0.05 then return false end

        local ac, bc = ai.col, bi.col
        if (ac and ac.r) ~= (bc and bc.r)
            or (ac and ac.g) ~= (bc and bc.g)
            or (ac and ac.b) ~= (bc and bc.b) then
            return false
        end

        if (ai.chrg ~= nil) ~= (bi.chrg ~= nil) then return false end
        if ai.chrg and bi.chrg then
            for k, v in pairs(ai.chrg) do
                if math.abs(v - (bi.chrg[k] or -1)) > 0.05 then return false end
            end
            for k in pairs(bi.chrg) do
                if ai.chrg[k] == nil then return false end
            end
        end
    end
    return true
end

net.Receive("inv_player_open", function()
    local rag = net.ReadEntity()
    local target = net.ReadEntity()
    local invItems = read_loot_items()
    local armorItems = read_armor_items()
    if not IsValid(rag) then return end

    local inv_panel = gg.OpenMainMenu(2)
    if not IsValid(inv_panel) then return end

    if IsValid(inv_panel.lootbox_frame) then
        inv_panel.lootbox_frame:Remove()
    end

    if IsValid(inv_panel.player_frame) then
        inv_panel.player_frame:Remove()
    elseif IsValid(active_playerframe) then
        active_playerframe:Remove()
    end

    local dragMgr = gg.Inv.GetDragManager(inv_panel)

    local maxSlot = 8
    for slotIndex in pairs(invItems) do
        if slotIndex > maxSlot then
            maxSlot = slotIndex
        end
    end

    local cols = 8
    local rows = math.max(1, math.ceil(maxSlot / cols))

    local slotsSize = 80
    local spacing = 0
    local pad = 10
    local headerH = 30
    local armorGap = 0

    local gridW = (slotsSize * cols) + (spacing * (cols - 1))
    local gridH = (slotsSize * rows) + (spacing * (rows - 1))

    local armorRows = #armorItems > 0 and math.ceil(#armorItems / cols) or 0
    local armorH = armorRows > 0 and (armorGap + (slotsSize * armorRows) + (spacing * (armorRows - 1))) or 0

    local frameW = gridW + pad * 2
    local frameH = headerH + gridH + armorH + pad * 2

    local targetName = IsValid(target) and target:Nick() or rag:GetNWString("PlayerName", "Unknown")
    local title = "Инвентарь - " .. targetName

    local frame = vgui.Create("DFrame", inv_panel)
    frame:SetSize(frameW, frameH)
    frame:SetPos((ScrW() - frameW) / 2, (ScrH() - frameH) / 2)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MoveToFront()

    frame.Ragdoll = rag
    frame.RagdollEntIndex = rag:EntIndex()
    frame.Target = target
    frame.InvItems = invItems
    frame.ArmorItems = armorItems

    frame.Think = function(self)
        if not IsValid(self.Ragdoll) then
            self:Remove()
        end
    end

    frame.Paint = function(self, w, h)
        draw.SimpleText(title, "GG.6", w / 2, (headerH + pad) / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    frame.Slots = {}
    frame.ArmorSlots = {}

    local function sendPlayerTake(slotIndex, itemClass, targetSlotIdx, armorID)
        if not (IsValid(frame.Ragdoll) and itemClass) then return end
        net.Start("inv_player_take")
            net.WriteEntity(frame.Ragdoll)
            net.WriteUInt(slotIndex, 8)
            net.WriteString(itemClass)
            net.WriteUInt(targetSlotIdx or 0, 8)
            net.WriteString(armorID or "")
        net.SendToServer()
    end

    local function rebuildArmorSlots()
        for i = #frame.ArmorSlots, 1, -1 do
            local s = frame.ArmorSlots[i]
            if IsValid(s) then
                s:SetMouseInputEnabled(false)
                s:SetVisible(false)
                s:Remove()
            end
            frame.ArmorSlots[i] = nil
        end

        local count = #frame.ArmorItems
        local aRows = count > 0 and math.ceil(count / cols) or 0
        local aH = aRows > 0 and (armorGap + (slotsSize * aRows) + (spacing * (aRows - 1))) or 0

        frame:SetTall(headerH + gridH + aH + pad * 2)

        for i = 1, count do
            local armorEntry = frame.ArmorItems[i]
            local armorClass = istable(armorEntry) and armorEntry.class or armorEntry

            local aRow = math.ceil(i / cols)
            local aCol = ((i - 1) % cols) + 1

            local slot = vgui.Create("DButton", frame)
            slot:SetSize(slotsSize, slotsSize)
            slot:SetPos(
                pad + (aCol - 1) * (slotsSize + spacing),
                headerH + pad + gridH + armorGap + (aRow - 1) * (slotsSize + spacing)
            )
            slot:SetText("")

            slot.SlotIndex = i
            slot.IsArmorSlot = true

            setup_slot_visuals(slot, slotsSize, dragMgr)
            apply_slot_item(slot, armorClass, istable(armorEntry) and armorEntry or nil)

            if dragMgr then
                dragMgr:BindSlot("player_armor", slot)
            end

            frame.ArmorSlots[i] = slot
        end
    end

    frame.RebuildArmorSlots = rebuildArmorSlots

    for row = 1, rows do
        for col = 1, cols do
            local slotIndex = (row - 1) * cols + col

            local slots = vgui.Create("DButton", frame)
            slots:SetSize(slotsSize, slotsSize)
            slots:SetPos(
                pad + (col - 1) * (slotsSize + spacing),
                headerH + pad + (row - 1) * (slotsSize + spacing)
            )
            slots:SetText("")

            slots.SlotIndex = slotIndex
            slots.SlotX = col
            slots.SlotY = row

            setup_slot_visuals(slots, slotsSize, dragMgr)
            if dragMgr then
                dragMgr:BindSlot("player_inv", slots)
            end

            frame.Slots[slotIndex] = slots
        end
    end

    if dragMgr then
        dragMgr:RegisterGroup("player_inv", {
            owner = frame,
            slots = frame.Slots,
            canDrag = true,
            getItem = get_vgui_slot_item,
            onClick = function(slot, item)
                if not (slot.ItemClass and IsValid(frame.Ragdoll)) then return end

                local itemClass = slot.ItemClass
                local takeItem = item or get_vgui_slot_item(slot)
                local ok, targetIdx = gg.Inv.QuickTakeExternalItem(inv_panel, slot, takeItem)
                if not ok then return end

                frame.InvItems[slot.SlotIndex] = nil
                apply_slot_item(slot, nil)
                sendPlayerTake(slot.SlotIndex, itemClass, targetIdx)
            end,
            onMove = function(fromSlot, toSlot, item, otherItem)
                if not IsValid(frame.Ragdoll) then return false end

                frame.InvItems[fromSlot.SlotIndex] = otherItem and otherItem.class or nil
                frame.InvItems[toSlot.SlotIndex] = item.class
                apply_slot_item(fromSlot, otherItem and otherItem.class or nil)
                apply_slot_item(toSlot, item.class)

                net.Start("inv_player_move")
                    net.WriteEntity(frame.Ragdoll)
                    net.WriteUInt(fromSlot.SlotIndex, 8)
                    net.WriteUInt(toSlot.SlotIndex, 8)
                net.SendToServer()

                return true
            end,
            onDropTo = function(fromSlot, targetGroupId, targetSlot, item, curX, curY, drag)
                if not IsValid(frame.Ragdoll) then return false end

                local ok, targetIdx = gg.Inv.AcceptExternalItem(inv_panel, item, targetGroupId, targetSlot, curX, curY, drag)
                if not ok then return false end

                frame.InvItems[fromSlot.SlotIndex] = nil
                apply_slot_item(fromSlot, nil)
                sendPlayerTake(fromSlot.SlotIndex, item.class, targetIdx)
                return true
            end,
            onDropOutside = function(fromSlot, item)
                if not (IsValid(frame.Ragdoll) and item and item.class) then return false end
                if LocalPlayer():GetPos():DistToSqr(frame.Ragdoll:GetPos()) > 200 * 200 then return false end

                frame.InvItems[fromSlot.SlotIndex] = nil
                apply_slot_item(fromSlot, nil)

                net.Start("inv_player_drop")
                    net.WriteEntity(frame.Ragdoll)
                    net.WriteUInt(fromSlot.SlotIndex, 8)
                    net.WriteString(item.class)
                    net.WriteString(item.armorID or "")
                net.SendToServer()

                return true
            end,
            onReceiveFromMain = function(fromSlot, targetSlot, item, curX, curY, drag)
                if not receive_from_main(dragMgr, frame.Ragdoll, frame.Slots, frame.InvItems, targetSlot, item, curX, curY, drag, true) then
                    return false
                end

                net.Start("inv_player_put")
                    net.WriteEntity(frame.Ragdoll)
                    net.WriteUInt(targetSlot.SlotIndex, 8)
                    net.WriteString(item.class)
                net.SendToServer()

                return true
            end,
        })

        dragMgr:RegisterGroup("player_armor", {
            owner = frame,
            slots = frame.ArmorSlots,
            canDrag = true,
            getItem = get_vgui_slot_item,
            onClick = function(slot, item)
                if not (slot.ItemClass and IsValid(frame.Ragdoll)) then return end

                local itemClass = slot.ItemClass
                local takeItem = item or get_vgui_slot_item(slot)
                local ok, targetIdx = gg.Inv.QuickTakeExternalItem(inv_panel, slot, takeItem)
                if not ok then return end

                table.remove(frame.ArmorItems, slot.SlotIndex)
                rebuildArmorSlots()
                sendPlayerTake(0, itemClass, targetIdx, takeItem and takeItem.armorID)
            end,
            onDropTo = function(fromSlot, targetGroupId, targetSlot, item, curX, curY, drag)
                if not IsValid(frame.Ragdoll) then return false end

                local ok, targetIdx = gg.Inv.AcceptExternalItem(inv_panel, item, targetGroupId, targetSlot, curX, curY, drag)
                if not ok then return false end

                table.remove(frame.ArmorItems, fromSlot.SlotIndex)
                rebuildArmorSlots()
                sendPlayerTake(0, item.class, targetIdx, item.armorID)
                return true
            end,
            onDropOutside = function(fromSlot, item)
                if not (IsValid(frame.Ragdoll) and item and item.class) then return false end
                if LocalPlayer():GetPos():DistToSqr(frame.Ragdoll:GetPos()) > 200 * 200 then return false end

                table.remove(frame.ArmorItems, fromSlot.SlotIndex)
                rebuildArmorSlots()

                net.Start("inv_player_drop")
                    net.WriteEntity(frame.Ragdoll)
                    net.WriteUInt(0, 8)
                    net.WriteString(item.class)
                    net.WriteString(item.armorID or "")
                net.SendToServer()

                return true
            end,
        })
    end

    apply_loot_to_frame(frame, invItems)
    rebuildArmorSlots()

    frame.OnKeyCodePressed = function(self, key)
        if key == KEY_W or key == KEY_A or key == KEY_S or key == KEY_D or key == KEY_TAB then
            self:Remove()
            if gg.CloseMainMenu then gg.CloseMainMenu() end
        end
    end

    local menu = inv_panel:GetParent():GetParent()
    if IsValid(menu) then
        menu:SetKeyboardInputEnabled(true)

        menu._baseKey = menu._baseKey or menu.OnKeyCodePressed
        menu.OnKeyCodePressed = function(self, key)
            if IsValid(frame) and (key == KEY_W or key == KEY_A or key == KEY_S or key == KEY_D or key == KEY_TAB) then
                frame:Remove()
                if gg.CloseMainMenu then gg.CloseMainMenu() end
                return
            end
            if self._baseKey then self._baseKey(self, key) end
        end
    end

    frame.OnRemove = function(self)
        if dragMgr then
            dragMgr:UnregisterGroup("player_inv", self)
            dragMgr:UnregisterGroup("player_armor", self)
        end
        if IsValid(menu) and active_playerframe == self then
            menu:SetKeyboardInputEnabled(false)
        end
    end

    inv_panel.player_frame = frame
    active_playerframe = frame
end)

net.Receive("inv_player_sync", function()
    local entIndex = net.ReadUInt(16)
    local syncedItems = read_loot_items()
    local syncedArmor = read_armor_items()

    if not IsValid(active_playerframe) or active_playerframe.RagdollEntIndex != entIndex then return end

    active_playerframe.InvItems = syncedItems
    apply_loot_to_frame(active_playerframe, syncedItems)

    if not armor_lists_equal(active_playerframe.ArmorItems or {}, syncedArmor) then
        active_playerframe.ArmorItems = syncedArmor
        active_playerframe.RebuildArmorSlots()
    end
end)
