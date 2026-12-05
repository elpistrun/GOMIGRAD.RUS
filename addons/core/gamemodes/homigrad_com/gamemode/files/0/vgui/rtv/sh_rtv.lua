--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/rtv/sh_rtv.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:12
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

if SERVER then
    AddCSLuaFile()
end

RTV = RTV or {}

RTV.valid_group = {
    ["superadmin"] = true,
    ["admin"] = true,

    ["dsuperadmin"] = true,
    ["dadmin"] = true,

    ["operator"] = true,
    ["doperator"] = true,

    ["megasponsor"] = true,
}

RTV.BonusStarMaterial = "gomigrad/icons/models/star.png"

function RTV.HasBonusVote(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return RTV.valid_group[ply:GetUserGroup()] == true
end

function RTV.GetVoteWeight(ply)
    return RTV.HasBonusVote(ply) and 2 or 1
end

RTV.VoteDuration = 20
RTV.MaxMaps = 10
RTV.ChangeDelay = 3
RTV.CardSize = 270

RTV.IntroDuration = 8.85
RTV.VoteMusic = "gomigrad/vgui/rounds/golosovanie.wav"
RTV.VoteMusicVolume = 0.5
RTV.MusicFadeOut = 2.5

RTV.RequiredPercent  = 0.60  
RTV.MinPlayers       = 1     
RTV.InitialDelay     = 120   
RTV.ContinueCooldown = 180   
RTV.CountBots        = false

RTV_Blacklist_Maps = {
    "gm_flatgrass",
    "background01",
    "background02",
    "background03",
    "background04",
    "background05",
    "background06",
    "background07",
}

if CLIENT then

    local matStar     = Material(RTV.BonusStarMaterial, "smooth")

    local colBg       = Color(26, 26, 26, 225)
    local colCard     = Color(48, 48, 48, 240)
    local colFooter   = Color(32, 32, 32, 195)
    local colSub      = Color(185, 185, 195)
    local colWin      = Color(158, 255, 186)
    local colWinFill  = Color(80, 210, 120, 70)
    local colVoteFill = Color(255, 255, 255, 26)
    local colBarBg    = Color(255, 255, 255, 30)

    local T_BG_FADE      = 0.45 -- затемнение экрана
    local T_CHANGE_IN    = 0.9 -- появление "СМЕНА КАРТЫ"
    local T_CHANGE_IN_D  = 0.30
    local T_CHANGE_OUT   = 5.75 -- ровно через 2 сек после полного появления
    local T_CHANGE_OUT_D = 0.30
    local T_ROWS_START   = 6.5 -- выезд 1-2 ряда
    local T_ROWS_DUR     = 0.65
    local T_EXTRA_START  = 7.75 -- выезд кнопок ПРОДОЛЖИТЬ и RANDOM
    local T_EXTRA_DUR    = 0.55
    local T_VOTE_IN      = RTV.IntroDuration -- появление "ГОЛОСОВАНИЕ!"
    local T_VOTE_IN_D    = 0.45
    local T_VOTE_OUT     = 10.8 -- увеличение на весь экран и исчезновение
    local T_VOTE_OUT_D   = 0.25 -- финиш на 5.60 сек (RTV.IntroDuration)

    local lastBannerH = 0
    local musicSession = 0

    local function EnsureBannerFont(sh)
        if lastBannerH == sh then return end
        lastBannerH = sh

        surface.CreateFont("RTV.Banner", {
            font = "TheSans Veolia W8 ExtraBold",
            size = math.Clamp(math.floor(sh * 0.085), 56, 110),
            weight = 800,
            extended = true,
            antialias = true,
        })
    end

    local function EaseOutCubic(t)
        return 1 - (1 - t) ^ 3
    end

    local function EaseInCubic(t)
        return t * t * t
    end

    local function EaseOutBack(t)
        local c1 = 1.70158
        local c3 = c1 + 1
        return 1 + c3 * ((t - 1) ^ 3) + c1 * ((t - 1) ^ 2)
    end

    local function DrawMatrixText(text, font, cx, cy, alpha, scale)
        if alpha <= 1 then return end

        local mat = Matrix()
        mat:Translate(Vector(cx, cy, 0))
        mat:Scale(Vector(scale, scale, 1))
        mat:Translate(Vector(-cx, -cy, 0))

        render.PushFilterMag(TEXFILTER.ANISOTROPIC)
        render.PushFilterMin(TEXFILTER.ANISOTROPIC)
        cam.PushModelMatrix(mat)
            draw.SimpleText(text, font, cx + 3, cy + 3, Color(0, 0, 0, math.floor(alpha * 0.65)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(text, font, cx, cy, Color(255, 255, 255, math.floor(alpha)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.PopModelMatrix()
        render.PopFilterMin()
        render.PopFilterMag()
    end

    local function StopVoteMusic()
        hook.Remove("Think", "RTV_MusicControl")
        if IsValid(RTV.MusicChannel) then
            RTV.MusicChannel:Stop()
        end
        RTV.MusicChannel = nil
    end

    local function StartVoteMusic()
        StopVoteMusic()

        if not RTV.VoteMusic or RTV.VoteMusic == "" then return end

        musicSession = musicSession + 1
        local curSession = musicSession

        local path = RTV.VoteMusic
        if not string.StartWith(path, "sound/") then
            path = "sound/" .. path
        end

        sound.PlayFile(path, "noplay", function(chan)
            if not IsValid(chan) then return end

            if curSession ~= musicSession or not IsValid(RTV.Panel) or RTV.Finished then
                chan:Stop()
                return
            end

            RTV.MusicChannel = chan
            chan:EnableLooping(true)
            chan:SetVolume(0)
            chan:Play()

            local fadeStart = SysTime()
            local fadeDur = T_BG_FADE
            local targetVol = RTV.VoteMusicVolume or 0.5

            hook.Add("Think", "RTV_MusicControl", function()
                if not IsValid(RTV.MusicChannel) then
                    hook.Remove("Think", "RTV_MusicControl")
                    return
                end

                local frac = math.Clamp((SysTime() - fadeStart) / fadeDur, 0, 1)
                RTV.MusicChannel:SetVolume(targetVol * frac)

                if frac >= 1 then
                    hook.Remove("Think", "RTV_MusicControl")
                end
            end)
        end)
    end

    local function FadeOutVoteMusic(fadeDur)
        musicSession = musicSession + 1
        fadeDur = math.max(0.1, fadeDur or RTV.MusicFadeOut or 2.5)

        if not IsValid(RTV.MusicChannel) then
            hook.Remove("Think", "RTV_MusicControl")
            return
        end

        local startVol = RTV.MusicChannel:GetVolume()
        local startTime = SysTime()

        hook.Add("Think", "RTV_MusicControl", function()
            if not IsValid(RTV.MusicChannel) then
                hook.Remove("Think", "RTV_MusicControl")
                return
            end

            local frac = math.Clamp((SysTime() - startTime) / fadeDur, 0, 1)
            RTV.MusicChannel:SetVolume(Lerp(frac, startVol, 0))

            if frac >= 1 then
                RTV.MusicChannel:Stop()
                RTV.MusicChannel = nil
                hook.Remove("Think", "RTV_MusicControl")
            end
        end)
    end

    local function LoadMapThumb(mapName)
        local path = "maps/thumb/" .. mapName .. ".png"
        if file.Exists(path, "GAME") then
            return Material(path, "smooth")
        end
    end

    local function OpenVoteMenu(duration, maps)
        if IsValid(RTV.Panel) then
            RTV.Panel:Remove()
        end

        local continueIdx = #maps + 1
        local randomIdx = #maps + 2

        RTV.Duration = duration
        RTV.EndTime = 0
        RTV.VotingActive = false
        RTV.Maps = maps
        RTV.Votes = {}
        RTV.Voters = {}
        RTV.TotalVotes = 0
        RTV.Selected = nil
        RTV.Finished = false
        RTV.Winner = nil
        RTV.WinnerMap = nil

        for i = 1, randomIdx do
            RTV.Votes[i] = 0
            RTV.Voters[i] = {}
        end

        local sw, sh = ScrW(), ScrH()
        EnsureBannerFont(sh)

        local cols = 5
        local rows = math.ceil(#maps / cols)
        local extraRow = rows
        local totalRows = extraRow + 1

        local barH = math.max(6, math.floor(sh * 0.006))
        local pad = 20
        local gap = 14

        local maxW = math.floor((sw - pad * 2 - gap * (cols - 1)) / cols)
        local maxH = math.floor((sh - barH - pad * 2 - gap * (totalRows - 1)) / totalRows)
        local size = math.min(RTV.CardSize or 270, maxW, maxH)
        local compact = sh < 850 or size < 220

        local startX = math.floor((sw - (size * cols + gap * (cols - 1))) / 2)
        local startY = barH + pad

        local textPad = compact and 12 or 18
        local footerH = compact and 50 or 68
        local voteFont = compact and "GG.1" or "GG.2"
        local actionFont = GetSizeFont("ПРОДОЛЖИТЬ", size - textPad * 2 - 48, compact)

        local frame = vgui.Create("EditablePanel")
        frame:SetSize(sw, sh)
        frame:SetPos(0, 0)
        frame:MakePopup()
        frame:SetKeyboardInputEnabled(false)

        local current_theme = gg.CurrentTheme or "default"
        local theme_cfg = gg.EventThemes[current_theme] or gg.EventThemes["default"]

        if theme_cfg.effect_frame then
            gg.ApplyThemeEffect(frame, theme_cfg.effect_frame)
        end

        frame.StartTime = SysTime()

        RTV.Panel = frame

        StartVoteMusic()

        local animatedCards = {}
        local cardButtons = {}

        frame.OnRemove = function(self)
            if RTV.Panel == self then
                RTV.Panel = nil
                RTV.RefreshCardAvatars = nil
            end
            if not RTV.Finished then
                StopVoteMusic()
            end
        end

        frame.Think = function(self)
            local elapsed = SysTime() - self.StartTime

            for _, item in ipairs(animatedCards) do
                if IsValid(item.panel) and not item.done then
                    local frac = math.Clamp((elapsed - item.animStart) / item.animDur, 0, 1)
                    local eased = EaseOutCubic(frac)
                    item.panel:SetPos(math.Round(Lerp(eased, item.startX, item.targetX)), item.targetY)

                    if frac >= 1 then
                        item.done = true
                    end
                end
            end

            if not RTV.VotingActive and not RTV.Finished and elapsed >= RTV.IntroDuration then
                RTV.VotingActive = true
                RTV.EndTime = CurTime() + RTV.Duration

                for _, item in ipairs(animatedCards) do
                    if IsValid(item.panel) then
                        item.panel:SetCursor("hand")
                    end
                end
            end
        end

        frame.Paint = function(self, w, h)
            local elapsed = SysTime() - self.StartTime
            local bgFrac = math.Clamp(elapsed / T_BG_FADE, 0, 1)
            -- оно существует?
            Derma_DrawBackgroundBlur(self, self.StartTime)

            --surface.SetDrawColor(colBg.r, colBg.g, colBg.b, math.floor(colBg.a * bgFrac))
            --surface.DrawRect(0, 0, w, h)

            if RTV.VotingActive or RTV.Finished then
                surface.SetDrawColor(colBarBg)
                surface.DrawRect(0, 0, w, barH)

                local left = RTV.Finished and 0 or math.max(0, RTV.EndTime - CurTime())
                local frac = math.Clamp(left / RTV.Duration, 0, 1)

                surface.SetDrawColor(color_white)
                surface.DrawRect(0, 0, math.floor(w * frac), barH)
            end
        end

        frame.PaintOver = function(self, w, h)
            local elapsed = SysTime() - self.StartTime
            local cx, cy = w * 0.5, h * 0.5

            if elapsed >= T_CHANGE_IN and elapsed <= (T_CHANGE_OUT + T_CHANGE_OUT_D) then
                local alpha = 255
                local scale = 1

                if elapsed < T_CHANGE_IN + T_CHANGE_IN_D then
                    local f = math.Clamp((elapsed - T_CHANGE_IN) / T_CHANGE_IN_D, 0, 1)
                    alpha = 255 * EaseOutCubic(f)
                    scale = Lerp(EaseOutCubic(f), 0.9, 1.0)
                elseif elapsed >= T_CHANGE_OUT then
                    local f = math.Clamp((elapsed - T_CHANGE_OUT) / T_CHANGE_OUT_D, 0, 1)
                    alpha = 255 * (1 - EaseInCubic(f))
                    scale = Lerp(EaseInCubic(f), 1.0, 1.08)
                end

                DrawMatrixText("СМЕНА КАРТЫ", "RTV.Banner", cx, cy, alpha, scale)
            end

            if elapsed >= T_VOTE_IN and elapsed <= (T_VOTE_OUT + T_VOTE_OUT_D) then
                local alpha = 255
                local scale = 1
                local dimAlpha = 110

                if elapsed < T_VOTE_IN + T_VOTE_IN_D then
                    local f = math.Clamp((elapsed - T_VOTE_IN) / T_VOTE_IN_D, 0, 1)
                    local eased = EaseOutCubic(f)
                    alpha = 255 * f
                    scale = Lerp(eased, 8.5, 1.0)
                    dimAlpha = 110 * f
                elseif elapsed >= T_VOTE_OUT then
                    local f = math.Clamp((elapsed - T_VOTE_OUT) / T_VOTE_OUT_D, 0, 1)
                    local eased = EaseInCubic(f)
                    alpha = 255 * (1 - f)
                    scale = Lerp(eased, 1.0, 0.72)
                    dimAlpha = 110 * (1 - f)
                end

                if dimAlpha > 1 then
                    surface.SetDrawColor(0, 0, 0, math.floor(dimAlpha))
                    surface.DrawRect(0, 0, w, h)
                end

                DrawMatrixText("ГОЛОСОВАНИЕ!", "RTV.Banner", cx, cy, alpha, scale)
            end

            local hovered = vgui.GetHoveredPanel()
            if IsValid(hovered) and hovered.GetRTVTooltip then
                local tip = hovered:GetRTVTooltip()
                if tip and tip ~= "" then
                    surface.SetFont("GG.6")
                    local tw, th = surface.GetTextSize(tip)
                    local padX, padY = 8, 4
                    local bw, bh = tw + padX * 2, th + padY * 2

                    local sx, sy = hovered:LocalToScreen(hovered:GetWide() * 0.5, 0)
                    local lx, ly = self:ScreenToLocal(sx, sy)

                    local tx = math.Clamp(math.floor(lx - bw * 0.5), 8, w - bw - 8)
                    local ty = math.floor(ly - bh - 6)
                    if ty < 8 then
                        ty = math.floor(ly + hovered:GetTall() + 6)
                    end

                    surface.SetDrawColor(20, 20, 20, 240)
                    surface.DrawRect(tx, ty, bw, bh)

                    surface.SetDrawColor(95, 95, 95, 220)
                    surface.DrawOutlinedRect(tx, ty, bw, bh, 1)

                    draw.SimpleText(tip, "GG.6", tx + padX, ty + padY + 1, Color(0, 0, 0, 210), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    draw.SimpleText(tip, "GG.6", tx + padX, ty + padY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                end
            end
        end

        local current_theme = gg.CurrentTheme or "default"
        local theme_cfg = gg.EventThemes[current_theme] or gg.EventThemes["default"]

        if theme_cfg.effect_frame then
            gg.ApplyThemeEffect(frame, theme_cfg.effect_frame)
        end

        local mapMats = {}
        local mapFonts = {}
        local mapMatsByName = {}
        local mapFontsByName = {}

        for i, mapName in ipairs(maps) do
            local mat = LoadMapThumb(mapName)
            local font = GetSizeFont(mapName, size - textPad * 2, compact)

            mapMats[i] = mat
            mapFonts[i] = font
            mapMatsByName[mapName] = mat
            mapFontsByName[mapName] = font
        end

        local avSize = compact and 28 or 37
        local avGap = compact and 4 or 5
        local avAvailW = size - textPad * 2
        local avTopLimit = textPad + (compact and 30 or 40)
        local avBottomY = size - footerH - (compact and 8 or 10)
        local avPerRow = math.max(1, math.floor((avAvailW + avGap) / (avSize + avGap)))
        local avMaxRows = math.max(1, math.floor((avBottomY - avTopLimit + avGap) / (avSize + avGap)))
        local avMaxSlots = avPerRow * avMaxRows

        local function UpdateCardAvatars(btn, idx)
            if not IsValid(btn) then return end

            local voters = RTV.Voters[idx] or {}
            local entries = {}
            local sigParts = {}

            for _, voter in ipairs(voters) do
                local ply = voter.ply
                if IsValid(ply) then
                    entries[#entries + 1] = { ply = ply, isStar = false }
                    sigParts[#sigParts + 1] = ply:EntIndex() .. (voter.isBonus and ":2" or ":1")

                    if voter.isBonus then
                        entries[#entries + 1] = { ply = ply, isStar = true }
                    end
                end
            end

            local sig = table.concat(sigParts, ",")
            if btn.LastVoterSig == sig then return end
            btn.LastVoterSig = sig

            if btn.AvatarPanels then
                for _, pnl in ipairs(btn.AvatarPanels) do
                    if IsValid(pnl) then
                        pnl:Remove()
                    end
                end
            end
            btn.AvatarPanels = {}

            local count = #entries
            if count == 0 then return end

            local hasOverflow = count > avMaxSlots
            local showCount = hasOverflow and (avMaxSlots - 1) or count

            for i = 1, showCount do
                local entry = entries[i]
                local ply = entry and entry.ply
                if IsValid(ply) then
                    local slot = i - 1
                    local col = slot % avPerRow
                    local row = math.floor(slot / avPerRow)
                    local ax = textPad + col * (avSize + avGap)
                    local ay = avBottomY - avSize - row * (avSize + avGap)

                    local holder = vgui.Create("DPanel", btn)
                    holder:SetSize(avSize, avSize)
                    holder:SetPos(ax, ay)
                    holder:SetMouseInputEnabled(true)
                    holder:SetCursor((RTV.VotingActive and not RTV.Finished) and "hand" or "arrow")

                    holder.OnCursorEntered = function(self)
                        self:SetCursor((RTV.VotingActive and not RTV.Finished) and "hand" or "arrow")
                    end

                    holder.OnMousePressed = function(_, code)
                        if code == MOUSE_LEFT and IsValid(btn) then
                            btn:DoClick()
                        end
                    end

                    holder.GetRTVTooltip = function()
                        return IsValid(ply) and ply:Nick() or ""
                    end

                    if entry.isStar then
                        holder.Paint = function(self, w, h)
                            surface.SetMaterial(matStar)
                            surface.SetDrawColor(255, 255, 255, 255)
                            surface.DrawTexturedRect(2, 2, w - 4, h - 4)
                        end
                    else
                        holder.Paint = function(self, w, h)
                            --surface.SetDrawColor(20, 20, 20, 0)
                            --surface.DrawRect(0, 0, w, h)
                        end

                        local av = vgui.Create("AvatarImage", holder)
                        av:SetPos(1, 1)
                        av:SetSize(avSize - 2, avSize - 2)
                        av:SetPlayer(ply, 32)
                        av:SetMouseInputEnabled(false)
                    end

                    holder.PaintOver = function(self, w, h)
                        if self:IsHovered() then
                            surface.SetDrawColor(color_white)
                        else
                            surface.SetDrawColor(20, 20, 20, 0)
                        end
                        surface.DrawOutlinedRect(0, 0, w, h, 1)
                    end

                    table.insert(btn.AvatarPanels, holder)
                end
            end

            if hasOverflow then
                local slot = avMaxSlots - 1
                local col = slot % avPerRow
                local row = math.floor(slot / avPerRow)
                local ax = textPad + col * (avSize + avGap)
                local ay = avBottomY - avSize - row * (avSize + avGap)
                local extraCount = count - showCount

                local more = vgui.Create("DPanel", btn)
                more:SetSize(avSize, avSize)
                more:SetPos(ax, ay)
                more:SetMouseInputEnabled(true)
                more:SetCursor((RTV.VotingActive and not RTV.Finished) and "hand" or "arrow")

                more.OnCursorEntered = function(self)
                    self:SetCursor((RTV.VotingActive and not RTV.Finished) and "hand" or "arrow")
                end

                more.OnMousePressed = function(_, code)
                    if code == MOUSE_LEFT and IsValid(btn) then
                        btn:DoClick()
                    end
                end

                more.GetRTVTooltip = function()
                    local names = {}
                    local seen = {}
                    for i = showCount + 1, count do
                        local p = entries[i] and entries[i].ply
                        if IsValid(p) and not seen[p] then
                            seen[p] = true
                            names[#names + 1] = p:Nick()
                        end
                    end
                    return table.concat(names, ", ")
                end

                more.Paint = function(self, w, h)
                    surface.SetDrawColor(30, 30, 30, 235)
                    surface.DrawRect(0, 0, w, h)

                    surface.SetDrawColor(self:IsHovered() and color_white or Color(90, 90, 90, 200))
                    surface.DrawOutlinedRect(0, 0, w, h, 1)

                    draw.SimpleText("+" .. extraCount, "GG.6", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end

                table.insert(btn.AvatarPanels, more)
            end
        end

        RTV.RefreshCardAvatars = function()
            for idx, btn in pairs(cardButtons) do
                UpdateCardAvatars(btn, idx)
            end
        end

        local function CreateCardButton(idx, targetX, targetY, offsetX, animStart, animDur, getDisplay)
            local btn = vgui.Create("DButton", frame)
            btn:SetText("")
            btn:SetSize(size, size)
            btn:SetPos(targetX + offsetX, targetY)
            btn:SetCursor("arrow")
            btn.Hover = 0

            cardButtons[idx] = btn

            table.insert(animatedCards, {
                panel = btn,
                startX = targetX + offsetX,
                targetX = targetX,
                targetY = targetY,
                animStart = animStart,
                animDur = animDur,
                done = false,
            })

            btn.Paint = function(self, w, h)
                local mat, mapName, mapFont, headerText = getDisplay(self)
                local hovered = (self:IsHovered() or self:IsChildHovered()) and RTV.VotingActive and not RTV.Finished
                local selected = RTV.Selected == idx
                local winner = RTV.Finished and RTV.Winner == idx

                self.Hover = Lerp(FrameTime() * 12, self.Hover, hovered and 1 or 0)

                surface.SetDrawColor(colCard)
                surface.DrawRect(0, 0, w, h)

                if mat then
                    surface.SetMaterial(mat)
                    surface.SetDrawColor(255, 255, 255, 75)
                    surface.DrawTexturedRect(0, 0, w, h)
                end

                surface.SetDrawColor(colFooter)
                surface.DrawRect(0, h - footerH, w, footerH)

                if self.Hover > 0 then
                    surface.SetDrawColor(255, 255, 255, 20 * self.Hover)
                    surface.DrawRect(0, 0, w, h)
                end

                local votes = RTV.Votes[idx] or 0
                if RTV.TotalVotes > 0 and votes > 0 then
                    surface.SetDrawColor(winner and colWinFill or colVoteFill)
                    surface.DrawRect(0, 0, math.floor(w * (votes / RTV.TotalVotes)), h)
                end

                if winner then
                    surface.SetDrawColor(colWin)
                    surface.DrawRect(0, h - 4, w, 4)
                    surface.DrawOutlinedRect(0, 0, w, h, 2)
                elseif selected then
                    surface.SetDrawColor(color_white)
                    surface.DrawRect(0, h - 4, w, 4)
                    surface.DrawOutlinedRect(0, 0, w, h, 2)
                else
                    surface.SetDrawColor(58, 58, 58, 190)

                    surface.DrawLine(0, 0, w, 0)
                    surface.DrawLine(0, 0, 0, h)

                    surface.SetDrawColor(0, 0, 0, 255)
                    surface.DrawLine(w - 1, 0, w - 1, h)
                    surface.DrawLine(0, h - 1, w, h - 1)
                end

                local status = "0%"
                if winner then
                    status = "ПОБЕДИТЕЛЬ"
                elseif selected then
                    status = "ВАШ ВЫБОР"
                elseif RTV.TotalVotes > 0 then
                    status = math.Round((votes / RTV.TotalVotes) * 100) .. "%"
                end

                if headerText then
                    draw.SimpleText(headerText, actionFont, textPad, textPad - 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                end

                draw.SimpleText(votes, voteFont, w - textPad, textPad - 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                draw.SimpleText(mapName, mapFont, textPad, h - footerH + (compact and 17 or 24), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(status, "GG.6", textPad, h - (compact and 13 or 18), colSub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            btn.DoClick = function()
                if not RTV.VotingActive or RTV.Finished then return end
                RTV.Selected = idx
                surface.PlaySound("ui/buttonclick.wav")

                net.Start("RTV_CastVote")
                    net.WriteUInt(idx, 8)
                net.SendToServer()
            end

            return btn
        end

        for i, mapName in ipairs(maps) do
            local col = (i - 1) % cols
            local row = math.floor((i - 1) / cols)
            local x = startX + col * (size + gap)
            local y = startY + row * (size + gap)
            local offsetX = (row % 2 == 0) and -sw or sw

            CreateCardButton(i, x, y, offsetX, T_ROWS_START, T_ROWS_DUR, function()
                return mapMats[i], mapName, mapFonts[i]
            end)
        end

        local extraY = startY + extraRow * (size + gap)

        local currentMap = game.GetMap()
        local currentMat = LoadMapThumb(currentMap)
        local currentFont = GetSizeFont(currentMap, size - textPad * 2, compact)

        CreateCardButton(continueIdx, startX, extraY, -sw, T_EXTRA_START, T_EXTRA_DUR, function()
            return currentMat, currentMap, currentFont, "ПРОДОЛЖИТЬ"
        end)

        local randomCol = (#maps > cols) and ((#maps - 1) % cols) or (cols - 1)
        if randomCol == 0 then
            randomCol = 1
        end

        local randBtn = CreateCardButton(randomIdx, startX + randomCol * (size + gap), extraY, sw, T_EXTRA_START, T_EXTRA_DUR, function(self)
            if RTV.Finished and RTV.Winner == randomIdx and RTV.WinnerMap and RTV.WinnerMap ~= "" then
                local winMap = RTV.WinnerMap
                local winFont = mapFontsByName[winMap] or GetSizeFont(winMap, size - textPad * 2, compact)
                return mapMatsByName[winMap], winMap, winFont, "RANDOM"
            end

            if not RTV.Finished and #maps > 0 and SysTime() >= self.NextSwitch then
                self.NextSwitch = SysTime() + 0.1

                if #maps > 1 then
                    local nextIdx = math.random(#maps - 1)
                    if nextIdx >= self.RandIdx then
                        nextIdx = nextIdx + 1
                    end
                    self.RandIdx = nextIdx
                else
                    self.RandIdx = 1
                end
            end

            local rIdx = self.RandIdx
            return mapMats[rIdx], maps[rIdx] or "", mapFonts[rIdx] or voteFont, "RANDOM"
        end)

        randBtn.RandIdx = (#maps > 0) and math.random(#maps) or 1
        randBtn.NextSwitch = SysTime() + 0.1
    end

    net.Receive("RTV_StartVote", function()
        local duration = net.ReadFloat()
        local count = net.ReadUInt(8)
        local maps = {}

        for i = 1, count do
            maps[i] = net.ReadString()
        end

        OpenVoteMenu(duration, maps)
    end)

    net.Receive("RTV_UpdateVotes", function()
        local count = net.ReadUInt(8)
        local total = 0

        RTV.Votes = {}
        RTV.Voters = {}

        for i = 1, count do
            local c = net.ReadUInt(16)
            local list = {}
            local voteSum = 0

            for j = 1, c do
                local ply = net.ReadEntity()
                local isBonus = net.ReadBool()
                if IsValid(ply) and ply:IsPlayer() then
                    table.insert(list, {
                        ply = ply,
                        isBonus = isBonus,
                    })
                    voteSum = voteSum + (isBonus and 2 or 1)
                end
            end

            RTV.Voters[i] = list
            RTV.Votes[i] = voteSum
            total = total + voteSum
        end

        RTV.TotalVotes = total

        if RTV.RefreshCardAvatars then
            RTV.RefreshCardAvatars()
        end
    end)

    net.Receive("RTV_EndVote", function()
        RTV.Winner = net.ReadUInt(8)
        RTV.WinnerMap = net.ReadString()
        RTV.Finished = true

        FadeOutVoteMusic(RTV.MusicFadeOut)
        surface.PlaySound("buttons/button14.wav")

        timer.Simple(RTV.ChangeDelay, function()
            if IsValid(RTV.Panel) then
                RTV.Panel:Remove()
            end
        end)
    end)
end
