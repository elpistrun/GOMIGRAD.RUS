--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/tab/pages/cl_scoreboard_page.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

local PANEL = {}

local group_color67 = {
    ["superadmin"] = {name = "SUPERADMIN", color = Color(223,156,94)},
    ["dsuperadmin"] = {name = "D.SUPERADMIN", color = Color(255,0,0)},
    ["admin"] = {name = "ADMIN", color = Color(34,109,0)},
    ["dadmin"] = {name = "D.ADMIN", color = Color(134,255,77)},
    ["operator"] = {name = "OPERATOR", color = Color(34,109,0)},
    ["doperator"] = {name = "D.OPERATOR", color = Color(0,140,255)},
    ["megasponsor"] = {name = "MEGASPONSOR", color = Color(255,115,0)},
}

local TEAM_SPLIT_ROUNDS = {
    ["riot"] = true,
    ["tdm"] = true,
    ["hunter"] = true,
}

local TEAM_TINT_ALPHA = 10       -- прозрачность оттенка плашки команды

local ALIVE_COLOR = Color(80, 255, 80)
local DEAD_COLOR = Color(255, 60, 60)
local ALIVE_GRADIENT_W = 120     -- ширина градиента от левой линии
local ALIVE_GRADIENT_ALPHA = 50  -- прозрачность градиента (как у ролей)
local DEAD_ROW_ALPHA = 100       -- прозрачность плашки и аватарки у мертвых (0-255)
local DEAD_ROW_HOVER_ALPHA = 175 -- чуть ярче при наведении (поставь 100, если не нужно)

local GROUP_DEFAULT_LABELS = {
    [1] = {name = "Команда 1", color = Color(0, 162, 255)},
    [2] = {name = "Команда 2", color = Color(255, 70, 70)},
    [3] = {name = "Остальные", color = Color(200, 200, 200)},
    [4] = {name = "Мертвые", color = DEAD_COLOR},
    [5] = {name = "Наблюдатели", color = Color(160, 160, 160)},
}

local ROW_GAP = 10         -- обычный отступ между плашками внутри группы
local DEAD_SPLIT_GAP = 18  -- дополнительный отступ перед категорией мертвых
local GROUP_EXTRA_GAP = 10 -- дополнительный отступ перед подписью следующей группы
local HEADER_HEIGHT = 28   -- высота плашки-подписи группы
local HEADER_BOTTOM_GAP = 6

local gu = Material("vgui/gradient_up", "noclamp smooth")
local gl = Material("gui/gradient", "noclamp smooth")
local muteDeadEnabled = false

local function CanSeeAliveStatus()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end

    return (not lp:Alive()) or (lp:Team() == 1002)
end

local function GetCurrentRoundTable()
    local curRound = gg and gg.RD and gg.RD.c_round
    if not isstring(curRound) then return nil end

    local tbl = _G[curRound] or _G[string.lower(curRound)]
    return istable(tbl) and tbl or nil
end

local function IsHMCDRound()
    local curRound = gg and gg.RD and gg.RD.c_round
    return isstring(curRound) and string.lower(curRound) == "hmcd"
end

local function IsTeamSplitRound()
    local curRound = gg and gg.RD and gg.RD.c_round
    return isstring(curRound) and TEAM_SPLIT_ROUNDS[string.lower(curRound)] == true
end

local function CanSeeTeams()
    if not IsHMCDRound() then return true end

    local lp = LocalPlayer()
    if not IsValid(lp) then return false end

    local lpTeam = lp:Team()
    return lpTeam == 2 or lpTeam == 1002
end

local function ShouldSplitTeams()
    if IsTeamSplitRound() then return true end
    if IsHMCDRound() then return CanSeeTeams() end

    return false
end

local function GetRoundTeamData(teamId)
    local roundTbl = GetCurrentRoundTable()
    if not (roundTbl and istable(roundTbl.Teams)) then return nil end

    local teamData = roundTbl.Teams[teamId]
    return istable(teamData) and teamData or nil
end

local function GetRoundTeamColor(teamId)
    local teamData = GetRoundTeamData(teamId)
    return (teamData and IsColor(teamData.Color)) and teamData.Color or nil
end

local function GetGroupHeaderInfo(groupId)
    local fallback = GROUP_DEFAULT_LABELS[groupId] or {name = "", color = color_white}

    if groupId == 1 or groupId == 2 then
        local teamData = GetRoundTeamData(groupId)
        if teamData then
            local name = isstring(teamData.Name) and teamData.Name or fallback.name
            local col = IsColor(teamData.Color) and teamData.Color or fallback.color
            return name, col
        end
    end

    return fallback.name, fallback.color
end

local function GetPlayerGroup(ply, isTeamRound, canSeeStatus)
    local plyTeam = ply:Team()

    if plyTeam == 1002 then
        return 5
    end

    if canSeeStatus and not ply:Alive() then
        return 4
    end

    if not isTeamRound then
        return 1
    end

    if plyTeam == 1 then
        return 1
    elseif plyTeam == 2 then
        return 2
    end

    return 3
end

local function GetFormattedPlayTime(ply)
    if not IsValid(ply) then return "0.00h" end

    local base = ply:GetNWInt("gg_BaseTime", 0)
    local join = ply:GetNWInt("gg_JoinTime", -1)
    local totalSeconds = base

    if join >= 0 then
        totalSeconds = base + math.max(0, math.floor(CurTime() - join))
    end

    local totalMinutes = math.floor(totalSeconds / 60)
    local hours = math.floor(totalMinutes / 60)
    local minutes = totalMinutes % 60

    return string.format("%d.%02dh", hours, minutes)
end

local function ShouldActuallyMute(ply)
    if not IsValid(ply) or ply == LocalPlayer() then return false end

    local manualMuted = (ply._ManualMute == true) or (ply:GetVoiceVolumeScale() <= 0)
    local deadMuted = muteDeadEnabled and (not ply:Alive()) and (not ply._ManualUnmuteDead)

    return manualMuted or deadMuted
end

local function IsPlayerVisuallyMuted(ply)
    if not IsValid(ply) or ply == LocalPlayer() then return false end

    local manualMuted = (ply._ManualMute == true) or (ply:GetVoiceVolumeScale() <= 0)
    if manualMuted then return true end

    if CanSeeAliveStatus() then
        return muteDeadEnabled and (not ply:Alive()) and (not ply._ManualUnmuteDead)
    end

    return false
end

local function SyncPlayerMute(ply)
    if not IsValid(ply) or ply == LocalPlayer() then return end

    if ply:Alive() and ply._ManualUnmuteDead then
        ply._ManualUnmuteDead = false
    end

    local shouldMute = ShouldActuallyMute(ply)
    if ply:IsMuted() != shouldMute then
        ply:SetMuted(shouldMute)
    end
end

local function SyncAllMutes()
    if not IsValid(LocalPlayer()) then return end

    for _, ply in player.Iterator() do
        SyncPlayerMute(ply)
    end
end

timer.Create("GG_Scoreboard_MuteDeadSync", 0.25, 0, SyncAllMutes)

local function AreAllPlayersManuallyMuted()
    local hasTargets = false

    for _, ply in player.Iterator() do
        if ply == LocalPlayer() then continue end
        hasTargets = true
        if not ((ply._ManualMute == true) or (ply:GetVoiceVolumeScale() <= 0)) then
            return false
        end
    end

    return hasTargets
end

local function SetManualMuteState(ply, shouldMute)
    if not IsValid(ply) or ply == LocalPlayer() then return end

    if shouldMute then
        local curVol = ply:GetVoiceVolumeScale()
        if curVol > 0 then
            ply._LastVoiceVolume = curVol
        end
        ply._ManualMute = true
        ply._ManualUnmuteDead = false
    else
        ply._ManualMute = false
        if ply:GetVoiceVolumeScale() <= 0 then
            local restoreVol = (ply._LastVoiceVolume and ply._LastVoiceVolume > 0) and ply._LastVoiceVolume or 1
            ply:SetVoiceVolumeScale(restoreVol)
        end

        if CanSeeAliveStatus() and muteDeadEnabled and not ply:Alive() then
            ply._ManualUnmuteDead = true
        end
    end

    SyncPlayerMute(ply)
end

local function PaintActionButton(s, w, h, text)
    if s:IsHovered() then
        draw.RoundedBox(0, 0, 0, w, h, Color(70, 70, 70, 150))
    else
        draw.RoundedBox(0, 0, 0, w, h, Color(43, 43, 43, 100))
    end

    surface.SetDrawColor(105, 105, 105)
    surface.DrawLine(0, 0, w, 0) -- Верх
    surface.DrawLine(0, 0, 0, h) -- Лево

    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawLine(w - 1, 0, w - 1, h)
    surface.DrawLine(0, h - 1, w, h - 1)

    draw.SimpleText(text, "GG.1", w / 2, h / 2 + 2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(text, "GG.1", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:Init()
    self:Dock(FILL)
    self.PlayerRows = {}
    self.GroupHeaders = {}
    self.NextRefresh = 0

    local title = vgui.Create("DLabel", self)
    title:SetText("Игроки")
    title:SetFont("GG.1")
    title:SizeToContents()
    title:SetPos(20, 20)

    self.Scroll = vgui.Create("DScrollPanel", self)
    self.Scroll:Dock(FILL)

    local vbar = self.Scroll:GetVBar()
    vbar:Dock(RIGHT)
    vbar:SetWide(4)
    vbar:SetHideButtons(true)

    vbar.Paint = function(s, w, h) end

    vbar.btnGrip.Paint = function(s, w, h)
        draw.RoundedBox(2, 0, 0, w, h, Color(255, 255, 255, 100))
    end

    vbar.btnUp.Paint = function(s, w, h) end
    vbar.btnDown.Paint = function(s, w, h) end

    vbar.TargetScroll = 0

    vbar.AddScroll = function(s, dlta)
        local oldScroll = s.TargetScroll
        s.TargetScroll = math.Clamp(s.TargetScroll + dlta * 50, 0, s.CanvasSize)
        return oldScroll != s.TargetScroll
    end

    vbar.Think = function(s)
        if s.Dragging then
            s.TargetScroll = s:GetScroll()
        else
            s.TargetScroll = math.Clamp(s.TargetScroll, 0, s.CanvasSize)
            local newScroll = Lerp(FrameTime() * 15, s:GetScroll(), s.TargetScroll)
            s:SetScroll(newScroll)
        end
    end

    self.MuteAllBtn = vgui.Create("DButton", self)
    self.MuteAllBtn:SetText("")
    self.MuteAllBtn.Paint = function(s, w, h)
        local text = AreAllPlayersManuallyMuted() and "Размутить всех" or "Замутить всех"
        PaintActionButton(s, w, h, text)
    end
    self.MuteAllBtn.DoClick = function()
        surface.PlaySound("ui/buttonclick.wav")
        local shouldMute = not AreAllPlayersManuallyMuted()

        for _, ply in player.Iterator() do
            if ply == LocalPlayer() then continue end
            if shouldMute then
                local curVol = ply:GetVoiceVolumeScale()
                if curVol > 0 then
                    ply._LastVoiceVolume = curVol
                end
                ply._ManualMute = true
                ply._ManualUnmuteDead = false
            else
                ply._ManualMute = false
                if ply:GetVoiceVolumeScale() <= 0 then
                    local restoreVol = (ply._LastVoiceVolume and ply._LastVoiceVolume > 0) and ply._LastVoiceVolume or 1
                    ply:SetVoiceVolumeScale(restoreVol)
                end
            end
        end

        SyncAllMutes()
    end

    self.MuteDeadBtn = vgui.Create("DButton", self)
    self.MuteDeadBtn:SetText("")
    self.MuteDeadBtn.Paint = function(s, w, h)
        local text = muteDeadEnabled and "Размутить мертвых" or "Замутить мертвых"
        PaintActionButton(s, w, h, text)
    end
    self.MuteDeadBtn.DoClick = function()
        surface.PlaySound("ui/buttonclick.wav")
        muteDeadEnabled = not muteDeadEnabled

        for _, ply in player.Iterator() do
            ply._ManualUnmuteDead = false
        end

        SyncAllMutes()
    end

    self:LoadPlayers()
end

function PANEL:PerformLayout(w, h)
    local panelWidth = 1024
    local sideMargin = math.max(0, (w - panelWidth) / 2)
    self.Scroll:DockMargin(sideMargin, 60, sideMargin, 100)

    local btnW, btnH = 260, 45
    local gap = 20
    local totalW = btnW * 2 + gap
    local startX = (w - totalW) / 2
    local posY = h - 72

    if IsValid(self.MuteAllBtn) then
        self.MuteAllBtn:SetPos(startX, posY)
        self.MuteAllBtn:SetSize(btnW, btnH)
    end

    if IsValid(self.MuteDeadBtn) then
        self.MuteDeadBtn:SetPos(startX + btnW + gap, posY)
        self.MuteDeadBtn:SetSize(btnW, btnH)
    end
end

function PANEL:Think()
    if CurTime() >= (self.NextRefresh or 0) then
        self.NextRefresh = CurTime() + 0.5
        self:RefreshPlayers()
    end
end

function PANEL:LoadPlayers()
    self:RefreshPlayers()
end

function PANEL:GetOrCreateGroupHeader(groupId)
    local header = self.GroupHeaders[groupId]
    if IsValid(header) then return header end

    header = self.Scroll:Add("DPanel")
    header:Dock(TOP)
    header:SetTall(HEADER_HEIGHT)
    header:DockMargin(0, 0, 0, HEADER_BOTTOM_GAP)
    header:SetMouseInputEnabled(false)
    header.HeaderText = ""
    header.HeaderColor = color_white
    header._TopMargin = 0

    header.Paint = function(s, w, h)
        local text = s.HeaderText or ""
        local col = s.HeaderColor or color_white
        local lineX = math.max(0, (w - 700) / 2)

        surface.SetDrawColor(col.r, col.g, col.b, 80)
        surface.DrawRect(lineX, h - 1, math.min(w, 700), 1)

        draw.SimpleText(text, "GG.1", w / 2, h / 2 + 1, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(text, "GG.1", w / 2, h / 2 - 1, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.GroupHeaders[groupId] = header
    return header
end

function PANEL:RefreshPlayers()
    local layoutDirty = false

    for ply, row in pairs(self.PlayerRows) do
        if not IsValid(ply) then
            if IsValid(row) then
                row:Remove()
            end
            self.PlayerRows[ply] = nil
            layoutDirty = true
        end
    end

    local shouldSplitTeams = ShouldSplitTeams()
    local canSeeStatus = CanSeeAliveStatus()
    local players = {}
    local groupCounts = {}

    for _, ply in player.Iterator() do
        local existingRow = self.PlayerRows[ply]

        if not IsValid(existingRow) then
            self:AddPlayerRow(ply)
            layoutDirty = true
        elseif IsValid(existingRow.NameLabel) then
            local nick = ply:Nick()
            if existingRow.NameLabel:GetText() != nick then
                existingRow.NameLabel:SetText(nick)
                existingRow.NameLabel:SizeToContents()
                existingRow.NameLabel:Center()
            end
        end

        local group = GetPlayerGroup(ply, shouldSplitTeams, canSeeStatus)
        groupCounts[group] = (groupCounts[group] or 0) + 1

        players[#players + 1] = {
            ply = ply,
            group = group,
            entIndex = ply:EntIndex(),
        }
    end

    table.sort(players, function(a, b)
        if a.group != b.group then
            return a.group < b.group
        end

        return a.entIndex < b.entIndex
    end)

    local usedGroups = {}
    local prevGroup = nil
    local zIndex = 1

    for _, entry in ipairs(players) do
        local row = self.PlayerRows[entry.ply]
        if not IsValid(row) then continue end

        local hasPlayers = (groupCounts[entry.group] or 0) > 0
        local showHeader = hasPlayers and (shouldSplitTeams or entry.group == 4 or entry.group == 5)

        if showHeader and entry.group != prevGroup then
            usedGroups[entry.group] = true

            local header = self:GetOrCreateGroupHeader(entry.group)
            local headerName, headerColor = GetGroupHeaderInfo(entry.group)
            local headerTopMargin = 0
            if prevGroup != nil then
                headerTopMargin = (entry.group == 4) and DEAD_SPLIT_GAP or GROUP_EXTRA_GAP
            end

            header.HeaderText = headerName
            header.HeaderColor = headerColor

            if header._SortZPos != zIndex then
                header:SetZPos(zIndex)
                header._SortZPos = zIndex
                layoutDirty = true
            end

            if header._TopMargin != headerTopMargin then
                header:DockMargin(0, headerTopMargin, 0, HEADER_BOTTOM_GAP)
                header._TopMargin = headerTopMargin
                layoutDirty = true
            end

            zIndex = zIndex + 1
        end

        if row._SortZPos != zIndex then
            row:SetZPos(zIndex)
            row._SortZPos = zIndex
            layoutDirty = true
        end

        zIndex = zIndex + 1
        prevGroup = entry.group
    end

    for groupId, header in pairs(self.GroupHeaders) do
        if (groupCounts[groupId] or 0) <= 0 or not usedGroups[groupId] then
            if IsValid(header) then
                header:Remove()
            end
            self.GroupHeaders[groupId] = nil
            layoutDirty = true
        end
    end

    if layoutDirty and IsValid(self.Scroll) then
        local canvas = self.Scroll:GetCanvas()
        if IsValid(canvas) then
            canvas:InvalidateLayout(true)
        end
        self.Scroll:InvalidateLayout(true)
    end
end

function PANEL:AddPlayerRow(ply)
    local row = self.Scroll:Add("DPanel")
    row:Dock(TOP)
    row:SetTall(80)
    row:DockMargin(0, 0, 0, ROW_GAP)
    row.Scale = 1
    row.RowAlpha = (CanSeeAliveStatus() and IsValid(ply) and not ply:Alive()) and DEAD_ROW_ALPHA or 255
    row.Paint = function() end

    local centerWrapper = vgui.Create("DPanel", row)
    centerWrapper:SetSize(700, 80)
    centerWrapper:SetPaintedManually(true)
    centerWrapper:SetAlpha(math.Round(row.RowAlpha))
    centerWrapper.Paint = function() end

    row.PerformLayout = function(s, w, h)
        centerWrapper:Center()
    end

    row.Think = function(s)
        local isHovered = s:IsHovered() or s:IsChildHovered()
        local targetScale = isHovered and 1.15 or 1.0

        s.Scale = Lerp(FrameTime() * 12, s.Scale, targetScale)

        local newHeight = math.Round(80 * s.Scale)
        if s:GetTall() != newHeight then
            s:SetTall(newHeight)
        end

        local isDead = CanSeeAliveStatus() and IsValid(ply) and not ply:Alive()
        local targetAlpha = isDead and (isHovered and DEAD_ROW_HOVER_ALPHA or DEAD_ROW_ALPHA) or 255
        s.RowAlpha = Lerp(FrameTime() * 12, s.RowAlpha, targetAlpha)

        local panelAlpha = math.Round(s.RowAlpha)
        if centerWrapper:GetAlpha() != panelAlpha then
            centerWrapper:SetAlpha(panelAlpha)
        end
    end

    row.Paint = function(s, w, h)
        local cw, ch = centerWrapper:GetSize()
        local cx, cy = centerWrapper:GetPos()

        local localCenterX = cx + cw / 2
        local localCenterY = cy + ch / 2

        local screenX, screenY = s:LocalToScreen(localCenterX, localCenterY)

        local m = Matrix()
        m:Translate(Vector(screenX, screenY, 0))
        m:Scale(Vector(s.Scale, s.Scale, 1))
        m:Translate(Vector(-screenX, -screenY, 0))

        local clipX, clipY = self.Scroll:LocalToScreen(0, 0)
        local clipW, clipH = self.Scroll:GetSize()

        DisableClipping(true)

        render.SetScissorRect(clipX, clipY, clipX + clipW, clipY + clipH, true)

        cam.PushModelMatrix(m)
            centerWrapper:PaintManual()
        cam.PopModelMatrix()

        render.SetScissorRect(0, 0, 0, 0, false)

        DisableClipping(false)
    end

    local avatar = vgui.Create("AvatarImage", centerWrapper)
    avatar:SetSize(80, 80)
    avatar:Dock(LEFT)
    avatar:SetPlayer(ply, 64)

    local plyPanel = vgui.Create("DButton", centerWrapper)
    plyPanel:SetSize(600, 80)
    plyPanel:Dock(RIGHT)
    plyPanel:SetText("")

    plyPanel.Paint = function(s, w, h)
        local isHovered = s:IsHovered()

        if isHovered then
            draw.RoundedBox(0, 0, 0, w, h, Color(70, 70, 70, 150))
        else
            draw.RoundedBox(0, 0, 0, w, h, Color(43, 43, 43, 100))
        end

        if IsValid(ply) and CanSeeTeams() then
            local teamCol = GetRoundTeamColor(ply:Team())
            if teamCol then
                surface.SetDrawColor(teamCol.r, teamCol.g, teamCol.b, TEAM_TINT_ALPHA)
                surface.DrawRect(0, 0, w, h)
            end
        end

        local statusColor = nil
        if CanSeeAliveStatus() and IsValid(ply) then
            statusColor = ply:Alive() and ALIVE_COLOR or DEAD_COLOR

            surface.SetDrawColor(statusColor.r, statusColor.g, statusColor.b, ALIVE_GRADIENT_ALPHA)
            surface.SetMaterial(gl)
            surface.DrawTexturedRect(0, 0, ALIVE_GRADIENT_W, h)
        end

        surface.SetDrawColor(105, 105, 105)
        surface.DrawLine(0, 0, w, 0) -- Верх
        if not statusColor then
            surface.DrawLine(0, 0, 0, h) -- Лево
        end

        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawLine(w - 1, 0, w - 1, h)

        local userGroup = IsValid(ply) and ply:GetUserGroup() or "user"
        local groupData = group_color67[userGroup]

        if userGroup != "user" and groupData then
            surface.SetDrawColor(groupData.color.r, groupData.color.g, groupData.color.b, 50)
            surface.SetMaterial(gu)
            surface.DrawTexturedRect(0, 0, w, h)

            draw.SimpleText(groupData.name, "GG.1", 60, h / 2 + 2, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(groupData.name, "GG.1", 60, h / 2, groupData.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            surface.SetDrawColor(groupData.color.r, groupData.color.g, groupData.color.b, 255)
            surface.DrawLine(0, h - 1, w, h - 1)
        else
            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawLine(0, h - 1, w, h - 1)
        end

        if statusColor then
            surface.SetDrawColor(statusColor.r, statusColor.g, statusColor.b, 255)
            surface.DrawLine(0, 0, 0, h)
        end

        local timeText = GetFormattedPlayTime(ply)
        draw.SimpleText(timeText, "GG.1", w - 60, h / 2 + 2, color_black, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(timeText, "GG.1", w - 60, h / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local muteIcon = vgui.Create("DImage", plyPanel)
    muteIcon:SetSize(32, 32)
    muteIcon:Dock(RIGHT)
    muteIcon:DockMargin(0, 24, 12, 24)
    muteIcon:SetMouseInputEnabled(false)

    local function UpdateRowMuteIcon()
        if not IsValid(ply) or not IsValid(muteIcon) then return end

        local isMuted = IsPlayerVisuallyMuted(ply)
        if muteIcon.Muted != isMuted then
            muteIcon.Muted = isMuted
            muteIcon:SetImage(isMuted and "icon32/muted.png" or "icon32/unmuted.png")
        end
    end

    muteIcon.Think = UpdateRowMuteIcon
    UpdateRowMuteIcon()

    plyPanel.DoClick = function(s)
        if not IsValid(ply) then return end

        surface.PlaySound("ui/buttonclick.wav")

        local menu = DermaMenu()

        menu:AddOption("Открыть профиль", function()
            if IsValid(ply) then ply:ShowProfile() end
        end)

        menu:AddOption("Скопировать SteamID", function()
            if IsValid(ply) then SetClipboardText(ply:SteamID() or "") end
        end)

        menu:AddOption("Скопировать SteamID 64", function()
            if IsValid(ply) then SetClipboardText(ply:SteamID64() or "") end
        end)

        menu:AddOption("Скопировать никнейм", function()
            if IsValid(ply) then SetClipboardText(ply:Nick() or "") end
        end)

        menu:AddSpacer()

        local volPanel = vgui.Create("DPanel")
        volPanel:SetSize(230, 36)
        volPanel.Paint = function() end

        local volSlider

        local menuMuteBtn = vgui.Create("DImageButton", volPanel)
        menuMuteBtn:SetSize(24, 24)
        menuMuteBtn:Dock(LEFT)
        menuMuteBtn:DockMargin(6, 6, 4, 6)

        local function UpdateMenuMuteIcon()
            if not IsValid(ply) or not IsValid(menuMuteBtn) then return end

            local isMuted = IsPlayerVisuallyMuted(ply)
            if menuMuteBtn.Muted != isMuted then
                menuMuteBtn.Muted = isMuted
                menuMuteBtn:SetImage(isMuted and "icon32/muted.png" or "icon32/unmuted.png")
            end
        end

        menuMuteBtn.DoClick = function()
            if not IsValid(ply) then return end

            surface.PlaySound("ui/buttonclick.wav")

            if IsPlayerVisuallyMuted(ply) then
                SetManualMuteState(ply, false)
                if IsValid(volSlider) then
                    volSlider.SuppressChange = true
                    volSlider:SetValue(math.Round(ply:GetVoiceVolumeScale() * 100))
                    volSlider.SuppressChange = false
                end
            else
                SetManualMuteState(ply, true)
                if IsValid(volSlider) then
                    volSlider.SuppressChange = true
                    volSlider:SetValue(0)
                    volSlider.SuppressChange = false
                end
            end

            UpdateMenuMuteIcon()
            UpdateRowMuteIcon()
        end

        menuMuteBtn.Think = UpdateMenuMuteIcon
        UpdateMenuMuteIcon()

        volSlider = vgui.Create("DNumSlider", volPanel)
        volSlider:Dock(FILL)
        volSlider:DockMargin(4, 0, 6, 0)
        volSlider:SetMin(0)
        volSlider:SetMax(100)
        volSlider:SetDecimals(0)
        volSlider:SetDark(true)
        volSlider.SuppressChange = true
        volSlider:SetValue(IsPlayerVisuallyMuted(ply) and 0 or math.Round(ply:GetVoiceVolumeScale() * 100))
        volSlider.SuppressChange = false
        volSlider.Label:SetVisible(false)
        volSlider.TextArea:SetEditable(false)
        volSlider.PerformLayout = function(sl)
            sl.Label:SetWide(0)
        end

        volSlider.OnValueChanged = function(sl, val)
            if sl.SuppressChange or not IsValid(ply) then return end

            local rounded = math.Round(val)
            local scale = math.Clamp(rounded / 100, 0, 1)

            ply:SetVoiceVolumeScale(scale)

            if rounded <= 0 then
                ply._ManualMute = true
                ply._ManualUnmuteDead = false
            else
                ply._LastVoiceVolume = scale
                ply._ManualMute = false

                if CanSeeAliveStatus() and muteDeadEnabled and not ply:Alive() then
                    ply._ManualUnmuteDead = true
                end
            end

            SyncPlayerMute(ply)
            UpdateMenuMuteIcon()
            UpdateRowMuteIcon()
        end

        menu:AddPanel(volPanel)
        menu:Open()
    end

    local nameLabel = vgui.Create("DLabel", plyPanel)
    nameLabel:SetText(ply:Nick())
    nameLabel:SetFont("GG.1")
    nameLabel:SizeToContents()
    nameLabel:Center()

    row.NameLabel = nameLabel
    self.PlayerRows[ply] = row
end

function PANEL:Paint(w, h)
end

vgui.Register("Scoreboard_page", PANEL, "EditablePanel")
