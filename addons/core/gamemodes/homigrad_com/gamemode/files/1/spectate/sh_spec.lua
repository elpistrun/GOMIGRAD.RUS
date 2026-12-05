--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/1/spectate/sh_spec.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:12
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

if CLIENT then
    local gu = Material("vgui/gradient_up", "noclamp smooth")

    local espEnabled = false
    local flashlightEnabled = false
    local wasAltDown = false
    local wasFDown = false

    if IsValid(specFlashlight) then
        specFlashlight:Remove()
        specFlashlight = nil
    end

    specFlashlight = nil

    local function IsSpectating(ply)
        return IsValid(ply) and (not ply:Alive() or ply:Team() == 1002)
    end

    local function RemoveFlashlight()
        if IsValid(specFlashlight) then
            specFlashlight:Remove()
            specFlashlight = nil
        end
    end

    hook.Add("Think", "spec_toggles_and_flashlight", function()
        local localPly = LocalPlayer()
        if not IsValid(localPly) then return end

        if not IsSpectating(localPly) then
            if flashlightEnabled or IsValid(specFlashlight) then
                flashlightEnabled = false
                RemoveFlashlight()
            end
            wasAltDown = input.IsKeyDown(KEY_LALT)
            wasFDown = input.IsKeyDown(KEY_F)
            return
        end

        local canToggle = not gui.IsGameUIVisible() and not localPly:IsTyping() and not IsValid(vgui.GetKeyboardFocus())

        local altDown = input.IsKeyDown(KEY_LALT)
        if altDown and not wasAltDown and canToggle then
            espEnabled = not espEnabled
        end
        wasAltDown = altDown

        local fDown = input.IsKeyDown(KEY_F)
        if fDown and not wasFDown and canToggle then
            flashlightEnabled = not flashlightEnabled
            surface.PlaySound("items/flashlight1.wav")
        end
        wasFDown = fDown

        if flashlightEnabled then
            if not IsValid(specFlashlight) then
                specFlashlight = ProjectedTexture()
                specFlashlight:SetTexture("effects/flashlight001")
                specFlashlight:SetFarZ(1500)
                specFlashlight:SetNearZ(4)
                specFlashlight:SetFOV(160)
                specFlashlight:SetBrightness(0.1)
                specFlashlight:SetColor(color_white)
            end

            specFlashlight:SetPos(EyePos())
            specFlashlight:SetAngles(EyeAngles())
            specFlashlight:Update()
        else
            RemoveFlashlight()
        end
    end)

    hook.Add("HUDPaint", "draw_hud_spec", function()
        local ply = LocalPlayer()
        local x, y = ScrW(), ScrH()

        if not IsValid(ply) or ply:GetObserverMode() != OBS_MODE_CHASE then return end

        local target = ply:GetObserverTarget()

        if IsValid(target) and target:IsPlayer() then
            local nick = target:Nick()
            local hp = target:Health()

            local colVec = target:GetPlayerColor()
            local plyColor = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 200)

            surface.SetFont("GG.1")

            local titleText = "Наблюдаем за:"
            local titleW, titleH = surface.GetTextSize(titleText)
            local nickW, nickH = surface.GetTextSize(nick)

            local startY = y / 1.1
            local nickY = startY + titleH

            local paddingX = 20
            local bgW = nickW + paddingX
            local bgH = nickH

            local bgX = (x / 2) - (bgW / 2)

            surface.SetMaterial(gu)
            surface.SetDrawColor(plyColor)
            surface.DrawTexturedRect(bgX, nickY, bgW, bgH)

            draw.DrawText(titleText .. "\n" .. nick .. "\n Здоровье - " .. hp, "GG.1", x / 2, startY + 2, color_black, TEXT_ALIGN_CENTER)
            draw.DrawText(titleText .. "\n" .. nick .. "\n Здоровье - " .. hp, "GG.1", x / 2, startY, color_white, TEXT_ALIGN_CENTER)
        end
    end)

    local COLOR_HP_HIGH = Color(50, 255, 50, 255)
    local COLOR_HP_MID  = Color(255, 220, 50, 255)
    local COLOR_HP_LOW  = Color(255, 165, 0, 255)
    local COLOR_HP_CRIT = Color(255, 50, 50, 255)
    local COLOR_HP_BG   = Color(0, 0, 0, 180)

    hook.Add("HUDPaint", "draw_hud_esp_alt", function()
        if not espEnabled then return end

        local localPly = LocalPlayer()
        if not IsSpectating(localPly) then return end

        for _, ply in player.Iterator() do
            if IsValid(ply) and ply:IsPlayer() and ply:Alive() and ply != localPly then
                local pos = ply:GetPos()
                local screenPos = pos:ToScreen()

                if screenPos.visible then
                    local nick = ply:Nick()

                    local colVec = ply:GetPlayerColor()
                    local plyColor = Color(colVec.x * 255, colVec.y * 255, colVec.z * 255, 200)

                    surface.SetFont("GG.5")
                    local nickW, nickH = surface.GetTextSize(nick)

                    local paddingX = 20
                    local bgW = nickW + paddingX
                    local bgH = nickH

                    local bgX = screenPos.x - (bgW / 2)
                    local nickY = screenPos.y

                    surface.SetMaterial(gu)
                    surface.SetDrawColor(plyColor)
                    surface.DrawTexturedRect(bgX, nickY, bgW, bgH)

                    draw.SimpleText(nick, "GG.5", screenPos.x, screenPos.y + 2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    draw.SimpleText(nick, "GG.5", screenPos.x, screenPos.y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

                    local hp = ply:Health()
                    local maxHp = math.max(ply:GetMaxHealth(), 1)
                    local hpFrac = math.Clamp(hp / maxHp, 0, 1)

                    local hpColor
                    if hp < 20 then
                        hpColor = COLOR_HP_CRIT
                    elseif hp < 50 then
                        hpColor = COLOR_HP_LOW
                    elseif hp > 60 then
                        hpColor = COLOR_HP_HIGH
                    else
                        hpColor = COLOR_HP_MID
                    end

                    local barH = 2.5
                    local lineY = nickY + bgH

                    surface.SetDrawColor(COLOR_HP_BG)
                    surface.DrawRect(bgX, lineY, bgW, barH)

                    if hpFrac > 0 then
                        surface.SetDrawColor(hpColor)
                        surface.DrawRect(bgX, lineY, bgW * hpFrac, barH)
                    end
                end
            end
        end
    end)
    

    // cache
    local MAX_DIST_SQR = 350 * 350
    local FADE_SPEED = 10
    local TAG_OFFSET = Vector(0, 0, -15)

    local specAlpha = setmetatable({}, { __mode = "k" })
    local colShadow = Color(0, 0, 0, 0)
    local colText = Color(255, 255, 255, 0)
    local traceData = {
        mask = MASK_VISIBLE,
        filter = {}
    }

    hook.Add("HUDPaint", "DrawSpectatorTag", function()
        local localPly = LocalPlayer()
        if not IsValid(localPly) then return end

        local myEyePos = localPly:EyePos()
        local lerpRate = math.min(FrameTime() * FADE_SPEED, 1)

        for _, ply in player.Iterator() do
            if ply == localPly then continue end
            if ply:GetNoDraw() then return end

            local alpha = specAlpha[ply] or 0
            local isValidSpec = ply:Team() == 1002 and not ply:IsDormant()

            if not isValidSpec and alpha <= 0 then continue end

            local targetPos = ply:EyePos()
            local shouldShow = false

            if isValidSpec and myEyePos:DistToSqr(targetPos) <= MAX_DIST_SQR then
                traceData.start = myEyePos
                traceData.endpos = targetPos
                traceData.filter[1] = localPly
                traceData.filter[2] = ply

                shouldShow = not util.TraceLine(traceData).Hit
            end

            alpha = Lerp(lerpRate, alpha, shouldShow and 255 or 0)

            if alpha < 1 then
                specAlpha[ply] = nil
                continue
            end

            specAlpha[ply] = alpha

            local screenPos = (targetPos + TAG_OFFSET):ToScreen()
            if not screenPos.visible then continue end

            local a = math.Round(alpha)
            colShadow.a = a
            colText.a = a

            draw.SimpleText(
                "Наблюдатель",
                "GG.1",
                screenPos.x,
                screenPos.y + 2,
                colShadow,
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER
            )

            draw.SimpleText(
                "Наблюдатель",
                "GG.1",
                screenPos.x,
                screenPos.y,
                colText,
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER
            )
        end
    end)
end
