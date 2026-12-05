--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/2/roundsystems/cl_roundsystem.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

local gg = gg or {}

gg.RD = gg.RD or {}

net.Receive("rd_data",function()
    gg.RD = net.ReadTable()
end)


local gd = Material("gui/gradient_down")
local gu = Material("gui/gradient_up")


function gg.HUDCheckState()
    local w, h = ScrW(), ScrH()

    if gg.RD.state == 0 then
        surface.SetDrawColor(255, 0, 0)
        surface.SetMaterial(gd)
        surface.DrawTexturedRect(w / 2 - 160, 0, w / 6, 60)
        draw.SimpleText("Необходимо 2 игрока", "GG.1", w / 2, 37, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Необходимо 2 игрока", "GG.1", w / 2, 35, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif gg.RD.state == 1 and gg.RD.timer then
        local text = "Раунд закончится через - " .. string.ToMinutesSeconds(math.max(0, math.floor(gg.RD.timer)))
        draw.SimpleText(text, "GG.1", w / 2, h / 1.03 + 2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(text, "GG.1", w / 2, h / 1.03, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

local loading_start = 0
local loading_end = 0
local loading_text = ""

local roles_start = 0
local show_roles_hud = 0
local roles_from_loading = false

net.Receive("loading_round", function()
    local now = CurTime()
    loading_start = now
    loading_end = now + 4

    local n_round = gg.RD.n_round
    local roundData = n_round and _G[n_round]
    loading_text = "Загружаем - " .. (roundData and roundData.Name or "Рандомный раунд")
end)

net.Receive("sync_roles", function()
    system.FlashWindow()

    local now = CurTime()
    roles_from_loading = now < loading_end

    if roles_from_loading then
        loading_end = now + 0.5
    end

    roles_start = now
    show_roles_hud = now + (roles_from_loading and 7.5 or 7)

    if gg.RD.c_round == "hmcd" or gg.RD.c_round == "hunter" then
        surface.PlaySound("gomigrad/vgui/rounds/panic.mp3")
    end

    if gg.RD.c_round == "tdm" or gg.RD.c_round == "dm" then
        surface.PlaySound("gomigrad/vgui/rounds/dm.mp3")
    end

    if gg.RD.c_round == "riot" then
        surface.PlaySound("gomigrad/vgui/rounds/riot.wav")
    end
end)

function gg.RolesHud()
    if LocalPlayer():Team() == 1002 then return end
    local now = CurTime()
    local isLoading = now < loading_end
    local isRoles = now < show_roles_hud

    if not isLoading and not isRoles then return end

    local w, h = ScrW(), ScrH()

    local bgAlpha = 0

    if isRoles then
        local timeLeft = show_roles_hud - now

        if timeLeft <= 2 then
            bgAlpha = (timeLeft / 2) * 255
        elseif roles_from_loading then
            bgAlpha = math.Clamp((now - loading_start) / 0.5, 0, 1) * 255
        else
            bgAlpha = math.Clamp((now - roles_start) / 0.5, 0, 1) * 255
        end
    else
        local fadeIn = math.Clamp((now - loading_start) / 0.5, 0, 1)
        local fadeOut = math.Clamp((loading_end - now) / 0.5, 0, 1)
        bgAlpha = math.min(fadeIn, fadeOut) * 255
    end

    surface.SetDrawColor(0, 0, 0, bgAlpha)
    surface.DrawRect(0, 0, w, h)

    if isLoading then
        local fadeIn = math.Clamp((now - loading_start) / 0.5, 0, 1)
        local fadeOut = math.Clamp((loading_end - now) / 0.5, 0, 1)
        local loadAlpha = math.min(fadeIn, fadeOut) * 255

        draw.SimpleText(loading_text, "GG.4", w / 2, h / 2 + 2, Color(0, 0, 0, loadAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(loading_text, "GG.4", w / 2, h / 2, Color(255, 255, 255, loadAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if isRoles then
        local delay = roles_from_loading and 0.5 or 0
        local fadeInTime = 1
        local elapsed = (now - roles_start) - delay

        if elapsed > 0 then
            local roundData = gg.RD.c_round and _G[gg.RD.c_round]
            local ply = LocalPlayer()
            local team_data = roundData and roundData.Teams and roundData.Teams[ply:Team()]

            if team_data then
                local textAlpha = math.min(bgAlpha, math.Clamp(elapsed / fadeInTime, 0, 1) * 255)

                local levelColor = Color(roundData.NameColor.r, roundData.NameColor.g, roundData.NameColor.b, textAlpha)
                local roleColor = Color(team_data.Color.r, team_data.Color.g, team_data.Color.b, textAlpha)
                local shadowColor = Color(0, 0, 0, textAlpha)
                local descColor = Color(255, 255, 255, textAlpha)

                draw.SimpleText(roundData.Name, "GG.4", w / 2, h / 9 + 2, shadowColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(roundData.Name, "GG.4", w / 2, h / 9, levelColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                draw.SimpleText("Вы - " .. team_data.Name, "GG.2", w / 2, h / 2 + 2, shadowColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Вы - " .. team_data.Name, "GG.2", w / 2, h / 2, roleColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                draw.SimpleText(team_data.Desc, "GG.1", w / 2, h / 1.1 + 2, shadowColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(team_data.Desc, "GG.1", w / 2, h / 1.1, descColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
end

hook.Add("HUDPaint", "show_roles_hud_1238971283721", gg.RolesHud)


local show_winner_hud = 0

net.Receive("winner_send", function()
    surface.PlaySound("gomigrad/vgui/xp_milestone_0" .. math.random(1,5) .. ".wav")

    if IsValid(gg.WinPanelUI) then 
        gg.WinPanelUI:Remove() 
    end

    local w , h = ScrW() , ScrH()

    gg.WinPanelUI = vgui.Create("DPanel")
    gg.WinPanelUI:SetSize(0, 128)
    gg.WinPanelUI:SetPos(0, h / 9)
    gg.WinPanelUI:CenterHorizontal()

    gg.WinPanelUI.TargetWidth = 500

    local winColor = Color(150, 150, 150, 150)
    local roundData = _G[gg.RD.c_round]
    
    if roundData and roundData.Teams then
        for _, teamData in pairs(roundData.Teams) do
            if teamData.Name == gg.RD.winner then
                winColor = Color(teamData.Color.r, teamData.Color.g, teamData.Color.b, 60)
                break
            end
        end
    end
    
    gg.WinPanelUI.TeamColor = winColor

    gg.WinPanelUI.Think = function(self)
        local curW = self:GetWide()
        
        local newW = Lerp(FrameTime() * 10, curW, self.TargetWidth)
        
        self:SetSize(newW, 128)
        self:CenterHorizontal()
    end

    gg.WinPanelUI.Paint = function(self, p_w, p_h)

        draw.RoundedBox(0, 0, 0, p_w, p_h, Color(29, 29, 29, 255))

        surface.SetDrawColor(self.TeamColor)
        surface.SetMaterial(gu)
        surface.DrawTexturedRect(0 , 0 , p_w, p_h)

        surface.SetDrawColor(105, 105, 105)
        surface.DrawLine(0, 0, p_w, 0)
        surface.DrawLine(0, 0, 0, p_h)

        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawLine(0, p_h - 1, p_w, p_h - 1)
        surface.DrawLine(p_w - 1, 0, p_w - 1, p_h)
        
        draw.SimpleText("Выиграли - " .. gg.RD.winner, "GG.2", p_w / 2, p_h / 2 + 2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Выиграли - " .. gg.RD.winner, "GG.2", p_w / 2, p_h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    timer.Simple(3.5, function()
        if IsValid(gg.WinPanelUI) then
            gg.WinPanelUI.TargetWidth = 0
        end
    end)

    timer.Simple(4, function()
        if IsValid(gg.WinPanelUI) then
            gg.WinPanelUI:Remove()
        end
    end)
end)

hook.Add("HUDPaint","check_statehud_1289734128973",gg.HUDCheckState)

hook.Add("HUDPaint","1win_panel_1238971283721",gg.WinPanel)
