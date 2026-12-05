--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gmod_tool/stools/spawn_ents.lua <
    > Callstack: gamemodes/sandbox/entities/weapons/gmod_tool/stool.lua:159
[C]:-1
gamemodes/sandbox/entities/weapons/gmod_tool/shared.lua:390
[C]:-1
gamemodes/sandbox/entities/weapons/gmod_tool/cl_init.lua:11 <
]]

TOOL.Category = "Gomigrad"
TOOL.Name = "#tool.spawn_ents.name"
TOOL.Command = nil
TOOL.ConfigName = ""

local valid_group = {
    ["superadmin"] = true,
    ["admin"] = true,
    ["operator"] = true,
}

local function IsValidGroup(ply)
    return IsValid(ply) and valid_group[ply:GetUserGroup()] == true
end

local CONTAINER_TYPES = {
    {
        name  = "Обычный контейнер",
        class = "ent_lootbox_base",
        color = Color(240, 175, 50, 255)
    },
}

TOOL.ClientConVar["mode"] = CONTAINER_TYPES[1].name

local POINT_TYPES = {}
local POINT_ENTITIES = {}
local POINT_COLORS = {}

for _, item in ipairs(CONTAINER_TYPES) do
    table.insert(POINT_TYPES, item.name)
    POINT_ENTITIES[item.name] = item.class
    POINT_COLORS[item.name] = item.color
end

if CLIENT then
    language.Add("tool.spawn_ents.name", "Спавн энтити")
    language.Add("tool.spawn_ents.desc", "ЛКМ — поставить точку спавна энтити, ПКМ — удалить ближайшую точку")
    language.Add("tool.spawn_ents.0", "ЛКМ: Поставить точку | ПКМ: Удалить точку")
end

if SERVER then
    util.AddNetworkString("gg_spawn_ents_sync")
    util.AddNetworkString("gg_spawn_ents_add")
    util.AddNetworkString("gg_spawn_ents_remove")

    gg = gg or {}
    gg.EntSpawnPoints = gg.EntSpawnPoints or {}
    for _, pType in ipairs(POINT_TYPES) do
        gg.EntSpawnPoints[pType] = gg.EntSpawnPoints[pType] or {}
    end

    gg.SpawnedLootboxes = gg.SpawnedLootboxes or {}

    local function GetDataDir()
        local mapName = game.GetMap() or "unknown_map"
        return "gg_spawnents/" .. mapName
    end

    local function GetDataFilePath()
        return GetDataDir() .. "/log.json"
    end

    local function NormalizePointsTable(raw)
        local clean = {}
        for _, pType in ipairs(POINT_TYPES) do
            clean[pType] = {}
        end

        if not istable(raw) then return clean end

        for _, pType in ipairs(POINT_TYPES) do
            if istable(raw[pType]) then
                for _, entry in ipairs(raw[pType]) do
                    if istable(entry) and istable(entry.pos) then
                        local pos = Vector(
                            tonumber(entry.pos.x) or 0,
                            tonumber(entry.pos.y) or 0,
                            tonumber(entry.pos.z) or 0
                        )
                        local ang = Angle(0, tonumber(entry.ang and entry.ang.y) or 0, 0)
                        table.insert(clean[pType], { pos = pos, ang = ang })
                    end
                end
            end
        end
        return clean
    end

    function gg.SaveEntSpawnPoints()
        local dir = GetDataDir()
        if not file.Exists(dir, "DATA") then
            file.CreateDir(dir)
        end

        local serializable = {}
        for _, pType in ipairs(POINT_TYPES) do
            serializable[pType] = {}
            for _, pt in ipairs(gg.EntSpawnPoints[pType] or {}) do
                table.insert(serializable[pType], {
                    pos = { x = pt.pos.x, y = pt.pos.y, z = pt.pos.z },
                    ang = { y = pt.ang.y }
                })
            end
        end

        file.Write(GetDataFilePath(), util.TableToJSON(serializable, true))
    end

    function gg.LoadEntSpawnPoints()
        local path = GetDataFilePath()
        if not file.Exists(path, "DATA") then
            gg.EntSpawnPoints = NormalizePointsTable(nil)
            return gg.EntSpawnPoints
        end

        local content = file.Read(path, "DATA")
        local parsed = content and util.JSONToTable(content)
        gg.EntSpawnPoints = NormalizePointsTable(parsed)
        return gg.EntSpawnPoints
    end

    function gg.SyncEntSpawnPointsToPlayer(ply)
        if not IsValidGroup(ply) then return end

        net.Start("gg_spawn_ents_sync")
            net.WriteUInt(#POINT_TYPES, 8)
            for _, pType in ipairs(POINT_TYPES) do
                local list = gg.EntSpawnPoints[pType] or {}
                net.WriteString(pType)
                net.WriteUInt(#list, 16)
                for _, pt in ipairs(list) do
                    net.WriteVector(pt.pos)
                    net.WriteFloat(pt.ang.y)
                end
            end
        net.Send(ply)
    end

    function gg.SyncEntSpawnPointsToSuperAdmins()
        for _, ply in ipairs(player.GetAll()) do
            if IsValidGroup(ply) then
                gg.SyncEntSpawnPointsToPlayer(ply)
            end
        end
    end

    function spawn_lootboxes()
        local hasAnyPoints = false
        if gg.EntSpawnPoints then
            for _, pType in ipairs(POINT_TYPES) do
                if #(gg.EntSpawnPoints[pType] or {}) > 0 then
                    hasAnyPoints = true
                    break
                end
            end
        end

        if not hasAnyPoints then
            gg.LoadEntSpawnPoints()
        end

        for _, oldEnt in ipairs(gg.SpawnedLootboxes) do
            if IsValid(oldEnt) then
                oldEnt:Remove()
            end
        end
        gg.SpawnedLootboxes = {}

        local spawned = {}
        for _, pType in ipairs(POINT_TYPES) do
            local entClass = POINT_ENTITIES[pType]
            local points = (gg.EntSpawnPoints and gg.EntSpawnPoints[pType]) or {}

            if entClass then
                for _, pt in ipairs(points) do
                    local ent = ents.Create(entClass)
                    if IsValid(ent) then
                        ent:SetPos(pt.pos)
                        ent:SetAngles(pt.ang)
                        ent:Spawn()
                        ent:Activate()
                        table.insert(gg.SpawnedLootboxes, ent)
                        table.insert(spawned, ent)
                    end
                end
            end
        end

        return spawned
    end

    gg.spawn_lootboxes = spawn_lootboxes

    hook.Add("Initialize", "gg_LoadEntSpawnPointsOnInit", function()
        gg.LoadEntSpawnPoints()
    end)

    hook.Add("PlayerInitialSpawn", "gg_SyncEntSpawnPointsOnJoin", function(ply)
        timer.Simple(2, function()
            if IsValidGroup(ply) then
                gg.SyncEntSpawnPointsToPlayer(ply)
            end
        end)
    end)

    net.Receive("gg_spawn_ents_add", function(_, ply)
        if not IsValidGroup(ply) then return end

        local pType = net.ReadString()
        local pos = net.ReadVector()
        local yaw = net.ReadFloat()

        if not gg.EntSpawnPoints[pType] then return end

        table.insert(gg.EntSpawnPoints[pType], {
            pos = pos,
            ang = Angle(0, yaw, 0)
        })

        gg.SaveEntSpawnPoints()
        gg.SyncEntSpawnPointsToSuperAdmins()
        ply:ChatPrint("[SpawnEnts] Добавлена точка типа '" .. pType .. "'.")
    end)

    net.Receive("gg_spawn_ents_remove", function(_, ply)
        if not IsValidGroup(ply) then return end

        local pType = net.ReadString()
        local idx = net.ReadUInt(16)

        if not gg.EntSpawnPoints[pType] or not gg.EntSpawnPoints[pType][idx] then return end

        table.remove(gg.EntSpawnPoints[pType], idx)
        gg.SaveEntSpawnPoints()
        gg.SyncEntSpawnPointsToSuperAdmins()
        ply:ChatPrint("[SpawnEnts] Удалена точка типа '" .. pType .. "'.")
    end)
end

if CLIENT then
    gg = gg or {}
    gg.ClientEntSpawnPoints = gg.ClientEntSpawnPoints or {}
    for _, pType in ipairs(POINT_TYPES) do
        gg.ClientEntSpawnPoints[pType] = gg.ClientEntSpawnPoints[pType] or {}
    end

    net.Receive("gg_spawn_ents_sync", function()
        local countTypes = net.ReadUInt(8)
        local received = {}
        for _, pType in ipairs(POINT_TYPES) do
            received[pType] = {}
        end

        for _ = 1, countTypes do
            local pType = net.ReadString()
            local countPts = net.ReadUInt(16)
            received[pType] = received[pType] or {}
            for _ = 1, countPts do
                local pos = net.ReadVector()
                local yaw = net.ReadFloat()
                table.insert(received[pType], {
                    pos = pos,
                    ang = Angle(0, yaw, 0)
                })
            end
        end

        gg.ClientEntSpawnPoints = received
    end)

    local function IsHoldingSpawnEntsTool()
        local ply = LocalPlayer()
        if not IsValidGroup(ply) then return false end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" then return false end

        local tool = ply:GetTool()
        return tool and tool.Mode == "spawn_ents"
    end

    local function FindLookedOrNearestPoint(ply, maxDist)
        maxDist = maxDist or 140
        local eyePos = ply:EyePos()
        local eyeDir = ply:GetAimVector()

        local bestType, bestIdx, bestScore = nil, nil, math.huge

        for _, pType in ipairs(POINT_TYPES) do
            local list = gg.ClientEntSpawnPoints[pType] or {}
            for idx, pt in ipairs(list) do
                local toPt = pt.pos - eyePos
                local dist = toPt:Length()
                if dist <= maxDist and dist > 1 then
                    local dirToPt = toPt:GetNormalized()
                    local dot = eyeDir:Dot(dirToPt)
                    if dot > 0.90 then
                        local anglePenalty = (1 - dot) * 250
                        local score = dist + anglePenalty
                        if score < bestScore then
                            bestScore = score
                            bestType = pType
                            bestIdx = idx
                        end
                    end
                end
            end
        end

        return bestType, bestIdx
    end

    hook.Add("PostDrawTranslucentRenderables", "gg_DrawSpawnEnts3D", function()
        if not IsHoldingSpawnEntsTool() then return end

        local ply = LocalPlayer()
        local hoveredType, hoveredIdx = FindLookedOrNearestPoint(ply, 160)

        for _, pType in ipairs(POINT_TYPES) do
            local baseCol = POINT_COLORS[pType] or Color(255, 255, 255, 255)
            local list = gg.ClientEntSpawnPoints[pType] or {}

            for idx, pt in ipairs(list) do
                local isHovered = (pType == hoveredType and idx == hoveredIdx)
                local col = isHovered and Color(255, 230, 80, 255) or baseCol

                render.SetColorMaterial()
                render.DrawSphere(pt.pos, isHovered and 12 or 9, 14, 14, Color(col.r, col.g, col.b, 160))
                render.DrawWireframeSphere(pt.pos, isHovered and 13 or 10, 12, 12, col, true)

                local forward = pt.ang:Forward() * 28
                render.DrawLine(pt.pos, pt.pos + forward, col, true)

                local screenPos = (pt.pos + Vector(0, 0, 18)):ToScreen()
                if screenPos.visible then
                    local label = pType .. " #" .. idx .. (isHovered and " [ПКМ: удалить]" or "")
                    draw.SimpleTextOutlined(
                        label,
                        "DermaDefaultBold",
                        screenPos.x,
                        screenPos.y,
                        col,
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER,
                        1,
                        Color(0, 0, 0, 220)
                    )
                end
            end
        end
    end)

    function TOOL:LeftClick(trace)
        local ply = self:GetOwner()
        if not IsValidGroup(ply) then return false end
        if not IsFirstTimePredicted() then return true end

        if CLIENT then
            local pType = self:GetClientInfo("mode") or CONTAINER_TYPES[1].name
            local hitPos = trace.HitPos or ply:GetPos()
            local yaw = ply:EyeAngles().y

            net.Start("gg_spawn_ents_add")
                net.WriteString(pType)
                net.WriteVector(hitPos)
                net.WriteFloat(yaw)
            net.SendToServer()
        end

        return true
    end

    function TOOL:RightClick(trace)
        local ply = self:GetOwner()
        if not IsValidGroup(ply) then return false end
        if not IsFirstTimePredicted() then return true end

        if CLIENT then
            local pType, idx = FindLookedOrNearestPoint(ply, 180)
            if pType and idx then
                net.Start("gg_spawn_ents_remove")
                    net.WriteString(pType)
                    net.WriteUInt(idx, 16)
                net.SendToServer()
            else
                chat.AddText(Color(255, 120, 120), "Наведите прицел на точку рядом с вами для удаления.")
            end
        end

        return true
    end

    function TOOL.BuildCPanel(panel)
        panel:ClearControls()

        if not IsValidGroup(LocalPlayer()) then
            return
        end

        panel:Help("Выберите тип точки спавна энтити:")

        local combo = panel:ComboBox("Тип энтити", "spawn_ents_mode")
        for _, pType in ipairs(POINT_TYPES) do
            combo:AddChoice(pType, pType)
        end

        local currentMode = GetConVar("spawn_ents_mode") and GetConVar("spawn_ents_mode"):GetString() or CONTAINER_TYPES[1].name
        combo:SetValue(currentMode)

        function combo:OnSelect(_, _, data)
            RunConsoleCommand("spawn_ents_mode", data)
        end

        panel:Help("ЛКМ — поставить точку выбранного типа.")
        panel:Help("ПКМ — удалить точку, на которую вы смотрите.")
    end
end
