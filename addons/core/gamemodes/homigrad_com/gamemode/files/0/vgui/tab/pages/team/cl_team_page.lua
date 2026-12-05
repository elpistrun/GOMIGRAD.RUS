--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/tab/pages/team/cl_team_page.lua <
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

local gu = Material("vgui/gradient_up", "noclamp smooth")

local color_card_bg = Color(31, 31, 31, 190)
local color_card_hover = Color(37, 37, 37, 225)
local color_accent = Color(88, 161, 245)
local color_shadow = Color(0, 0, 0, 200)
local color_text = Color(255, 255, 255, 255)
local color_text_dim = Color(195, 195, 195, 255)

local function setup_model_idle(ent)
    if not IsValid(ent) then return end
    local seq = ent:LookupSequence("idle_all_01")
    if seq < 0 then seq = ent:LookupSequence("idle_subtle") end
    if seq >= 0 then ent:ResetSequence(seq) end
end

local function apply_inv_model_setup(mdl, ent)
    if not (IsValid(mdl) and IsValid(ent)) then return end

    local mn, mx = ent:GetRenderBounds()
    local height = mx.z - mn.z
    local centerZ = (mn.z + mx.z) / 2

    mdl:SetCamPos(Vector(height * 1.6, 0, centerZ + 15))
    mdl:SetLookAt(Vector(0, 0, centerZ))
    mdl:SetFOV(15)

    mdl:SetAmbientLight(Color(255, 255, 255))
    mdl:SetDirectionalLight(BOX_FRONT, Color(255, 255, 255))
end

local function select_team(teamID)
    net.Start("gg_team_select")
        net.WriteUInt(teamID, 16)
    net.SendToServer()
end

function PANEL:Init()
    self:Dock(FILL)
    self.Paint = function() end

    self.PlayersCard = self:CreateTeamCard("Игроки", 1, true)
    self.SpecCard = self:CreateTeamCard("Наблюдатель", 1002, false)
end

function PANEL:CreateTeamCard(title, teamID, isRandomModels)
    local holder = vgui.Create("DPanel", self)
    holder.Paint = function(pnl, w, h)
        local btn = pnl.Button
        local hover = IsValid(btn) and btn.HoverAnim or 0
        local isCurrent = IsValid(LocalPlayer()) and LocalPlayer():Team() == teamID

        local titleY = 20 - hover * 4
        local col = (hover > 0.1 or isCurrent) and color_text or color_text_dim

        draw.SimpleText(title, "GG.2", w / 2 + 2, titleY + 2, color_shadow, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(title, "GG.2", w / 2, titleY, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local btn = vgui.Create("DButton", holder)
    btn:SetText("")
    btn.HoverAnim = 0
    btn.NextModelSwitch = 0
    btn.LastModelIdx = 0
    btn.CurrentColorVec = Vector(1, 1, 1)

    local mdl = vgui.Create("DModelPanel", btn)
    mdl:Dock(FILL)
    mdl:SetMouseInputEnabled(false)
    mdl.Angles = Angle(0, 0, 0)

    if isRandomModels then
        local models = hmcd.Models
        mdl:SetModel(models[1])
        setup_model_idle(mdl.Entity)
        apply_inv_model_setup(mdl, mdl.Entity)
        if IsValid(mdl.Entity) then
            mdl.Entity.GetPlayerColor = function()
                return btn.CurrentColorVec
            end
        end
    else
        mdl:SetModel("models/player/gman_high.mdl")
        setup_model_idle(mdl.Entity)
        apply_inv_model_setup(mdl, mdl.Entity)
    end

    function mdl:LayoutEntity(ent)
        ent:SetAngles(self.Angles)
    end

    btn.ModelPanel = mdl
    holder.Button = btn

    btn.Think = function(s)
        local target = s:IsHovered() and 1 or 0
        s.HoverAnim = Lerp(FrameTime() * 12, s.HoverAnim, target)

        if isRandomModels then
            local now = SysTime()
            if now >= s.NextModelSwitch then
                s.NextModelSwitch = now + 0.1

                local models = hmcd.Models
                local idx = math.random(1, #models)
                if #models > 1 and idx == s.LastModelIdx then
                    idx = (idx % #models) + 1
                end
                s.LastModelIdx = idx

                s.CurrentColorVec = Vector(math.Rand(0, 1), math.Rand(0, 1), math.Rand(0, 1))

                local ent = s.ModelPanel.Entity
                if IsValid(ent) then
                    ent:SetModel(models[idx])
                    ent:InvalidateBoneCache()
                    setup_model_idle(ent)
                    ent.GetPlayerColor = function()
                        return s.CurrentColorVec
                    end
                    apply_inv_model_setup(s.ModelPanel, ent)
                else
                    s.ModelPanel:SetModel(models[idx])
                    setup_model_idle(s.ModelPanel.Entity)
                    if IsValid(s.ModelPanel.Entity) then
                        s.ModelPanel.Entity.GetPlayerColor = function()
                            return s.CurrentColorVec
                        end
                        apply_inv_model_setup(s.ModelPanel, s.ModelPanel.Entity)
                    end
                end
            end
        end

        if IsValid(s.ModelPanel) then
            s.ModelPanel:SetFOV(Lerp(s.HoverAnim, 15, 13.5))
        end
    end

    btn.Paint = function(s, w, h)
        local bgR = Lerp(s.HoverAnim, color_card_bg.r, color_card_hover.r)
        local bgG = Lerp(s.HoverAnim, color_card_bg.g, color_card_hover.g)
        local bgB = Lerp(s.HoverAnim, color_card_bg.b, color_card_hover.b)
        local bgA = Lerp(s.HoverAnim, color_card_bg.a, color_card_hover.a)

        surface.SetDrawColor(bgR, bgG, bgB, bgA)
        surface.DrawRect(0, 0, w, h)

        local cr, cg, cb = 255, 255, 255
        if isRandomModels then
            cr = s.CurrentColorVec.x * 255
            cg = s.CurrentColorVec.y * 255
            cb = s.CurrentColorVec.z * 255
        end

        local gradAlpha = Lerp(s.HoverAnim, 60, 175)
        local gradH = Lerp(s.HoverAnim, h * 0.4, h * 0.85)

        surface.SetMaterial(gu)
        surface.SetDrawColor(cr, cg, cb, gradAlpha)
        surface.DrawTexturedRect(0, h - gradH, w, gradH)
    end

    btn.PaintOver = function(s, w, h)
        local isCurrent = IsValid(LocalPlayer()) and LocalPlayer():Team() == teamID

        surface.SetDrawColor(105, 105, 105, 255)
        surface.DrawLine(0, 0, w, 0) -- Верх
        surface.DrawLine(0, 0, 0, h) -- Лево

        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawLine(w - 1, 0, w - 1, h) -- Право
        surface.DrawLine(0, h - 1, w, h - 1) -- Низ

        if isCurrent then
            draw.SimpleText("Выбрано", "GG.1", w / 2 + 1, h - 23, color_shadow, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Выбрано", "GG.1", w / 2, h - 24, color_accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    btn.DoClick = function()
        surface.PlaySound("gomigrad/vgui/csgo_ui_store_select.wav")
        select_team(teamID)
    end

    return holder
end

function PANEL:PerformLayout(w, h)
    local titleHeight = 46
    local cardW = 300
    local cardH = math.Clamp(math.floor(h * 0.78), 550, 900)
    local gap = 50

    local totalW = cardW * 2 + gap
    local totalH = cardH + titleHeight

    local startX = math.floor((w - totalW) / 2)
    local startY = math.floor((h - totalH) / 2)

    if IsValid(self.PlayersCard) then
        self.PlayersCard:SetSize(cardW, totalH)
        self.PlayersCard:SetPos(startX, startY)
        self.PlayersCard.Button:SetPos(0, titleHeight)
        self.PlayersCard.Button:SetSize(cardW, cardH)
    end

    if IsValid(self.SpecCard) then
        self.SpecCard:SetSize(cardW, totalH)
        self.SpecCard:SetPos(startX + cardW + gap, startY)
        self.SpecCard.Button:SetPos(0, titleHeight)
        self.SpecCard.Button:SetSize(cardW, cardH)
    end
end

vgui.Register("team_page", PANEL, "DPanel")
