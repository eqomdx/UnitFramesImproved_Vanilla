--[[
    MobHealth3: Blizzard Frames!
        "I don't need no flashy unit frame mods!" "Sage isn't flashy!" "Shhh, you!"

    By Neronix of Hellscream EU
        Some code by KamuiGT
    
    Based on code from MobHealth2
--]]

if not MobHealth3 then error("<MH3 Blizzard Frames> MobHealth3 isn't loaded! Are you SURE you have MobHealth3 installed?"); return; end

MH3Blizz = AceLibrary("AceAddon-2.0"):new("AceEvent-2.0", "AceConsole-2.0")

--[[
    File-scope local vars
--]]

local htext, ptext

--[[
    Init/Enable methods
--]]

function MH3Blizz:OnInitialize()
    MH3BlizzConfig = MH3BlizzConfig or {
        healthX = 0,
        healthY = 0,
        powerX = 0,
        powerY = 0,
        healthAbs = true,
        healthPerc = true,
        powerAbs = true,
        powerPerc = true,
    }

    -- Create frame and fontstrings

    local frame = CreateFrame("frame", "MobHealth3BlizzardFrame", TargetFrame)
    -- OVERLAY layer + raised level so the texts draw above the frame outline,
    -- like the player frame texts do
    frame:SetAllPoints(TargetFrame)
    frame:SetFrameLevel(TargetFrame:GetFrameLevel() + 2)

    htext = frame:CreateFontString("MobHealth3BlizzardHealthText", "OVERLAY")
    htext:SetFontObject(GameFontNormalSmall)
    htext:SetTextColor(1, 1, 1, 1)

    ptext = frame:CreateFontString("MobHealth3BlizzardPowerText", "OVERLAY")
    ptext:SetFontObject(GameFontNormalSmall)
    ptext:SetTextColor(1, 1, 1, 1)
	
    self:RegisterChatCommand({"/mh3b", "/mh3blizz"}, {
        type = "group",
		args = {
			abshealth = {
				name = "Show absolute health",
				desc = "Toggles showing absolute health on the target frame",
				type = "toggle",
				get = function() return MH3BlizzConfig.healthAbs end,
				set = function(val)
                    MH3BlizzConfig.healthAbs = val
                    self:HealthUpdate()
                end,
			},
			perchealth = {
				name = "Show health percentage",
				desc = "Toggles showing percentage health on the target frame",
				type = "toggle",
				get = function() return MH3BlizzConfig.healthPerc end,
				set = function(val)
                    MH3BlizzConfig.healthPerc = val
                    self:HealthUpdate()
                end,
			},
			abspower = {
				name = "Show absolute power",
				desc = "Toggles showing absolute mana/energy/rage on the target frame",
				type = "toggle",
				get = function() return MH3BlizzConfig.powerAbs end,
				set = function(val)
                    MH3BlizzConfig.powerAbs = val
                    self:PowerUpdate()
                end,
			},
			percpower = {
				name = "Show power percentage",
				desc = "Toggles showing percentage mana/energy/rage on the target frame",
				type = "toggle",
				get = function() return MH3BlizzConfig.powerPerc end,
				set = function(val)
                    MH3BlizzConfig.powerPerc = val
                    self:PowerUpdate()
                end,
			},
			healthx = {
				name = "Health X offset",
				desc = "Adjusts the X offset of the health text",
				type = "text",
				usage = "<number>",
				get = function() return MH3BlizzConfig.healthX end,
				set = function(val) 
                    MH3BlizzConfig.healthX = tonumber(val)
                    htext:SetPoint("TOP", TargetFrameHealthBar, "BOTTOM", MH3BlizzConfig.healthX-2, MH3BlizzConfig.healthY+22)
                end,
			},
			healthy = {
				name = "Health Y offset",
				desc = "Adjusts the Y offset of the health text",
				type = "text",
				usage = "<number>",
				get = function() return MH3BlizzConfig.healthY end,
				set = function(val) 
                    MH3BlizzConfig.healthY = tonumber(val)
                    htext:SetPoint("TOP", TargetFrameHealthBar, "BOTTOM", MH3BlizzConfig.healthX-2, MH3BlizzConfig.healthY+22)
                end,
			},
			powerx = {
				name = "Power X offset",
				desc = "Adjusts the X offset of the power text",
				type = "text",
				usage = "<number>",
				get = function() return MH3BlizzConfig.powerX end,
				set = function(val) 
                    MH3BlizzConfig.powerX = tonumber(val)
                    ptext:SetPoint("TOP", TargetFrameManaBar, "BOTTOM", MH3BlizzConfig.powerX-2, MH3BlizzConfig.powerY+22)
                end,
			},
			powery = {
				name = "Power Y offset",
				desc = "Adjusts the Y offset of the power text",
				type = "text",
				usage = "<number>",
				get = function() return MH3BlizzConfig.powerY end,
				set = function(val) 
                    MH3BlizzConfig.powerY = tonumber(val)
                    ptext:SetPoint("TOP", TargetFrameManaBar, "BOTTOM", MH3BlizzConfig.powerX-2, MH3BlizzConfig.powerY+22)
                end,
			},
		},
	})
    
    -- WARNING WARNING WARNING
    -- BIG DIRTY HACK AHEAD
    
    TargetDeadText:SetText()
    
    -- Ok, it wasn't even big, nor was it actually a hack
end

function MH3Blizz:OnEnable()
    self:RegisterEvent("UNIT_HEALTH")
    self:RegisterEvent("UNIT_MANA")
    self:RegisterEvent("PLAYER_TARGET_CHANGED")

    -- Apply the configured UFI font sizes to the target texts
    if UnitFramesImproved_UpdateStatusFonts and not ufi_modui then
        UnitFramesImproved_UpdateStatusFonts()
    end
end

--[[
    Event handlers
--]]

function MH3Blizz:UNIT_HEALTH()
    if arg1 == "target" then self:HealthUpdate() end
end

function MH3Blizz:UNIT_MANA()
    if arg1 == "target" then self:PowerUpdate() end
end

function MH3Blizz:PLAYER_TARGET_CHANGED()
    if UnitExists("target") then
        self:HealthUpdate()
        self:PowerUpdate()
    end
end

--[[
    Updaters
--]]

function MH3Blizz_Update_TextPos()
	if not (MH3BlizzConfig and htext) then return end
	-- UFI health/power text offsets, X mirrored on the target frame (like the name sliders)
	local ufiX, ufiY, ufiPX, ufiPY = 0, 0, 0, 0
	if UnitFramesImprovedConfig then
		ufiX = UnitFramesImprovedConfig.HealthTextX or 0
		ufiY = UnitFramesImprovedConfig.HealthTextY or 0
		ufiPX = UnitFramesImprovedConfig.PowerTextX or 0
		ufiPY = UnitFramesImprovedConfig.PowerTextY or 0
	end
	-- Anchored to the target's own bars, mirroring the player texts (see
	-- UnitFramesImproved_UpdateHealthTextPos), so both frames stay aligned
	htext:ClearAllPoints()
	htext:SetPoint("CENTER", TargetFrameHealthBar, "CENTER", (MH3BlizzConfig.healthX or 0) - ufiX, (MH3BlizzConfig.healthY or 0) + ufiY)
	ptext:ClearAllPoints()
	ptext:SetPoint("CENTER", TargetFrameManaBar, "CENTER", (MH3BlizzConfig.powerX or 0) - ufiPX, (MH3BlizzConfig.powerY or 0) + ufiPY)
end

function MH3Blizz:HealthUpdate()
    local cur, max = MobHealth3:GetUnitHealth("target", UnitHealth("target"), UnitHealthMax("target"))

    -- UFI format override (1 = value/max, 2 = value, 3 = percent, 4 = value (percent))
    if UnitFramesImprovedConfig and UnitFramesImprovedConfig.HealthFormat and ufi_FormatStatusText then
        if UnitFramesImprovedConfig.HealthFormat == 5 then
            htext:SetText("")
        elseif max == 100 then
            -- MobHealth only knows a percentage for this unit
            htext:SetText(cur.."%")
        else
            htext:SetText(ufi_FormatStatusText(math.floor(cur), max, UnitFramesImprovedConfig.HealthFormat))
        end
        return
    end

    local absText, percText = "", ""

    -- Set absolute text
    if MH3BlizzConfig.healthAbs then
        if max == 100 then
            -- Do nothing!
        elseif max > 999999 then
            -- Display numbers in K notation
            absText = string.format("%dK/%dK", cur/1000, max/1000)
        else
            absText = string.format("%d/%d", cur, max)
        end
    end

    -- Set percentage text
    if MH3BlizzConfig.healthPerc then
        percText = string.format("(%d%%)", max == 100 and cur or math.floor(cur/max*100 + 0.5))
    end

    htext:SetText(absText.." "..percText)
end

function MH3Blizz:PowerUpdate()
    local cur, max = UnitMana("target"), UnitManaMax("target")
    
    -- No power? No text!
    if max == 0 then ptext:SetText(); return; end

    -- UFI format override (1 = value/max, 2 = value, 3 = percent, 4 = value (percent))
    if UnitFramesImprovedConfig and UnitFramesImprovedConfig.PowerFormat and ufi_FormatStatusText then
        ptext:SetText(ufi_FormatStatusText(cur, max, UnitFramesImprovedConfig.PowerFormat))
        return
    end

    local absText, percText = "", ""

    -- Set absolute text
    if MH3BlizzConfig.powerAbs then
        if max > 999999 then
            -- Display numbers in K notation
            absText = string.format("%dK/%dK", cur/1000, max/1000)
        else
            absText = string.format("%d/%d", cur, max)
        end
    end

    -- Set percentage text
    if MH3BlizzConfig.powerPerc then
        percText = string.format("(%d%%)", max == 100 and cur or math.floor(cur/max*100 + 0.5))
    end

    ptext:SetText(absText.." "..percText)
end

local f = CreateFrame'Frame'
    --f:RegisterEvent'PLAYER_ENTERING_WORLD'
	f:RegisterEvent'ADDON_LOADED'
    f:SetScript('OnEvent', function()

		if arg1 == "UnitFramesImproved_Vanilla" then
			MH3Blizz_Update_TextPos();
		end

	end)