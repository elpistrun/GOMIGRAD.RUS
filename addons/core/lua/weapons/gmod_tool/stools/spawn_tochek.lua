--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gmod_tool/stools/spawn_tochek.lua <
    > Callstack: gamemodes/sandbox/entities/weapons/gmod_tool/stool.lua:159
[C]:-1
gamemodes/sandbox/entities/weapons/gmod_tool/shared.lua:390
[C]:-1
gamemodes/sandbox/entities/weapons/gmod_tool/cl_init.lua:11 <
]]

TOOL.Category = "Gomigrad"
TOOL.Name = "#tool.spawn_tochek.name"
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

local SPAWN_POINT_TYPES = {
    {
        name  = "Global",
        color = Color(80, 220, 120, 255)
    },
    {
        name  = "Красные",
        color = Color(235, 65, 65, 255)
    },
    {
        name  = "Синие",
        color = Color(65, 135, 245, 255)
    },
    {
        name  = "Красная зона",
        color = Color(255, 20, 80, 255)
    },
}

TOOL.ClientConVar["mode"] = SPAWN_POINT_TYPES[1].name

local POINT_TYPES = {}
local POINT_COLORS = {}

for _, item in ipairs(SPAWN_POINT_TYPES) do
    table.insert(POINT_TYPES, item.name)
    POINT_COLORS[item.name] = item.color
end

if CLIENT then
    language.Add("tool.spawn_tochek.name", "Спавн точек")
    language.Add("tool.spawn_tochek.desc", "ЛКМ — поставить точку, ПКМ — удалить ближайшую точку")
    language.Add("tool.spawn_tochek.0", "ЛКМ: Поставить точку | ПКМ: Удалить точку")
end

if SERVER then
    util.AddNetworkString("gg_spawn_tochek_sync")
    util.AddNetworkString("gg_spawn_tochek_add")
    util.AddNetworkString("gg_spawn_tochek_remove")
    util.AddNetworkString("gg_spawn_tochek_open_redzone_ui")

    gg = gg or {}
    gg.SpawnPoints = gg.SpawnPoints or {}
    for _, pType in ipairs(POINT_TYPES) do
        gg.SpawnPoints[pType] = gg.SpawnPoints[pType] or {}
    end

    local function GetDataDir()
        local mapName = game.GetMap() or "unknown_map"
        return "gomigrad_points/" .. mapName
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
                        local pt = { pos = pos, ang = ang }

                        local rad = tonumber(entry.radius)
                        if rad and rad > 0 then
                            pt.radius = rad
                        end

                        table.insert(clean[pType], pt)
                    end
                end
            end
        end
        return clean
    end

    function gg.SaveSpawnPoints()
        local dir = GetDataDir()
        if not file.Exists(dir, "DATA") then
            file.CreateDir(dir)
        end

        local serializable = {}
        for _, pType in ipairs(POINT_TYPES) do
            serializable[pType] = {}
            for _, pt in ipairs(gg.SpawnPoints[pType] or {}) do
                local entry = {
                    pos = { x = pt.pos.x, y = pt.pos.y, z = pt.pos.z },
                    ang = { y = pt.ang.y }
                }
                if pt.radius and pt.radius > 0 then
                    entry.radius = pt.radius
                end
                table.insert(serializable[pType], entry)
            end
        end

        file.Write(GetDataFilePath(), util.TableToJSON(serializable, true))
    end

    function gg.LoadSpawnPoints()
        local path = GetDataFilePath()
        if not file.Exists(path, "DATA") then
            gg.SpawnPoints = NormalizePointsTable(nil)
            return gg.SpawnPoints
        end

        local content = file.Read(path, "DATA")
        local parsed = content and util.JSONToTable(content)
        gg.SpawnPoints = NormalizePointsTable(parsed)
        return gg.SpawnPoints
    end

    function gg.SyncSpawnPointsToPlayer(ply)
        if not IsValidGroup(ply) then return end

        net.Start("gg_spawn_tochek_sync")
            net.WriteUInt(#POINT_TYPES, 8)
            for _, pType in ipairs(POINT_TYPES) do
                local list = gg.SpawnPoints[pType] or {}
                net.WriteString(pType)
                net.WriteUInt(#list, 16)
                for _, pt in ipairs(list) do
                    net.WriteVector(pt.pos)
                    net.WriteFloat(pt.ang.y)
                    net.WriteFloat(pt.radius or 0)
                end
            end
        net.Send(ply)
    end

    function gg.SyncSpawnPointsToSuperAdmins()
        for _, ply in ipairs(player.GetAll()) do
            if IsValidGroup(ply) then
                gg.SyncSpawnPointsToPlayer(ply)
            end
        end
    end

    hook.Add("Initialize", "gg_LoadSpawnPointsOnInit", function()
        gg.LoadSpawnPoints()
    end)

    hook.Add("PlayerInitialSpawn", "gg_SyncSpawnPointsOnJoin", function(ply)
        timer.Simple(2, function()
            if IsValidGroup(ply) then
                gg.SyncSpawnPointsToPlayer(ply)
            end
        end)
    end)

    net.Receive("gg_spawn_tochek_add", function(_, ply)
        if not IsValidGroup(ply) then return end

        local pType = net.ReadString()
        local pos = net.ReadVector()
        local yaw = net.ReadFloat()
        local radius = net.ReadFloat()

        if not gg.SpawnPoints[pType] then return end

        local pt = {
            pos = pos,
            ang = Angle(0, yaw, 0)
        }

        if pType == "Красная зона" then
            pt.radius = math.max(10, radius or 1000)
        end

        table.insert(gg.SpawnPoints[pType], pt)

        gg.SaveSpawnPoints()
        gg.SyncSpawnPointsToSuperAdmins()

        if pt.radius then
            ply:ChatPrint("Добавлена точка '" .. pType .. "' (радиус: " .. math.Round(pt.radius) .. ").")
        else
            ply:ChatPrint("Добавлена точка типа '" .. pType .. "'.")
        end
    end)

    net.Receive("gg_spawn_tochek_remove", function(_, ply)
        if not IsValidGroup(ply) then return end

        local pType = net.ReadString()
        local idx = net.ReadUInt(16)

        if not gg.SpawnPoints[pType] or not gg.SpawnPoints[pType][idx] then return end

        table.remove(gg.SpawnPoints[pType], idx)
        gg.SaveSpawnPoints()
        gg.SyncSpawnPointsToSuperAdmins()
        ply:ChatPrint("Удалена точка типа '" .. pType .. "'.")
    end)

    hook.Add("PlayerSpawn", "gg_PlayerSelectSpawnPoints", function(ply)
        if not IsValid(ply) then return end

        gg.RD = gg.RD or {}
        local c_round = gg.RD.c_round
        local teamID = ply:Team()
        local candidates

        if c_round == "hmcd" or c_round == "dm" or c_round == "event" then
            if teamID == 1 or teamID == 2 then
                candidates = gg.SpawnPoints["Global"]
            end
        elseif c_round == "tdm" or c_round == "hunter" or c_round == "riot" then
            if teamID == 2 then
                candidates = gg.SpawnPoints["Красные"]
            else
                candidates = gg.SpawnPoints["Синие"]
            end
        end

        if not istable(candidates) or #candidates == 0 then return end

        local now = CurTime()
        local free = {}

        for _, pt in ipairs(candidates) do
            if not pt.pos or (now - (pt.lastUsed or -10)) < 2 then continue end

            local occupied = false
            for _, other in ipairs(player.GetAll()) do
                if other ~= ply and other:Alive() and other:GetPos():DistToSqr(pt.pos) < 4096 then
                    occupied = true
                    break
                end
            end

            if not occupied then
                table.insert(free, pt)
            end
        end

        local chosen = (#free > 0) and free[math.random(#free)] or candidates[math.random(#candidates)]
        if chosen and chosen.pos then
            chosen.lastUsed = now
            timer.Simple(0, function()
                if not IsValid(ply) or not ply:Alive() then return end
                ply:SetPos(chosen.pos + Vector(0, 0, 4))
                if chosen.ang then
                    ply:SetEyeAngles(chosen.ang)
                end
            end)
        end
    end)
end

if CLIENT then
    gg = gg or {}
    gg.ClientSpawnPoints = gg.ClientSpawnPoints or {}
    for _, pType in ipairs(POINT_TYPES) do
        gg.ClientSpawnPoints[pType] = gg.ClientSpawnPoints[pType] or {}
    end

    local REDZONE_SEGMENTS = 30
    local REDZONE_COLOR = Color(255, 0, 0, 50)
    local REDZONE_HOVER_COLOR = Color(255, 180, 50, 70)

    local function DrawRedZoneSphere(pos, radius, col)
        if not pos or not radius or radius <= 0 then return end

        render.SetColorMaterial()

        render.CullMode(MATERIAL_CULLMODE_CW)
        render.DrawSphere(pos, radius, REDZONE_SEGMENTS, REDZONE_SEGMENTS, col)

        render.CullMode(MATERIAL_CULLMODE_CCW)
        render.DrawSphere(pos, radius, REDZONE_SEGMENTS, REDZONE_SEGMENTS, col)
    end

    local function OpenRedZoneRadiusMenu(hitPos, yaw)
        if IsValid(gg.RedZoneRadiusFrame) then
            gg.RedZoneRadiusFrame:Close()
        end

        gg.RedZonePreview = {
            pos = hitPos,
            radius = 1000
        }

        local frame = vgui.Create("DFrame")
        frame:SetSize(300, 145)
        frame:Center()
        frame:SetTitle("Красная зона — установка радиуса")
        frame:MakePopup()
        frame.OnRemove = function()
            gg.RedZonePreview = nil
        end
        gg.RedZoneRadiusFrame = frame

        local lbl = vgui.Create("DLabel", frame)
        lbl:SetPos(15, 34)
        lbl:SetSize(270, 20)
        lbl:SetText("Начальный радиус зоны (юниты):")

        local entry = vgui.Create("DTextEntry", frame)
        entry:SetPos(15, 58)
        entry:SetSize(270, 28)
        entry:SetNumeric(true)
        entry:SetValue("1000")
        entry:SetUpdateOnType(true)
        entry:RequestFocus()

        entry.OnValueChange = function(_, val)
            local rad = tonumber(val)
            if gg.RedZonePreview then
                gg.RedZonePreview.radius = (rad and rad > 0) and rad or 0
            end
        end

        local function ApplyRadius()
            local radius = tonumber(entry:GetValue())
            if not radius or radius <= 0 then
                chat.AddText(Color(255, 100, 100), "Введите корректный радиус больше 0.")
                return
            end

            net.Start("gg_spawn_tochek_add")
                net.WriteString("Красная зона")
                net.WriteVector(hitPos)
                net.WriteFloat(yaw)
                net.WriteFloat(radius)
            net.SendToServer()

            if IsValid(frame) then
                frame:Close()
            end
        end

        entry.OnEnter = ApplyRadius

        local btn = vgui.Create("DButton", frame)
        btn:SetPos(15, 98)
        btn:SetSize(270, 32)
        btn:SetText("Применить")
        btn.DoClick = ApplyRadius
    end

    net.Receive("gg_spawn_tochek_open_redzone_ui", function()
        local hitPos = net.ReadVector()
        local yaw = net.ReadFloat()
        OpenRedZoneRadiusMenu(hitPos, yaw)
    end)

    net.Receive("gg_spawn_tochek_sync", function()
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
                local radius = net.ReadFloat()
                table.insert(received[pType], {
                    pos = pos,
                    ang = Angle(0, yaw, 0),
                    radius = (radius > 0) and radius or nil
                })
            end
        end

        gg.ClientSpawnPoints = received
    end)

    local function IsHoldingSpawnTool()
        local ply = LocalPlayer()
        if not IsValidGroup(ply) then return false end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" then return false end

        local tool = ply:GetTool()
        return tool and tool.Mode == "spawn_tochek"
    end

    local function FindLookedOrNearestPoint(ply, maxDist)
        maxDist = maxDist or 140
        local eyePos = ply:EyePos()
        local eyeDir = ply:GetAimVector()

        local bestType, bestIdx, bestScore = nil, nil, math.huge

        for _, pType in ipairs(POINT_TYPES) do
            local list = gg.ClientSpawnPoints[pType] or {}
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

    hook.Add("PostDrawTranslucentRenderables", "gg_DrawSpawnTochek3D", function(bDepth, bSkybox)
        if bDepth or bSkybox then return end
        if not IsHoldingSpawnTool() then return end

        local ply = LocalPlayer()
        local hoveredType, hoveredIdx = FindLookedOrNearestPoint(ply, 160)

        for _, pType in ipairs(POINT_TYPES) do
            local baseCol = POINT_COLORS[pType] or Color(255, 255, 255, 255)
            local list = gg.ClientSpawnPoints[pType] or {}

            for idx, pt in ipairs(list) do
                local isHovered = (pType == hoveredType and idx == hoveredIdx)
                local col = isHovered and Color(255, 230, 80, 255) or baseCol

                render.SetColorMaterial()
                render.DrawSphere(pt.pos, isHovered and 12 or 9, 14, 14, Color(col.r, col.g, col.b, 160))
                render.DrawWireframeSphere(pt.pos, isHovered and 13 or 10, 12, 12, col, true)

                if pType == "Красная зона" and pt.radius and pt.radius > 0 then
                    DrawRedZoneSphere(pt.pos, pt.radius, isHovered and REDZONE_HOVER_COLOR or REDZONE_COLOR)
                end

                local forward = pt.ang:Forward() * 28
                render.DrawLine(pt.pos, pt.pos + forward, col, true)

                local screenPos = (pt.pos + Vector(0, 0, 18)):ToScreen()
                if screenPos.visible then
                    local extra = (pt.radius and pt.radius > 0) and (" (R: " .. math.Round(pt.radius) .. ")") or ""
                    local label = pType .. " #" .. idx .. extra .. (isHovered and " [ПКМ: удалить]" or "")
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

        if gg.RedZonePreview and gg.RedZonePreview.radius and gg.RedZonePreview.radius > 0 then
            DrawRedZoneSphere(gg.RedZonePreview.pos, gg.RedZonePreview.radius, REDZONE_COLOR)
        end
    end)

    function TOOL.BuildCPanel(panel)
        panel:ClearControls()

        if not IsValidGroup(LocalPlayer()) then
            return
        end

        panel:Help("Выберите тип точки спавна:")

        local combo = panel:ComboBox("Тип точки", "spawn_tochek_mode")
        for _, pType in ipairs(POINT_TYPES) do
            combo:AddChoice(pType, pType)
        end

        local currentMode = GetConVar("spawn_tochek_mode") and GetConVar("spawn_tochek_mode"):GetString() or SPAWN_POINT_TYPES[1].name
        combo:SetValue(currentMode)

        function combo:OnSelect(_, _, data)
            RunConsoleCommand("spawn_tochek_mode", data)
        end

        panel:Help("ЛКМ — поставить точку выбранного типа.")
        panel:Help("ПКМ — удалить точку, на которую вы смотрите.")
    end

    TOOL.FindLookedOrNearestPoint = FindLookedOrNearestPoint
end

function TOOL:LeftClick(trace)
    local ply = self:GetOwner()
    if not IsValidGroup(ply) then return false end
    if CLIENT then return true end

    local pType = self:GetClientInfo("mode") or SPAWN_POINT_TYPES[1].name
    local hitPos = trace.HitPos or ply:GetPos()
    local yaw = ply:EyeAngles().y

    if pType == "Красная зона" then
        net.Start("gg_spawn_tochek_open_redzone_ui")
            net.WriteVector(hitPos)
            net.WriteFloat(yaw)
        net.Send(ply)
        return true
    end

    if not gg.SpawnPoints[pType] then return false end

    table.insert(gg.SpawnPoints[pType], {
        pos = hitPos,
        ang = Angle(0, yaw, 0)
    })

    gg.SaveSpawnPoints()
    gg.SyncSpawnPointsToSuperAdmins()
    ply:ChatPrint("Добавлена точка типа '" .. pType .. "'.")

    return true
end

function TOOL:RightClick(trace)
    local ply = self:GetOwner()
    if not IsValidGroup(ply) then return false end
    if not IsFirstTimePredicted() then return true end

    if CLIENT and self.FindLookedOrNearestPoint then
        local pType, idx = self.FindLookedOrNearestPoint(ply, 180)
        if pType and idx then
            net.Start("gg_spawn_tochek_remove")
                net.WriteString(pType)
                net.WriteUInt(idx, 16)
            net.SendToServer()
        else
            chat.AddText(Color(255, 120, 120), "Наведите прицел на точку рядом с вами для удаления.")
        end
    end

    return true
end
