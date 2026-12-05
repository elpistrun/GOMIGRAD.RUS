--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/1/orgasm/cl_visual.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

gg = gg or {}
gg.DeathScreen = gg.DeathScreen or {
	DeadTime = nil,
	Spectating = false,
	Reason = ""
}

net.Receive("gg_DeathScreen_Info", function()
	local deathType = net.ReadUInt(2)

	if deathType == 0 then
		gg.DeathScreen.Reason = "Вы суициднулись"
	elseif deathType == 1 then
		local killer = net.ReadString()
		local weapon = net.ReadString()

		if string.StartWith(weapon, "#") then
			weapon = language.GetPhrase(weapon)
		end

		gg.DeathScreen.Reason = "Вас убил " .. killer .. " с помощью " .. weapon
	else
		gg.DeathScreen.Reason = "Вы убиты пропом"
	end
end)

local tab = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0
}

local blurMat    = Material("pp/blurscreen")
local gradLeft   = Material("gui/gradient")
local gradTop    = Material("gui/gradient_down")
local gradBottom = Material("gui/gradient_up")

local currentColour = 1
local currentBlur = 0
local currentRed = 0
local currentContrast = 1

local deathDarken = 0
local unconsciousDarken = 0
local painFlash = 0
local lastPain = 0

local function DrawScreenBlur(amount)
	cam.Start2D()
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(blurMat)

		for i = 1, 3 do
			blurMat:SetFloat("$blur", (i / 3) * amount)
			blurMat:Recompute()
			render.UpdateScreenEffectTexture()
			surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
		end
	cam.End2D()
end

local function DrawVignette(w, h, r, g, b, alpha, sizeFrac)
	if alpha <= 1 then return end
	local sw, sh = w * sizeFrac, h * sizeFrac

	surface.SetDrawColor(r, g, b, alpha)
	surface.SetMaterial(gradLeft)
	surface.DrawTexturedRect(0, 0, sw, h)
	surface.DrawTexturedRectUV(w - sw, 0, sw, h, 1, 0, 0, 1)

	surface.SetMaterial(gradTop)
	surface.DrawTexturedRect(0, 0, w, sh)

	surface.SetMaterial(gradBottom)
	surface.DrawTexturedRect(0, h - sh, w, sh)
end

local wasAlive = false
local hasSpawned = false

hook.Add("RenderScreenspaceEffects", "HealthPostProcessing", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local alive = ply:Alive()
	if alive then
		hasSpawned = true
	elseif not hasSpawned then
		return
	end

	if alive and not wasAlive then
		currentColour = 1
		currentBlur = 0
		currentRed = 0
		currentContrast = 1
		deathDarken = 0
		unconsciousDarken = 0
		painFlash = 0
		lastPain = 0
		gg.DeathScreen.DeadTime = nil
		gg.DeathScreen.Spectating = false
		gg.DeathScreen.Reason = ""
	end
	wasAlive = alive

	local targetColour = 1
	local targetBlur = 0
	local targetRed = 0
	local targetContrast = 1
	local targetDarken = 0
	local targetUnconscious = 0
	local useMotionBlur = false
	local speed = 4

	if not alive then
		painFlash = 0
		lastPain = 0

		if not gg.DeathScreen.DeadTime then
			gg.DeathScreen.DeadTime = CurTime()
			gg.DeathScreen.Spectating = false
		end

		if gg.DeathScreen.Spectating then
			speed = 6
		else
			targetColour = 0.15
			targetBlur = 4
			targetDarken = 1
			speed = 1.2
		end
	else
		local hp = ply:Health()
		if hp <= 30 then
			targetColour = 0.15
			targetBlur = 2.5
			useMotionBlur = true
		elseif hp <= 40 then
			targetColour = 0.35
			targetBlur = 1.5
		elseif hp <= 60 then
			targetColour = 0.6
		end

		local pain = ply:GetNWFloat("gg_Pain", 0)
		local unconscious = ply:GetNWBool("gg_Unconscious", false)
		local painFrac = math.Clamp(pain / 80, 0, 1)

		if pain > lastPain + 2 then
			painFlash = math.min(painFlash + (pain - lastPain) * 0.025, 1)
		end
		lastPain = pain
		painFlash = math.max(0, painFlash - FrameTime() * 1.8)

		local pulse = (math.sin(CurTime() * (3 + painFrac * 4.5)) * 0.5 + 0.5) * painFrac

		targetColour = math.min(targetColour, 1 - painFrac * 0.75)
		targetBlur = math.max(targetBlur, painFrac * 2.4 + painFlash * 1.6)
		targetRed = painFlash * 0.18 + pulse * 0.06
		targetContrast = 1 + painFrac * 0.22 + painFlash * 0.15

		if painFrac > 0.55 or painFlash > 0.35 then
			useMotionBlur = true
		end

		if unconscious then
			targetUnconscious = 1
			targetColour = 0.1
			targetBlur = 4
			speed = 2.5
		end
	end

	local ft = math.min(FrameTime() * speed, 1)
	currentColour = Lerp(ft, currentColour, targetColour)
	currentBlur = Lerp(ft, currentBlur, targetBlur)
	currentRed = Lerp(math.min(FrameTime() * 6, 1), currentRed, targetRed)
	currentContrast = Lerp(ft, currentContrast, targetContrast)
	deathDarken = Lerp(ft, deathDarken, targetDarken)
	unconsciousDarken = Lerp(math.min(FrameTime() * (targetUnconscious > 0 and 2.5 or 1.2), 1), unconsciousDarken, targetUnconscious)

	if currentColour < 0.99 or currentRed > 0.005 or currentContrast > 1.01 then
		tab["$pp_colour_colour"] = currentColour
		tab["$pp_colour_addr"] = currentRed
		tab["$pp_colour_contrast"] = currentContrast
		DrawColorModify(tab)
	end

	if currentBlur > 0.05 then
		DrawScreenBlur(currentBlur)
	end

	if useMotionBlur then
		DrawMotionBlur(0.20, 0.57, 0.05)
	end
end)

local deathSoundPlayed = false

hook.Add("HUDPaint", "DeathScreen_HUD", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not hasSpawned then return end

	local w, h = ScrW(), ScrH()

	if ply:Alive() then
		deathSoundPlayed = false

		local pain = ply:GetNWFloat("gg_Pain", 0)
		local painFrac = math.Clamp(pain / 80, 0, 1)

		if painFrac > 0.05 or painFlash > 0.02 then
			local pulse = math.sin(CurTime() * (3 + painFrac * 4.5)) * 0.5 + 0.5
			local redAlpha = math.Clamp((painFrac * (75 + pulse * 65)) + painFlash * 130, 0, 210)
			DrawVignette(w, h, 140, 10, 10, redAlpha, 0.16 + painFrac * 0.14)

			if painFrac > 0.45 then
				local darkAlpha = (painFrac - 0.45) / 0.55 * (120 + pulse * 50)
				DrawVignette(w, h, 0, 0, 0, darkAlpha, 0.25 + painFrac * 0.12)
			end
		end

		if unconsciousDarken > 0.01 then
			surface.SetDrawColor(0, 0, 0, math.Clamp(unconsciousDarken * 248, 0, 248))
			surface.DrawRect(0, 0, w, h)

			if unconsciousDarken > 0.4 then
				local breath = 0.65 + math.sin(CurTime() * 2.2) * 0.35
				local textAlpha = math.Clamp((unconsciousDarken - 0.4) / 0.6, 0, 1) * 220 * breath
				draw.SimpleText("Вы без сознания...", "GG.2", w / 2, h / 1.5, Color(220, 220, 220, textAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		return
	end

	if deathDarken > 0.01 then
		surface.SetDrawColor(0, 0, 0, math.Clamp(deathDarken * 200, 0, 200))
		surface.DrawRect(0, 0, w, h)
	end

	if gg.DeathScreen.Spectating or not gg.DeathScreen.DeadTime then return end

	if not deathSoundPlayed then
		surface.PlaySound("gomigrad/vgui/panorama/gameover_showpanel_01.wav")
		deathSoundPlayed = true
	end

	local elapsed = CurTime() - gg.DeathScreen.DeadTime

	if elapsed >= 1 then
		local titleAlpha = math.Clamp((elapsed - 1) / 0.6, 0, 1) * 255
		draw.SimpleText("МЕРТВ", "GG.7", w / 2, h / 2, Color(255, 0, 0, titleAlpha * 0.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("МЕРТВ", "GG.7", w / 2, h / 2 - 2, Color(255, 255, 255, titleAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		if gg.DeathScreen.Reason and gg.DeathScreen.Reason ~= "" then
			draw.SimpleText(gg.DeathScreen.Reason, "GG.1", w / 2, h / 2 + 102, Color(0, 0, 0, titleAlpha * 0.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(gg.DeathScreen.Reason, "GG.1", w / 2, h / 2 + 100, Color(235, 235, 235, titleAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	if elapsed >= 3 then
		local subAlpha = math.Clamp((elapsed - 3) / 0.6, 0, 1) * 255
		draw.SimpleText("Нажмите ЛКМ чтобы наблюдать за всеми", "GG.1", w / 2, h / 1.1, Color(0, 0, 0, subAlpha * 0.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Нажмите ЛКМ чтобы наблюдать за всеми", "GG.1", w / 2, h / 1.1, Color(235, 235, 235, subAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end)
