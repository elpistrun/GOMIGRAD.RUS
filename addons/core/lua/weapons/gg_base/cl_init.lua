--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: GOMIGRAD RU 1 Event | РАННИЙ ДОСТУП (194.34.244.18:24215) <
    > File: addons/core/lua/weapons/gg_base/cl_init.lua <
    > Callstack:  <
]]

include("shared.lua")
include("sh_movement.lua")
include("sh_wm.lua")
include("sh_firing.lua")
include("sh_effects.lua")
include("sh_deploy.lua")

concommand.Add("_huy", function()
    local ply = LocalPlayer()
    local wep = ply:GetActiveWeapon()

    --if not ply:IsGay() then return end
    
    if not IsValid(wep) then
        return
    end
    
    wep.WorldOffset = wep.WorldOffset or { Pos = Vector(0, 0, 0), Ang = Angle(0, 0, 0) }
    wep.LWorldOffset = wep.LWorldOffset or { Pos = Vector(0, 0, 0), Ang = Angle(0, 0, 0) }
    wep.PricelOffset = wep.PricelOffset or { Pos = Vector(0, 0, 0), Ang = Angle(0, 0, 0), Speed = 0, FOV = 50 }
    if wep.PricelOffset.FOV == nil then
        wep.PricelOffset.FOV = 50
    end
    wep.IconPos = wep.IconPos or { Pos = Vector(0, 0, 0), Ang = Angle(0, 0, 0), FOV = 45 }

    local frame = vgui.Create("DFrame")
    frame:SetSize(800, 520)
    frame:Center()
    frame:SetTitle(wep:GetClass() .. " - Offset Editor")
    frame:MakePopup()

    local sheet = vgui.Create("DPropertySheet", frame)
    sheet:Dock(FILL)

    local function CreateOffsetPanel(name, offsetTable)
        local panel = vgui.Create("DPanel", sheet)
        panel:Dock(FILL)
        panel.Paint = function() end

        if name == "IconPos" then
            local previewPanel = vgui.Create("DPanel", panel)
            previewPanel:Dock(RIGHT)
            previewPanel:SetWide(400)
            previewPanel.Paint = function(self, w, h)
                surface.SetDrawColor(40, 40, 40, 150)
                surface.DrawRect(0, 0, w, h)
                
                local screenX, screenY = self:LocalToScreen(0, 0)
                
                if IsValid(wep) and NDrawWeaponSelection then
                    NDrawWeaponSelection(wep, screenX, screenY, w, h, 255)
                end
            end
        end

        local leftPanel = vgui.Create("DPanel", panel)
        leftPanel:Dock(FILL)
        leftPanel.Paint = function() end

        local function AddSlider(text, min, max, val, callback)
            local slider = vgui.Create("DNumSlider", leftPanel)
            slider:Dock(TOP)
            slider:DockMargin(10, 5, 10, 5)
            slider:SetText(text)
            slider:SetMin(min)
            slider:SetMax(max)
            slider:SetDecimals(3)
            slider:SetValue(val)
            slider.OnValueChanged = function(self, value)
                callback(value)
            end
        end

        AddSlider("Pos X", -150, 150, offsetTable.Pos.x, function(v) offsetTable.Pos.x = v end)
        AddSlider("Pos Y", -150, 150, offsetTable.Pos.y, function(v) offsetTable.Pos.y = v end)
        AddSlider("Pos Z", -150, 150, offsetTable.Pos.z, function(v) offsetTable.Pos.z = v end)
        
        AddSlider("Ang Pitch", -180, 180, offsetTable.Ang.p, function(v) offsetTable.Ang.p = v end)
        AddSlider("Ang Yaw", -180, 180, offsetTable.Ang.y, function(v) offsetTable.Ang.y = v end)
        AddSlider("Ang Roll", -180, 180, offsetTable.Ang.r, function(v) offsetTable.Ang.r = v end)

        if offsetTable.Speed ~= nil then
            AddSlider("Speed", 0, 50, offsetTable.Speed, function(v) offsetTable.Speed = v end)
        end

        if offsetTable.FOV ~= nil then
            AddSlider("FOV", 10, 120, offsetTable.FOV, function(v) offsetTable.FOV = v end)
        end

        local btn = vgui.Create("DButton", leftPanel)
        btn:Dock(BOTTOM)
        btn:SetTall(30)
        btn:DockMargin(10, 10, 10, 10)
        btn:SetText("Скопировать " .. name)
        btn.DoClick = function()
            local speedStr = offsetTable.Speed ~= nil and string.format(", Speed = %g", math.Round(offsetTable.Speed, 3)) or ""
            local fovStr = offsetTable.FOV ~= nil and string.format(", FOV = %g", math.Round(offsetTable.FOV, 3)) or ""
            
            local str = string.format("SWEP.%s = { Pos = Vector(%g, %g, %g), Ang = Angle(%g, %g, %g)%s%s }",
                name,
                math.Round(offsetTable.Pos.x, 3), math.Round(offsetTable.Pos.y, 3), math.Round(offsetTable.Pos.z, 3),
                math.Round(offsetTable.Ang.p, 3), math.Round(offsetTable.Ang.y, 3), math.Round(offsetTable.Ang.r, 3),
                speedStr, fovStr
            )

            SetClipboardText(str)
            print(str .. "\n")
        end

        return panel
    end

    sheet:AddSheet("LWorldOffset", CreateOffsetPanel("LWorldOffset", wep.LWorldOffset))
    sheet:AddSheet("WorldOffset", CreateOffsetPanel("WorldOffset", wep.WorldOffset))
    sheet:AddSheet("PricelOffset", CreateOffsetPanel("PricelOffset", wep.PricelOffset))
    sheet:AddSheet("IconPos", CreateOffsetPanel("IconPos", wep.IconPos))

    sheet.OnActiveTabChanged = function(pnl, old, new)
        if IsValid(wep) then
            wep.istest = (new:GetText() == "PricelOffset")
        end
    end

    frame.OnClose = function()
        if IsValid(wep) then
            wep.istest = false
        end
    end
    
    local copyAllBtn = vgui.Create("DButton", frame)
    copyAllBtn:Dock(BOTTOM)
    copyAllBtn:SetTall(30)
    copyAllBtn:SetText("Скопировать all")
    copyAllBtn.DoClick = function()
        local str = string.format(
            "SWEP.LWorldOffset = { Pos = Vector(%g, %g, %g), Ang = Angle(%g, %g, %g) }\n" ..
            "SWEP.WorldOffset = { Pos = Vector(%g, %g, %g), Ang = Angle(%g, %g, %g) }\n" ..
            "SWEP.PricelOffset = { Pos = Vector(%g, %g, %g), Ang = Angle(%g, %g, %g), Speed = %g, FOV = %g }\n" ..
            "SWEP.IconPos = { Pos = Vector(%g, %g, %g), Ang = Angle(%g, %g, %g), FOV = %g }",
            
            math.Round(wep.LWorldOffset.Pos.x, 3), math.Round(wep.LWorldOffset.Pos.y, 3), math.Round(wep.LWorldOffset.Pos.z, 3),
            math.Round(wep.LWorldOffset.Ang.p, 3), math.Round(wep.LWorldOffset.Ang.y, 3), math.Round(wep.LWorldOffset.Ang.r, 3),
            
            math.Round(wep.WorldOffset.Pos.x, 3), math.Round(wep.WorldOffset.Pos.y, 3), math.Round(wep.WorldOffset.Pos.z, 3),
            math.Round(wep.WorldOffset.Ang.p, 3), math.Round(wep.WorldOffset.Ang.y, 3), math.Round(wep.WorldOffset.Ang.r, 3),
            
            math.Round(wep.PricelOffset.Pos.x, 3), math.Round(wep.PricelOffset.Pos.y, 3), math.Round(wep.PricelOffset.Pos.z, 3),
            math.Round(wep.PricelOffset.Ang.p, 3), math.Round(wep.PricelOffset.Ang.y, 3), math.Round(wep.PricelOffset.Ang.r, 3),
            math.Round(wep.PricelOffset.Speed or 2, 3),
            math.Round(wep.PricelOffset.FOV or 50, 3),
            
            math.Round(wep.IconPos.Pos.x, 3), math.Round(wep.IconPos.Pos.y, 3), math.Round(wep.IconPos.Pos.z, 3),
            math.Round(wep.IconPos.Ang.p, 3), math.Round(wep.IconPos.Ang.y, 3), math.Round(wep.IconPos.Ang.r, 3),
            math.Round(wep.IconPos.FOV or 45, 3)
        )
        SetClipboardText(str)
        print(str)
        print("=======================================================\n")
    end
end)
