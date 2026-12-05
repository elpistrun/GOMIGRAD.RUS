--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/0/vgui/voice/cl_voice.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

if SERVER then return end

local VOICE_PANELS = {}
local BLUR_MAT = Material("pp/blurscreen")
local CIRCLE_MAT = Material("gomigrad/icons/models/circle.png")

local CFG = {
	RightMargin = 80,   -- Отступ от правого края экрана
	BottomMargin = 80,  -- Отступ от нижнего края экрана

	RowWidth = 220,     -- Ширина плашки plyRow
	RowHeight = 40,     -- Высота плашки и размер стороны аватарки

	AvatarGap = 5,      -- Дистанция между аватаркой и plyRow
	RowSpacing = 6,     -- Вертикальный отступ между говорящими игроками
	BlurAmount = 4,     -- Сила локального блюра
	BgColor = Color(44, 44, 44, 175),
	DeadBgColor = Color(150, 35, 35, 175),

	CircleVoiceMult = 15,
	CircleColor = Color(255, 255, 255, 140)
}

local function DrawPanelBlur(panel, amount)
	local x, y = panel:LocalToScreen(0, 0)
	local scrW, scrH = ScrW(), ScrH()

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(BLUR_MAT)

	for i = 1, 3 do
		BLUR_MAT:SetFloat("$blur", (i / 3) * (amount or 4))
		BLUR_MAT:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
	end
end

local function DrawBevelBorder(w, h)
	surface.SetDrawColor(105, 105, 105)
	surface.DrawLine(0, 0, w, 0) -- Верх
	surface.DrawLine(0, 0, 0, h) -- Лево

	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawLine(w - 1, 0, w - 1, h)
	surface.DrawLine(0, h - 1, w, h - 1)
end

local PANEL = {}

function PANEL:Init()
	local avatarSize = CFG.RowHeight
	local totalW = avatarSize + CFG.AvatarGap + CFG.RowWidth

	self:SetSize(totalW, CFG.RowHeight)
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)

	self.Alpha = 0
	self.TargetAlpha = 255
	self.Nick = ""
	self.VoiceVol = 0
	self.IsAlive = true

	self.avatarBox = vgui.Create("DPanel", self)
	self.avatarBox:SetPos(0, 0)
	self.avatarBox:SetSize(avatarSize, avatarSize)
	self.avatarBox.Paint = function(pnl, w, h)
	end

	self.avatar = vgui.Create("AvatarImage", self.avatarBox)
	self.avatar:SetPos(1, 1)
	self.avatar:SetSize(avatarSize - 2, avatarSize - 2)

	self.plyRow = vgui.Create("DPanel", self)
	self.plyRow:SetPos(avatarSize + CFG.AvatarGap, 0)
	self.plyRow:SetSize(CFG.RowWidth, CFG.RowHeight)
	self.plyRow.Paint = function(pnl, w, h)
		DrawPanelBlur(pnl, CFG.BlurAmount)

		surface.SetDrawColor(self.IsAlive and CFG.BgColor or CFG.DeadBgColor)
		surface.DrawRect(0, 0, w, h)

		DrawBevelBorder(w, h)

		local nick = self.Nick
		local cx, cy = w * 0.5, h * 0.5

		draw.SimpleText(nick, "GG.5", cx + 2, cy + 2, Color(0, 0, 0, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(nick, "GG.5", cx, cy, Color(255, 255, 255, 245), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function PANEL:Paint(w, h) end

function PANEL:Setup(ply)
	self.Player = ply
	self.Nick = IsValid(ply) and ply:Nick() or "Unknown"
	self.IsAlive = IsValid(ply) and ply:Alive() or false
	self.avatar:SetPlayer(ply, 64)
end

function PANEL:Think()
	local ft = FrameTime()
	self.Alpha = Lerp(math.Clamp(ft * 14, 0, 1), self.Alpha, self.TargetAlpha)
	self:SetAlpha(math.Clamp(self.Alpha, 0, 255))

	local rawVol = 0
	if IsValid(self.Player) then
		self.Nick = self.Player:Nick()
		self.IsAlive = self.Player:Alive()
		rawVol = self.Player:VoiceVolume()
	elseif self.TargetAlpha > 0 then
		self.TargetAlpha = 0
	end

	local volSpeed = rawVol > self.VoiceVol and 24 or 12
	self.VoiceVol = Lerp(math.Clamp(ft * volSpeed, 0, 1), self.VoiceVol, rawVol)

	if self.TargetAlpha == 0 and self.Alpha <= 2 then
		if IsValid(self.Player) and VOICE_PANELS[self.Player] == self then
			VOICE_PANELS[self.Player] = nil
		end
		self:Remove()
	end
end

vgui.Register("CustomVoiceRow", PANEL, "DPanel")

local function UpdateVoiceLayout(instant)
	local scrW, scrH = ScrW(), ScrH()
	local index = 0
	local ft = FrameTime()

	for ply, pnl in pairs(VOICE_PANELS) do
		if not IsValid(pnl) then
			VOICE_PANELS[ply] = nil
			continue
		end

		local targetX = scrW - CFG.RightMargin - pnl:GetWide()
		local targetY = scrH - CFG.BottomMargin - CFG.RowHeight - index * (CFG.RowHeight + CFG.RowSpacing)

		if instant or not pnl.CurY then
			pnl.CurY = targetY
		else
			pnl.CurY = Lerp(math.Clamp(ft * 14, 0, 1), pnl.CurY, targetY)
		end

		pnl:SetPos(targetX, math.Round(pnl.CurY))
		index = index + 1
	end
end

local function DrawVoiceCircles()
	surface.SetMaterial(CIRCLE_MAT)

	local baseSize = CFG.RowHeight - 2
	local halfAvatar = CFG.RowHeight * 0.5
	local col = CFG.CircleColor

	for ply, pnl in pairs(VOICE_PANELS) do
		if not IsValid(pnl) then continue end

		local alphaFrac = math.Clamp((pnl.Alpha or 0) / 255, 0, 1)
		if alphaFrac <= 0.01 then continue end

		local vol = pnl.VoiceVol or 0
		local size = baseSize + (CFG.RowHeight * vol * CFG.CircleVoiceMult)

		local x, y = pnl:GetPos()
		local cx = x + halfAvatar
		local cy = y + halfAvatar

		surface.SetDrawColor(col.r, col.g, col.b, col.a * alphaFrac)
		surface.DrawTexturedRect(cx - size * 0.5, cy - size * 0.5, size, size)
	end
end

hook.Add("HUDPaint", "CustomVoice_Layout", function()
	UpdateVoiceLayout(false)
	DrawVoiceCircles()
end)

local function DisableDefaultVoice()
	if IsValid(g_VoicePanelList) then
		g_VoicePanelList:Remove()
	end

	if GAMEMODE then
		GAMEMODE.PlayerStartVoice = function() return true end
		GAMEMODE.PlayerEndVoice = function() return true end
	end
end

hook.Add("InitPostEntity", "CustomVoice_DisableDefault", DisableDefaultVoice)
hook.Add("OnGamemodeLoaded", "CustomVoice_DisableDefault", DisableDefaultVoice)
DisableDefaultVoice()

hook.Add("PlayerStartVoice", "CustomVoice_Start", function(ply)
	if not IsValid(ply) then return true end

	local pnl = VOICE_PANELS[ply]
	if IsValid(pnl) then
		pnl.TargetAlpha = 255
		return true
	end

	pnl = vgui.Create("CustomVoiceRow")
	pnl:Setup(ply)
	VOICE_PANELS[ply] = pnl
	UpdateVoiceLayout(true)

	return true
end)

hook.Add("PlayerEndVoice", "CustomVoice_End", function(ply)
	local pnl = VOICE_PANELS[ply]
	if IsValid(pnl) then
		pnl.TargetAlpha = 0
	end

	return true
end)
