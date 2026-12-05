--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/swep_eventspeaker.lua <
    > Callstack:  <
]]

SWEP.Base = "weapon_base"

SWEP.SupportTPIK = true
SWEP.IsEventSpeaker = true

SWEP.PrintName = "Event Speaker"
SWEP.Category = "Weapons - Other"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.NoLHand = true
SWEP.HoldType = "normal"

SWEP.DrawWeaponSelection = NDrawWeaponSelection

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.WorldModel = "models/radio/w_radio.mdl"
SWEP.WorldModelReal = "models/radio/c_radio.mdl"

SWEP.IconPos = { Pos = Vector(81.731, -12.5, -12.577), Ang = Angle(-45.154, 93.462, 0), FOV = 10 }

SWEP.WorldOffset = { Pos = Vector(-5.769, 0, 4), Ang = Angle(0, 0, 0) }
SWEP.LWorldOffset = { Pos = Vector(0, -6, -2), Ang = Angle(0, 0, 0) }

SWEP.Slot = 3

SWEP.Animations = {
	["draw"] = {
		seq = "draw",
		mult = 1,
		sounds = {
			{snd = "путь к звуку", timer = 0},
		}
	},
	["start_talk"] = {
		seq = "fire",
		mult = 1,
		sounds = {
			{snd = "gomigrad/vgui/radio/startvoice1.wav", timer = 0.5},
            {snd = "gomigrad/vgui/radio/startvoice2.wav", timer = 0.5},
		}
	},
	["end_talk"] = {
		seq = "fire",
		mult = 1,
		sounds = {
			{snd = "gomigrad/vgui/radio/endvoice1.wav", timer = 0.5},
            {snd = "gomigrad/vgui/radio/endvoice2.wav", timer = 0.5},
		}
	},
}

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Talking")
end

function SWEP:SetTalkingState(state)
	if self:GetTalking() == state then return end

	self:SetTalking(state)

	local animName = state and "start_talk" or "end_talk"
	local anim_table = self.Animations[animName]

	if anim_table and anim_table.sounds and #anim_table.sounds > 0 then
		local sound_play = anim_table.sounds[math.random(1, #anim_table.sounds)]
		local delay = sound_play.timer or 0
		local randomPitch = math.random(95, 105)

		if delay > 0 then
			if SERVER then
				timer.Simple(delay, function()
					if IsValid(self) then
						self:EmitSound(sound_play.snd, 75, randomPitch, 1, CHAN_STATIC)
					end
				end)
			end
		else
			if IsFirstTimePredicted() then
				self:EmitSound(sound_play.snd, 75, randomPitch, 1, CHAN_STATIC)
			end
		end
	end

	if IsFirstTimePredicted() then
		gg.PlayAnimation(self, animName)
	end
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldTypeWep or self.HoldType)

	gg.PlayAnimation(self, "draw")
end

function SWEP:Deploy()
	if not IsFirstTimePredicted() then return true end

	self:SetNextPrimaryFire(CurTime())
	self:SetHoldType(self.HoldTypeWep or self.HoldType)
	self:SetTalking(false)

	gg.PlayAnimation(self, "draw")

	return true
end

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then
		if self:GetTalking() then
			self:SetTalking(false)
		end
		return
	end

	local wantTalk = owner:Alive()
		and not owner:GetNWBool("gg_Unconscious")
		and owner:KeyDown(IN_ATTACK)

	self:SetTalkingState(wantTalk)
end

function SWEP:Holster()
	if self:GetTalking() then
		self:SetTalking(false)
	end

	return true
end

function SWEP:OnDrop()
	if self.GetTalking and self:GetTalking() then
		self:SetTalking(false)
	end
end

function SWEP:OnRemove()
	if self.GetTalking and self:GetTalking() then
		self:SetTalking(false)
	end
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:GetWM()
	if CLIENT then
		if not self.WModel then self.WModel = {} end

		if not IsValid(self.WModel[1]) then
			self.WModel[1] = ClientsideModel(self.WorldModelReal or self.WorldModel)
			self.WModel[1]:SetNoDraw(true)
			self.WModel[1]:SetupBones()

			if self.GGBodyGroups then
				self.WModel[1]:SetBodyGroups(self.GGBodyGroups)
			end
		end

		return self.WModel[1]
	end
	return self
end

if CLIENT then
	function SWEP:UpdateWM(target)
		local owner = self:GetOwner()
		local wm = self:GetWM()

		if not IsValid(wm) then return end

		local net_animtime = self:GetNW2Float("gg_AnimTime", 0)
		if net_animtime > 0 and self.LastNetAnimTime != net_animtime then
			local isLocal = (IsValid(owner) and owner == LocalPlayer())
			local missedPrediction = isLocal and ((self.LastLocalAnimTime or 0) < CurTime() - 0.2)

			if not isLocal or missedPrediction then
				local netAnim = self:GetNW2String("gg_Anim", "")

				if gg.PlayAnimation(self, netAnim, missedPrediction) then
					self.LastNetAnimTime = net_animtime
				end
			else
				self.LastNetAnimTime = net_animtime
			end
		end

		if IsValid(owner) then
			target = target or owner

			local is_fake = owner:IsPlayer() and IsValid(owner:GetNWEntity("FakeRagdoll"))

			if is_fake then
				target = owner:GetNWEntity("FakeRagdoll")
			end

			-- cl
			if owner == LocalPlayer() and owner == GetViewEntity() then
				local pos = view_origin or EyePos()
				local ang = view_angles or EyeAngles()

				local n_pos, n_ang = gg.rotateweapon_gay(self, pos, ang, self.LWorldOffset.Pos, self.LWorldOffset.Ang)

				wm:SetPos(n_pos)
				wm:SetAngles(n_ang)
			-- all
			else
				local boneIndex = target:LookupBone("ValveBiped.Bip01_Spine4")

				if boneIndex then
					local matrix = target:GetBoneMatrix(boneIndex)

					if matrix then
						local spinePos = matrix:GetTranslation()

						if not owner.larp_eyes then owner.larp_eyes = owner:EyeAngles() end
						owner.larp_eyes = LerpAngle(FrameTime() * 15, owner.larp_eyes, owner:EyeAngles())

						local eyeAng = owner.larp_eyes

						eyeAng.r = 0
						eyeAng.p = math.Clamp(eyeAng.p, -60, 89)

						local pos, ang = gg.rotateweapon_gay(self, spinePos, eyeAng, self.WorldOffset.Pos, self.WorldOffset.Ang)

						wm:SetPos(pos)
						wm:SetAngles(ang)
					end
				end
			end
		else
			wm:SetPos(self:GetPos())
			wm:SetAngles(self:GetAngles())
		end

		wm:SetupBones()
	end

	function SWEP:DrawWorldModel()
		if not IsValid(self:GetOwner()) then
			self:DrawModel()
			return
		end

		if self:GetOwner():GetNWBool("gg_Unconscious") then return end

		local wm = self:GetWM()
		if not IsValid(wm) then return end

		self:UpdateWM()
		wm:DrawModel()
	end
end
