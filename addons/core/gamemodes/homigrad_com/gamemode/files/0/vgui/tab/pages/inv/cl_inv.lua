--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/tab/pages/inv/cl_inv.lua <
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

local PANEL = {}

gg = gg or {}
gg.Inv = gg.Inv or {}
gg.Inv.WeaponSlotOrder = gg.Inv.WeaponSlotOrder or {}
gg.Inv.PendingTakeSlots = gg.Inv.PendingTakeSlots or {}

gg.Inv.WobbleConfig = {
    DETACH_DIST = 16,     -- сколько пикселей нужно потянуть, чтобы «оторвать» предмет
    CLICK_MAX_DIST = 7,   -- максимальный сдвиг, при котором нажатие считается обычным кликом
    WOBBLE_ANGLE = 16,    -- сила пошатывания по углу (градусы) при отрыве
    WOBBLE_POS = 5.5,     -- сила бокового покачивания (пиксели) при отрыве
    WOBBLE_DECAY = 6.0,   -- скорость затухания пошатывания
    WOBBLE_FREQ = 32,     -- частота колебаний при отрыве
}

local gu = Material("vgui/gradient_up", "noclamp smooth")

local color1 = Color(42, 42, 42, 255)
local color2 = Color(103, 103, 103, 255)
local color3 = Color(0, 0, 0, 255)
local color4 = Color(72, 71, 71, 255)
local color5 = Color(46, 46, 46, 100)

local armor_icons = {
    ["armband"]       = Material("gomigrad/icons/armor/armband.png", "smooth"),
    ["backpack"]      = Material("gomigrad/icons/armor/backpack.png", "smooth"),
    ["head"]          = Material("gomigrad/icons/armor/head.png", "smooth"),
    ["headset"]       = Material("gomigrad/icons/armor/headset.png", "smooth"),
    ["left_arm"]      = Material("gomigrad/icons/armor/left_arm.png", "smooth"),
    ["left_calf"]     = Material("gomigrad/icons/armor/left_calf.png", "smooth"),
    ["left_forearm"]  = Material("gomigrad/icons/armor/left_forearm.png", "smooth"),
    ["left_leg"]      = Material("gomigrad/icons/armor/left_leg.png", "smooth"),
    ["mask"]          = Material("gomigrad/icons/armor/mask.png", "smooth"),
    ["neck"]          = Material("gomigrad/icons/armor/neck.png", "smooth"),
    ["pelvis"]        = Material("gomigrad/icons/armor/pelvis.png", "smooth"),
    ["pnv"]           = Material("gomigrad/icons/armor/pnv.png", "smooth"),
    ["right_arm"]     = Material("gomigrad/icons/armor/right_arm.png", "smooth"),
    ["right_calf"]    = Material("gomigrad/icons/armor/right_calf.png", "smooth"),
    ["right_forearm"] = Material("gomigrad/icons/armor/right_forearm.png", "smooth"),
    ["right_leg"]     = Material("gomigrad/icons/armor/right_leg.png", "smooth"),
    ["torso"]         = Material("gomigrad/icons/armor/torso.png", "smooth"),
    ["updump"]        = Material("gomigrad/icons/armor/updump.png", "smooth"),
}
// armor_icon -> jmod
local slot_to_jmod = {
    ["head"]          = "head",
    ["pnv"]           = "eyes",
    ["mask"]          = "mouthnose",
    ["headset"]       = "ears",
    ["torso"]         = "chest",
    ["backpack"]      = "back",
    ["updump"]        = "waist",
    ["pelvis"]        = "pelvis",
    ["left_arm"]      = "leftshoulder",
    ["left_forearm"]  = "leftforearm",
    ["left_leg"]      = "leftthigh",
    ["left_calf"]     = "leftcalf",
    ["right_arm"]     = "rightshoulder",
    ["right_forearm"] = "rightforearm",
    ["right_leg"]     = "rightthigh",
    ["right_calf"]    = "rightcalf",
}
// jmod -> armor_icon
local jmod_to_icon = {
    ["head"]          = "head",
    ["eyes"]          = "pnv",
    ["mouthnose"]     = "mask",
    ["ears"]          = "headset",
    ["chest"]         = "torso",
    ["back"]          = "backpack",
    ["waist"]         = "updump",
    ["pelvis"]        = "pelvis",
    ["leftshoulder"]  = "left_arm",
    ["leftforearm"]   = "left_forearm",
    ["leftthigh"]     = "left_leg",
    ["leftcalf"]      = "left_calf",
    ["rightshoulder"] = "right_arm",
    ["rightforearm"]  = "right_forearm",
    ["rightthigh"]    = "right_leg",
    ["rightcalf"]     = "right_calf",
}
// jmod/cl.gui.lua
local ArmorResourceNiceNames = {
    chemicals = "Chemicals",
    power     = "Electricity",
    gas       = "Compressed Gas",
    fuel      = "Fuel",
}
local ResourceColors = {
    chemicals = Color(19, 155, 19),
    power = Color(200, 200, 0),
    gas = Color(132, 187, 187),
    fuel = Color(200, 20, 0),
}

function gg.Inv.DrawArmorBars(w, h, itemInfo, dur, chrg)
    if not itemInfo then return end

    local maxDur = math.max(itemInfo.dur or 1, 1)
    local curDur = (dur ~= nil) and dur or maxDur
    local durFrac = math.Clamp(curDur / maxDur, 0, 1)

    local dr, dg, db = 80, 220, 80
    if JMod and JMod.GoodBadColor then
        dr, dg, db = JMod.GoodBadColor(durFrac, false)
    end

    surface.SetDrawColor(0, 0, 0, 140)
    surface.DrawRect(6, 4, w - 12, 3)
    surface.SetDrawColor(dr, dg, db, 220)
    surface.DrawRect(6, 4, (w - 12) * durFrac, 3)

    if istable(itemInfo.chrg) and istable(chrg) then
        local idx = 0
        for res, maxAmt in pairs(itemInfo.chrg) do
            local barCol = ResourceColors[res] or color_white
            local frac = math.Clamp((chrg[res] or 0) / math.max(maxAmt, 1), 0, 1)
            local barY = 9 + idx * 4
            surface.SetDrawColor(0, 0, 0, 140)
            surface.DrawRect(6, barY, w - 12, 3)
            surface.SetDrawColor(barCol.r, barCol.g, barCol.b, 220)
            surface.DrawRect(6, barY, (w - 12) * frac, 3)
            idx = idx + 1
        end
    end
end

local armorByEntCache = nil
local armorByEntCacheCount = 0

function gg.Inv.GetArmorInfo(itemClass)
    if not itemClass or itemClass == "" then return nil, nil end

    if JMod and JMod.ArmorTable then
        if JMod.ArmorTable[itemClass] then
            return itemClass, JMod.ArmorTable[itemClass]
        end

        local curCount = table.Count(JMod.ArmorTable)
        if (not armorByEntCache or armorByEntCacheCount ~= curCount) and curCount > 0 then
            armorByEntCache = {}
            armorByEntCacheCount = curCount
            for armorName, info in pairs(JMod.ArmorTable) do
                if info and info.ent then
                    armorByEntCache[info.ent] = { name = armorName, info = info }
                end
            end
        end

        if armorByEntCache and armorByEntCache[itemClass] then
            return armorByEntCache[itemClass].name, armorByEntCache[itemClass].info
        end
    end

    local sent = scripted_ents.Get(itemClass)
    if sent then
        if sent.ArmorName and JMod and JMod.ArmorTable and JMod.ArmorTable[sent.ArmorName] then
            return sent.ArmorName, JMod.ArmorTable[sent.ArmorName]
        end

        if sent.ArmorName or string.StartWith(itemClass, "ent_jack_gmod_ezarmor") then
            return sent.ArmorName or sent.PrintName or itemClass, {
                ent = itemClass,
                mdl = sent.Model,
                mat = sent.Material,
                clr = sent.ModelColor,
            }
        end
    end

    return nil, nil
end

function gg.Inv.CreateArmorModelPanel(parent, size)
    size = (size and size > 0) and size or (IsValid(parent) and parent:GetWide() > 0 and parent:GetWide()) or 80

    local mdlPanel = vgui.Create("DModelPanel", parent)
    mdlPanel:SetPos(4, 4)
    mdlPanel:SetSize(size - 8, size - 18)
    mdlPanel:SetMouseInputEnabled(false)
    mdlPanel:SetVisible(false)
    function mdlPanel:LayoutEntity(e) end
    return mdlPanel
end

function gg.Inv.ApplyArmorVisual(mdlPanel, itemInfo, col)
    if not (IsValid(mdlPanel) and itemInfo and isstring(itemInfo.mdl) and itemInfo.mdl ~= "") then
        if IsValid(mdlPanel) then
            mdlPanel:SetVisible(false)
        end
        return nil
    end

    local mdl = string.Replace(itemInfo.mdl, "\\", "/")
    if not file.Exists(mdl, "GAME") and not util.IsValidModel(mdl) then
        mdlPanel:SetVisible(false)
        return nil
    end

    util.PrecacheModel(mdl)

    local c = col or itemInfo.clr
    mdlPanel:SetModel(mdl)
    mdlPanel:SetColor(c and Color(c.r or 255, c.g or 255, c.b or 255) or color_white)

    local mdlEnt = mdlPanel:GetEntity()
    if not IsValid(mdlEnt) then
        mdlPanel:SetVisible(false)
        return nil
    end

    mdlPanel:SetVisible(true)
    mdlEnt:SetMaterial(itemInfo.mat or "")

    local bMin, bMax = mdlEnt:GetRenderBounds()
    local diff = bMax - bMin
    local size = math.max(math.abs(diff.x), math.abs(diff.y), math.abs(diff.z))
    if size <= 0 then size = 20 end
    local center = (bMin + bMax) * 0.5

    mdlPanel:SetFOV(45)
    mdlPanel:SetCamPos(center + Vector(size * 0.9, size * 0.9, size * 0.45))
    mdlPanel:SetLookAt(center)

    return mdlEnt
end

function gg.Inv.EnsureArmorIcon(parent, itemInfo, col, size)
    if not IsValid(parent) then return nil end

    if not (itemInfo and isstring(itemInfo.mdl) and itemInfo.mdl ~= "") then
        if IsValid(parent.ModelPanel) then
            parent.ModelPanel:SetVisible(false)
        end
        return nil
    end

    if not IsValid(parent.ModelPanel) then
        parent.ModelPanel = gg.Inv.CreateArmorModelPanel(parent, size)
    end

    local mdlPanel = parent.ModelPanel
    local c = col or itemInfo.clr
    local key = itemInfo.mdl
        .. "|" .. (itemInfo.mat or "")
        .. "|" .. (c and ((c.r or 255) .. "_" .. (c.g or 255) .. "_" .. (c.b or 255)) or "255_255_255")

    if not IsValid(mdlPanel:GetEntity()) or mdlPanel._ArmorVisualKey ~= key then
        local ent = gg.Inv.ApplyArmorVisual(mdlPanel, itemInfo, col)
        mdlPanel._ArmorVisualKey = IsValid(ent) and key or nil
    end

    return mdlPanel
end

local hoverBgColor = Color(color1.r, color1.g, color1.b, 255)

function gg.Inv.DrawSlotBase(panel, w, h, itemClass)
    local dt = math.Clamp(FrameTime(), 0.001, 0.05)
    local target = panel:IsHovered() and 1 or 0
    panel.HoverFrac = Lerp(1 - math.exp(-18 * dt), panel.HoverFrac or 0, target)

    local bgCol = color1
    if panel.HoverFrac >= 0.995 then
        bgCol = color4
    elseif panel.HoverFrac > 0.005 then
        local f = panel.HoverFrac
        hoverBgColor.r = Lerp(f, color1.r, color4.r)
        hoverBgColor.g = Lerp(f, color1.g, color4.g)
        hoverBgColor.b = Lerp(f, color1.b, color4.b)
        bgCol = hoverBgColor
    end

    draw.RoundedBox(8, 0, 0, w - 1, h - 1, color2)
    draw.RoundedBox(8, 1, 1, w - 1, h - 1, color3)
    draw.RoundedBox(8, 1, 1, w - 2, h - 2, bgCol)

    if not itemClass then return end

    local itemColor = gg.AutoItemColors(itemClass)

    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilReferenceValue(1)

    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)

    render.OverrideColorWriteEnable(true, false)
    draw.DrawRoundedMask(8, 1, 1, w - 2, h - 2)
    render.OverrideColorWriteEnable(false, false)

    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)

    surface.SetMaterial(gu)
    surface.SetDrawColor(itemColor)
    surface.DrawTexturedRect(1, 1, w - 2, h - 2)

    render.SetStencilEnable(false)
    render.ClearStencil()
end

function gg.Inv.CalcWobble(drag, scx, scy, mx, my, dt)
    local cfg = gg.Inv.WobbleConfig

    if drag.mode == "pulling" then
        local dx = mx - drag.pressX
        local dy = my - drag.pressY
        local dist = math.sqrt(dx * dx + dy * dy)
        drag.pullDist = dist

        local pullFrac = math.Clamp(dist / cfg.DETACH_DIST, 0, 1)
        local tremor = (pullFrac > 0.45) and (math.sin(CurTime() * 72) * 1.5 * pullFrac) or 0

        drag.x = scx + dx * 0.35 + tremor
        drag.y = scy + dy * 0.35
        drag.ang = math.Clamp(dx * 0.45, -8, 8)
        drag.sx = 1 + math.abs(dx / cfg.DETACH_DIST) * 0.07 - pullFrac * 0.03
        drag.sy = 1 + math.abs(dy / cfg.DETACH_DIST) * 0.07 - pullFrac * 0.03
        drag.renderX = drag.x
        drag.renderY = drag.y

        if dist >= cfg.DETACH_DIST then
            drag.mode = "dragging"
            drag.detachTime = CurTime()
            drag.wobbleDir = (dx ~= 0) and (dx > 0 and 1 or -1) or (math.random(0, 1) == 1 and 1 or -1)
            drag.scale = 1.0
            drag.scaleVel = 2.8
            drag.vx = dx * 8
            drag.vy = dy * 8
            local snd = gg.AutoItemSound(drag.item and drag.item.class, "drag")
            if snd then surface.PlaySound(snd) end
            return true
        end
    elseif drag.mode == "dragging" then
        local tx = mx - drag.grabOffX * 0.4
        local ty = my - drag.grabOffY * 0.4

        local follow = 1 - math.exp(-26 * dt)
        local prevX, prevY = drag.x, drag.y
        drag.x = Lerp(follow, drag.x, tx)
        drag.y = Lerp(follow, drag.y, ty)

        local instVx = (drag.x - prevX) / dt
        local instVy = (drag.y - prevY) / dt
        local velSmooth = 1 - math.exp(-16 * dt)
        drag.vx = Lerp(velSmooth, drag.vx, instVx)
        drag.vy = Lerp(velSmooth, drag.vy, instVy)

        local targetScale = 1.08
        local force = (targetScale - drag.scale) * 260 - drag.scaleVel * 18
        drag.scaleVel = drag.scaleVel + force * dt
        drag.scale = math.Clamp(drag.scale + drag.scaleVel * dt, 0.78, 1.32)

        local elapsed = CurTime() - drag.detachTime
        local wobbleDecay = math.exp(-elapsed * cfg.WOBBLE_DECAY)
        local wobbleAng = math.sin(elapsed * cfg.WOBBLE_FREQ) * cfg.WOBBLE_ANGLE * wobbleDecay * drag.wobbleDir
        local wobbleOffX = math.sin(elapsed * (cfg.WOBBLE_FREQ - 5)) * cfg.WOBBLE_POS * wobbleDecay * drag.wobbleDir
        local wobbleOffY = math.cos(elapsed * (cfg.WOBBLE_FREQ - 9)) * (cfg.WOBBLE_POS * 0.55) * wobbleDecay
        local wobbleSquash = math.sin(elapsed * (cfg.WOBBLE_FREQ - 2)) * 0.06 * wobbleDecay

        local swayAng = math.Clamp(drag.vx * 0.022, -14, 14)
        drag.ang = swayAng + wobbleAng
        drag.sx = drag.scale + wobbleSquash
        drag.sy = drag.scale - wobbleSquash
        drag.renderX = drag.x + wobbleOffX
        drag.renderY = drag.y + wobbleOffY
    end

    return false
end

function gg.Inv.GetDragManager(parent)
    if not IsValid(parent) then return nil end
    if parent.DragManager and IsValid(parent.DragManager.Overlay) then
        return parent.DragManager
    end

    local mgr = {
        Parent = parent,
        Groups = {},
        GroupOrder = {},
        Drag = nil,
        Settling = {},
        HoveredGroupId = nil,
        HoveredSlot = nil,
        ArmorPanels = {},
    }

    local overlay = vgui.Create("DPanel", parent)
    overlay:SetPos(0, 0)
    overlay:SetSize(parent:GetWide() > 0 and parent:GetWide() or ScrW(), parent:GetTall() > 0 and parent:GetTall() or ScrH())
    overlay:SetMouseInputEnabled(false)
    overlay:SetKeyboardInputEnabled(false)
    overlay:SetZPos(32767)
    mgr.Overlay = overlay

    local dragFakePanel = {
        HoverFrac = 1,
        IsHovered = function() return true end
    }

    function mgr:GetSlotCenter(slot)
        if not (IsValid(slot) and IsValid(self.Overlay)) then return 0, 0 end
        local sx, sy = slot:LocalToScreen(slot:GetWide() * 0.5, slot:GetTall() * 0.5)
        return self.Overlay:ScreenToLocal(sx, sy)
    end

    function mgr:FindSlotAt(mx, my)
        local pad = 4
        for gIdx = #self.GroupOrder, 1, -1 do
            local groupId = self.GroupOrder[gIdx]
            local group = self.Groups[groupId]
            if not group then continue end

            for _, slot in pairs(group.slots) do
                if not (IsValid(slot) and slot:IsVisible()) then continue end

                local sx, sy = slot:LocalToScreen(0, 0)
                local lx, ly = self.Overlay:ScreenToLocal(sx, sy)
                local sw, sh = slot:GetSize()

                if mx >= lx - pad and mx <= lx + sw + pad and my >= ly - pad and my <= ly + sh + pad then
                    return groupId, slot
                end
            end
        end
        return nil, nil
    end

    function mgr:IsSlotHidden(slot)
        if not IsValid(slot) then return false end

        local d = self.Drag
        if d and d.sourceSlot == slot then
            if d.mode == "dragging" or d.pullDist > 2 then
                return true
            end
        end

        for i = 1, #self.Settling do
            if self.Settling[i].destSlot == slot then
                return true
            end
        end

        return false
    end

    function mgr:ClearSettlingForSlot(slot)
        for i = #self.Settling, 1, -1 do
            if self.Settling[i].destSlot == slot then
                table.remove(self.Settling, i)
            end
        end
    end

    function mgr:SpawnSettling(item, startX, startY, startAng, startSX, startSY, destSlot, playSound, opts)
        if not (item and item.class and IsValid(destSlot)) then return end
        self:ClearSettlingForSlot(destSlot)

        if IsValid(self.Overlay) then
            self.Overlay:MoveToFront()
        end

        opts = istable(opts) and opts or nil
        local isArc = opts and opts.isArc or false
        local tx, ty = self:GetSlotCenter(destSlot)
        local dist = math.sqrt((tx - startX) ^ 2 + (ty - startY) ^ 2)

        table.insert(self.Settling, {
            phase = "flying",
            isArc = isArc,
            destSlot = destSlot,
            hoverProxy = {
                HoverFrac = 1,
                IsHovered = function()
                    return IsValid(destSlot) and destSlot:IsHovered()
                end
            },
            item = item,
            slotSize = (opts and opts.slotSize) or (destSlot:GetWide() > 0 and destSlot:GetWide() or 80),
            startX = startX,
            startY = startY,
            x = startX,
            y = startY,
            ang = startAng or 0,
            sx = startSX or 1,
            sy = startSY or 1,
            startTime = CurTime(),
            duration = isArc and math.Clamp(dist / 1500, 0.22, 0.36) or 0.35,
            arcHeight = isArc and math.Clamp(dist * 0.16, 20, 75) or 0,
            wobbleDir = (tx >= startX) and 1 or -1,
            stickTime = 0,
            flashAlpha = 0,
            playSound = playSound,
        })
    end

    function mgr:CancelDrag()
        local d = self.Drag
        if not d then return end
        if IsValid(d.sourceSlot) then
            d.sourceSlot:MouseCapture(false)
        end
        self.Drag = nil
        self.HoveredGroupId = nil
        self.HoveredSlot = nil
    end

    function mgr:RegisterGroup(groupId, cfg)
        self.Groups[groupId] = cfg
        table.RemoveByValue(self.GroupOrder, groupId)
        table.insert(self.GroupOrder, groupId)

        if IsValid(self.Overlay) then
            self.Overlay:MoveToFront()
        end
    end

    function mgr:UnregisterGroup(groupId, owner)
        local group = self.Groups[groupId]
        if not group then return end
        if owner and group.owner and group.owner ~= owner then return end

        if self.Drag and self.Drag.sourceGroupId == groupId then
            self:CancelDrag()
        end

        for i = #self.Settling, 1, -1 do
            local dest = self.Settling[i].destSlot
            if not IsValid(dest) or dest._DragGroupId == groupId then
                table.remove(self.Settling, i)
            end
        end

        self.Groups[groupId] = nil
        table.RemoveByValue(self.GroupOrder, groupId)
    end

    local function getOrCreateArmorPanel(item)
        local key = item.class
        local pnl = mgr.ArmorPanels[key]
        if not IsValid(pnl) then
            pnl = gg.Inv.CreateArmorModelPanel(overlay, 80)
            pnl:SetPaintedManually(true)
            mgr.ArmorPanels[key] = pnl
        end

        local col = item.armorCol or item.armorColor
        if not IsValid(pnl:GetEntity()) then
            gg.Inv.ApplyArmorVisual(pnl, item.armorInfo, col)
        else
            local c = col or (item.armorInfo and item.armorInfo.clr)
            pnl:SetColor(c and Color(c.r or 255, c.g or 255, c.b or 255) or color_white)
        end

        return pnl
    end

    local function drawFloatingItem(item, slotSize, cx, cy, ang, sx, sy, shadowAlpha, flashAlpha, bgPanel)
        -- ...
        if not (item and item.class) then return end
        slotSize = slotSize or 80

        local oldClip = DisableClipping(true)

        local m = Matrix()
        m:Translate(Vector(cx, cy, 0))
        m:Rotate(Angle(0, ang, 0))
        m:Scale(Vector(sx, sy, 1))
        m:Translate(Vector(-slotSize * 0.5, -slotSize * 0.5, 0))

        cam.PushModelMatrix(m, true)
            if shadowAlpha and shadowAlpha > 1 then
                draw.RoundedBox(8, 3, 7, slotSize - 2, slotSize - 2, Color(0, 0, 0, math.floor(shadowAlpha)))
            end

            gg.Inv.DrawSlotBase(bgPanel or dragFakePanel, slotSize, slotSize, item.class)

            if flashAlpha and flashAlpha >= 1 then
                draw.RoundedBox(8, 1, 1, slotSize - 2, slotSize - 2, Color(255, 255, 255, math.floor(flashAlpha)))
            end
        cam.PopModelMatrix()

        if item.isArmor and item.armorInfo then
            local armorPnl = getOrCreateArmorPanel(item)
            if IsValid(armorPnl) and armorPnl:IsVisible() then
                local drawW = math.max(1, (slotSize - 8) * sx)
                local drawH = math.max(1, (slotSize - 18) * sy)
                armorPnl:SetPos(cx - slotSize * 0.5 * sx + 4 * sx, cy - slotSize * 0.5 * sy + 4 * sy)
                armorPnl:SetSize(drawW, drawH)
                DisableClipping(false)
                armorPnl:PaintManual()
                DisableClipping(true)
            end
        elseif item.wep and IsValid(item.wep) then
            local drawW = slotSize * sx
            local drawH = slotSize * sy
            local scrX, scrY = overlay:LocalToScreen(cx - drawW * 0.5, cy - drawH * 0.5 - 15 * sy)

            if NDrawWeaponSelection then
                NDrawWeaponSelection(item.wep, scrX, scrY, drawW, drawH, 255)
            elseif DrawWeaponSelection then
                DrawWeaponSelection(item.wep, scrX, scrY, drawW, drawH, 255)
            elseif item.wep.DrawWeaponSelection then
                item.wep:DrawWeaponSelection(scrX, scrY, drawW, drawH, 255)
            end
        end

        if (item.isArmor and item.armorInfo) or (item.name and item.name ~= "") then
            cam.PushModelMatrix(m, true)
                if item.isArmor and item.armorInfo then
                    gg.Inv.DrawArmorBars(slotSize, slotSize, item.armorInfo, item.armorDur, item.armorChrg)
                end
                if item.name and item.name ~= "" then
                    draw.SimpleText(item.name, "GG.6", slotSize / 2, slotSize - 5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
                end
            cam.PopModelMatrix()
        end

        DisableClipping(oldClip)
    end

    function mgr:FinishDrag()
        local d = self.Drag
        if not d then return end

        self.Drag = nil
        self.HoveredGroupId = nil
        self.HoveredSlot = nil

        if IsValid(d.sourceSlot) then
            d.sourceSlot:MouseCapture(false)
        end

        local sourceGroup = self.Groups[d.sourceGroupId]
        if not (sourceGroup and IsValid(d.sourceSlot)) then return end

        local mx, my = self.Overlay:ScreenToLocal(gui.MousePos())
        local targetGroupId, targetSlot = self:FindSlotAt(mx, my)

        if d.mode == "pulling" then
            if d.pullDist <= gg.Inv.WobbleConfig.CLICK_MAX_DIST and targetSlot == d.sourceSlot then
                if sourceGroup.onClick then
                    sourceGroup.onClick(d.sourceSlot, d.item)
                end
            elseif d.pullDist > 2 then
                self:SpawnSettling(d.item, d.x, d.y, d.ang, d.sx, d.sy, d.sourceSlot, false)
            end
            return
        end

        local curX = d.renderX or d.x
        local curY = d.renderY or d.y

        if targetSlot and targetGroupId == d.sourceGroupId and targetSlot ~= d.sourceSlot then
            local otherItem = sourceGroup.getItem and sourceGroup.getItem(targetSlot) or nil
            local handled = true

            if sourceGroup.onMove then
                handled = sourceGroup.onMove(d.sourceSlot, targetSlot, d.item, otherItem, d)
                if handled == nil then handled = true end
            end

            if handled then
                if otherItem and otherItem.class then
                    local ox, oy = self:GetSlotCenter(targetSlot)
                    self:SpawnSettling(otherItem, ox, oy, -d.wobbleDir * 8, 1.05, 1.05, d.sourceSlot, false)
                end
                self:SpawnSettling(d.item, curX, curY, d.ang, d.sx, d.sy, targetSlot, true)
                return
            end
        elseif targetSlot and targetGroupId and targetGroupId ~= d.sourceGroupId then
            if sourceGroup.onDropTo then
                local handled = sourceGroup.onDropTo(d.sourceSlot, targetGroupId, targetSlot, d.item, curX, curY, d)
                if handled then
                    return
                end
            end
        elseif not targetSlot and sourceGroup.onDropOutside then
            local handled = sourceGroup.onDropOutside(d.sourceSlot, d.item, curX, curY, d)
            if handled then
                return
            end
        end

        self:SpawnSettling(d.item, curX, curY, d.ang, d.sx, d.sy, d.sourceSlot, true)
    end

    function mgr:BindSlot(groupId, slot)
        if not IsValid(slot) then return end
        slot._DragGroupId = groupId

        slot.OnMousePressed = function(s, code)
            if code ~= MOUSE_LEFT then return end

            local group = self.Groups[groupId]
            if not group or group.canDrag == false or not group.getItem then return end

            local item = group.getItem(s)
            if not (item and item.class) then return end

            if IsValid(self.Overlay) then
                self.Overlay:MoveToFront()
            end

            self:ClearSettlingForSlot(s)
            s:MouseCapture(true)

            local mx, my = self.Overlay:ScreenToLocal(gui.MousePos())
            local cx, cy = self:GetSlotCenter(s)

            self.Drag = {
                mode = "pulling",
                sourceGroupId = groupId,
                sourceSlot = s,
                item = item,
                slotSize = s:GetWide() > 0 and s:GetWide() or 80,
                pressX = mx,
                pressY = my,
                grabOffX = mx - cx,
                grabOffY = my - cy,
                x = cx,
                y = cy,
                renderX = cx,
                renderY = cy,
                vx = 0,
                vy = 0,
                ang = 0,
                sx = 1,
                sy = 1,
                scale = 1,
                scaleVel = 0,
                detachTime = 0,
                wobbleDir = 1,
                pullDist = 0,
            }
        end

        slot.OnMouseReleased = function(s, code)
            if code ~= MOUSE_LEFT then return end
            if self.Drag and self.Drag.sourceSlot == s then
                self:FinishDrag()
            end
        end

        slot.DoClick = function() end
    end

    overlay.Think = function(self)
        local pw, ph = parent:GetSize()
        if pw > 0 and ph > 0 and (self:GetWide() ~= pw or self:GetTall() ~= ph) then
            self:SetSize(pw, ph)
        end

        local dt = math.Clamp(FrameTime(), 0.001, 0.05)
        local d = mgr.Drag

        if d then
            local group = mgr.Groups[d.sourceGroupId]
            local curItem = (group and IsValid(d.sourceSlot) and group.getItem) and group.getItem(d.sourceSlot) or nil

            if not (group and IsValid(d.sourceSlot) and curItem and curItem.class == d.item.class) then
                mgr:CancelDrag()
            elseif not input.IsMouseDown(MOUSE_LEFT) then
                mgr:FinishDrag()
            else
                local mx, my = self:ScreenToLocal(gui.MousePos())
                local scx, scy = mgr:GetSlotCenter(d.sourceSlot)

                gg.Inv.CalcWobble(d, scx, scy, mx, my, dt)

                if d.mode == "dragging" then
                    mgr.HoveredGroupId, mgr.HoveredSlot = mgr:FindSlotAt(mx, my)
                else
                    mgr.HoveredGroupId, mgr.HoveredSlot = nil, nil
                end
            end
        else
            mgr.HoveredGroupId = nil
            mgr.HoveredSlot = nil
        end

        for i = #mgr.Settling, 1, -1 do
            local sItem = mgr.Settling[i]
            local destSlot = sItem.destSlot

            if not IsValid(destSlot) then
                table.remove(mgr.Settling, i)
                continue
            end

            local tx, ty = mgr:GetSlotCenter(destSlot)

            if sItem.phase == "flying" then
                if sItem.isArc then
                    local p = math.Clamp((CurTime() - sItem.startTime) / math.max(sItem.duration, 0.01), 0, 1)
                    local ease = 1 - (1 - p) ^ 3
                    local arcWave = math.sin(p * math.pi)

                    sItem.x = Lerp(ease, sItem.startX, tx)
                    sItem.y = Lerp(ease, sItem.startY, ty) - arcWave * sItem.arcHeight

                    local dir = math.Clamp((tx - sItem.startX) / 220, -1, 1)
                    if math.abs(dir) < 0.2 then
                        dir = (sItem.wobbleDir or 1) * 0.35
                    end
                    sItem.ang = dir * 16 * arcWave

                    local pop = 1 + 0.14 * arcWave
                    sItem.sx = pop
                    sItem.sy = pop

                    if p >= 1 then
                        sItem.x = tx
                        sItem.y = ty
                        sItem.ang = 0
                        sItem.sx = 1
                        sItem.sy = 1
                        sItem.phase = "sticking"
                        sItem.stickTime = CurTime()
                        if sItem.playSound then
                            local snd = gg.AutoItemSound(sItem.item and sItem.item.class, "put")
                            if snd then surface.PlaySound(snd) end
                        end
                    end
                else
                    local dist = math.sqrt((tx - sItem.x) ^ 2 + (ty - sItem.y) ^ 2)
                    local speed = (dist < 35) and 34 or 22
                    local f = 1 - math.exp(-speed * dt)

                    sItem.x = Lerp(f, sItem.x, tx)
                    sItem.y = Lerp(f, sItem.y, ty)
                    sItem.ang = Lerp(f, sItem.ang, 0)
                    sItem.sx = Lerp(f, sItem.sx, 1)
                    sItem.sy = Lerp(f, sItem.sy, 1)

                    if dist < 1.8 or (CurTime() - sItem.startTime) > 0.35 then
                        sItem.x = tx
                        sItem.y = ty
                        sItem.ang = 0
                        sItem.phase = "sticking"
                        sItem.stickTime = CurTime()
                        if sItem.playSound then
                            local snd = gg.AutoItemSound(sItem.item and sItem.item.class, "put")
                            if snd then surface.PlaySound(snd) end
                        end
                    end
                end
            elseif sItem.phase == "sticking" then
                sItem.x = tx
                sItem.y = ty

                local t = CurTime() - sItem.stickTime
                local damp = math.exp(-t * 14)
                local wave = math.cos(t * 32)

                sItem.sx = 1 + 0.13 * damp * wave
                sItem.sy = 1 - 0.12 * damp * wave
                sItem.flashAlpha = (math.max(0, 1 - t / 0.28) ^ 2) * 20

                if t >= 0.28 then
                    if sItem.hoverProxy then
                        destSlot.HoverFrac = sItem.hoverProxy.HoverFrac
                    end
                    table.remove(mgr.Settling, i)
                end
            end
        end
    end

    overlay.Paint = function(self, w, h)
        for i = 1, #mgr.Settling do
            local sItem = mgr.Settling[i]
            local shadowA = (sItem.phase == "flying") and 70 or 0
            drawFloatingItem(sItem.item, sItem.slotSize, sItem.x, sItem.y, sItem.ang, sItem.sx, sItem.sy, shadowA, sItem.flashAlpha, sItem.hoverProxy)
        end

        local d = mgr.Drag
        if d and (d.mode == "dragging" or d.pullDist > 2) then
            local shadowA = (d.mode == "dragging") and 115 or (40 * math.Clamp(d.pullDist / gg.Inv.WobbleConfig.DETACH_DIST, 0, 1))
            drawFloatingItem(d.item, d.slotSize, d.renderX or d.x, d.renderY or d.y, d.ang, d.sx, d.sy, shadowA, 0)
        end
    end

    overlay.OnRemove = function()
        for _, pnl in pairs(mgr.ArmorPanels) do
            if IsValid(pnl) then pnl:Remove() end
        end
        mgr.ArmorPanels = {}
    end

    parent.DragManager = mgr
    return mgr
end

function gg.Inv.SendOwnSlotOrder()
    local list = {}
    for slotIdx, cls in pairs(gg.Inv.WeaponSlotOrder) do
        if isnumber(slotIdx) and slotIdx >= 1 and slotIdx <= 8 and isstring(cls) and cls ~= "" then
            list[#list + 1] = { slot = slotIdx, class = cls }
        end
    end

    net.Start("inv_own_move")
        net.WriteUInt(#list, 8)
        for _, entry in ipairs(list) do
            net.WriteUInt(entry.slot, 8)
            net.WriteString(entry.class)
        end
    net.SendToServer()
end

net.Receive("inv_own_sync", function()
    local count = net.ReadUInt(8)
    local newOrder = {}

    for _ = 1, count do
        local slotIdx = net.ReadUInt(8)
        local cls = net.ReadString()
        if slotIdx >= 1 and cls ~= "" then
            newOrder[slotIdx] = cls
        end
    end

    gg.Inv.WeaponSlotOrder = newOrder
end)

function gg.Inv.AcceptExternalItem(parent, item, targetGroupId, targetSlot, startX, startY, drag)
    if not (IsValid(parent) and item and item.class and IsValid(targetSlot)) then return false, 0 end

    local mgr = gg.Inv.GetDragManager(parent)
    if not mgr then return false, 0 end

    if item.isArmor then
        if targetGroupId ~= "main_inv" and targetGroupId ~= "armor" then
            return false, 0
        end

        local visualDest = targetSlot
        if targetGroupId ~= "armor" and item.armorInfo and istable(item.armorInfo.slots) and istable(parent.ArmorSlots) then
            for _, aSlot in ipairs(parent.ArmorSlots) do
                if IsValid(aSlot) and item.armorInfo.slots[aSlot.JModSlot] then
                    visualDest = aSlot
                    break
                end
            end
        end

        mgr:SpawnSettling(item, startX, startY, drag.ang, drag.sx, drag.sy, visualDest, true)
        return true, 0
    end

    if targetGroupId ~= "main_inv" then return false, 0 end

    local ply = LocalPlayer()
    if IsValid(ply) and ply:HasWeapon(item.class) then
        return false, 0
    end

    local targetIdx = targetSlot.SlotIdx
    local wepSlots = parent.WepSlots
    if not (targetIdx and istable(wepSlots) and IsValid(wepSlots[targetIdx])) then
        return false, 0
    end

    local order = gg.Inv.WeaponSlotOrder
    local existingClass = order[targetIdx]

    if existingClass and existingClass ~= item.class then
        local freeIdx = nil
        for i = 1, #wepSlots do
            if i ~= targetIdx and not order[i] then
                freeIdx = i
                break
            end
        end

        if not freeIdx then
            return false, 0
        end

        local oldSlot = wepSlots[targetIdx]
        local freeSlot = wepSlots[freeIdx]
        local oldItem = (IsValid(oldSlot) and IsValid(oldSlot.Wep)) and {
            class = oldSlot.WepClass,
            name = oldSlot.WepName,
            wep = oldSlot.Wep,
            isArmor = false,
        } or nil

        order[freeIdx] = existingClass
        order[targetIdx] = nil

        if parent.RefreshWeapons then
            parent.RefreshWeapons()
        end
        gg.Inv.SendOwnSlotOrder()

        if oldItem and IsValid(freeSlot) then
            local ox, oy = mgr:GetSlotCenter(oldSlot)
            mgr:SpawnSettling(oldItem, ox, oy, -drag.wobbleDir * 8, 1.05, 1.05, freeSlot, false)
        end
    end

    gg.Inv.PendingTakeSlots[item.class] = {
        idx = targetIdx,
        time = CurTime(),
    }

    mgr:SpawnSettling(item, startX, startY, drag.ang, drag.sx, drag.sy, targetSlot, true)
    return true, targetIdx
end

function gg.Inv.QuickTakeExternalItem(parent, fromSlot, item)
    if not (IsValid(parent) and IsValid(fromSlot) and item and item.class) then return false, 0 end

    local mgr = gg.Inv.GetDragManager(parent)
    if not mgr then return false, 0 end

    local startX, startY = mgr:GetSlotCenter(fromSlot)
    local cardSize = fromSlot:GetWide() > 0 and fromSlot:GetWide() or 80

    if item.isArmor then
        local visualDest = nil
        if item.armorInfo and istable(item.armorInfo.slots) and istable(parent.ArmorSlots) then
            for _, aSlot in ipairs(parent.ArmorSlots) do
                if IsValid(aSlot) and item.armorInfo.slots[aSlot.JModSlot] then
                    visualDest = aSlot
                    break
                end
            end
        end

        if not IsValid(visualDest) and IsValid(parent.PlayerModel) then
            visualDest = parent.PlayerModel
        end

        if IsValid(visualDest) then
            local snd = gg.AutoItemSound(item.class, "drag")
            if snd then surface.PlaySound(snd) end
            mgr:SpawnSettling(item, startX, startY, 0, 1, 1, visualDest, true, {
                isArc = true,
                slotSize = cardSize,
            })
        end

        return true, 0
    end

    local ply = LocalPlayer()
    if IsValid(ply) and ply:HasWeapon(item.class) then
        return false, 0
    end

    local wepSlots = parent.WepSlots
    if not istable(wepSlots) then return false, 0 end

    local order = gg.Inv.WeaponSlotOrder
    local now = CurTime()
    local reserved = {}

    for cls, p in pairs(gg.Inv.PendingTakeSlots) do
        if now - p.time > 2 then
            gg.Inv.PendingTakeSlots[cls] = nil
        elseif p.idx then
            reserved[p.idx] = cls
        end
    end

    if gg.Inv.PendingTakeSlots[item.class] then
        return false, 0
    end

    local freeIdx = nil
    for i = 1, #wepSlots do
        if IsValid(wepSlots[i]) and not order[i] and not reserved[i] then
            freeIdx = i
            break
        end
    end

    if not freeIdx then
        return false, 0
    end

    local destSlot = wepSlots[freeIdx]
    gg.Inv.PendingTakeSlots[item.class] = {
        idx = freeIdx,
        time = now,
    }

    local snd = gg.AutoItemSound(item.class, "drag")
    if snd then surface.PlaySound(snd) end
    mgr:SpawnSettling(item, startX, startY, 0, 1, 1, destSlot, true, {
        isArc = true,
        slotSize = cardSize,
    })

    return true, freeIdx
end

local function GetArmorInSlot(ply, slotName)
    if not (JMod and JMod.GetItemInSlot and IsValid(ply)) then return nil, nil, nil end
    local armorTbl = ply.EZarmor or JMod.DEFAULT_ARMOR
    if not armorTbl then return nil, nil, nil end

    local jmodSlot = slot_to_jmod[slotName] or slotName
    return JMod.GetItemInSlot(armorTbl, jmodSlot)
end

local function GetSlotBgIcon(slotName)
    if armor_icons[slotName] then return armor_icons[slotName] end
    local mapped = jmod_to_icon[slotName]
    return mapped and armor_icons[mapped] or nil
end
// done

local wep_blacklist = {
    ["wep_jack_gmod_hands"] = true,
["weapon_hands"] = true,
    ["weapon_physgun"] = true,
    ["gmod_tool"] = true,
}

local function main_inv(parent)
    local ply = LocalPlayer()

    local w, h = ScrW(), ScrH()
    -- slots main
    local bottomContainer = vgui.Create("DPanel", parent)
    bottomContainer:Dock(BOTTOM)
    bottomContainer:SetTall(80)
    bottomContainer:DockMargin(0, 0, 0, 10)
    bottomContainer.Paint = function() end

    local slotsCount = 8
    local slotsSize = 80
    local spacing = 0
    local t_w = (slotsSize * slotsCount) + (spacing * (slotsCount - 1))

    local slots_row = vgui.Create("DPanel", bottomContainer)
    slots_row:SetSize(t_w, slotsSize)
    slots_row:SetPos((w - t_w) / 2, 0)
    slots_row.Paint = function() end

    local wep_slots = {}
    local dragMgr = gg.Inv.GetDragManager(parent)

    local function getWeaponNiceName(wep, wepClass)
        local swep = weapons.Get(wepClass)
        local wepName = (wep.GetPrintName and wep:GetPrintName()) or ""
        if wepName == "" then
            wepName = (swep and swep.PrintName) or wepClass
        end
        return language.GetPhrase(wepName)
    end

    local function refresh_weapons()
        if not IsValid(ply) then return end

        local ownedByClass = {}
        local ownedList = {}

        for _, wep in ipairs(ply:GetWeapons()) do
            if not IsValid(wep) then continue end

            local class = wep:GetClass()
            if not class or class == "" or wep_blacklist[class] then continue end

            if not ownedByClass[class] then
                ownedByClass[class] = wep
                table.insert(ownedList, class)
            end
        end

        local order = gg.Inv.WeaponSlotOrder
        local assigned = {}
        local now = CurTime()

        for cls, p in pairs(gg.Inv.PendingTakeSlots) do
            if now - p.time > 2 then
                gg.Inv.PendingTakeSlots[cls] = nil
            end
        end

        for i = 1, slotsCount do
            local class = order[i]
            if class and ownedByClass[class] and not assigned[class] then
                assigned[class] = true
            else
                order[i] = nil
            end
        end

        for _, class in ipairs(ownedList) do
            if not assigned[class] then
                local pending = gg.Inv.PendingTakeSlots[class]
                local placed = false

                if pending and pending.idx >= 1 and pending.idx <= slotsCount then
                    local targetIdx = pending.idx
                    if order[targetIdx] then
                        for i = 1, slotsCount do
                            if not order[i] then
                                order[i] = order[targetIdx]
                                order[targetIdx] = nil
                                break
                            end
                        end
                    end

                    if not order[targetIdx] then
                        order[targetIdx] = class
                        assigned[class] = true
                        placed = true
                    end
                    gg.Inv.PendingTakeSlots[class] = nil
                end

                if not placed then
                    for i = 1, slotsCount do
                        if not order[i] then
                            order[i] = class
                            assigned[class] = true
                            break
                        end
                    end
                end
            end
        end

        for i = 1, slotsCount do
            local slot = wep_slots[i]
            if not IsValid(slot) then continue end

            local wepClass = order[i]
            local wep = wepClass and ownedByClass[wepClass] or nil

            if IsValid(wep) and wepClass then
                if slot.Wep == wep and slot.WepClass == wepClass and slot.WepName != "" then
                    continue
                end

                slot.Wep = wep
                slot.WepClass = wepClass
                slot.WepName = getWeaponNiceName(wep, wepClass)
            elseif slot.Wep != nil or slot.WepClass != nil then
                slot.Wep = nil
                slot.WepClass = nil
                slot.WepName = ""
                slot.PendingDropClass = nil
            end
        end
    end

    for i = 1, slotsCount do
        local slots = vgui.Create("DButton", slots_row)
        slots:SetSize(slotsSize, slotsSize)
        slots:Dock(LEFT)

        if i < slotsCount then
            slots:DockMargin(0, 0, spacing, 0)
        end

        slots:SetText("")
        slots.SlotIdx = i
        slots.Wep = nil
        slots.WepClass = nil
        slots.WepName = ""

        slots.Paint = function(self, w, h)
            local pendingDrop = self.PendingDropClass and self.PendingDropClass == self.WepClass and (CurTime() - (self.PendingDropTime or 0)) < 0.5
            local hidden = dragMgr:IsSlotHidden(self) or pendingDrop
            local visibleClass = not hidden and self.WepClass or nil

            gg.Inv.DrawSlotBase(self, w, h, visibleClass)

            if hidden then return end

            if self.WepClass and IsValid(self.Wep) then
                local scrX, scrY = self:LocalToScreen(0, -15)
                if NDrawWeaponSelection then
                    NDrawWeaponSelection(self.Wep, scrX, scrY, w, h, 255)
                elseif DrawWeaponSelection then
                    DrawWeaponSelection(self.Wep, scrX, scrY, w, h, 255)
                end
            end

            if self.WepName != "" then
                draw.SimpleText(self.WepName, "GG.6", w / 2, h - 5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
            end
        end

        dragMgr:BindSlot("main_inv", slots)
        wep_slots[i] = slots
    end

    dragMgr:RegisterGroup("main_inv", {
        owner = parent,
        slots = wep_slots,
        canDrag = true,
        getItem = function(slot)
            if not (IsValid(slot) and IsValid(slot.Wep) and slot.WepClass) then return nil end
            if slot.PendingDropClass and slot.PendingDropClass == slot.WepClass and (CurTime() - (slot.PendingDropTime or 0)) < 0.5 then
                return nil
            end
            return {
                class = slot.WepClass,
                name = slot.WepName or "",
                wep = slot.Wep,
                isArmor = false,
            }
        end,
        onClick = function(slot, item)
            if item and item.wep and IsValid(item.wep) then
                RunConsoleCommand("use", item.class)
            end
        end,
        onMove = function(fromSlot, toSlot, item, otherItem)
            gg.Inv.WeaponSlotOrder[fromSlot.SlotIdx] = otherItem and otherItem.class or nil
            gg.Inv.WeaponSlotOrder[toSlot.SlotIdx] = item.class
            refresh_weapons()
            gg.Inv.SendOwnSlotOrder()
            return true
        end,
        onDropTo = function(fromSlot, targetGroupId, targetSlot, item, curX, curY, drag)
            if not (item and item.class and IsValid(item.wep)) then return false end

            local targetGroup = dragMgr.Groups[targetGroupId]
            if not (targetGroup and targetGroup.onReceiveFromMain) then return false end

            local ok = targetGroup.onReceiveFromMain(fromSlot, targetSlot, item, curX, curY, drag)
            if not ok then return false end

            fromSlot.PendingDropClass = item.class
            fromSlot.PendingDropTime = CurTime()
            return true
        end,
        onDropOutside = function(slot, item)
            if not (item and item.class and IsValid(item.wep)) then return false end

            slot.PendingDropClass = item.class
            slot.PendingDropTime = CurTime()

            RunConsoleCommand("+drop", item.class)
            return true
        end,
    })

    parent.WepSlots = wep_slots
    parent.RefreshWeapons = refresh_weapons

    refresh_weapons()
    gg.Inv.SendOwnSlotOrder()

    slots_row.Think = function(self)
        refresh_weapons()
    end

    --model
    local plymodel = vgui.Create("DModelPanel", parent)
    plymodel:Dock(LEFT)
    plymodel:DockMargin(250, 0, 0, 0)
    plymodel:SetWide(300)
    plymodel:SetModel(ply:GetModel())

    plymodel.Angles = Angle(0, 0, 0)
    plymodel.Dragging = false

    local oldPaint = plymodel.Paint
    plymodel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 100, w, h / 1.3, color5)
        oldPaint(self, w, h)
    end

    function plymodel:OnMousePressed(code)
        if code == MOUSE_LEFT then
            self.Dragging = true
            self.PressX, self.PressY = gui.MousePos()
            self:MouseCapture(true)
        end
    end

    function plymodel:OnMouseReleased(code)
        if code == MOUSE_LEFT then
            self.Dragging = false
            self:MouseCapture(false)
        end
    end

    function plymodel:LayoutEntity(ent)
        if self.Dragging then
            local mx, my = gui.MousePos()
            self.Angles.y = self.Angles.y + (mx - self.PressX) * 0.5
            self.PressX, self.PressY = mx, my
        end

        ent:SetAngles(self.Angles)
    end

    function plymodel:PostDrawModel(mdlEnt)
        if JMod and JMod.ArmorPlayerModelDraw and ply.EZarmor then
            mdlEnt.EZarmor = ply.EZarmor
            JMod.ArmorPlayerModelDraw(mdlEnt, true)
        end
    end

    local oldOnRemove = plymodel.OnRemove
    plymodel.OnRemove = function(self)
        local mdlEnt = self:GetEntity()
        if IsValid(mdlEnt) and mdlEnt.EZarmor and mdlEnt.EZarmor.items and mdlEnt.EZarmorModels then
            for id, _ in pairs(mdlEnt.EZarmor.items) do
                if IsValid(mdlEnt.EZarmorModels[id]) then
                    mdlEnt.EZarmorModels[id]:Remove()
                end
            end
        end
        if oldOnRemove then oldOnRemove(self) end
    end

    local ent = plymodel.Entity
    if IsValid(ent) then
        ent.GetPlayerColor = function() return ply:GetPlayerColor() end
        ent.GetWeaponColor = function() return ply:GetWeaponColor() end

        for _, bg in ipairs(ply:GetBodyGroups()) do
            ent:SetBodygroup(bg.id, ply:GetBodygroup(bg.id))
        end

        ent:SetSkin(ply:GetSkin())

        ent:SetMaterial(ply:GetMaterial())
        for k, v in pairs(ply:GetMaterials()) do
            ent:SetSubMaterial(k - 1, ply:GetSubMaterial(k - 1))
        end

        local mn, mx = ent:GetRenderBounds()
        local height = mx.z - mn.z
        local centerZ = (mn.z + mx.z) / 2

        plymodel:SetCamPos(Vector(height * 1.6, 0, centerZ + 15))
        plymodel:SetLookAt(Vector(0, 0, centerZ))
        plymodel:SetFOV(15)

        plymodel:SetAmbientLight(Color(255, 255, 255))
        plymodel:SetDirectionalLight(BOX_FRONT, Color(255, 255, 255))
    end

    ent.GetPlayerColor = function() return ply:GetPlayerColor() end
    ent.GetWeaponColor = function() return ply:GetWeaponColor() end

    for _, bg in ipairs(ply:GetBodyGroups()) do
        ent:SetBodygroup(bg.id, ply:GetBodygroup(bg.id))
    end

    ent:SetSkin(ply:GetSkin())

    ent:SetMaterial(ply:GetMaterial())
    for k, v in pairs(ply:GetMaterials()) do
        ent:SetSubMaterial(k - 1, ply:GetSubMaterial(k - 1))
    end

    local mn, mx = ent:GetRenderBounds()
    local height = mx.z - mn.z
    local centerZ = (mn.z + mx.z) / 2

    plymodel:SetCamPos(Vector(height * 1.6, 0, centerZ + 15))
    plymodel:SetLookAt(Vector(0, 0, centerZ))
    plymodel:SetFOV(15)

    plymodel:SetAmbientLight(Color(255, 255, 255))
    plymodel:SetDirectionalLight(BOX_FRONT, Color(255, 255, 255))

    -- slots armor
    local pos_slots_armor = {
        ["left"] = {
            [1] = {"head", "eyes", "mouthnose"},
            [2] = {"chest", "back"},
            [3] = {"ears"}
        },
        ["right"] = {
            [1] = {"ears", "waist", "pelvis", "right_calf"},
            [2] = {"leftshoulder", "rightshoulder"},
        },
    }

    local armorSlotSize = 80
    local armorGapX = 0
    local armorGapY = 0
    local modelOffsetX = 0
    local startOffsetY = 100

    local armorSlots = {}

    for side, rows in pairs(pos_slots_armor) do
        for rowIndex, rowData in pairs(rows) do
            local slotList = istable(rowData) and rowData or {rowData}

            for slotIndex, slotName in ipairs(slotList) do
                local slot = vgui.Create("DButton", parent)
                slot:SetSize(armorSlotSize, armorSlotSize)
                slot:SetText("")

                slot.SlotSide = side
                slot.RowIndex = rowIndex
                slot.SlotIndex = slotIndex
                slot.SlotName = slotName
                slot.JModSlot = slot_to_jmod[slotName] or slotName

                slot.ModelPanel = nil
                slot.LastItemID = nil

                slot.UpdateArmorVisual = function(self)
                    local itemID, itemData, itemInfo = GetArmorInSlot(ply, self.SlotName)
                    self.ItemID = itemID
                    self.ItemData = itemData
                    self.ItemInfo = itemInfo

                    if not itemID or not itemData or not itemInfo then
                        if IsValid(self.ModelPanel) then
                            self.ModelPanel:SetVisible(false)
                        end
                        if self.LastItemID ~= nil then
                            self.LastItemID = nil
                            self:SetTooltip(JMod and JMod.ArmorSlotNiceNames and JMod.ArmorSlotNiceNames[self.JModSlot] or self.SlotName)
                        end
                        return
                    end

                    self.LastItemID = itemID
                    gg.Inv.EnsureArmorIcon(self, itemInfo, itemData.col, armorSlotSize)

                    local durDesc = (itemData.name or "Armor") .. "\nDurability: " .. math.Round(itemData.dur or 0, 1) .. "/" .. tostring(itemInfo.dur or 0)
                    if itemInfo.chrg and itemData.chrg then
                        for res, maxAmt in pairs(itemInfo.chrg) do
                            local niceName = ArmorResourceNiceNames[res] or res
                            durDesc = durDesc .. "\n" .. niceName .. ": " .. math.Round(itemData.chrg[res] or 0, 1) .. "/" .. tostring(maxAmt)
                        end
                    end
                    self:SetTooltip(durDesc)
                end

                slot.Think = function(self)
                    self:UpdateArmorVisual()
                end

                slot.Paint = function(self, w, h)
                    local hidden = dragMgr:IsSlotHidden(self)
                    local itemID, itemData, itemInfo = self.ItemID, self.ItemData, self.ItemInfo
                    local hasItem = not hidden and itemID and itemData and itemInfo

                    if hasItem then
                        local mdlPanel = gg.Inv.EnsureArmorIcon(self, itemInfo, itemData.col, armorSlotSize)
                        if IsValid(mdlPanel) then
                            local showModel = IsValid(mdlPanel:GetEntity())
                            if mdlPanel:IsVisible() ~= showModel then
                                mdlPanel:SetVisible(showModel)
                            end
                        end
                    elseif IsValid(self.ModelPanel) and self.ModelPanel:IsVisible() then
                        self.ModelPanel:SetVisible(false)
                    end

                    gg.Inv.DrawSlotBase(self, w, h, hasItem and (itemInfo.ent or itemData.name) or nil)

                    if not hasItem then
                        local icon = GetSlotBgIcon(self.SlotName)
                        if icon and not icon:IsError() then
                            local pad = 12
                            surface.SetDrawColor(255, 255, 255, 10)
                            surface.SetMaterial(icon)
                            surface.DrawTexturedRect(pad, pad, w - pad * 2, h - pad * 2)
                        elseif self.SlotName and self.SlotName != "" then
                            draw.SimpleText(self.SlotName, "GG.6", w / 2, h - 5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
                        end
                    end
                end

                slot.PaintOver = function(self, w, h)
                    if dragMgr:IsSlotHidden(self) then return end
                    local itemID, itemData, itemInfo = self.ItemID, self.ItemData, self.ItemInfo
                    if not (itemID and itemData and itemInfo) then return end

                    gg.Inv.DrawArmorBars(w, h, itemInfo, itemData.dur, itemData.chrg)

                    local label = itemData.name or ""
                    local isDisengaged = itemData.tgl and itemInfo.tgl and itemInfo.tgl.slots and itemInfo.tgl.slots[self.JModSlot] == 0
                    if isDisengaged then
                        label = "DISENGAGED"
                    end

                    draw.SimpleText(label, "GG.6", w / 2, h - 5, isDisengaged and Color(255, 160, 160) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
                end

                slot.DoClick = function(self)
                    local itemID, itemData, itemInfo = self.ItemID, self.ItemData, self.ItemInfo
                    if not (itemID and itemData and itemInfo and JMod and JMod.NETWORK_INDEX) then return end

                    local menu = DermaMenu()

                    menu:AddOption("Drop", function()
                        net.Start("JMod_Inventory")
                        net.WriteInt(JMod.NETWORK_INDEX.ARMOR_INVENTORY.DROP, 8)
                        net.WriteString(itemID)
                        net.SendToServer()
                    end)

                    if itemInfo.tgl then
                        menu:AddOption("Toggle", function()
                            net.Start("JMod_Inventory")
                            net.WriteInt(JMod.NETWORK_INDEX.ARMOR_INVENTORY.TOGGLE, 8)
                            net.WriteString(itemID)
                            net.SendToServer()
                        end)
                    end

                    if (itemData.dur or 0) < (itemInfo.dur or 0) * 0.9 then
                        menu:AddOption("Repair", function()
                            net.Start("JMod_Inventory")
                            net.WriteInt(JMod.NETWORK_INDEX.ARMOR_INVENTORY.REPAIR, 8)
                            net.WriteString(itemID)
                            net.SendToServer()
                        end)
                    end

                    if itemInfo.chrg and itemData.chrg then
                        local needsRecharge = false
                        for res, maxAmt in pairs(itemInfo.chrg) do
                            if (itemData.chrg[res] or 0) < maxAmt then
                                needsRecharge = true
                                break
                            end
                        end
                        if needsRecharge then
                            menu:AddOption("Recharge", function()
                                net.Start("JMod_Inventory")
                                net.WriteInt(JMod.NETWORK_INDEX.ARMOR_INVENTORY.RECHARGE, 8)
                                net.WriteString(itemID)
                                net.SendToServer()
                            end)
                        end
                    end

                    menu:Open()
                end

                slot:UpdateArmorVisual()
                table.insert(armorSlots, slot)
            end
        end
    end

    parent.ArmorSlots = armorSlots
    dragMgr:RegisterGroup("armor", {
        owner = parent,
        slots = armorSlots,
        canDrag = false,
    })

    local function UpdateArmorSlotsPos()
        if not IsValid(plymodel) then return end

        local mx, my = plymodel:GetPos()
        local mw = plymodel:GetWide()

        for _, slot in ipairs(armorSlots) do
            if not IsValid(slot) then continue end

            local y = my + startOffsetY + (slot.RowIndex - 1) * (armorSlotSize + armorGapY)
            local x

            if slot.SlotSide == "left" then
                x = mx - modelOffsetX - (slot.SlotIndex * armorSlotSize) - ((slot.SlotIndex - 1) * armorGapX)
            elseif slot.SlotSide == "right" then
                x = mx + mw + modelOffsetX + ((slot.SlotIndex - 1) * (armorSlotSize + armorGapX))
            end

            if x then
                slot:SetPos(x, y)
            end
        end
    end

    local oldLayout = plymodel.PerformLayout
    plymodel.PerformLayout = function(self, w, h)
        if oldLayout then oldLayout(self, w, h) end
        UpdateArmorSlotsPos()
    end

    dragMgr.Overlay:MoveToFront()

    return plymodel
end

function PANEL:Init()
    self:Dock(FILL)

    self.PlayerModel = main_inv(self)
end

function PANEL:Paint(w, h)
end

vgui.Register("inv_page", PANEL, "EditablePanel")
