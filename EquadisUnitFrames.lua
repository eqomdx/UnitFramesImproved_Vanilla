--UnitFrames by Equadis. Forked from UnitFramesImproved_Vanilla by Ko0zi (Richard Bertilsson),
--itself a Vanilla backport of UnitFramesImproved for Legion by Althalla (Kim Forsberg).
--Cred to the dev of ModUI, darkmode in this addon is heavily inspired from his/hers addon.

_G = getfenv(0)

UNITFRAMES_UI_COLOR = {r = .3, g = .3, b = .3}
local UnitFrames = CreateFrame('Button', 'UnitFrames');
local ADDON_NAME = "EquadisUnitFrames";

uf_modui = false;
--uf_KTM = false;

FLAT_TEXTURE   = [[Interface\AddOns\EquadisUnitFrames\Textures\name.tga]]
ORIG_TEXTURE   = [[Interface\TargetingFrame\UI-StatusBar.blp]]

-- Selectable statusbar textures. Saved by id, so the list can be reordered
-- or extended without invalidating anyone's setting.
UF_STATUSBAR_TEXTURES = {
	{ id = 'blizzard',    label = 'Blizzard',    path = ORIG_TEXTURE },
	{ id = 'flat',        label = 'Flat',        path = FLAT_TEXTURE },
	{ id = 'elvui',       label = 'ElvUI',       path = [[Interface\AddOns\EquadisUnitFrames\Textures\elvui.tga]] },
	{ id = 'gradient',    label = 'Gradient',    path = [[Interface\AddOns\EquadisUnitFrames\Textures\gradient.tga]] },
	{ id = 'shaguplates', label = 'ShaguPlates', path = [[Interface\AddOns\EquadisUnitFrames\Textures\shaguplates.tga]] },
	{ id = 'striped',     label = 'Striped',     path = [[Interface\AddOns\EquadisUnitFrames\Textures\striped.tga]] },
	{ id = 'tukui',       label = 'TukUI',       path = [[Interface\AddOns\EquadisUnitFrames\Textures\tukui.tga]] },
}

-- Returns the path and label for the configured texture, falling back to
-- Blizzard's if the saved id is unknown
function UnitFrames_GetStatusBarTexture()
	local id = UnitFramesConfig and UnitFramesConfig.StatusBarTexture
	for _, t in ipairs(UF_STATUSBAR_TEXTURES) do
		if t.id == id then
			return t.path, t.label
		end
	end
	return ORIG_TEXTURE, 'Blizzard'
end

-- Dark mode is on or off, stored in the ufDarkMode CVar. It cannot be a
-- strength: the player and target frame art is a second set of textures rather
-- than a tint, so it can only be swapped in whole. Only the elements in
-- UnitFrames_DarkMode take the UNITFRAMES_UI_COLOR vertex color.

-- Default health bar colors. Stored per key so the options panel can hand a
-- table straight to the color picker.
UNITFRAMES_DEFAULT_COLORS = {
	Player   = {r = 0,   g = 1, b = 0},		-- overridden by the class color option
	Friendly = {r = 0,   g = 1, b = 0},
	Neutral  = {r = 1,   g = 1, b = 0},
	Hostile  = {r = 1,   g = 0, b = 0},
	Tapped   = {r = 0.5, g = 0.5, b = 0.5},
}

-- GetCVar raises an error for a name that was never registered, and nothing
-- registers the old ufi* CVars any more, so legacy values have to be read
-- through a pcall. Returns nil when the CVar does not exist.
local function uf_GetLegacyCVar(name)
	local ok, value = pcall(GetCVar, name)
	if ok then
		return value
	end
end

function UnitFrames_Default_Options()

	-- Settings saved before the UnitFramesImproved_Vanilla -> UnitFrames rename
	-- carry over: the old value is handed to RegisterCVar as this run's default.
	-- RegisterCVar ignores the default once the new CVar exists, so this only
	-- matters on first run.
	RegisterCVar('ufClassPortrait',	uf_GetLegacyCVar('ufiClassPortrait')	or 1, true)	-- must be CVar
	RegisterCVar('ufDarkMode',			uf_GetLegacyCVar('ufiDarkMode')		or 1, true)	-- must be Cvar
	RegisterCVar('ufImprovedPet',		uf_GetLegacyCVar('ufiImprovedPet')	or 1, true)	-- must be Cvar
	RegisterCVar('ufCompactMode',		uf_GetLegacyCVar('ufiCompactMode')	or 1, true)	-- CVar?

	if not UnitFramesConfig then
		UnitFramesConfig = UnitFramesImprovedConfig or { }
	end

	if not UnitFramesConfig.NameOutline			then	UnitFramesConfig.NameOutline		= 1		end
	if not UnitFramesConfig.NPCClassColor		then	UnitFramesConfig.NPCClassColor		= 0		end
	if not UnitFramesConfig.PlayerClassColor	then	UnitFramesConfig.PlayerClassColor	= 1		end
	if not UnitFramesConfig.TrueFormat			then	UnitFramesConfig.TrueFormat			= 0		end
	if not UnitFramesConfig.HidePetText			then	UnitFramesConfig.HidePetText		= 1		end
	-- Migrate the old Flat Statusbars toggle to the texture selection
	if not UnitFramesConfig.StatusBarTexture then
		if UnitFramesConfig.HealthTexture == 1 then
			UnitFramesConfig.StatusBarTexture = 'flat'
		else
			UnitFramesConfig.StatusBarTexture = 'blizzard'
		end
	end
	if not UnitFramesConfig.StatusGlow			then	UnitFramesConfig.StatusGlow			= 0		end
	if not UnitFramesConfig.ColoredSbText		then	UnitFramesConfig.ColoredSbText		= 1		end
	--------
	if not UnitFramesConfig.NameTextX			then	UnitFramesConfig.NameTextX			= 0		end
	if not UnitFramesConfig.NameTextY			then	UnitFramesConfig.NameTextY			= 5		end
	if not UnitFramesConfig.NameTextFontSize	then	UnitFramesConfig.NameTextFontSize	= 11	end
	if not UnitFramesConfig.HPFontSize			then	UnitFramesConfig.HPFontSize			= 10	end
	if not UnitFramesConfig.MPFontSize			then	UnitFramesConfig.MPFontSize			= 10	end
	if not UnitFramesConfig.HealthTextX			then	UnitFramesConfig.HealthTextX		= 0		end
	if not UnitFramesConfig.HealthTextY			then	UnitFramesConfig.HealthTextY		= 0		end
	if not UnitFramesConfig.PowerTextX			then	UnitFramesConfig.PowerTextX			= 0		end
	if not UnitFramesConfig.PowerTextY			then	UnitFramesConfig.PowerTextY			= 0		end
	if not UnitFramesConfig.HealthFormat		then	UnitFramesConfig.HealthFormat		= 1		end
	if not UnitFramesConfig.PowerFormat			then	UnitFramesConfig.PowerFormat		= 1		end
	if not UnitFramesConfig.ResourceTicker		then	UnitFramesConfig.ResourceTicker		= 1		end
	if not UnitFramesConfig.Decimals			then	UnitFramesConfig.Decimals			= 2		end
	--------
	if not UnitFramesConfig.Colors then UnitFramesConfig.Colors = { } end
	for key, c in pairs(UNITFRAMES_DEFAULT_COLORS) do
		if not UnitFramesConfig.Colors[key] then
			UnitFramesConfig.Colors[key] = {r = c.r, g = c.g, b = c.b}
		end
	end
end

-- Defaults grouped by options category, so the panel can reset one page at a
-- time. These only write the saved value: nothing here restyles a frame, so a
-- reset shows in the panel but does not take effect until the UI reloads.
UNITFRAMES_RESET = { }

UNITFRAMES_RESET.General = function()
	SetCVar('ufClassPortrait',		1, true)
    SetCVar('ufDarkMode',			1, true)
	SetCVar('ufImprovedPet',		1, true)
	SetCVar('ufCompactMode',		1, true)

	UnitFramesConfig.StatusGlow			= 0
	UnitFramesConfig.NameOutline		= 1
end

UNITFRAMES_RESET.Colors = function()
	UnitFramesConfig.PlayerClassColor	= 1
	UnitFramesConfig.NPCClassColor		= 0
	UnitFramesConfig.ColoredSbText		= 1

	UnitFramesConfig.Colors = { }
	for key, c in pairs(UNITFRAMES_DEFAULT_COLORS) do
		UnitFramesConfig.Colors[key] = {r = c.r, g = c.g, b = c.b}
	end
end

UNITFRAMES_RESET.Text = function()
	UnitFramesConfig.HealthFormat		= 1
	UnitFramesConfig.PowerFormat		= 1
	UnitFramesConfig.Decimals			= 2
	UnitFramesConfig.TrueFormat			= 0
	UnitFramesConfig.HidePetText		= 1
	UnitFramesConfig.NameTextFontSize	= 11
	UnitFramesConfig.HPFontSize			= 10
	UnitFramesConfig.MPFontSize			= 10
end

UNITFRAMES_RESET.Position = function()
	UnitFramesConfig.NameTextX			= 0
	UnitFramesConfig.NameTextY			= 5
	UnitFramesConfig.HealthTextX		= 0
	UnitFramesConfig.HealthTextY		= 0
	UnitFramesConfig.PowerTextX			= 0
	UnitFramesConfig.PowerTextY			= 0
end

UNITFRAMES_RESET.Bars = function()
	UnitFramesConfig.StatusBarTexture	= 'blizzard'
	UnitFramesConfig.ResourceTicker		= 1
end

function UnitFrames_Initialize()
	
	UnitFrames_Default_Options();
	-- Generic status text hook
	
	HealthBar_OnValueChanged = UnitFrames_ColorUpdate;
	--PlayerFrame_Update = UnitFrames_PlayerFrame_Update;
	TargetFrame_OnUpdate = UnitFrames_TargetFrame_Update;
	TargetFrame_CheckClassification = UnitFrames_TargetFrame_CheckClassification;
	PetFrame_OnUpdate = UnitFrames_PetFrame_OnUpdate;
	
	uf_chattext( fontLightGreen..'UnitFrames Loaded. ' .. fontLightRed .. 'Type ' ..fontOrange.. '/equf ' ..fontLightRed.. 'for options.' );

	-------------------------------------------------------------------------------------
	-- FOR MODUI COMPATIBILITY
	if (uf_modui == false or uf_modui == nil) then
		TextStatusBar_UpdateTextString = UnitFrames_TextStatusBar_UpdateTextString;
	else
		uf_chattext( fontOrange.. 'modUI ' ..fontLightGreen.. 'detected.' );
		PlayerFrameBackground.bg:Hide();
		SetCVar('ufDarkMode', 0, false)
		--SetCVar('ufPlayerClassColor', 1, true)
		UnitFramesConfig.PlayerClassColor = 1;
		UnitFramesConfig.StatusBarTexture = 'flat';
		--SetCVar('ufColoredSbText', 0, false)
		UnitFramesConfig.ColoredSbText = 0;
		SetCVar('ufImprovedPet', 0, false)
	end
			-- Set up some stylings
	UnitFrames_Style_PlayerFrame();
	UnitFrames_TargetFrame_CheckClassification();
	UnitFrames_Style_TargetFrame(TargetFrame);
	--UnitFrames_Style_TargetFrame(FocusFrame);
	UnitFrames_Style_TargetOfTargetFrame();
	UnitFrames_Style_PetFrame();

	UnitFrames_HealthBarTexture((UnitFrames_GetStatusBarTexture()));
	if GetCVar'ufClassPortrait' == '1' then
		UnitFrames_ClassPortraits();
	end
	if GetCVar'ufDarkMode' == '1' then
		UnitFrames_DarkMode();
	end
	--[[
	if GetCVar'ufCompactMode' == '1' then
		htext:SetPoint("TOP", TargetFrameHealthBar, "BOTTOM", MH3BlizzConfig.healthX-2, MH3BlizzConfig.healthY+13)
		ptext:SetPoint("TOP", TargetFrameManaBar, "BOTTOM", MH3BlizzConfig.powerX-2, MH3BlizzConfig.powerY+12)
	else
		htext:SetPoint("TOP", TargetFrameHealthBar, "BOTTOM", MH3BlizzConfig.healthX, MH3BlizzConfig.healthY+11)
		ptext:SetPoint("TOP", TargetFrameManaBar, "BOTTOM", MH3BlizzConfig.powerX, MH3BlizzConfig.powerY+10)
	end
	-- Skin TargetFrame buffs and debuffs
	--
	
	--]]
	-- Update some values
	TextStatusBar_UpdateTextString(PlayerFrame.healthbar);
	TextStatusBar_UpdateTextString(PlayerFrame.manabar);
	TextStatusBar_UpdateTextString(PetFrame.healthbar);
	TextStatusBar_UpdateTextString(PetFrame.manabar);

	-- At this point we know variables have been loaded so calling MH3Blizz function now should be fine.
	--MH3Blizz_Update_TextPos();
end

--Sets the texture for the StatusBars
function UnitFrames_HealthBarTexture(NAME_TEXTURE)
	PlayerFrameHealthBar:SetStatusBarTexture(NAME_TEXTURE)
	PlayerFrameManaBar:SetStatusBarTexture(NAME_TEXTURE)
	TargetFrameHealthBar:SetStatusBarTexture(NAME_TEXTURE)
	TargetFrameManaBar:SetStatusBarTexture(NAME_TEXTURE)
	PetFrameHealthBar:SetStatusBarTexture(NAME_TEXTURE)
	PetFrameManaBar:SetStatusBarTexture(NAME_TEXTURE)
	TargetofTargetHealthBar:SetStatusBarTexture(NAME_TEXTURE)
	TargetofTargetManaBar:SetStatusBarTexture(NAME_TEXTURE)

	-- Druid shapeshift mana bar, only present for druids
	if PlayerFrame.ExtraManaBar then
		PlayerFrame.ExtraManaBar:SetStatusBarTexture(NAME_TEXTURE)
	end

	--PartyMemberFrame1HealthBar:SetStatusBarTexture(NAME_TEXTURE);
	--PartyMemberFrame1ManaBar:SetStatusBarTexture(NAME_TEXTURE);
	--Add party frames
end

function UnitFrames_Style_TargetOfTargetFrame()
	-- May use this at some point
	TargetofTargetPortrait:ClearAllPoints()
	TargetofTargetPortrait:SetPoint("BOTTOMRIGHT", TargetofTargetFrame, "BOTTOMRIGHT", -53, 5)

	--MainMenuBarTexture3:Hide()
	--MainMenuBarTexture2:Hide()
	--MainMenuBarTexture1:Hide()
	--MainMenuMaxLevelBar0:Hide()
	--ActionBarUpButton:Hide()
	--ActionBarDownButton:Hide()
	--MainMenuBarPerformanceBarFrame:Hide()
	--KeyRingButton:Hide();

	--ShowBonusActionBar();
end

function UnitFrames_Style_PetFrame()
	-- May use this at some point
	--PetFrameTexture:SetTexture("Interface\\TargetingFrame\\UI-TargetofTargetFrame");
	
	if (GetCVar("ufImprovedPet") == "1") then
		PetFrameTexture:SetTexCoord(1, 0, 0, 1)
		PetFrameTexture:ClearAllPoints()
		PetFrameTexture:SetPoint("BOTTOMRIGHT", PlayerFrame, "BOTTOMRIGHT", -104, -28)--HERE -102, -29 -- -2, +1

		--PetFrame:SetPoint("BOTTOMRIGHT",0,0);

		PetPortrait:ClearAllPoints() 
		PetPortrait:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", -86, 8)

		PetAttackModeTexture:ClearAllPoints() 
		PetAttackModeTexture:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", -46, -22)

		PetFrameHealthBar:ClearAllPoints()
		PetFrameHealthBar:SetWidth(45)
		PetFrameHealthBar:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", -125, 27)

		PetFrameHealthBarText:ClearAllPoints()
		PetFrameHealthBarText:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", -125, 27)

		PetFrameManaBar:ClearAllPoints()
		PetFrameManaBar:SetWidth(45)
		PetFrameManaBar:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", -125, 18)

		PetFrameManaBarText:ClearAllPoints()
		PetFrameManaBarText:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", -125, 17)

		PetName:ClearAllPoints()
		PetName:SetPoint("BOTTOMRIGHT", PetFrame, "BOTTOMRIGHT", -125, 6)
	end
end

-- Single place that decides the player frame art, from the dark/compact CVars.
-- The player frame has no classification art, unlike the target frame.
function UnitFrames_ApplyPlayerTexture()
	local style;
	if (GetCVar("ufCompactMode") == "1") then
		if (GetCVar("ufDarkMode") == "1") then
			style = "DarkCompactUI";
		else
			style = "compactUI";
		end
	else
		if (GetCVar("ufDarkMode") == "1") then
			style = "darkUI";
		else
			style = "UI";
		end
	end

	PlayerFrameTexture:SetTexture("Interface\\Addons\\EquadisUnitFrames\\Textures\\" .. style .. "-TargetingFrame");
end

function UnitFrames_Style_PlayerFrame()
	PlayerFrameHealthBar.lockColor = true;
	PlayerFrameHealthBar.capNumericDisplay = true;


	--PlayerFrame:SetScale(1.3);
	--TargetFrame:SetScale(1.3);

	--PlayerFrameManaBarText:SetTextColor(.6, .65, 1)

	UnitFrames_ApplyPlayerTexture();

	if (GetCVar("ufCompactMode") == "0") then
		PlayerFrameHealthBar:SetWidth(119);
		PlayerFrameHealthBar:SetHeight(29);
		PlayerFrameHealthBar:SetPoint("TOPLEFT",106,-22);
		UnitFrames_UpdateHealthTextPos();

		PlayerFrameManaBar:SetPoint("TOPLEFT",106,-51);
		UnitFrames_UpdatePowerTextPos();
	else
		--PlayerFrameTexture:SetTexture("");
		--PlayerFrameTexture:SetTexCoord(1, 0, 0, 1)
		--PlayerFrameTexture:ClearAllPoints()
		--PlayerFrameTexture:SetPoint("CENTER", PlayerFrame, "CENTER", 49, -22)

		PlayerFrameBackground:SetPoint("TOPLEFT",106,-24);
		PlayerFrameBackground:SetHeight(30);

		PlayerFrameHealthBar:SetHeight(20);
		PlayerFrameHealthBar:SetPoint("TOPLEFT",106,-22);
		UnitFrames_UpdateHealthTextPos();

		PlayerFrameManaBar:SetPoint("TOPLEFT",106,-42);
		UnitFrames_UpdatePowerTextPos();

		--[[
		if (GetCVar("ufDarkMode") == "1") then
			PlayerFrameTexture:SetVertexColor(.3,.3,.3)
			TargetofTargetTexture:SetVertexColor(.3,.3,.3)
			PetFrameTexture:SetVertexColor(.3,.3,.3)
		end --]]

	end

	if UnitFramesConfig.StatusGlow == 1 then
	--if (GetCVar("ufStatusGlow") == "1") then
		PlayerStatusTexture:SetTexture("Interface\\Addons\\EquadisUnitFrames\\Textures\\UI-Player-Status");
	else
		PlayerStatusTexture:SetTexture(nil);
	end
end

function UnitFrames_ColorUpdate(value, smooth) --> HealthBar_OnValueChanged
	if this == PlayerFrameHealthBar then
		--cv = tonumber(GetCVar'ufPlayerClassColor')
		--if cv == 1 then
		--if GetCVar'ufPlayerClassColor' == '1' then
		if UnitFramesConfig.PlayerClassColor == 1 then
			PlayerFrameHealthBar:SetStatusBarColor(UnitColor("player"));
		else
			PlayerFrameHealthBar:SetStatusBarColor(UnitFrames_Color('Player'));
		end
	else
		if ( not value ) then
			return;
		end
		local r, g, b;
		local min, max = this:GetMinMaxValues();
		if ( (value < min) or (value > max) ) then
			return;
		end
		if ( (max - min) > 0 ) then
			value = (value - min) / (max - min);
		else
			value = 0;
		end
		if(smooth) then
			if(value > 0.5) then
				r = (1.0 - value) * 2;
				g = 1.0;
			else
				r = 1.0;
				g = value * 2;
			end
		else
			r = 0.0;
			g = 1.0;
		end
		b = 0.0;
		this:SetStatusBarColor(r, g, b);
	end
end

function UnitFrames_Style_TargetFrame(unit)
		local classification = UnitClassification("target");
		if (GetCVar("ufCompactMode") == "1") then
			TargetFrameBackground:SetHeight(30);
			TargetFrameHealthBar:SetHeight(20);
			TargetFrameHealthBar:SetPoint("TOPLEFT",6,-22);
			TargetFrameManaBar:ClearAllPoints()
			TargetFrameManaBar:SetPoint("TOPRIGHT",-106,-42);
			TargetFrameNameBackground:Hide();
		else
			if (classification == "minus") then
				TargetFrameHealthBar:SetHeight(12);
				TargetFrameHealthBar:SetPoint("TOPLEFT",6,-41);
				TargetFrameManaBar:SetPoint("TOPLEFT",6,-51);
				TargetDeadText:SetPoint("CENTER",-50,4);
				TargetFrameNameBackground:Hide()
			else
				TargetFrameHealthBar:SetHeight(29);
				TargetFrameHealthBar:SetPoint("TOPLEFT",6,-22);
				TargetFrameManaBar:SetPoint("TOPLEFT",6,-51);
				TargetDeadText:SetPoint("CENTER",-50,6);
				TargetFrameNameBackground:Hide();
			end
			TargetFrameHealthBar:SetWidth(119);
			TargetFrameHealthBar.lockColor = true;
		end
end

function true_format(v)            -- STATUS TEXT FORMATTING ie 1.11k, 2.34m
         -- Decimals decides the precision, e.g. 1110 -> 1k / 1.1k / 1.11k / 1.11k.
         -- 'Format HP<10k' decides whether values between 1k and 10k are
         -- abbreviated at all.
         local dp = UnitFramesConfig.Decimals or 2
         if dp < 0 then dp = 0 elseif dp > 3 then dp = 3 end
         if v > 1E6 then return string.format('%.'..dp..'fm', v/1E6)
         elseif v > 1E4 then return string.format('%.'..dp..'fk', v/1E3)
         elseif v > 1E3 and UnitFramesConfig.TrueFormat == 1 then return string.format('%.'..dp..'fk', v/1E3)
         else return v
	end
end

-- Formats a statusbar value according to format:
-- 1 = value/max, 2 = value, 3 = percent, 4 = value (percent), 5 = none
function uf_FormatStatusText(v, max, format)
	if format == 5 then
		return ''
	end
	local percent = 0
	if max > 0 then
		percent = math.floor(v/max*100)
	end
	if format == 3 then
		return percent..'%'
	elseif format == 4 then
		return true_format(v)..' ('..percent..'%)'
	elseif format == 2 then
		return true_format(v)
	else
		return true_format(v)..'/'..true_format(max)
	end
end

-- Text positioning
--
-- Every text anchors to its OWN bar rather than to the frame, so player and target
-- stay aligned automatically: the two frames' bars are the same size and sit at the
-- same height, and a bar that grows (resource bar hidden) carries its text with it.
-- The target side is X mirrored, matching the mirrored frame art.

function UnitFrames_UpdateHealthTextPos()
	local x = UnitFramesConfig.HealthTextX or 0
	local y = UnitFramesConfig.HealthTextY or 0
	PlayerFrameHealthBarText:ClearAllPoints()
	PlayerFrameHealthBarText:SetPoint("CENTER", PlayerFrameHealthBar, "CENTER", x, y)
	if MH3Blizz_Update_TextPos then
		MH3Blizz_Update_TextPos()
	end
end

function UnitFrames_UpdatePowerTextPos()
	local x = UnitFramesConfig.PowerTextX or 0
	local y = UnitFramesConfig.PowerTextY or 0
	PlayerFrameManaBarText:ClearAllPoints()
	PlayerFrameManaBarText:SetPoint("CENTER", PlayerFrameManaBar, "CENTER", x, y)
	if MH3Blizz_Update_TextPos then
		MH3Blizz_Update_TextPos()
	end
end

-- Names anchor to the health bar's TOP edge, which stays put when the bar grows
function UnitFrames_UpdateNamePos()
	local x = UnitFramesConfig.NameTextX or 0
	local y = UnitFramesConfig.NameTextY or 0
	PlayerName:ClearAllPoints()
	PlayerName:SetPoint("CENTER", PlayerFrameHealthBar, "TOP", x, y + 5)
	TargetName:ClearAllPoints()
	TargetName:SetPoint("CENTER", TargetFrameHealthBar, "TOP", -x, y + 5)
end

-- Applies HPFontSize to all health texts and MPFontSize to all resource texts
function UnitFrames_UpdateStatusFonts()
	local hp = UnitFramesConfig.HPFontSize or 10
	local mp = UnitFramesConfig.MPFontSize or 10
	local flags
	if UnitFramesConfig.NameOutline == 1 then
		flags = 'OUTLINE'
	end
	PlayerFrameHealthBarText:SetFont(STANDARD_TEXT_FONT, hp, flags)
	PetFrameHealthBarText:SetFont(STANDARD_TEXT_FONT, hp - 2, flags)
	if MobHealth3BlizzardHealthText then
		MobHealth3BlizzardHealthText:SetFont(STANDARD_TEXT_FONT, hp, flags)
	end
	PlayerFrameManaBarText:SetFont(STANDARD_TEXT_FONT, mp, flags)
	PetFrameManaBarText:SetFont(STANDARD_TEXT_FONT, mp - 2, flags)
	if MobHealth3BlizzardPowerText then
		MobHealth3BlizzardPowerText:SetFont(STANDARD_TEXT_FONT, mp, flags)
	end
	if emtext then
		emtext:SetFont(STANDARD_TEXT_FONT, mp, flags)
	end
end

-- Applies NameTextFontSize and the outline setting to every unit name
function UnitFrames_UpdateNameFonts()
	local size = UnitFramesConfig.NameTextFontSize or 11
	local flags
	if UnitFramesConfig.NameOutline == 1 then
		flags = 'OUTLINE'
	end
	PlayerName:SetFont("Fonts\\FRIZQT__.TTF", size, flags)
	TargetName:SetFont("Fonts\\FRIZQT__.TTF", size, flags)
	TargetofTargetName:SetFont("Fonts\\FRIZQT__.TTF", size - 1, flags)
	PetName:SetFont("Fonts\\FRIZQT__.TTF", size - 1, flags)
end

function UnitFrames_TextStatusBar_UpdateTextString(textStatusBar)	
	if ( not textStatusBar ) then
		textStatusBar = this;
	end
	local string = textStatusBar.TextString;

	if(string) then
		local value = textStatusBar:GetValue();
		local valueMin, valueMax = textStatusBar:GetMinMaxValues();
		local pp = UnitPowerType'player'
    	local v  = math.floor(textStatusBar:GetValue())
    	local min, max = textStatusBar:GetMinMaxValues()
        local percent = math.floor(v/max*100)
		local _, class = UnitClass("player")
		--if (GetCVar("ufColoredSbText") == "1") then
		if UnitFramesConfig.ColoredSbText == 1 then
			if  textStatusBar:GetName() == 'PlayerFrameManaBar' or textStatusBar:GetName() == 'TargetFrameManaBar' then
				if class == 'ROGUE' or (class == 'DRUID' and pp == 3) then
					string:SetTextColor(250/255, 240/255, 200/255)
				elseif class == 'WARRIOR' or (class == 'DRUID' and pp == 1) then
					string:SetTextColor(250/255, 108/255, 108/255)
				else
					string:SetTextColor(.6, .65, 1)
				end
			elseif textStatusBar:GetName() == 'PlayerFrameHealthBar' then
				gradient(v, string, min, max)
			end
		end
			
		local format = UnitFramesConfig.HealthFormat or 1
		if strfind(textStatusBar:GetName() or '', 'ManaBar') then
			format = UnitFramesConfig.PowerFormat or 1
		end

		if ( valueMax > 0 ) then
			textStatusBar:Show();

			-- 'None' suppresses the text entirely, including the zero/dead text
			if ( format == 5 ) then
				string:SetText('');
				string:Hide();
			elseif ( value == 0 and textStatusBar.zeroText ) then
				string:SetText(textStatusBar.zeroText);
				textStatusBar.isZero = 1;
				string:Show();
			else
				textStatusBar.isZero = nil;
					string:SetText(uf_FormatStatusText(v, max, format))
				if ( GetCVar("statusBarText") == "1" and textStatusBar.textLockable ) then
					string:Show();
				elseif ( textStatusBar.lockShow > 0 ) then
					string:Show();
				else
					string:Hide();
				end
			end
		else
			textStatusBar:Hide();
		end
	end
end

function UnitFrames_TargetFrame_Update()

	for i = 1, 5 do
        local bu = _G['TargetFrameBuff'..i]
        modSkin(bu, 1)
        modSkinColor(bu, .3, .3, .3)
		--bu:Show()
    end

    for i = 1, 16 do
        local bu = _G['TargetFrameDebuff'..i]
        --modSkin(bu, 1)
        --modSkinColor(bu, 1, 0, 0)
		--bu:Show()
    end

    for i = 1, 4 do
        local bu = _G['TargetofTargetFrameDebuff'..i]
        modSkin(bu, -1)
        modSkinColor(bu, 1, 0, 0)
		--bu:Show()
    end

	--ShowBonusActionBar();
	--BONUSACTIONBAR_XPOS = 512


	MH3Blizz:PowerUpdate();
	-- Set back color of health bar
	TargetofTarget_Update();
	if ( UnitIsTapped("target") and not UnitIsTappedByPlayer("target") ) then
		-- Gray if npc is tapped by other player
		this.healthbar:SetStatusBarColor(UnitFrames_Color('Tapped'));
	else
		-- Standard by class etc if not
		this.healthbar:SetStatusBarColor(UnitColor(this.healthbar.unit));	
	end
end

function UnitFrames_PetFrame_OnUpdate(elapsed)
	if ( PetAttackModeTexture:IsVisible() ) then
		local alpha = 255;
		local counter = this.attackModeCounter + elapsed;
		local sign    = this.attackModeSign;
		

		if ( counter > 0.5 ) then
			sign = -sign;
			this.attackModeSign = sign;
		end
		counter = mod(counter, 0.5);
		this.attackModeCounter = counter;

		if ( sign == 1 ) then
			alpha = (55  + (counter * 400)) / 255;
		else
			alpha = (255 - (counter * 400)) / 255;
		end
		PetAttackModeTexture:SetVertexColor(1.0, 1.0, 1.0, alpha);
	end

	if (GetCVar("ufImprovedPet") == "1") then
		PetFrameTexture:SetTexture("Interface\\TargetingFrame\\UI-TargetofTargetFrame");
		PetFrameHappiness:Hide()

		local happiness, damagePercentage, loyaltyRate = GetPetHappiness()
		local pp = UnitPowerType'pet'
		local _, class = UnitClass("player")

		if(pp == 2) then
			-- Better color for pet energy bar
			this.manabar:SetStatusBarColor(1,102/255,0)
		else
			this.manabar:SetStatusBarColor(0,0,1)
		end
		if class == 'HUNTER' then
			-- Hunter pets read happiness instead: fed, content, unhappy
			if (happiness == 3) then
				this.healthbar:SetStatusBarColor(UnitFrames_Color('Friendly'))
			elseif (happiness == 2) then
				this.healthbar:SetStatusBarColor(UnitFrames_Color('Neutral'))
			else
				this.healthbar:SetStatusBarColor(UnitFrames_Color('Hostile'))
			end
		else
			-- Warlock pets, totems and other summons; Blizzard leaves these on
			-- the player-controlled reaction color, which is a blue
			this.healthbar:SetStatusBarColor(UnitFrames_Color('Friendly'))
		end
	end
	CombatFeedback_OnUpdate(elapsed);

	--if (GetCVar("ufHidePetText") == "1") then
	if UnitFramesConfig.HidePetText == 1 then
		PetFrame.healthbar.TextString:Hide();
		PetFrame.manabar.TextString:Hide();
	end
end

function UnitFrames_TargetFrame_CheckClassification()
	local classification = UnitClassification("target");

	if (GetCVar("ufDarkMode") == "1") then

		if (GetCVar("ufCompactMode") == "1") then
			-- DARK COMPACT FRAMES
			UnitFrames_SetTexture(TargetFrameTexture, "DarkCompactUI");

		else
			-- DARK EXTENDED FRAMES
			UnitFrames_SetTexture(TargetFrameTexture, "darkUI");
		end
	else
		if (GetCVar("ufCompactMode") == "1") then
			-- LIGHT COMPACT FRAMES
			UnitFrames_SetTexture(TargetFrameTexture, "compactUI");
		else
			-- LIGHT EXTENDED FRAMES
			UnitFrames_SetTexture(TargetFrameTexture, "UI");
		end
	end
end

function UnitFrames_SetTexture(frame, type)
	local classification = UnitClassification("target");

	if ( classification == "worldboss" ) then
		frame:SetTexture("Interface\\Addons\\EquadisUnitFrames\\Textures\\" .. type .. "-TargetingFrame-Elite");
	elseif ( classification == "rareelite"  ) then
		frame:SetTexture("Interface\\Addons\\EquadisUnitFrames\\Textures\\" .. type .. "-TargetingFrame-Rare-Elite");
	elseif ( classification == "elite"  ) then
		frame:SetTexture("Interface\\Addons\\EquadisUnitFrames\\Textures\\" .. type .. "-TargetingFrame-Elite");
	elseif ( classification == "rare"  ) then
		frame:SetTexture("Interface\\Addons\\EquadisUnitFrames\\Textures\\" .. type .. "-TargetingFrame-Rare");
	else
		frame:SetTexture("Interface\\Addons\\EquadisUnitFrames\\Textures\\" .. type .. "-TargetingFrame");
	end
end

function UnitFrames_Settings_Compact()
	--TargetFrameTexture:SetTexture("Interface\\Addons\\EquadisUnitFrames\\Textures\\UI-TargetingFrame-NoMana");
	
	TargetFrameBackground:SetHeight(30);
	TargetFrameHealthBar:SetHeight(20);
	TargetFrameManaBar:ClearAllPoints()
	TargetFrameManaBar:SetPoint("TOPRIGHT",-106,-42);

end

function UnitFrames_TargetFrame_CheckFaction()
	local factionGroup = UnitFactionGroup("target");
	if ( UnitIsPVPFreeForAll("target") ) then
		TargetPVPIcon:SetTexture("Interface\\TargetingFrame\\UI-PVP-FFA");
		TargetPVPIcon:Show();
	elseif ( factionGroup and UnitIsPVP("target") ) then
		TargetPVPIcon:SetTexture("Interface\\TargetingFrame\\UI-PVP-"..factionGroup);
		TargetPVPIcon:Show();
	else
		TargetPVPIcon:Hide();
	end
	UnitFrames_Style_TargetFrame(this.unit);
end

-- Utility functions

-- One configured health color, falling back to the shipped default so a
-- half-written saved variable cannot blank a bar out.
function UnitFrames_Color(key)
	local c = UnitFramesConfig and UnitFramesConfig.Colors and UnitFramesConfig.Colors[key];
	if not c then
		c = UNITFRAMES_DEFAULT_COLORS[key];
	end
	return c.r, c.g, c.b;
end

-- Reaction color for anything that is not class colored. Pets, totems and
-- summons are friendly and player controlled, which Blizzard paints with
-- UnitReactionColor[1] (a blue) rather than the friendly green, so reaction is
-- read from UnitReaction/UnitIsFriend here instead of from the target frame's
-- name background.
function UnitFrames_ReactionColor(unit)
	if ( UnitCanAttack("player", unit) and UnitCanAttack(unit, "player") ) then
		local reaction = UnitReaction(unit, "player");
		if ( reaction and reaction == 4 ) then
			return UnitFrames_Color('Neutral');
		end
		return UnitFrames_Color('Hostile');
	elseif ( UnitIsFriend("player", unit) ) then
		return UnitFrames_Color('Friendly');
	end
	-- Attackable but not attacking back: still an enemy
	if ( UnitCanAttack("player", unit) ) then
		return UnitFrames_Color('Hostile');
	end
	return UnitFrames_Color('Neutral');
end

-- Repaints every health bar the addon owns, so a color change in the options
-- panel shows without waiting for the next target/health event.
function UnitFrames_RefreshColors()
	if UnitFramesConfig.PlayerClassColor == 1 then
		PlayerFrameHealthBar:SetStatusBarColor(UnitColor("player"));
	else
		PlayerFrameHealthBar:SetStatusBarColor(UnitFrames_Color('Player'));
	end
	if UnitExists("target") then
		if ( UnitIsTapped("target") and not UnitIsTappedByPlayer("target") ) then
			TargetFrameHealthBar:SetStatusBarColor(UnitFrames_Color('Tapped'));
		else
			TargetFrameHealthBar:SetStatusBarColor(UnitColor("target"));
		end
	end
	if UnitExists("targettarget") then
		TargetofTargetHealthBar:SetStatusBarColor(UnitColor("targettarget"));
	end
end

function UnitColor(unit)
	local r, g, b;
	local localizedClass, englishClass = UnitClass(unit);
	local classColor = RAID_CLASS_COLORS[englishClass];
	--local cv;

	if ( ( not UnitIsPlayer(unit) ) and ( ( not UnitIsConnected(unit) ) or ( UnitIsDeadOrGhost(unit) ) ) ) then
		--Color it gray
		r, g, b = UnitFrames_Color('Tapped');
	elseif ( UnitIsPlayer(unit) ) then
		--Try to color it by class.
		if UnitFramesConfig.PlayerClassColor == 1 then
			if ( classColor ) then
				if ( englishClass == "SHAMAN" ) then
					r, g, b = 0, 0.44, 0.87;
				else
					r, g, b = classColor.r, classColor.g, classColor.b;
				end
			else
				r, g, b = UnitFrames_ReactionColor(unit);
			end
		elseif ( UnitIsUnit(unit, "player") ) then
			r, g, b = UnitFrames_Color('Player');
		else
			r, g, b = UnitFrames_ReactionColor(unit);
		end

	else
		-- NPCs, pets, totems and summons
		if UnitFramesConfig.NPCClassColor == 1 and classColor then
			r, g, b = classColor.r, classColor.g, classColor.b;
		else
			r, g, b = UnitFrames_ReactionColor(unit);
		end
	end
	
	return r, g, b;
end


function UnitFrames_ClassPortraits ()
	
	if GetCVar'ufClassPortrait' == '0' then
		return;
	
	else 
		local function log(msg) DEFAULT_CHAT_FRAME:AddMessage(msg) end -- alias for convenience
		local ClassPortraits = CreateFrame("Frame", nil, UIParent);
		local iconPath="Interface\\Addons\\EquadisUnitFrames\\UI-CLASSES-CIRCLES"
		-- copied from TBC Client 2.4.3
		local CLASS_BUTTONS = {
			["HUNTER"] = {
				0, -- [1]	
				0.25, -- [2] 
				0.25, -- [3] 
				0.5, -- [4]  
			},
			["WARRIOR"] = {
				0, -- [1]
				0.25, -- [2]
				0, -- [3]
				0.25, -- [4]
			},
			["ROGUE"] = {
				0.49609375, -- [1]
				0.7421875, -- [2]
				0, -- [3]
				0.25, -- [4]
			},
			["MAGE"] = {
				0.25, -- [1]
				0.49609375, -- [2]
				0, -- [3]
				0.25, -- [4]
			},
			["PRIEST"] = {
				0.49609375, -- [1]
				0.7421875, -- [2]
				0.25, -- [3]
				0.5, -- [4]
			},
			["WARLOCK"] = {
				0.7421875, -- [1]
				0.98828125, -- [2]
				0.25, -- [3]
				0.5, -- [4]
			},
			["DRUID"] = {
				0.7421875, -- [1]
				0.98828125, -- [2]
				0, -- [3]
				0.25, -- [4]
			},
			["SHAMAN"] = {
				0.25, -- [1]
				0.49609375, -- [2]
				0.25, -- [3]
				0.5, -- [4]
			},
			["PALADIN"] = {
				0, -- [1]
				0.25, -- [2]
				0.5, -- [3]
				0.75, -- [4]
			},
		}

		-- event: UNIT_PORTRAIT_UPDATE
		-- found this: 16.11.2013; can probably be used

		local partyFrames = {
			[1] = PartyMemberFrame1,
			[2] = PartyMemberFrame2,
			[3] = PartyMemberFrame3,
			[4] = PartyMemberFrame4,
		}

		ClassPortraits:SetScript("OnUpdate",  function()
			if PlayerFrame.portrait~=nil then
				local _, class = UnitClass("player")
				local iconCoords = CLASS_BUTTONS[class]
				PlayerFrame.portrait:SetTexture(iconPath, true)
				PlayerFrame.portrait:SetTexCoord(unpack(iconCoords))
			end
			for i=1, GetNumPartyMembers() do
				if partyFrames[i].portrait~=nil then
					local _, class = UnitClass("party"..i)
					if not CLASS_BUTTONS[class] then return end
					partyFrames[i].portrait:SetTexture(iconPath, true)
					partyFrames[i].portrait:SetTexCoord(unpack(CLASS_BUTTONS[class]))
				end
			end
				if(UnitName("target")~=nil and UnitIsPlayer("target") ~= nil and TargetFrame.portrait~=nil) then
					local _, class = UnitClass("target")
					TargetFrame.portrait:SetTexture(iconPath, true)
					TargetFrame.portrait:SetTexCoord(unpack(CLASS_BUTTONS[class]))
				elseif(UnitName("target")~=nil) then
					TargetFrame.portrait:SetTexCoord(0,1,0,1)
				end
		
				if(UnitName("targettarget")~=nil and UnitIsPlayer("targettarget") ~= nil and TargetofTargetFrame.portrait~=nil) then
				local _, class = UnitClass("targettarget")
				TargetofTargetFrame.portrait:SetTexture(iconPath, true)
				TargetofTargetFrame.portrait:SetTexCoord(unpack(CLASS_BUTTONS[class]))
				elseif(UnitName("targettarget")~=nil) then
					TargetofTargetFrame.portrait:SetTexCoord(0,1,0,1)
			end
		end
		)
	end
end

function UnitFrames_DarkMode()
	-- Dark borders UI, code from modUI
	for _, v in pairs({
			-- MINIMAP CLUSTER
		MinimapBorder,
		MiniMapMailBorder,
		MiniMapTrackingBorder,
		MiniMapMeetingStoneBorder,
		MiniMapMailBorder,
		MiniMapBattlefieldBorder,
			-- UNIT & CASTBAR
		--PlayerFrameTexture,
		--TargetFrameTexture,
		PetFrameTexture,
		PartyMemberFrame1Texture,
		PartyMemberFrame2Texture,
		PartyMemberFrame3Texture,
		PartyMemberFrame4Texture,
		PartyMemberFrame1PetFrameTexture,
		PartyMemberFrame2PetFrameTexture,
		PartyMemberFrame3PetFrameTexture,
		PartyMemberFrame4PetFrameTexture,
		TargetofTargetTexture,
		CastingBarBorder,
			-- MAIN MENU BAR
		MainMenuBarTexture0,
		MainMenuBarTexture1,
		MainMenuBarTexture2,
		MainMenuBarTexture3,
		MainMenuMaxLevelBar0,
		MainMenuMaxLevelBar1,
		MainMenuMaxLevelBar2,
		MainMenuMaxLevelBar3,
		MainMenuXPBarTextureLeftCap,
		MainMenuXPBarTextureRightCap,
		MainMenuXPBarTextureMid,
		BonusActionBarTexture0,
		BonusActionBarTexture1,
		ReputationWatchBarTexture0,
		ReputationWatchBarTexture1,
		ReputationWatchBarTexture2,
		ReputationWatchBarTexture3,
		ReputationXPBarTexture0,
		ReputationXPBarTexture1,
		ReputationXPBarTexture2,
		ReputationXPBarTexture3,
		SlidingActionBarTexture0,
		SlidingActionBarTexture1,
		MainMenuBarLeftEndCap,
		MainMenuBarRightEndCap,
		ExhaustionTick:GetNormalTexture(),
	})	do 
		v:SetVertexColor(UNITFRAMES_UI_COLOR.r, UNITFRAMES_UI_COLOR.g, UNITFRAMES_UI_COLOR.b)
	end
end

gradient = function(v, f, min, max)
        
    if v < min or v > max then return end
    if (max - min) > 0 then
        v = (v - min)/(max - min)
    else
        v = 0
    end
    if v > .5 then
        r = (1 - v)*2
        g = 1
    else
        r = 1
        g = v*2
    end
    b = 0
    f:SetTextColor(r*1.5, g*1.5, b*1.5)
end

function uf_chattext(txt)
	if( DEFAULT_CHAT_FRAME ) then
		DEFAULT_CHAT_FRAME:AddMessage( fontLightBlue.."<UnitFrames> "..txt)
	end
end 

function UnitFrames_OnLoad() 
	UnitFrames:SetScript("OnEvent", UnitFrames_OnEvent)
	UnitFrames:RegisterEvent('ADDON_LOADED');
	UnitFrames:RegisterEvent('PLAYER_ENTERING_WORLD');
	--UnitFrames:RegisterEvent('VARIABLES_LOADED');
end

function UnitFrames_OnEvent() 	
	if IsAddOnLoaded'modui' then                   -- modUI
    	uf_modui = true;
    end

	--if IsAddOnLoaded'KLHThreatMeter' then                   -- modUI
    --	uf_KTM = true;
    --end

	if (event == "ADDON_LOADED") then	--makes sure it doesnt fire more than once.
		if (arg1 == ADDON_NAME) then 
			--if (event == "PLAYER_ENTERING_WORLD") then
				UnitFrames_Initialize(); 
			--end
		end
    end 
end

UnitFrames_OnLoad();
