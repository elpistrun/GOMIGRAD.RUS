--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_base/sh_movement.lua <
    > Callstack: addons/core/lua/weapons/gg_base/cl_init.lua:2 <
]]

gg = gg or {}

function gg.IsWeaponZanyat(owner, wpn)
    if not IsValid(owner) or not owner:IsPlayer() then return false end

    wpn = wpn or owner:GetActiveWeapon()
    if IsValid(wpn) then
        local isReloading = wpn.IsReloading or wpn:GetNW2Bool("GG_IsReloading", false)
        if isReloading or (wpn.ReloadTime and (CurTime() - wpn.ReloadTime) < 0.1) then
            return true
        end
    end

    return owner:IsSprinting() and owner:GetVelocity():Length2D() > 100
end

if CLIENT then
	function gg.rotateweapon_gay(wpn, pos, ang, offsetPos, offsetAng)
		if not IsValid(wpn) then return pos, ang end

		local currentFrame = FrameNumber()
		
		if wpn.LastSwayFrame != currentFrame then
			wpn.SwayLastAng = wpn.SwayLastAng or ang
			
			local swayDiff = ang - wpn.SwayLastAng
			swayDiff:Normalize()
			
			wpn.SwayLastAng = LerpAngle(FrameTime() * 15, wpn.SwayLastAng, ang)
			
			wpn.LastSwayOffsetAng = Angle(swayDiff.p * 0.2, swayDiff.y * 0.2, 0)
			wpn.LastSwayFrame = currentFrame
		end
		
		local finalOffsetAng = offsetAng + (wpn.LastSwayOffsetAng or Angle(0, 0, 0))
		local pivotPoint = Vector(0, 30, 0) 
		
		return gg.RotateAroundPoint(pos, ang, pivotPoint, offsetPos, finalOffsetAng)
	end


    function gg.pricelwep_gay(wpn, pos, ang, offsetPos, offsetAng)
        if not IsValid(wpn) then return offsetPos, offsetAng end
        
        local owner = wpn:GetOwner()
        if not IsValid(owner) or not owner:IsPlayer() then return offsetPos, offsetAng end

        if not wpn.PricelOffset then return offsetPos, offsetAng end

        wpn.pricel_prog = wpn.pricel_prog or 0

        local currentFrame = FrameNumber()
        if wpn.LastPricelFrame ~= currentFrame then
            local isRunning = gg.IsWeaponZanyat(owner)
            local isaim = (not isRunning and owner:KeyDown(IN_ATTACK2)) or wpn.istest
            local aim_yes_or_no = isaim and 1 or 0

            wpn.is_aiming = isaim
            wpn.pricel_prog = Lerp(math.min(FrameTime() * wpn.PricelOffset.Speed, 1), wpn.pricel_prog, aim_yes_or_no)
            if not isaim and wpn.pricel_prog < 0.001 then
                wpn.pricel_prog = 0
            end

            wpn.LastPricelFrame = currentFrame
        end

        if wpn.pricel_prog <= 0 then
            return offsetPos, offsetAng
        end

        local n_pos = LerpVector(wpn.pricel_prog, offsetPos, wpn.PricelOffset.Pos)
        local n_ang = LerpAngle(wpn.pricel_prog, offsetAng, wpn.PricelOffset.Ang)
        
        return n_pos, n_ang
    end

    function gg.wep_wallcheck(wpn, pos, ang, aimAng)
        if not IsValid(wpn) then return pos, ang end

        local owner = wpn:GetOwner()
        if not IsValid(owner) then return pos, ang end

        local wm = wpn:GetWM()
        if not IsValid(wm) then return pos, ang end

        local dir = (aimAng or ang):Forward()
        local currentFrame = FrameNumber()

        if wpn.LastWallCheckFrame != currentFrame then
            local muzzlePos = wpn:GetTracerOrigin(true)
            local targetPush = 0

            if muzzlePos then
                local backDist = 20
                local forwardDist = 5
                local maxPush = 18
                local totalDist = backDist + forwardDist

                local filter = { owner, wpn, wm }
                local rag = owner:GetNWEntity("FakeRagdoll")
                if IsValid(rag) then
                    filter[#filter + 1] = rag
                end

                local tr = util.TraceLine({
                    start = muzzlePos - dir * backDist,
                    endpos = muzzlePos + dir * forwardDist,
                    filter = filter,
                    mask = MASK_SOLID
                })

                if tr.Hit then
                    targetPush = math.Clamp((1 - tr.Fraction) * totalDist, 0, maxPush)
                end
            end

            wpn.wallcheck_push = Lerp(math.min(FrameTime() * 15, 1), wpn.wallcheck_push or 0, targetPush)
            wpn.LastWallCheckFrame = currentFrame
        end

        local push = wpn.wallcheck_push or 0
        if push > 0.01 then
            pos = pos - dir * push
        end

        return pos, ang
    end

    gg.FootstepData = gg.FootstepData or {}
    gg.FootstepData.tick = gg.FootstepData.tick or 0
    gg.FootstepData.foot = gg.FootstepData.foot or 0
    gg.FootstepData.lastTime = gg.FootstepData.lastTime or 0
    gg.FootstepData.interval = gg.FootstepData.interval or 0.42

    hook.Add("PlayerFootstep", "GG_WeaponFootstepRecord", function(ply, pos, foot)
        if ply ~= LocalPlayer() then return end

        local tick = engine.TickCount()
        local now = CurTime()
        local dt = now - (gg.FootstepData.lastTime or 0)

        if gg.FootstepData.tick == tick or math.abs(dt) < 0.12 then
            return
        end

        if dt > 0.15 and dt < 0.9 then
            gg.FootstepData.interval = Lerp(0.45, gg.FootstepData.interval or 0.42, math.Clamp(dt, 0.24, 0.65))
        end

        gg.FootstepData.tick = tick
        gg.FootstepData.foot = foot
        gg.FootstepData.lastTime = now
    end)

    local function SpringStep(val, vel, target, stiffness, damping, dt)
        vel = vel + (target - val) * stiffness * dt
        vel = vel * math.exp(-damping * dt)
        val = val + vel * dt
        return val, vel
    end

    function gg.wep_animation_run(wpn, offsetPos, offsetAng)
        if not IsValid(wpn) then return offsetPos, offsetAng end

        local owner = wpn:GetOwner()
        if not IsValid(owner) or not owner:IsPlayer() then return offsetPos, offsetAng end

        wpn.run_prog      = wpn.run_prog or 0
        wpn.walk_weight   = wpn.walk_weight or 0
        wpn.step_phase    = wpn.step_phase or 0
        wpn.step_foot     = wpn.step_foot or 1

        wpn.bob_pos       = wpn.bob_pos or Vector(0, 0, 0)
        wpn.bob_pos_vel   = wpn.bob_pos_vel or Vector(0, 0, 0)
        wpn.bob_ang       = wpn.bob_ang or Angle(0, 0, 0)
        wpn.bob_ang_vel   = wpn.bob_ang_vel or Angle(0, 0, 0)

        wpn.breath_time   = wpn.breath_time or 0
        wpn.breath_pos    = wpn.breath_pos or Vector(0, 0, 0)
        wpn.breath_ang    = wpn.breath_ang or Angle(0, 0, 0)

        local runCfg = wpn.RunOffset
        local speed  = (runCfg and runCfg.Speed) or 6
        local addPos = (runCfg and runCfg.Pos) or Vector(0, 0, 0)
        local addAng = (runCfg and runCfg.Ang) or Angle(15, 0, 0)

        local cfg       = wpn.StepOffset or {}
        local sideMove  = cfg.SideMove  or 0.25  -- перенос веса влево-вправо
        local arcMove   = cfg.ArcMove   or 0.3  -- лёгкая дуга вверх-вниз
        local rollAmt   = cfg.Roll      or 1.1   -- наклон оружия влево-вправо
        local yawAmt    = cfg.Yaw       or 0.45  -- запаздывание ствола по горизонтали
        local pitchAmt  = cfg.Pitch     or 0.9   -- микро-кивок по траектории шага
        local stiffness = cfg.Stiffness or 85    -- жёсткость «рук» (ниже = тяжелее ствол)
        local damping   = cfg.Damping   or 13    -- плавность затухания

        local breathCfg     = wpn.BreathOffset or {}
        local breathSpeed   = breathCfg.Speed   or 1.4   -- скорость дыхания
        local breathPosX    = breathCfg.PosX    or 0.08  -- смещение влево-вправо
        local breathPosZ    = breathCfg.PosZ    or 0.12  -- подъём/опускание на вдохе-выдохе
        local breathPitch   = breathCfg.Pitch   or 0.35  -- вертикальный кивок
        local breathYaw     = breathCfg.Yaw     or 0.25  -- горизонтальное уведение
        local breathRoll    = breathCfg.Roll    or 0.3   -- лёгкий крен
        local breathAimMult = breathCfg.AimMult or 0.22  -- множитель дыхания в прицеливании (0.22 = 22%)

        local currentFrame = FrameNumber()
        if wpn.LastRunFrame ~= currentFrame then
            local ft = math.min(FrameTime(), 0.05)
            local now = CurTime()
            local vel2D = owner:GetVelocity():Length2D()

            local isRunning = gg.IsWeaponZanyat(owner)
            wpn.run_prog = Lerp(math.min(ft * speed, 1), wpn.run_prog, isRunning and 1 or 0)

            local stepData = gg.FootstepData
            local interval = (stepData and stepData.interval) or 0.42
            local speedMult = math.Clamp(vel2D / 180, 0.35, 1.35)

            if stepData then
                if wpn.LastStepTick == nil then
                    wpn.LastStepTick = stepData.tick
                elseif stepData.tick ~= 0 and wpn.LastStepTick ~= stepData.tick then
                    wpn.LastStepTick = stepData.tick
                    wpn.step_phase = 0
                    wpn.step_foot = (stepData.foot == 0) and -1 or 1

                    local kick = 4.5 * speedMult
                    wpn.bob_ang_vel.p = wpn.bob_ang_vel.p + kick * 0.55
                    wpn.bob_ang_vel.r = wpn.bob_ang_vel.r + kick * wpn.step_foot
                end
            end

            local isWalking = owner:OnGround() and vel2D > 15 and (now - (stepData and stepData.lastTime or 0)) < (interval * 1.65)
            wpn.walk_weight = Lerp(math.min(ft * 8, 1), wpn.walk_weight, isWalking and 1 or 0)

            if isWalking then
                wpn.step_phase = math.min(wpn.step_phase + ft / interval, 1)
            end

            local p = wpn.step_phase
            local sideWave = math.cos(p * math.pi) * wpn.step_foot
            local lagWave  = -math.sin(p * math.pi) * wpn.step_foot
            local arcWave  = -math.cos(p * math.pi * 2) * 0.9

            local weight = wpn.walk_weight * speedMult

            local targetPos = Vector(
                sideWave * sideMove * weight,
                0,
                arcWave * arcMove * weight
            )

            local targetAng = Angle(
                arcWave * pitchAmt * weight,
                lagWave * yawAmt * weight,
                sideWave * rollAmt * weight
            )

            wpn.bob_pos.x, wpn.bob_pos_vel.x = SpringStep(wpn.bob_pos.x, wpn.bob_pos_vel.x, targetPos.x, stiffness, damping, ft)
            wpn.bob_pos.y, wpn.bob_pos_vel.y = SpringStep(wpn.bob_pos.y, wpn.bob_pos_vel.y, targetPos.y, stiffness, damping, ft)
            wpn.bob_pos.z, wpn.bob_pos_vel.z = SpringStep(wpn.bob_pos.z, wpn.bob_pos_vel.z, targetPos.z, stiffness, damping, ft)

            wpn.bob_ang.p, wpn.bob_ang_vel.p = SpringStep(wpn.bob_ang.p, wpn.bob_ang_vel.p, targetAng.p, stiffness, damping, ft)
            wpn.bob_ang.y, wpn.bob_ang_vel.y = SpringStep(wpn.bob_ang.y, wpn.bob_ang_vel.y, targetAng.y, stiffness, damping, ft)
            wpn.bob_ang.r, wpn.bob_ang_vel.r = SpringStep(wpn.bob_ang.r, wpn.bob_ang_vel.r, targetAng.r, stiffness, damping, ft)

            -- Дыхание (две частоты, чтобы движение не выглядело механическим)
            wpn.breath_time = wpn.breath_time + ft * breathSpeed
            local bt = wpn.breath_time

            local breathUp   = math.sin(bt)
            local breathSide = math.sin(bt * 0.5 + 0.8)
            local breathLag  = math.cos(bt)
            local breathTurn = math.cos(bt * 0.5 + 0.8)

            wpn.breath_pos.x = breathSide * breathPosX
            wpn.breath_pos.y = 0
            wpn.breath_pos.z = breathUp * breathPosZ

            wpn.breath_ang.p = breathLag * breathPitch
            wpn.breath_ang.y = breathTurn * breathYaw
            wpn.breath_ang.r = breathSide * breathRoll

            wpn.LastRunFrame = currentFrame
        end

        local n_pos = offsetPos
        local n_ang = offsetAng

        if wpn.run_prog > 0.001 then
            n_pos = LerpVector(wpn.run_prog, n_pos, n_pos + addPos)
            n_ang = LerpAngle(wpn.run_prog, n_ang, n_ang + addAng)
        end

        local aimProg = wpn.pricel_prog or 0
        local aimMult = 1 - aimProg * 0.78
        local curBreathMult = Lerp(aimProg, 1, breathAimMult)

        n_pos = n_pos + wpn.bob_pos * aimMult + wpn.breath_pos * curBreathMult
        n_ang = n_ang + wpn.bob_ang * aimMult + wpn.breath_ang * curBreathMult

        return n_pos, n_ang
    end
end

if CLIENT then
    local lastPitch, lastYaw
// переделать
    hook.Add("CreateMove", "wpn_recoil_visual", function(cmd)
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local view = cmd:GetViewAngles()
        local wep = ply:GetActiveWeapon()

        local mousePitch = lastPitch and math.AngleDifference(view.pitch, lastPitch) or 0
        local mouseYaw = lastYaw and math.AngleDifference(view.yaw, lastYaw) or 0

        if math.abs(mousePitch) > 45 then mousePitch = 0 end
        if math.abs(mouseYaw) > 45 then mouseYaw = 0 end

        if IsValid(wep) and wep.c_recoil_pitch then
            local recoilPitch = wep.c_recoil_pitch
            local recoilYaw = wep.c_recoil_yaw or 0

            if recoilPitch > 0 or math.abs(recoilYaw) > 0.001 then
                local ft = FrameTime()
                local recoilSpeed = 10

                local stepPitch = math.min(recoilPitch * ft * recoilSpeed, recoilPitch)
                local stepYaw = recoilYaw * ft * recoilSpeed

                if stepYaw > 0 then
                    stepYaw = math.min(stepYaw, recoilYaw)
                else
                    stepYaw = math.max(stepYaw, recoilYaw)
                end

                local resistStrength = 0.25
                local maxResist = 0.7

                local pitchResist = 0

                if mousePitch > 0 and recoilPitch > 0 then
                    local factor = math.Clamp(recoilPitch * resistStrength, 0, maxResist)
                    pitchResist = mousePitch * factor
                end

                local yawResist = 0

                if (recoilYaw > 0 and mouseYaw < 0) or (recoilYaw < 0 and mouseYaw > 0) then
                    local factor = math.Clamp(math.abs(recoilYaw) * resistStrength, 0, maxResist)
                    yawResist = mouseYaw * factor
                end

                view.pitch = math.Clamp(math.NormalizeAngle(view.pitch - stepPitch - pitchResist), -89, 89)
                view.yaw = math.NormalizeAngle(view.yaw + stepYaw - yawResist)

                cmd:SetViewAngles(view)

                wep.c_recoil_pitch = recoilPitch - stepPitch
                wep.c_recoil_yaw = recoilYaw - stepYaw
            end
        end

        lastPitch = view.pitch
        lastYaw = view.yaw
    end)
end

if SERVER then
    function SWEP:TriggerAnimViewPunch(animName)
        self.GG_ViewPunchID = (self.GG_ViewPunchID or 0) + 1

        local anim = self.Animations and self.Animations[animName]
        if not anim then return end

        local owner = self:GetOwner()
        if not IsValid(owner) or not owner:IsPlayer() then return end

        local punchID = self.GG_ViewPunchID
        local mult = (anim.mult and anim.mult > 0) and anim.mult or 1

        local function schedule(delay, ang)
            if not isangle(ang) then return end
            delay = math.max(0, (delay or 0) / mult)

            local function apply()
                if not IsValid(self) or not IsValid(owner) then return end
                if not owner:Alive() or owner:GetActiveWeapon() ~= self then return end
                if self.GG_ViewPunchID ~= punchID then return end

                owner:ViewPunch(ang)
            end

            if delay == 0 then
                apply()
            else
                timer.Simple(delay, apply)
            end
        end

        if anim.sounds then
            for _, s in ipairs(anim.sounds) do
                if s.vp then
                    schedule(s.timer, s.vp)
                end
            end
        end

        if anim.viewpunch then
            for _, vp in ipairs(anim.viewpunch) do
                schedule(vp.timer, vp.ang)
            end
        end
    end
end
