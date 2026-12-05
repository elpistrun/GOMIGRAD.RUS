--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/1/cl_camera.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

gg = gg or {}

gg.DeathScreen = gg.DeathScreen or {
	DeadTime = nil,
	Spectating = false,
	LastPos = nil,
	LastAng = nil,
	HasSpawned = false,
}

local vec1 = Vector(1, 1, 1)
local vec0 = Vector(0, 0, 0)

local smooth_angle = Angle(0, 0, 0)
-- getint
view_fov = CreateClientConVar("gg_fov", 120, true, false, "", 90, 120)

local black_penis_list = {
	["weapon_physgun"] = true,
	["gmod_tool"] = true,
}

local t_dead_fov = view_fov:GetInt()
local smooth_dead_fov = view_fov:GetInt()
local smooth_fov = view_fov:GetInt()

hook.Add("PlayerBindPress", "Scroll_Fov", function(ply, bind, pressed)
	if not ply:Alive() and pressed then
		if gg.DeathScreen.HasSpawned and not gg.DeathScreen.Spectating then
			if string.find(bind, "+attack", 1, true) and not string.find(bind, "+attack2", 1, true) then
				local elapsed = CurTime() - (gg.DeathScreen.DeadTime or CurTime())
				if elapsed >= 3 then
					gg.DeathScreen.Spectating = true
				end
				return true
			end
			return
		end

		if string.find(bind, "invnext") then
			t_dead_fov = math.Clamp(t_dead_fov + 10, 20, 150)
			return true
		elseif string.find(bind, "invprev") then
			t_dead_fov = math.Clamp(t_dead_fov - 10, 20, 150)
			return true
		end
	end
end)

hook.Add("CalcView", "MyCalcView", function(ply, pos, angles, fov, znear, zfar)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply:InVehicle() then return end

	if not ply:Alive() then
		smooth_fov = view_fov:GetInt()

		if gg.DeathScreen.HasSpawned then
			if not gg.DeathScreen.DeadTime then
				gg.DeathScreen.DeadTime = CurTime()
				gg.DeathScreen.Spectating = false
			end

			if not gg.DeathScreen.Spectating then
				local deathRag = ply:GetNWEntity("DeathRagdoll")
				if IsValid(deathRag) then
					local att = deathRag:LookupAttachment("eyes")
					if att and att > 0 then
						local eyes = deathRag:GetAttachment(att)
						if eyes then
							smooth_angle = angles--LerpAngle(math.min(FrameTime() * 10, 1), smooth_angle, eyes.Ang)
							gg.DeathScreen.LastPos = eyes.Pos
							gg.DeathScreen.LastAng = smooth_angle

							return {
								origin = eyes.Pos,
								angles = smooth_angle,
								fov = view_fov:GetInt(),
								znear = 1.0,
							}
						end
					end
				end

				return {
					origin = gg.DeathScreen.LastPos or pos,
					angles = gg.DeathScreen.LastAng or smooth_angle,
					fov = view_fov:GetInt(),
					znear = 1.0,
				}
			end
		end

		smooth_dead_fov = Lerp(math.min(FrameTime() * 10, 1), smooth_dead_fov, t_dead_fov)

		return {
			origin = pos,
			angles = angles,
			fov = smooth_dead_fov,
		}
	end

	gg.DeathScreen.HasSpawned = true
	gg.DeathScreen.DeadTime = nil
	gg.DeathScreen.Spectating = false

	smooth_angle = angles--LerpAngle(math.min(FrameTime() * 15, 1), smooth_angle, angles)

	t_dead_fov = view_fov:GetInt()
	smooth_dead_fov = view_fov:GetInt()

	local rag = ply:GetNWEntity("FakeRagdoll")
	local target = IsValid(rag) and rag or ply

	local att = target:LookupAttachment("eyes")
	if not att then return end

	local eyes = target:GetAttachment(att)
	if not eyes then return end

	local wep = ply:GetActiveWeapon()
	if IsValid(wep) and wep:GetClass() == "gmod_camera" then
		smooth_fov = view_fov:GetInt()
		return {
			origin = pos,
			angles = smooth_angle,
			fov = fov,
		}
	end

	if IsValid(wep) and black_penis_list[wep:GetClass()] then
		smooth_fov = view_fov:GetInt()
		return {
			origin = IsValid(rag) and eyes.Pos or pos,
			angles = smooth_angle,
			fov = view_fov:GetInt(),
		}
	end

	if GetViewEntity() != ply then
		smooth_fov = view_fov:GetInt()
		return {
			origin = pos,
			angles = smooth_angle,
			fov = view_fov:GetInt(),
			drawviewer = true,
		}
	end

	local final_angle = Angle(smooth_angle.p, smooth_angle.y, smooth_angle.r)

	if IsValid(wep) then
		local shake = wep.c_shake or 0
		if shake > 0.01 then
			wep.c_shake = shake * math.exp(-18 * FrameTime())

			local t = CurTime() * 60
			final_angle.p = final_angle.p + math.sin(t) * shake * 0.5
			final_angle.y = final_angle.y + math.cos(t * 1.3) * shake * 0.5
			final_angle.r = final_angle.r + math.sin(t * 1.7) * shake * 0.8
		else
			wep.c_shake = 0
		end
	end

	local base_fov = view_fov:GetInt()
	local target_fov = base_fov
	local fov_speed = 1

	if IsValid(wep) and wep.PricelOffset and wep.PricelOffset.FOV then
		local isRunning = gg.IsWeaponZanyat and gg.IsWeaponZanyat(ply) or (ply:IsSprinting() and ply:GetVelocity():Length2D() > 100)
		local isaim = (not isRunning and ply:KeyDown(IN_ATTACK2)) or wep.istest
		if isaim then
			target_fov = wep.PricelOffset.FOV
		end

		if wep.PricelOffset.Speed and wep.PricelOffset.Speed > 0 then
			fov_speed = wep.PricelOffset.Speed
		end
	end

	smooth_fov = Lerp(math.min(FrameTime() * fov_speed, 1), smooth_fov, target_fov)

	local view = {
		origin = eyes.Pos,
		angles = final_angle,
		fov = smooth_fov,
		drawviewer = true,
		znear = 1.0,
	}

	view_origin = view.origin
	view_angles = view.angles
	gg.DeathScreen.LastPos = view.origin
	gg.DeathScreen.LastAng = smooth_angle

	return view
end)
