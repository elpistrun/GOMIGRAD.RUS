--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/esc/cl_settings_esc.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

local PANEL = {}

local gr = Material("vgui/gradient-r")

function PANEL:Init()
    local scrW, scrH = ScrW(), ScrH()

    self.PanelW = math.max(450, scrW * 0.42)
    self.PanelH = scrH
    self.MarginRight = 0
    self.TargetX = scrW - self.PanelW - self.MarginRight
    self.TargetY = 0
    self.AnimDur = 0.3
    self.IsClosing = false

    self:SetSize(self.PanelW, self.PanelH)
    self:SetPos(scrW + 20, self.TargetY)

    self.CloseBtn = vgui.Create("DButton", self)
    self.CloseBtn:SetSize(40, 40)
    self.CloseBtn:SetText("✕")
    self.CloseBtn:SetFont("GG.2")
    self.CloseBtn:SetTextColor(Color(255, 255, 255, 180))
    self.CloseBtn.Paint = function(s, w, h)
        s:SetTextColor(s:IsHovered() and Color(255, 255, 150) or Color(255, 255, 255, 180))
    end
    self.CloseBtn.DoClick = function()
        self:Close()
    end

    self.Content = vgui.Create("DScrollPanel", self)
    self.Content:Dock(FILL)
    self.Content:DockMargin(25, 85, 25, 25)

    local sbar = self.Content:GetVBar()
    sbar:SetWide(4)
    sbar:SetHideButtons(true)
    sbar.Paint = function() end
    sbar.btnGrip.Paint = function(s, w, h)
        draw.RoundedBox(2, 0, 0, w, h, Color(255, 255, 255, 100))
    end

    self:AddSlider("Поле зрения (FOV)", "gg_fov", 90, 120, 0)

    self:AddCheckbox("Индикатор захвата", "gg_indicators")

    --[[self:AddCheckbox("Анимация половых губ", "test1")
    self:AddCheckbox("Рендер вен на члене", "test2")
    self:AddCheckbox("Воблинг пениса", "test2")
    self:AddCheckbox("Кольцевая рук", "test2")
    self:AddCheckbox("Распольцовка вен на члене", "test2")
    self:AddCheckbox("Закрыть сервер", "test2")--]]

    self:SlideIn()
end

function PANEL:AddSlider(title, cvarName, min, max, decimals, onChange)
    decimals = decimals or 0

    local cvar = cvarName and GetConVar(cvarName) or nil
    local val = cvar and cvar:GetFloat() or min

    local row = self.Content:Add("DPanel")
    row:Dock(TOP)
    row:DockMargin(0, 0, 10, 18)
    row:SetTall(58)
    row.Paint = function(s, w, h)
        if not s.Slider.Dragging and cvar then
            val = cvar:GetFloat()
        end

        local displayVal = math.Round(val, decimals)
        draw.SimpleText(title, "GG.1", 0, 2, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(title, "GG.1", 0, 0, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.SimpleText(tostring(displayVal), "GG.1", w, 2, color_black, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        draw.SimpleText(tostring(displayVal), "GG.1", w, 0, Color(255, 255, 255, 180), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    local slider = vgui.Create("DPanel", row)
    slider:Dock(BOTTOM)
    slider:SetTall(24)
    slider:SetCursor("hand")
    slider.Dragging = false
    row.Slider = slider

    local knobSize = 14
    local pad = knobSize / 2

    local function updateValue(mouseX)
        local trackW = math.max(1, slider:GetWide() - pad * 2)
        local frac = math.Clamp((mouseX - pad) / trackW, 0, 1)
        local newVal = math.Round(Lerp(frac, min, max), decimals)

        if newVal ~= val then
            val = newVal
            if cvarName then
                RunConsoleCommand(cvarName, tostring(val))
            end
            if onChange then onChange(val) end
        end
    end

    slider.OnMousePressed = function(s, code)
        if code ~= MOUSE_LEFT then return end
        s.Dragging = true
        s:MouseCapture(true)

        local x = s:CursorPos()
        updateValue(x)
    end

    slider.OnMouseReleased = function(s, code)
        if code ~= MOUSE_LEFT then return end
        s.Dragging = false
        s:MouseCapture(false)
    end

    slider.OnCursorMoved = function(s, x, y)
        if not s.Dragging then return end
        updateValue(x)
    end

    slider.Paint = function(s, w, h)
        local frac = math.Clamp((val - min) / math.max(0.0001, max - min), 0, 1)
        local lineY = math.floor(h / 2)
        local knobX = pad + (w - pad * 2) * frac

        surface.SetDrawColor(color_black)
        surface.DrawRect(pad, lineY - 1, w - pad * 2, 2)

        local curSize = (s:IsHovered() or s.Dragging) and (knobSize + 2) or knobSize
        draw.RoundedBox(curSize / 2, knobX - curSize / 2, lineY - curSize / 2, curSize, curSize, color_white)
    end

    return row
end

function PANEL:AddCheckbox(title, cvarName, onChange)
    local cvar = cvarName and GetConVar(cvarName) or nil
    local state = cvar and cvar:GetBool() or false
    local animFrac = state and 1 or 0

    local row = self.Content:Add("DButton")
    row:Dock(TOP)
    row:DockMargin(0, 0, 10, 14)
    row:SetTall(36)
    row:SetText("")
    row:SetCursor("hand")

    row.DoClick = function()
        state = not state

        if cvar then
            cvar:SetBool(state)
        elseif cvarName then
            RunConsoleCommand(cvarName, state and "1" or "0")
        end

        if onChange then onChange(state) end
    end

    row.Paint = function(s, w, h)
        if cvar then
            state = cvar:GetBool()
        end

        animFrac = math.Approach(animFrac, state and 1 or 0, RealFrameTime() * 10)

        local textCol = s:IsHovered() and Color(255, 255, 150) or color_white
        draw.SimpleText(title, "GG.1", 0, h / 2 + 2, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(title, "GG.1", 0, h / 2, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local outerSize = 24
        local cx = w - outerSize
        local cy = math.floor((h - outerSize) / 2)

        draw.RoundedBox(outerSize / 2, cx, cy, outerSize, outerSize, color_white)

        if animFrac > 0.05 then
            local innerSize = math.max(2, math.Round(6 * animFrac) * 2)
            local ix = cx + (outerSize - innerSize) / 2
            local iy = cy + (outerSize - innerSize) / 2
            draw.RoundedBox(innerSize / 2, ix, iy, innerSize, innerSize, Color(135,255,105))
        end
    end

    return row
end

function PANEL:PerformLayout(w, h)
    if IsValid(self.CloseBtn) then
        self.CloseBtn:SetPos(w - 55, 20)
    end
end

function PANEL:SlideIn()
    self.IsClosing = false
    self:Stop()
    self:SetMouseInputEnabled(true)
    self:SetKeyboardInputEnabled(true)
    self:MoveTo(self.TargetX, self.TargetY, self.AnimDur, 0, 0.25)
end

function PANEL:Close(onFinished)
    if self.IsClosing then return end
    self.IsClosing = true

    self:Stop()
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)

    self:MoveTo(ScrW() + 20, self.TargetY, self.AnimDur, 0, 2, function()
        if IsValid(self) then
            self:Remove()
        end
        if onFinished then onFinished() end
    end)
end

function PANEL:OnKeyCodePressed(key)
    if key == KEY_ESCAPE then
        self:Close()
    end
end

function PANEL:Paint(w, h)
    surface.SetMaterial(gr)
    surface.SetDrawColor(15, 15, 18, 240)
    surface.DrawTexturedRect(0, 0, w, h)

    draw.SimpleText("НАСТРОЙКИ", "GG.2", 25, 26, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("НАСТРОЙКИ", "GG.2", 25, 24, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

vgui.Register("esc_settings", PANEL, "EditablePanel")
