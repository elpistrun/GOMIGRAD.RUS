--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/esc/cl_main_esc.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

local esc_menu = nil

-- RUSSIAN FEDERATION, ROSSIA-PUTIN-WIN
local russian_bukvi = {
    ["а"]="А", ["б"]="Б", ["в"]="В", ["г"]="Г", ["д"]="Д", ["е"]="Е", ["ё"]="Ё",
    ["ж"]="Ж", ["з"]="З", ["и"]="И", ["й"]="Й", ["к"]="К", ["л"]="Л", ["м"]="М",
    ["н"]="Н", ["о"]="О", ["п"]="П", ["р"]="Р", ["с"]="С", ["т"]="Т", ["у"]="У",
    ["ф"]="Ф", ["х"]="Х", ["ц"]="Ц", ["ч"]="Ч", ["ш"]="Ш", ["щ"]="Щ", ["ъ"]="Ъ",
    ["ы"]="Ы", ["ь"]="Ь", ["э"]="Э", ["ю"]="Ю", ["я"]="Я" -- else string.upper bcs russian kurva
}

local function getUTF8Chars(str)
    local chars = {}
    for char in string.gmatch(str, "[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(chars, char)
    end
    return chars
end


local event_menus = {
    ["default"] = {
        logo = "gomigrad/logo512_default.png",
        can_click = false,
        sound = nil,
        effect_frame = nil
    },
    ["new_year"] = {
        logo = "gomigrad/logos512/logo512_new_year.png",
        can_click = true,
        sound = "gomigrad/vgui/events/new_year.wav",
        effect_frame = "snow"
    },
}


local function close_custom_esc(call)
    if !IsValid(esc_menu) then return end
    if esc_menu.isClosing then return end
    esc_menu.isClosing = true

    local theme_cfg = esc_menu.theme_cfg or gg.EventThemes[gg.CurrentTheme or "default"] or gg.EventThemes["default"]
    if theme_cfg and theme_cfg.close_sound and theme_cfg.close_sound ~= "" then
        surface.PlaySound(theme_cfg.close_sound)
    end

    esc_menu:SetMouseInputEnabled(false)
    esc_menu:SetKeyboardInputEnabled(false)
    
    local move_dur = 0.25
    local delay_step = 0.05
    local max_delay = 0

    if esc_menu.buttons then
        for i = 1, #esc_menu.buttons do
            local btn = esc_menu.buttons[i]
            if IsValid(btn) then
                local cX, cY = btn:GetPos()
                local delay = (i - 1) * delay_step
                
                btn:MoveTo(-btn:GetWide() - 20, cY, move_dur, delay, -1)
                max_delay = delay + move_dur
            end
        end
    end

    if IsValid(esc_menu.settings_panel) then
        esc_menu.settings_panel:Close()
        max_delay = math.max(max_delay, esc_menu.settings_panel.AnimDur or 0.3)
    end
    
    esc_menu:AlphaTo(0, max_delay, 0, function()
        if IsValid(esc_menu) then
            esc_menu:Remove()
            esc_menu = nil
        end
        if call then call() end -- возьми телефон детка
    end)
end

local function open_custom_esc()
    if IsValid(esc_menu) then return end

    local w, h = ScrW(), ScrH()

    esc_menu = vgui.Create("EditablePanel")
    esc_menu:SetSize(w, h)
    esc_menu:MakePopup()
    esc_menu:SetAlpha(0)
    
    esc_menu.isClosing = false
    esc_menu.startTime = SysTime()

    local current_theme = gg.CurrentTheme or "default"
    local theme_cfg = gg.EventThemes[current_theme] or gg.EventThemes["default"]
    esc_menu.theme_cfg = theme_cfg

    if theme_cfg.esc_sound and theme_cfg.esc_sound ~= "" then
        surface.PlaySound(theme_cfg.esc_sound)
    end

    if theme_cfg.effect_frame then
        gg.ApplyThemeEffect(esc_menu, theme_cfg.effect_frame)
    end

    esc_menu.buttons = {}
    
    esc_menu:AlphaTo(255, 0.2)

    esc_menu.Paint = function(self, w, h)
        Derma_DrawBackgroundBlur(self, self.startTime)
    end

    esc_menu.OnKeyCodePressed = function(self, key)
        if key != KEY_ESCAPE then return end
        close_custom_esc()
    end

    local buttons = {
        {
            name = "Продолжить",
            action = function() 
                close_custom_esc() 
            end
        },
        {
            name = "Настройки",
            action = function()
                if IsValid(esc_menu.settings_panel) then
                    if esc_menu.settings_panel.IsClosing then
                        esc_menu.settings_panel:SlideIn()
                    else
                        esc_menu.settings_panel:Close()
                    end
                    return
                end

                esc_menu.settings_panel = vgui.Create("esc_settings", esc_menu)
                esc_menu.settings_panel:MoveToFront()
            end
        },
        {
            name = "Discord",
            action = function()
                gui.OpenURL("https://discord.gg/fePCtCRZUb")
            end
        },
        {
            name = "Cтарое меню",
            action = function()
                gui.ActivateGameUI()
                if IsValid(esc_menu) then
                    esc_menu:Remove()
                    esc_menu = nil
                end
            end
        },
        {
            name = "Выйти",
            action = function() 
                RunConsoleCommand("disconnect") 
            end
        }
    }

    local btnW, btnH = math.max(300, w * 0.15), 50
    local n_x = w * 0.05
    local probel = 5
    
    local start_y = (h / 2) - ((#buttons * (btnH + probel)) / 2) + 100
    
    local move_dur = 0.3
    local delay_step = 0.05

    local logoW, logoH = 700, 180
    local logo_y = start_y - logoH - 80
    
    local logo = vgui.Create(theme_cfg.can_click and "DButton" or "DPanel", esc_menu)
    logo:SetSize(logoW, logoH)
    logo:SetPos(-logoW - 20, logo_y)
    logo.clickScale = 1

    if theme_cfg.can_click then
        logo:SetText("")
        logo.DoClick = function(self)
            if esc_menu.isClosing then return end

            self.clickScale = 0.82 -- резкое уменьшение при клике

            if theme_cfg.sound and theme_cfg.sound ~= "" then
                surface.PlaySound(theme_cfg.sound)
            end
        end
    end

    local logoMat = Material(theme_cfg.logo, "noclamp smooth")

    logo.Paint = function(self, w, h)
        local t = RealTime() -- FrameTime() не варик
        
        local scale_speed = 2
        local scale_amp = 0.05
        
        local rot_speed = 1.5
        local rot_amp = 3 

        self.clickScale = Lerp(math.min(RealFrameTime() * 12, 1), self.clickScale or 1, 1)

        local scale = (1 + (math.sin(t * scale_speed) * scale_amp)) * self.clickScale
        local rot = math.sin(t * rot_speed) * rot_amp
        
        local drawW, drawH = w * scale, h * scale
        
        local centerX, centerY = w / 2, h / 2

        DisableClipping(true)

        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(logoMat)
        
        surface.DrawTexturedRectRotated(centerX, centerY, drawW, drawH, rot)

        DisableClipping(false)
    end

    logo:MoveTo(n_x, logo_y, move_dur, 0, -1)
    table.insert(esc_menu.buttons, logo)

    for i = 1, #buttons do
        local btnData = buttons[i]
        local btn = vgui.Create("DButton", esc_menu)
        
        btn:SetPos(-btnW - 20, start_y + (i - 1) * (btnH + probel))
        btn:SetSize(btnW, btnH)
        
        local original_text = btnData.name
        btn:SetText("")
        btn.displayText = original_text
        btn.textColor = Color(255, 255, 255)
        
        btn.Paint = function(self, w, h)
            draw.SimpleText(self.displayText, "GG.2", 10, h / 2 + 2, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(self.displayText, "GG.2", 10, h / 2, self.textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function()
            if esc_menu.isClosing then return end
            btnData.action()
        end
        
        btn:MoveTo(n_x, start_y + (i - 1) * (btnH + probel), move_dur, (i - 1) * delay_step, -1)
        
        table.insert(esc_menu.buttons, btn)

        local chars = getUTF8Chars(original_text)
        local isHovered = false
        local colorLerp = 0
        local charIndex = 1
        local nextCharTime = 0
        local charDelay = 0.01

        btn.OnCursorEntered = function(self)
            isHovered = true
            nextCharTime = CurTime()
        end

        btn.OnCursorExited = function(self)
            isHovered = false
            nextCharTime = CurTime()
        end

        btn.Think = function(self)
            if isHovered then
                colorLerp = math.Approach(colorLerp, 1, FrameTime() * 8)
            else
                colorLerp = math.Approach(colorLerp, 0, FrameTime() * 8)
            end

            self.textColor.r = Lerp(colorLerp, 255, 255)
            self.textColor.g = Lerp(colorLerp, 255, 255)
            self.textColor.b = Lerp(colorLerp, 255, 150)

            if CurTime() >= nextCharTime then
                if isHovered then
                    if charIndex <= #chars then
                        local current_chars = getUTF8Chars(self.displayText)
                        local orig_char = chars[charIndex]
                        
                        local upper_char = russian_bukvi[orig_char]
                        if not upper_char then
                            upper_char = string.upper(orig_char)
                        end

                        current_chars[charIndex] = upper_char
                        self.displayText = table.concat(current_chars)

                        if orig_char:match("%S") and (charIndex % 3 == 0) then
                            surface.PlaySound("gomigrad/vgui/csgo_ui_contract_type" .. math.random(1,10) .. ".wav")
                        end

                        charIndex = charIndex + 1
                        nextCharTime = CurTime() + charDelay
                    end
                else
                    if charIndex > 1 then
                        charIndex = charIndex - 1
                        
                        local current_chars = getUTF8Chars(self.displayText)
                        local orig_char = chars[charIndex]
                        
                        current_chars[charIndex] = orig_char
                        self.displayText = table.concat(current_chars)

                        --if orig_char:match("%S") then
                            --surface.PlaySound("UI/buttonrollover.wav")
                        --end

                        nextCharTime = CurTime() + charDelay
                    end
                end
            end
        end
    end

    local authorText = "Версия - " .. (gg.GGVersion or "RePack") .. "\nАвторы сборки - Asyan"
    local authorLabel = vgui.Create("DLabel", esc_menu)
    authorLabel:SetText(authorText)
    authorLabel:SetFont("GG.2")
    authorLabel:SizeToContents()
    authorLabel:SetTall(authorLabel:GetTall() + 2)
    authorLabel:SetText("")

    authorLabel.Paint = function(self, w, h)
        draw.DrawText(authorText, "GG.2", 0, 2, Color(0, 0, 0, 50), TEXT_ALIGN_LEFT)
        draw.DrawText(authorText, "GG.2", 0, 0, Color(255, 255, 255, 50), TEXT_ALIGN_LEFT)
    end
    
    local author_y = h - authorLabel:GetTall() - 0
    authorLabel:SetPos(-authorLabel:GetWide() - 0, author_y)

    timer.Simple(0.5,function()
        if IsValid(authorLabel) then
            authorLabel:MoveTo(n_x - 75, author_y, move_dur, #buttons * delay_step, -1)
        end
    end)
    
    table.insert(esc_menu.buttons, authorLabel)
end

hook.Add("OnPauseMenuShow", "CustomEscMenu_Override", function()
    if IsValid(esc_menu) then
        close_custom_esc()
        return false
    end

    open_custom_esc()
    
    return false
end)
