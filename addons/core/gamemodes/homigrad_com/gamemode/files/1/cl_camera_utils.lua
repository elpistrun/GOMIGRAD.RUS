--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/gamemodes/homigrad_com/gamemode/files/1/cl_camera_utils.lua <
    > Callstack: addons/core/gamemodes/homigrad_com/gamemode/include.lua:17
addons/core/gamemodes/homigrad_com/gamemode/include.lua:29
addons/core/gamemodes/homigrad_com/gamemode/include.lua:34
addons/core/gamemodes/homigrad_com/gamemode/shared.lua:27
[C]:-1
addons/core/gamemodes/homigrad_com/gamemode/cl_init.lua:1 <
]]

local vec1 = Vector(1, 1, 1)
local vec0 = Vector(0, 0, 0)
local lastHiddenTarget = nil

local function GetHiddenHeadTarget(ply)
	if not IsValid(ply) then return nil end

	if ply:Alive() then
		if GetViewEntity() ~= ply then return nil end
		local rag = ply:GetNWEntity("FakeRagdoll")
		return IsValid(rag) and rag or ply
	end

	if gg and gg.DeathScreen and not gg.DeathScreen.Spectating then
		local deathRag = ply:GetNWEntity("DeathRagdoll")
		if IsValid(deathRag) then return deathRag end

		local fakeRag = ply:GetNWEntity("FakeRagdoll")
		if IsValid(fakeRag) then return fakeRag end
	end

	return nil
end

hook.Add("PreDrawOpaqueRenderables", "Hide Head", function(bDrawingDepth, bDrawingSkybox, isDraw3DSkybox)
	---if bDrawingSkybox or isDraw3DSkybox then return end

	local ply = LocalPlayer()
	local target = GetHiddenHeadTarget(ply)

	if IsValid(lastHiddenTarget) and lastHiddenTarget ~= target then
		local oldBone = lastHiddenTarget:LookupBone("ValveBiped.Bip01_Head1")
		if oldBone then
			lastHiddenTarget:ManipulateBoneScale(oldBone, vec1)
		end
	end

	if IsValid(target) then
		local bone = target:LookupBone("ValveBiped.Bip01_Head1")
		if bone then
			target:ManipulateBoneScale(bone, vec0)
		end
	end

	lastHiddenTarget = target
end)

local hide = {
	["CHudHealth"] = true,
	["CHudBattery"] = true,
    ["CHudCrosshair"] = true,

    ["CHudSecondaryAmmo"] = true,
    ["CHudAmmo"] = true,
}

hook.Add( "HUDShouldDraw", "HideHUD", function( name )if ( hide[ name ] ) then return false end end )

hook.Add("InputMouseApply", "hfe82189f12 123412312", function(cmd, x, y, angle)
	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() then 
        angle[3] = 0
		cmd:SetViewAngles(angle)
        return 
    end
	
	local follow = ply:GetNWEntity("FakeRagdoll")
    
	if not IsValid(follow) then
		angle[3] = 0
		cmd:SetViewAngles(angle)
		return
	end

	local att = follow:GetAttachment(follow:LookupAttachment("eyes"))
	if not att then return end

	local angRad = math.rad(angle[3])
	local newX = x * math.cos(angRad) - y * math.sin(angRad)
	local newY = x * math.sin(angRad) + y * math.cos(angRad)

	angle.pitch = math.Clamp(angle.pitch + newY / 50, -180, 180)
	angle.yaw = angle.yaw - newX / 50

	if math.abs(angle.pitch) > 89 then
		angle.roll = angle.roll + 180
		angle.yaw = angle.yaw + 180
		angle.pitch = 89 * angle.pitch / math.abs(angle.pitch)
	end

	cmd:SetViewAngles(angle)

	return true
end)

hook.Add("CalcViewModelView", "HideViewModelOnDeathOrSpec", function(wep, vm, oldPos, oldAng, pos, ang)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if not ply:Alive() or ply:GetObserverMode() ~= OBS_MODE_NONE then
		return vector_origin, angle_zero
	end
end)
