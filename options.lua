-- Options panel: category list down the left, one page shown on the right.

local menu = CreateFrame('Frame', 'UnitFrames_OptionsFrame', UIParent)

	local _, class = UnitClass'player'

	local PANEL_W, PANEL_H = 470, 430
	local SIDEBAR_W        = 104
	local CONTENT_X        = SIDEBAR_W + 30	-- left edge of the page area
	local CONTENT_Y        = -62			-- top edge of the page area

	menu:SetWidth(PANEL_W) menu:SetHeight(PANEL_H)
	menu:SetPoint('CENTER', UIParent)
	menu:SetBackdrop({bgFile   = [[Interface\Tooltips\UI-Tooltip-Background]],
	                  edgeFile = [[Interface\DialogFrame\UI-DialogBox-Border]],
					  insets   = {left = 11, right = 12, top = 12, bottom = 11}})
	menu:SetBackdropColor(0, 0, 0, 1)
	menu:SetBackdropBorderColor(.2, .2, .2)
	menu:SetMovable(true) menu:SetUserPlaced(true)
	menu:RegisterForDrag'LeftButton' menu:EnableMouse(true)
	menu:SetScript('OnDragStart', function() menu:StartMoving() end)
	menu:SetScript('OnDragStop', function() menu:StopMovingOrSizing() end)
	menu:SetFrameStrata'DIALOG'
	menu:Hide();

	menu.x = CreateFrame('Button', 'UnitFrames_OptionsClose', menu, 'UIPanelCloseButton')
	menu.x:SetPoint('TOPRIGHT', -6, -6)
	menu.x:SetScript('OnClick', function() menu:Hide() end)

	menu.header = menu:CreateTexture(nil, 'ARTWORK')
	menu.header:SetWidth(256) menu.header:SetHeight(64)
	menu.header:SetPoint('TOP', menu, 0, 12)
	menu.header:SetTexture[[Interface\DialogFrame\UI-DialogBox-Header]]
	menu.header:SetVertexColor(.2, .2, .2)

	menu.header.t = menu:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
	menu.header.t:SetPoint('TOP', menu.header, 0, -14)
	menu.header.t:SetText"Equadis' UnitFrames"

	-- Divider between the category list and the page area
	menu.divider = menu:CreateTexture(nil, 'ARTWORK')
	menu.divider:SetTexture(1, 1, 1, .12)
	menu.divider:SetWidth(1) menu.divider:SetHeight(PANEL_H - 130)
	menu.divider:SetPoint('TOPLEFT', menu, CONTENT_X - 14, CONTENT_Y + 4)

	----------------------------------------------------
	-- Reload prompt, shown by options that only take effect on a fresh UI
	menu.reload = CreateFrame('Button', 'UnitFrames_OptionsReload', menu, 'UIPanelButtonTemplate')
	menu.reload:SetWidth(100) menu.reload:SetHeight(20)
	menu.reload:SetText'Reload UI'
	menu.reload:SetFont(STANDARD_TEXT_FONT, 10)
	menu.reload:SetPoint('BOTTOM', menu, 0, 20)
	menu.reload:SetScript('OnClick', ReloadUI)
	menu.reload:Hide()

	menu.reload.description = menu:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
	menu.reload.description:SetPoint('BOTTOM', menu.reload, 'TOP', 0, 4)
	menu.reload.description:SetWidth(260)
	menu.reload.description:SetText'|cffff6c6cThese settings need a UI reload.|r'
	menu.reload.description:Hide()

	function reload_request()
		menu.reload:Show();
		menu.reload.description:Show();
	end

	----------------------------------------------------
	-- Category list and pages
	menu.pages      = {}
	menu.categories = {}

	local function uf_SelectCategory(name)
		for _, cat in ipairs(menu.categories) do
			if cat.name == name then
				cat.page:Show()
				cat.button:LockHighlight()
				cat.label:SetTextColor(1, .82, 0)
			else
				cat.page:Hide()
				cat.button:UnlockHighlight()
				cat.label:SetTextColor(.7, .7, .7)
			end
		end
		menu.selected = name
	end

	local function uf_AddCategory(name)
		local index = table.getn(menu.categories) + 1

		local page = CreateFrame('Frame', nil, menu)
		page:SetPoint('TOPLEFT', menu, CONTENT_X, CONTENT_Y)
		page:SetWidth(PANEL_W - CONTENT_X - 20)
		page:SetHeight(PANEL_H + CONTENT_Y - 60)
		page:Hide()
		menu.pages[name] = page

		local button = CreateFrame('Button', nil, menu)
		button:SetWidth(SIDEBAR_W) button:SetHeight(22)
		button:SetPoint('TOPLEFT', menu, 18, CONTENT_Y + 4 - (index - 1) * 24)
		button:SetHighlightTexture[[Interface\QuestFrame\UI-QuestTitleHighlight]]

		-- A bare button has no font string of its own in 1.12, so build one
		local label = button:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
		label:SetPoint('LEFT', button, 6, 0)
		label:SetJustifyH'LEFT'
		label:SetText(name)
		button:SetFontString(label)

		button:SetScript('OnClick', function() uf_SelectCategory(name) end)

		table.insert(menu.categories, {name = name, page = page, button = button, label = label})
		return page
	end

	local general  = uf_AddCategory'General'
	local colors   = uf_AddCategory'Colors'
	local text     = uf_AddCategory'Text'
	local position = uf_AddCategory'Position'
	local bars     = uf_AddCategory'Bars'

	----------------------------------------------------
	-- Widget helpers. Every one anchors to its page, so a control can be moved
	-- between categories by changing one argument.

	local function uf_AddCheck(page, name, label, x, y)
		local c = CreateFrame('CheckButton', 'UnitFrames_check_'..name, page, 'UICheckButtonTemplate')
		c:SetHeight(20) c:SetWidth(20)
		c:SetPoint('TOPLEFT', page, x, y)
		local t = _G[c:GetName()..'Text']
		t:SetJustifyH'LEFT'
		t:SetWidth(150)
		t:SetPoint('LEFT', c, 'RIGHT', 4, 0)
		t:SetText(label)
		return c
	end

	local function uf_AddDropDown(page, name, label, x, y, width, init)
		local l = page:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
		l:SetPoint('TOPLEFT', page, x + 18, y)
		l:SetText(label)

		local d = CreateFrame('Frame', 'UnitFrames_dd_'..name, page, 'UIDropDownMenuTemplate')
		d:SetPoint('TOPLEFT', page, x - 16, y - 12)
		UIDropDownMenu_Initialize(d, init)
		UIDropDownMenu_SetWidth(width, d)
		return d
	end

	-- Slider paired with an edit box for typing an exact value
	local function uf_AddSlider(page, id, label, minv, maxv, x, y, setter)
		local s = CreateFrame('Slider', 'UnitFrames_slider_'..id, page, 'OptionsSliderTemplate')
		s:SetWidth(180)
		s:SetHeight(16)
		s:SetPoint('TOPLEFT', page, x, y)
		s:SetMinMaxValues(minv, maxv)
		s:SetValueStep(1)
		s:SetValue(minv)
		_G[s:GetName()..'Low']:SetText''
		_G[s:GetName()..'High']:SetText''
		_G[s:GetName()..'Text']:SetText(label)

		local box = CreateFrame('EditBox', 'UnitFrames_slider_'..id..'Box', page, 'InputBoxTemplate')
		box:SetWidth(36)
		box:SetHeight(18)
		box:SetPoint('LEFT', s, 'RIGHT', 14, 0)
		box:SetFont(STANDARD_TEXT_FONT, 10)
		box:SetAutoFocus(false)
		box:SetMaxLetters(4)
		box:SetJustifyH'CENTER'

		s.box = box
		s.setter = setter

		-- syncing guards against the slider and the box re-triggering each other;
		-- quiet moves the slider without applying, for values only being shown
		s:SetScript('OnValueChanged', function()
			local v = s:GetValue()
			if not s.syncing then
				s.syncing = true
				box:SetText(v)
				s.syncing = false
			end
			if not s.quiet then
				setter(v)
			end
		end)

		local commit = function()
			local v = tonumber(box:GetText())
			if v then
				if v < minv then v = minv end
				if v > maxv then v = maxv end
				s.syncing = true
				box:SetText(v)
				s.syncing = false
				s:SetValue(v)
				setter(v)
			else
				box:SetText(s:GetValue())
			end
			box:ClearFocus()
		end

		box:SetScript('OnEnterPressed', commit)
		box:SetScript('OnEditFocusLost', commit)
		box:SetScript('OnEscapePressed', function()
			box:SetText(s:GetValue())
			box:ClearFocus()
		end)

		return s
	end

	-- Color swatch that opens Blizzard's picker and writes back to Colors[key]
	local function uf_AddSwatch(page, key, label, x, y)
		local b = CreateFrame('Button', 'UnitFrames_swatch_'..key, page)
		b:SetWidth(18) b:SetHeight(18)
		b:SetPoint('TOPLEFT', page, x, y)

		b.border = b:CreateTexture(nil, 'BACKGROUND')
		b.border:SetTexture(.35, .35, .35)
		b.border:SetPoint('TOPLEFT', b, -1, 1)
		b.border:SetPoint('BOTTOMRIGHT', b, 1, -1)

		b.color = b:CreateTexture(nil, 'ARTWORK')
		b.color:SetAllPoints(b)

		b.label = page:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
		b.label:SetPoint('LEFT', b, 'RIGHT', 6, 0)
		b.label:SetText(label)

		b:SetHighlightTexture[[Interface\Buttons\ButtonHilight-Square]]

		function b:Refresh()
			self.color:SetTexture(UnitFrames_Color(key))
		end

		local function apply(r, g, b2)
			UnitFramesConfig.Colors[key] = {r = r, g = g, b = b2}
			b:Refresh()
			UnitFrames_RefreshColors()
		end

		b:SetScript('OnClick', function()
			local r, g, b2 = UnitFrames_Color(key)
			ColorPickerFrame.hasOpacity   = false
			ColorPickerFrame.previousValues = {r = r, g = g, b = b2}
			ColorPickerFrame.func         = function()
				apply(ColorPickerFrame:GetColorRGB())
			end
			ColorPickerFrame.cancelFunc   = function(prev)
				if prev then apply(prev.r, prev.g, prev.b) end
			end
			ColorPickerFrame:SetFrameStrata'FULLSCREEN_DIALOG'
			ShowUIPanel(ColorPickerFrame)
			ColorPickerFrame:SetColorRGB(r, g, b2)
		end)

		table.insert(menu.swatches, b)
		return b
	end

	menu.swatches = {}

	----------------------------------------------------
	-- GENERAL
	menu.classportrait = uf_AddCheck(general, 'classportraits', 'Class Portraits',  0,   0)
	menu.compactmode   = uf_AddCheck(general, 'compactmode',    'Compact Mode',     0,  -24)
	menu.improvedpet   = uf_AddCheck(general, 'improvedpet',    'Improved Pet',     0,  -48)
	menu.statusglow    = uf_AddCheck(general, 'statusglow',     'Status Glow',      0,  -72)
	menu.textoutline   = uf_AddCheck(general, 'textoutline',    'Font Outline',     0,  -96)
	menu.darkmode      = uf_AddCheck(general, 'darkmode',       'Dark Mode',        0, -120)

	----------------------------------------------------
	-- COLORS
	menu.swatchplayer   = uf_AddSwatch(colors, 'Player',   'Player Health',   2,  -4)
	menu.swatchfriendly = uf_AddSwatch(colors, 'Friendly', 'Friendly Health', 2, -28)
	menu.swatchneutral  = uf_AddSwatch(colors, 'Neutral',  'Neutral Health',  2, -52)
	menu.swatchhostile  = uf_AddSwatch(colors, 'Hostile',  'Enemy Health',    2, -76)
	menu.swatchtapped   = uf_AddSwatch(colors, 'Tapped',   'Tapped by Other', 2, -100)

	menu.playerclasscolor = uf_AddCheck(colors, 'playerclasscolor', 'Player Class Color', 0, -132)
	menu.npcclasscolor    = uf_AddCheck(colors, 'npcclasscolor',    'NPC Class Colors',   0, -156)
	menu.colorsbtext      = uf_AddCheck(colors, 'colorsbtext',      'Colored SB Text',    0, -180)

	menu.colorhint = colors:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmall')
	menu.colorhint:SetPoint('TOPLEFT', colors, 2, -212)
	menu.colorhint:SetWidth(300)
	menu.colorhint:SetJustifyH'LEFT'
	menu.colorhint:SetText'Player Class Color overrides the player and friendly swatches for players. Pets, totems and summons use Friendly.'

	----------------------------------------------------
	-- TEXT
	-- (1 = value/max, 2 = value, 3 = percent, 4 = value (percent), 5 = none)
	local formatLabels = {'Value / Max', 'Value', 'Percent', 'Value (Percent)', 'None'}

	menu.healthformat = uf_AddDropDown(text, 'healthformat', 'Health Text', 0, 0, 100, function()
		for i = 1, table.getn(formatLabels) do
			local info = {}
			info.text    = formatLabels[i]
			info.value   = i
			info.checked = (UnitFramesConfig and UnitFramesConfig.HealthFormat == i)
			info.func    = function()
				UnitFramesConfig.HealthFormat = this.value
				UIDropDownMenu_SetSelectedValue(menu.healthformat, this.value)
				UIDropDownMenu_SetText(formatLabels[this.value], menu.healthformat)
				TextStatusBar_UpdateTextString(PlayerFrame.healthbar);
				TextStatusBar_UpdateTextString(PetFrame.healthbar);
				if MH3Blizz then MH3Blizz:HealthUpdate() end
			end
			UIDropDownMenu_AddButton(info)
		end
	end)

	menu.powerformat = uf_AddDropDown(text, 'powerformat', 'Resource Text', 170, 0, 100, function()
		for i = 1, table.getn(formatLabels) do
			local info = {}
			info.text    = formatLabels[i]
			info.value   = i
			info.checked = (UnitFramesConfig and UnitFramesConfig.PowerFormat == i)
			info.func    = function()
				UnitFramesConfig.PowerFormat = this.value
				UIDropDownMenu_SetSelectedValue(menu.powerformat, this.value)
				UIDropDownMenu_SetText(formatLabels[this.value], menu.powerformat)
				TextStatusBar_UpdateTextString(PlayerFrame.manabar);
				TextStatusBar_UpdateTextString(PetFrame.manabar);
				if MH3Blizz then MH3Blizz:PowerUpdate() end
			end
			UIDropDownMenu_AddButton(info)
		end
	end)

	-- Decimal places on abbreviated values, e.g. 1110 -> 1k / 1.1k / 1.11k
	local decimalLabels = {'0  (1k)', '1  (1.1k)', '2  (1.11k)', '3  (1.113k)'}

	local function uf_RefreshAllText()
		TextStatusBar_UpdateTextString(PlayerFrame.healthbar);
		TextStatusBar_UpdateTextString(PlayerFrame.manabar);
		TextStatusBar_UpdateTextString(PetFrame.healthbar);
		TextStatusBar_UpdateTextString(PetFrame.manabar);
		if MH3Blizz then
			MH3Blizz:HealthUpdate();
			MH3Blizz:PowerUpdate();
		end
	end

	menu.decimals = uf_AddDropDown(text, 'decimals', 'Decimals', 0, -46, 100, function()
		for i = 1, table.getn(decimalLabels) do
			local info = {}
			info.text    = decimalLabels[i]
			info.value   = i - 1				-- list position 1..4 -> 0..3 places
			info.checked = (UnitFramesConfig and UnitFramesConfig.Decimals == (i - 1))
			info.func    = function()
				UnitFramesConfig.Decimals = this.value
				UIDropDownMenu_SetSelectedValue(menu.decimals, this.value)
				UIDropDownMenu_SetText(decimalLabels[this.value + 1], menu.decimals)
				uf_RefreshAllText();
			end
			UIDropDownMenu_AddButton(info)
		end
	end)

	menu.trueformat  = uf_AddCheck(text, 'trueformat',  'Format HP<10k', 170, -52)
	menu.hidepettext = uf_AddCheck(text, 'hidepettext', 'Hide Pet Text', 170, -76)

	menu.nametextfontsize = uf_AddSlider(text, 'nametextfontsize', 'Name Font Size',     7, 20, 10, -120, function(v)
		UnitFramesConfig.NameTextFontSize = v
		UnitFrames_UpdateNameFonts()
	end)

	menu.hpfontsize = uf_AddSlider(text, 'hpfontsize', 'HP Font Size', 7, 20, 10, -160, function(v)
		UnitFramesConfig.HPFontSize = v
		UnitFrames_UpdateStatusFonts()
	end)

	menu.mpfontsize = uf_AddSlider(text, 'mpfontsize', 'Resource Font Size', 7, 20, 10, -200, function(v)
		UnitFramesConfig.MPFontSize = v
		UnitFrames_UpdateStatusFonts()
	end)

	----------------------------------------------------
	-- POSITION
	menu.nametextX = uf_AddSlider(position, 'nametextX', 'Name position X', -40, 40, 10, -4, function(v)
		UnitFramesConfig.NameTextX = v
		UnitFrames_UpdateNamePos()
	end)

	menu.nametextY = uf_AddSlider(position, 'nametextY', 'Name position Y', -40, 40, 10, -44, function(v)
		UnitFramesConfig.NameTextY = v
		UnitFrames_UpdateNamePos()
	end)

	menu.healthtextX = uf_AddSlider(position, 'healthtextX', 'HP position X', -40, 40, 10, -84, function(v)
		UnitFramesConfig.HealthTextX = v
		UnitFrames_UpdateHealthTextPos()
	end)

	menu.healthtextY = uf_AddSlider(position, 'healthtextY', 'HP position Y', -40, 40, 10, -124, function(v)
		UnitFramesConfig.HealthTextY = v
		UnitFrames_UpdateHealthTextPos()
	end)

	menu.powertextX = uf_AddSlider(position, 'powertextX', 'Resource position X', -40, 40, 10, -164, function(v)
		UnitFramesConfig.PowerTextX = v
		UnitFrames_UpdatePowerTextPos()
	end)

	menu.powertextY = uf_AddSlider(position, 'powertextY', 'Resource position Y', -40, 40, 10, -204, function(v)
		UnitFramesConfig.PowerTextY = v
		UnitFrames_UpdatePowerTextPos()
	end)

	----------------------------------------------------
	-- BARS
	menu.texture = uf_AddDropDown(bars, 'texture', 'Statusbar Texture', 0, 0, 130, function()
		for _, t in ipairs(UF_STATUSBAR_TEXTURES) do
			local info = {}
			info.text    = t.label
			info.value   = t.id
			info.checked = (UnitFramesConfig and UnitFramesConfig.StatusBarTexture == t.id)
			info.func    = function()
				UnitFramesConfig.StatusBarTexture = this.value
				local path, label = UnitFrames_GetStatusBarTexture()
				UIDropDownMenu_SetSelectedValue(menu.texture, this.value)
				UIDropDownMenu_SetText(label, menu.texture)
				UnitFrames_HealthBarTexture(path)
			end
			UIDropDownMenu_AddButton(info)
		end
	end)

	menu.resourceticker = uf_AddCheck(bars, 'resourceticker', 'Resource Ticker', 0, -52)

	menu.tickerhint = bars:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmall')
	menu.tickerhint:SetPoint('TOPLEFT', bars, 2, -80)
	menu.tickerhint:SetWidth(300)
	menu.tickerhint:SetJustifyH'LEFT'
	menu.tickerhint:SetText'Sweeps a spark across the resource bar in time with the energy or mana tick.'

	----------------------------------------------------
	-- Buttons shared by every page
	menu.unlock = CreateFrame('Button', 'UnitFrames_Unlock', menu, 'UIPanelButtonTemplate')
	menu.unlock:SetWidth(100)
	menu.unlock:SetHeight(20)
	menu.unlock:SetText'Unlock/Lock'
	menu.unlock:SetFont(STANDARD_TEXT_FONT, 10)
	menu.unlock:SetPoint('BOTTOMLEFT', menu, 25, 58)

	menu.resetdefault = CreateFrame('Button', 'UnitFrames_ResetDefault', menu, 'UIPanelButtonTemplate')
	menu.resetdefault:SetWidth(100)
	menu.resetdefault:SetHeight(20)
	menu.resetdefault:SetText'Reset tab'
	menu.resetdefault:SetFont(STANDARD_TEXT_FONT, 10)
	menu.resetdefault:SetPoint('BOTTOMRIGHT', menu, -25, 58)

	-----------------------------------------------------------
	-- OnClick Button functions
	menu.classportrait:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			SetCVar('ufClassPortrait',		1, true)
		else
			SetCVar('ufClassPortrait',		0, false)
		end
		reload_request();
	end)

	menu.darkmode:SetScript('OnClick', function()
		local shade
		if this:GetChecked() == 1 then
			SetCVar('ufDarkMode', 1, true)
			shade = .3
		else
			SetCVar('ufDarkMode', 0, false)
			shade = 1
		end
		UNITFRAMES_UI_COLOR = {r = shade, g = shade, b = shade}
		if class == 'DRUID' and PlayerFrame.ExtraManaBar then
			modSkinColor(PlayerFrame.ExtraManaBar, shade, shade, shade)
		end
		UnitFrames_Style_PlayerFrame();
		UnitFrames_TargetFrame_CheckClassification();
		UnitFrames_DarkMode();
	end)

	menu.textoutline:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			UnitFramesConfig.NameOutline = 1;
		else
			UnitFramesConfig.NameOutline = 0;
		end
		UnitFrames_UpdateNameFonts();
		UnitFrames_UpdateStatusFonts();
	end)

	menu.npcclasscolor:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			UnitFramesConfig.NPCClassColor = 1;
		else
			UnitFramesConfig.NPCClassColor = 0;
		end
		UnitFrames_RefreshColors();
	end)

	menu.playerclasscolor:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			UnitFramesConfig.PlayerClassColor = 1;
		else
			UnitFramesConfig.PlayerClassColor = 0;
		end
		UnitFrames_RefreshColors();
	end)

	menu.colorsbtext:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			UnitFramesConfig.ColoredSbText = 1;
		else
			UnitFramesConfig.ColoredSbText = 0;
			PlayerFrameHealthBarText:SetTextColor(1, 1, 1)
			PlayerFrameManaBarText:SetTextColor(1, 1, 1)
			MobHealth3BlizzardHealthText:SetTextColor(1, 1, 1)
			MobHealth3BlizzardPowerText:SetTextColor(1, 1, 1)
		end
		uf_RefreshAllText();
	end)

	menu.trueformat:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			UnitFramesConfig.TrueFormat = 1;
		else
			UnitFramesConfig.TrueFormat = 0;
		end
		uf_RefreshAllText();
	end)

	menu.hidepettext:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			UnitFramesConfig.HidePetText = 1;
		else
			UnitFramesConfig.HidePetText = 0;
		end
		TextStatusBar_UpdateTextString(PetFrame.healthbar);
		TextStatusBar_UpdateTextString(PetFrame.manabar);
	end)

	menu.improvedpet:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			SetCVar('ufImprovedPet', 1, true)
		else
			SetCVar('ufImprovedPet', 0, false)
		end
		reload_request();
	end)

	menu.statusglow:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			UnitFramesConfig.StatusGlow = 1;
			PlayerStatusTexture:SetTexture("Interface\\Addons\\EquadisUnitFrames\\Textures\\UI-Player-Status");
			PetAttackModeTexture:SetTexture("Interface\\TargetingFrame\\UI-Player-AttackStatus");
		else
			UnitFramesConfig.StatusGlow = 0;
			PetAttackModeTexture:SetTexture(nil);
			PlayerStatusTexture:SetTexture(nil);
		end
	end)

	menu.resourceticker:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			UnitFramesConfig.ResourceTicker = 1;
		else
			UnitFramesConfig.ResourceTicker = 0;
		end
		UnitFrames_UpdateResourceTicker();
	end)

	menu.compactmode:SetScript('OnClick', function()
		if this:GetChecked() == 1 then
			SetCVar('ufCompactMode', 1, true)
			UnitFramesConfig.NameTextY = 5;
		else
			SetCVar('ufCompactMode', 0, false)
			UnitFramesConfig.NameTextY = 0;
		end
		UnitFramesConfig.NameTextX = 0;
		UnitFrames_Style_PlayerFrame();
		UnitFrames_TargetFrame_CheckClassification();
		UnitFrames_Style_TargetFrame(TargetFrame);
		UnitFrames_UpdateNamePos();
		MH3Blizz_Update_TextPos();
		menu.nametextX:SetValue(UnitFramesConfig.NameTextX);
		menu.nametextY:SetValue(UnitFramesConfig.NameTextY);

		if class == 'DRUID' then
			ExtraManaInitialize()
			ExtraManaStyle();
		end
	end)

	menu.resetdefault:SetScript('OnClick', function()
		StaticPopup_Show("UNITFRAMES_RESET_PAGE", menu.selected);
	end)

	local uf_locked = true;
	menu.unlock:SetScript('OnClick', function()
		if uf_locked == true then
			local function PlayerDragStart()
				PlayerFrame:StartMoving();
			end
			local function PlayerDragStop()
				PlayerFrame:StopMovingOrSizing();
			end
			local function TargetDragStart()
				TargetFrame:StartMoving();
			end
			local function TargetDragStop()
				TargetFrame:StopMovingOrSizing();
			end
			PlayerFrame:SetClampedToScreen(true);
			TargetFrame:SetClampedToScreen(true);
			PlayerFrame:SetMovable(true);
			PlayerFrame:EnableMouse(true);
			PlayerFrame:RegisterForDrag("LeftButton");
			PlayerFrame:SetScript("OnDragStart", PlayerDragStart);
			PlayerFrame:SetScript("OnDragStop", PlayerDragStop);
			uf_chattext( fontRed.. ' PlayerFrame Unlocked' );
			TargetFrame:SetMovable(true);
			TargetFrame:EnableMouse(true);
			TargetFrame:RegisterForDrag("LeftButton");
			TargetFrame:SetScript("OnDragStart", TargetDragStart);
			TargetFrame:SetScript("OnDragStop", TargetDragStop);
			uf_chattext( fontRed.. ' TargetFrame Unlocked' );
			PlayerFrameTexture:SetVertexColor(0, 1, 0);
			TargetFrameTexture:SetVertexColor(0, 1, 0);
			uf_locked = false;
			return
		else
			PlayerFrame:SetClampedToScreen(false);
			TargetFrame:SetClampedToScreen(false);
			PlayerFrameTexture:SetVertexColor(1, 1, 1);
			TargetFrameTexture:SetVertexColor(1, 1, 1);
			PlayerFrame:StopMovingOrSizing();
			TargetFrame:StopMovingOrSizing();
			PlayerFrame:SetScript("OnDragStart", nil);
			PlayerFrame:SetScript("OnDragStop", nil);
			TargetFrame:SetScript("OnDragStart", nil);
			TargetFrame:SetScript("OnDragStop", nil);
			PlayerFrame:IsUserPlaced(true);
			TargetFrame:IsUserPlaced(true);
			uf_chattext( fontLightGreen.. ' PlayerFrame Locked' )
			uf_chattext( fontLightGreen.. ' TargetFrame Locked' )
			uf_locked = true;
			return
		end
	end)

	------------------------------------------------------------
	local function uf_SetChecked(button, on)
		if on then button:SetChecked(true) else button:SetChecked(false) end
	end

	-- Moves a slider and its box without running the setter, so a value can be
	-- shown in the panel without being applied
	local function uf_SetSlider(s, v)
		s.quiet = true
		s:SetValue(v)
		s.quiet = false
		s.syncing = true
		s.box:SetText(s:GetValue())
		s.syncing = false
	end

	-- Pushes saved values into the controls, one page at a time. These only
	-- read: none of them restyle a frame, so they are safe to call after a
	-- reset that should not take effect until the UI reloads.
	local uf_RefreshPage = { }

	uf_RefreshPage.General = function()
		uf_SetChecked(menu.classportrait,	GetCVar("ufClassPortrait") == "1")
		uf_SetChecked(menu.compactmode,		GetCVar("ufCompactMode") == "1")
		uf_SetChecked(menu.improvedpet,		GetCVar("ufImprovedPet") == "1")
		uf_SetChecked(menu.statusglow,		UnitFramesConfig.StatusGlow == 1)
		uf_SetChecked(menu.textoutline,		UnitFramesConfig.NameOutline == 1)
		uf_SetChecked(menu.darkmode,		GetCVar("ufDarkMode") == "1")
	end

	uf_RefreshPage.Colors = function()
		uf_SetChecked(menu.playerclasscolor,UnitFramesConfig.PlayerClassColor == 1)
		uf_SetChecked(menu.npcclasscolor,	UnitFramesConfig.NPCClassColor == 1)
		uf_SetChecked(menu.colorsbtext,		UnitFramesConfig.ColoredSbText == 1)

		for _, s in ipairs(menu.swatches) do
			s:Refresh()
		end
	end

	uf_RefreshPage.Text = function()
		uf_SetChecked(menu.trueformat,		UnitFramesConfig.TrueFormat == 1)
		uf_SetChecked(menu.hidepettext,		UnitFramesConfig.HidePetText == 1)

		UIDropDownMenu_SetSelectedValue(menu.healthformat, UnitFramesConfig.HealthFormat or 1)
		UIDropDownMenu_SetText(formatLabels[UnitFramesConfig.HealthFormat or 1], menu.healthformat)
		UIDropDownMenu_SetSelectedValue(menu.powerformat, UnitFramesConfig.PowerFormat or 1)
		UIDropDownMenu_SetText(formatLabels[UnitFramesConfig.PowerFormat or 1], menu.powerformat)

		local dp = UnitFramesConfig.Decimals or 2
		UIDropDownMenu_SetSelectedValue(menu.decimals, dp)
		UIDropDownMenu_SetText(decimalLabels[dp + 1], menu.decimals)

		uf_SetSlider(menu.nametextfontsize,	UnitFramesConfig.NameTextFontSize or 11)
		uf_SetSlider(menu.hpfontsize,		UnitFramesConfig.HPFontSize or 10)
		uf_SetSlider(menu.mpfontsize,		UnitFramesConfig.MPFontSize or 10)
	end

	uf_RefreshPage.Position = function()
		uf_SetSlider(menu.nametextX,	UnitFramesConfig.NameTextX or 0)
		uf_SetSlider(menu.nametextY,	UnitFramesConfig.NameTextY or 0)
		uf_SetSlider(menu.healthtextX,	UnitFramesConfig.HealthTextX or 0)
		uf_SetSlider(menu.healthtextY,	UnitFramesConfig.HealthTextY or 0)
		uf_SetSlider(menu.powertextX,	UnitFramesConfig.PowerTextX or 0)
		uf_SetSlider(menu.powertextY,	UnitFramesConfig.PowerTextY or 0)
	end

	uf_RefreshPage.Bars = function()
		uf_SetChecked(menu.resourceticker,	UnitFramesConfig.ResourceTicker == 1)

		local texPath, texLabel = UnitFrames_GetStatusBarTexture()
		UIDropDownMenu_SetSelectedValue(menu.texture, UnitFramesConfig.StatusBarTexture)
		UIDropDownMenu_SetText(texLabel, menu.texture)
	end

	-- Restores one page's defaults, shows them in the panel and asks for a
	-- reload. Deliberately applies nothing, so the change can be read off the
	-- options before it takes effect.
	local function uf_ResetPage(name)
		if not UNITFRAMES_RESET[name] or not UnitFramesConfig then return end
		UNITFRAMES_RESET[name]();
		uf_RefreshPage[name]();
		reload_request();
	end

	local f = CreateFrame'Frame'
	f:RegisterEvent'ADDON_LOADED'
	f:SetScript('OnEvent', function()
		-- ADDON_LOADED fires for every addon; our saved variables only exist
		-- once UnitFrames_Default_Options has run
		if not UnitFramesConfig then return end

		for _, cat in ipairs(menu.categories) do
			uf_RefreshPage[cat.name]();
		end

		if UnitFramesConfig.StatusGlow == 1 then
			PetAttackModeTexture:SetTexture("Interface\\TargetingFrame\\UI-Player-AttackStatus");
		else
			PetAttackModeTexture:SetTexture(nil);
		end

		UnitFrames_UpdateHealthTextPos();
		UnitFrames_UpdatePowerTextPos();
		UnitFrames_UpdateNamePos();
		UnitFrames_UpdateNameFonts();

		if uf_modui == true then
			menu.darkmode:Disable();
			menu.unlock:Disable();
			menu.playerclasscolor:Disable();
			menu.colorsbtext:Disable();
			if UIDropDownMenu_DisableDropDown then
				UIDropDownMenu_DisableDropDown(menu.texture);
			end
			_G[menu.darkmode:GetName()..'Text']:SetText'|cffff6c6cmodUI locked|r'
			_G[menu.playerclasscolor:GetName()..'Text']:SetText'|cffff6c6cmodUI locked|r'
			_G[menu.colorsbtext:GetName()..'Text']:SetText'|cffff6c6cmodUI locked|r'
		else
			UnitFrames_UpdateStatusFonts();
			PlayerFrameHealthBarText:SetJustifyV'MIDDLE'
			PlayerFrameManaBarText:SetJustifyV'MIDDLE'
			PetFrameHealthBarText:SetJustifyV'MIDDLE'
			PetFrameManaBarText:SetJustifyV'MIDDLE'
		end
	end)

	uf_SelectCategory'General'

	-------------------------------------------------------------------------
	StaticPopupDialogs["UNITFRAMES_RESET_PAGE"] = {
		text = "Reset the %s settings to default? They take effect on reload.",
		button1 = "Reset",
		button2 = "Cancel",
		OnAccept = function()
			uf_ResetPage(menu.selected);
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true
	}

	fontLightBlue = "|cff00e0ff"
	fontLightGreen = "|cff60ff60"
	fontLightRed = "|cffff8080"
	fontRed = "|cffff0000"
	fontOrange = "|cffff7000"
	fontWhite = "|cffffffff"
	fontGreen = "|cff00ff00"

	SLASH_UNITFRAMES_OPTIONS1 = '/equf'
	SLASH_UNITFRAMES_OPTIONS2 = '/unitframes'
	SlashCmdList['UNITFRAMES_OPTIONS'] = function(arg)
		if menu:IsShown() then menu:Hide() else menu:Show() end
	end
