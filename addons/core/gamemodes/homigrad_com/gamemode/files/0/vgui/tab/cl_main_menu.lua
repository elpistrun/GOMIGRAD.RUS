--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/tab/cl_main_menu.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

if IsValid(scoreboard_menu) then
    scoreboard_menu:Remove()
end

scoreboard_menu = nil

local last_active_tab = 1

local click_catagory = {
    [1] = {logo = "gomigrad/icons/users.png", name = "Игроки", frame = "Scoreboard_page", show_players = true},
    [2] = {
        logo = "gomigrad/icons/inventory.png",
        name = "Инвентарь",
        frame = "inv_page",
        only_alive = true,
        open_sound = "gomigrad/snd_jack_hmcd_disguise.wav", 
        close_sound = nil,
        sound_volume = 0.25,
    },
    [3] = {logo = "gomigrad/icons/gamemodes.png", name = "Команды", frame = "team_page"},
}

local function play_tab_sound(path, volume)
    if not path then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    sound.Play(path, ply:GetPos(), 0, 100, volume or 0.25)
end

local function is_player_alive()
    local ply = LocalPlayer()
    return IsValid(ply) and ply:Alive()
end

local function is_tab_available(tab_id)
    local data = click_catagory[tab_id]
    if not data then return false end
    if data.only_alive and not is_player_alive() then
        return false
    end
    return true
end

local btn_size = 90
local spacing = -10
local move_dur = 0.3
local delay_step = 0.05

local function update_buttons_layout(menu, is_opening)
    if not IsValid(menu) or not menu.buttons then return end

    local w, h = ScrW(), ScrH()
    local visible_count = 0

    for i = 1, #click_catagory do
        if is_tab_available(i) then
            visible_count = visible_count + 1
        end
    end

    local start_y = (h / 2) - ((visible_count * (btn_size + spacing)) / 2)
    local target_x = w - btn_size - 30
    local vis_idx = 0

    for i = 1, #click_catagory do
        local btn = menu.buttons[i]
        if IsValid(btn) then
            if is_tab_available(i) then
                vis_idx = vis_idx + 1
                local target_y = start_y + (vis_idx - 1) * (btn_size + spacing)

                if is_opening then
                    btn:SetVisible(true)
                    btn:SetPos(w + 20, target_y)
                    btn:MoveTo(target_x, target_y, move_dur, (vis_idx - 1) * delay_step, -1)
                elseif not btn:IsVisible() then
                    btn:SetVisible(true)
                    btn:SetPos(w + 20, target_y)
                    btn:MoveTo(target_x, target_y, 0.25, 0, -1)
                else
                    btn:MoveTo(target_x, target_y, 0.2, 0, -1)
                end
            else
                btn.HoverAnim = 0
                btn:SetVisible(false)
            end
        end
    end
end

local function close_scoreboard()
    if not IsValid(scoreboard_menu) then return end
    if scoreboard_menu.isClosing then return end
    scoreboard_menu.isClosing = true

    local active_data = scoreboard_menu.active_tab and click_catagory[scoreboard_menu.active_tab]
    if active_data and active_data.close_sound then
        play_tab_sound(active_data.close_sound, active_data.sound_volume)
    end
    scoreboard_menu.active_tab = nil

    scoreboard_menu:SetMouseInputEnabled(false)
    scoreboard_menu:SetKeyboardInputEnabled(false)

    local w = ScrW()
    local close_dur = 0.25
    local max_delay = 0

    if scoreboard_menu.buttons then
        local vis_idx = 0
        for i = 1, #click_catagory do
            local btn = scoreboard_menu.buttons[i]
            if IsValid(btn) and btn:IsVisible() then
                vis_idx = vis_idx + 1
                local _, cY = btn:GetPos()
                local delay = (vis_idx - 1) * delay_step
                btn:MoveTo(w + 20, cY, close_dur, delay, -1)
                max_delay = delay + close_dur
            end
        end
    end

    --scoreboard_menu:AlphaTo(0, max_delay, 0, function()
        --if IsValid(scoreboard_menu) then
            scoreboard_menu:Remove()
            scoreboard_menu = nil
        --end
    --end)
end

local color_white1 = Color(255, 255, 255, 10)
local color_badge_bg = Color(51, 133, 226)
local color_shadow = Color(0, 0, 0, 200)

local function open_scoreboard(tab)
    if tab then
        last_active_tab = tab
    end

    if not is_tab_available(last_active_tab) then
        last_active_tab = 1
    end

    if IsValid(scoreboard_menu) then
        if tab and scoreboard_menu.buttons and IsValid(scoreboard_menu.buttons[last_active_tab]) then
            scoreboard_menu.buttons[last_active_tab]:DoClick()
        end
        return scoreboard_menu.active_frame
    end

    local w, h = ScrW(), ScrH()

    scoreboard_menu = vgui.Create("EditablePanel")
    scoreboard_menu:SetSize(w, h)
    scoreboard_menu:MakePopup()
    scoreboard_menu:SetKeyboardInputEnabled(false)
    --scoreboard_menu:SetAlpha(0)
    --scoreboard_menu:AlphaTo(255, 0.2)
    scoreboard_menu.isClosing = false
    scoreboard_menu.startTime = SysTime()
    scoreboard_menu.last_alive = is_player_alive()

    local current_theme = gg.CurrentTheme or "default"
    local theme_cfg = gg.EventThemes and gg.EventThemes[current_theme]

    if theme_cfg and theme_cfg.effect_frame then
        gg.ApplyThemeEffect(scoreboard_menu, theme_cfg.effect_frame)
    end

    scoreboard_menu.OnRemove = function(self)
        local active_data = self.active_tab and click_catagory[self.active_tab]
        if active_data and active_data.close_sound then
            play_tab_sound(active_data.close_sound, active_data.sound_volume)
        end
        self.active_tab = nil
    end

    scoreboard_menu.Think = function(self)
        if self.isClosing then return end

        local alive = is_player_alive()
        if alive ~= self.last_alive then
            self.last_alive = alive
            update_buttons_layout(self, false)

            if not is_tab_available(last_active_tab) then
                last_active_tab = 1
                if IsValid(self.buttons[1]) then
                    self.buttons[1]:DoClick()
                end
            end
        end
    end

    scoreboard_menu.Paint = function(self, pw, ph)
        Derma_DrawBackgroundBlur(self, self.startTime)

        draw.SimpleText("GOMIGRAD.COM", "GG.4", pw / 2, ph / 2, color_white1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local content_panel = vgui.Create("DPanel", scoreboard_menu)
    content_panel:SetSize(w, h)
    content_panel:SetPos(0, 0)
    content_panel.Paint = function() end

    scoreboard_menu.content_panel = content_panel
    scoreboard_menu.buttons = {}
    scoreboard_menu.active_frame = nil
    scoreboard_menu.active_tab = nil

    for i = 1, #click_catagory do
        local data = click_catagory[i]

        local btn = vgui.Create("DButton", scoreboard_menu)
        btn:SetSize(btn_size, btn_size)
        btn:SetText("")
        btn:SetZPos(100)

        local iconMat = Material(data.logo, "noclamp smooth")

        btn.HoverAnim = 0

        btn.Think = function(self)
            local target = (self:IsHovered() or last_active_tab == i) and 1 or 0
            self.HoverAnim = Lerp(FrameTime() * 12, self.HoverAnim, target)
        end

        btn.Paint = function(self, bw, bh)
            local is_active = self:IsHovered() or last_active_tab == i
            local col = is_active and Color(255, 255, 255) or Color(180, 180, 180)

            surface.SetDrawColor(col)
            surface.SetMaterial(iconMat)
            surface.DrawTexturedRect(16, 16, bw - 32, bh - 32)

            if data.show_players then
                local countText = tostring(player.GetCount())

                surface.SetFont("GG.1")
                local tw, th = surface.GetTextSize(countText)

                local padX, padY = 0.1, 0.1
                local badgeW = math.max(tw + padX * 0.3, th + padY * 0.3)
                local badgeH = th + padY * 0.3

                local bx = bw - badgeW - 8
                local by = bh - badgeH - 8

                draw.RoundedBox(10, bx, by, badgeW, badgeH, color_badge_bg)
                draw.SimpleText(countText, "GG.1", bx + badgeW / 2, by + badgeH / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            if self.HoverAnim > 0.01 then
                DisableClipping(true)

                local offsetX = Lerp(self.HoverAnim, 10, -15)
                local alpha = self.HoverAnim * 255

                draw.SimpleText(data.name, "GG.1", offsetX, bh / 2, Color(255, 255, 255, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

                DisableClipping(false)
            end
        end

        btn.DoClick = function()
            --surface.PlaySound("gomigrad/vgui/menu_accept.wav")
            if scoreboard_menu.isClosing then return end
            if not is_tab_available(i) then return end
            if scoreboard_menu.active_tab == i and IsValid(scoreboard_menu.active_frame) then return end

            local prev_data = scoreboard_menu.active_tab and click_catagory[scoreboard_menu.active_tab]
            if prev_data and prev_data.close_sound then
                play_tab_sound(prev_data.close_sound, prev_data.sound_volume)
            end

            last_active_tab = i
            scoreboard_menu.active_tab = i

            if IsValid(scoreboard_menu.active_frame) then
                scoreboard_menu.active_frame:Remove()
            end

            if data.open_sound then
                play_tab_sound(data.open_sound, data.sound_volume)
            end

            scoreboard_menu.active_frame = vgui.Create(data.frame, scoreboard_menu.content_panel)
        end

        scoreboard_menu.buttons[i] = btn
    end

    update_buttons_layout(scoreboard_menu, true)

    if IsValid(scoreboard_menu.buttons[last_active_tab]) then
        scoreboard_menu.buttons[last_active_tab]:DoClick()
    end

    return scoreboard_menu.active_frame
end

gg = gg or {}

gg.OpenMainMenu = open_scoreboard
gg.CloseMainMenu = close_scoreboard

hook.Add("KeyPress", "tab_menu_open", function(ply, key)
    if not IsFirstTimePredicted() then return end
    if ply != LocalPlayer() then return end
    if key != IN_SCORE then return end

    if IsValid(scoreboard_menu) then
        if not scoreboard_menu.isClosing then
            close_scoreboard()
        end
    else
        open_scoreboard()
    end
end)

hook.Add("ScoreboardShow", "CustomTabMenu_Open", function()
    return false
end)

hook.Add("ScoreboardHide", "CustomTabMenu_Close", function()
    return false
end)
