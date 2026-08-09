    -- Thanks to Obble/modui

    local lastPowerValue        = 0     -- The power value after the last regen pulse.
    local currentPowerValue     = 0     -- The current power value at the time of the current regen pulse.
    local preLastPulseTime      = 2.0   -- Time of the second to last regen pulse.
    local lastPulseTime         = 2.0   -- Time of the last regen pulse.
    local pulseTotal            = 0     -- Total time of all regen pulse gaps > 2.0.
    local pulseCount            = 0     -- Total number of regen pulses > 2.0.
    local syncNextUpdate        = false -- True if a regen pulse just ocurred and power value will sync next frame.

    -- Energy ticks are timed off the 20 point regen pulse above. Mana has no
    -- such marker, so the sweep is restarted from what the last change looked
    -- like: spending restarts the five second rule, and a gain large enough to
    -- stand out from the mp5/spirit trickle is a real tick. Heuristic taken
    -- from ShaguTweaks' unitframe-energytick.
    local mode                          -- 'ENERGY', 'MANA', or nil for rage/focus
    local manaStart                     -- GetTime() the running sweep began
    local manaPeriod                    -- length of the running sweep, 2 or 5
    local manaRestart                   -- sweep length requested by the last event
    local manaTrickle                   -- largest gain seen that was not a tick

    local ticker = CreateFrame('Statusbar', nil, PlayerFrameManaBar)
    ticker:SetWidth(PlayerFrameManaBar:GetWidth())
    ticker:SetAllPoints(PlayerFrameManaBar)
    ticker:Hide()

    local spark = ticker:CreateTexture(nil, 'OVERLAY')
    spark:SetTexture[[Interface\CastingBar\UI-CastingBar-Spark]]
    spark:SetWidth(32) spark:SetHeight(32)
    spark:SetBlendMode('ADD')
    spark:SetAlpha(.4)
    spark:SetPoint('CENTER', ticker, 'LEFT', 0, 0)

    -- The ticker can be switched off in /equf. Saved variables are not loaded
    -- yet when this file runs, so the check has to happen per event.
    local function ticker_enabled()
        return not (UnitFramesConfig and UnitFramesConfig.ResourceTicker == 0)
    end

    -- Picks the mode from the player's current power and shows the ticker if
    -- the option allows it. Global so the options checkbox applies without a
    -- reload.
    function UnitFrames_UpdateResourceTicker()
        local power = UnitPowerType'player'
        if power == 3 then
            mode = 'ENERGY'
        elseif power == 0 then
            mode = 'MANA'
        else
            mode = nil                  -- rage and focus do not tick
        end

        if mode and ticker_enabled() then
            if mode == 'ENERGY' then
                spark:Show()            -- mana mode may have parked it
            end
            ticker:Show()
        else
            ticker:Hide()
        end
    end

    local ticker_OnUpdate = function()
        if (mode == 'MANA') then
            if (manaRestart) then
                manaStart, manaPeriod = GetTime(), manaRestart
                manaRestart = nil
            end

            if (not manaStart) then
                -- nothing observed yet, so there is no honest position to draw
                spark:Hide()
                return
            end
            spark:Show()

            local elapsed = GetTime() - manaStart
            if (elapsed > manaPeriod) then
                -- ticks keep coming whether or not mana changed, so roll over
                manaStart, manaPeriod, elapsed = GetTime(), 2, 0
            end
            spark:SetPoint('CENTER', ticker, 'LEFT', (ticker:GetWidth() * (elapsed / manaPeriod)), 0)
            return
        end

        if (syncNextUpdate) then
            local v = mod((GetTime() - lastPulseTime), 2.0)
            spark:SetPoint('CENTER', ticker, 'LEFT', (ticker:GetWidth() * (v / 2.0)), 0)

            local nextPulseTotalAddition = (lastPulseTime - preLastPulseTime)
            if ((nextPulseTotalAddition > 2.0) and (nextPulseTotalAddition < 2.5)) then
                pulseTotal = pulseTotal + (lastPulseTime - preLastPulseTime)
                pulseCount = (pulseCount + 1)

                -- -- TEST BLOCK ---------------------------
                -- print('Sync update just ocurred')
                -- print('time to be added to total: ' .. (lastPulseTime - preLastPulseTime))
                -- print('pulseTotal: '.. pulseTotal)
                -- print('pulseCount: ' .. pulseCount)
                -- print('pulseAverage: ' .. pulseTotal / pulseCount)
                -- -- END TESTBLOCK ------------------------
            end
            syncNextUpdate = false
        else
            if (pulseCount == 0) then
                local v = mod((GetTime() - lastPulseTime), 2.0)
                spark:SetPoint('CENTER', ticker, 'LEFT', (ticker:GetWidth() * (v / 2.0)), 0)
            else
                local v = mod((GetTime() - lastPulseTime), (pulseTotal / pulseCount))
                spark:SetPoint('CENTER', ticker, 'LEFT', (ticker:GetWidth() * (v / (pulseTotal / pulseCount))), 0)

                if ((GetTime() - lastPulseTime) > 120) then
                    ticker:Hide()
                end

                -- -- TEST BLOCK ---------------------------
                -- print('running average mode')
                -- print('pulseTotal: '.. pulseTotal)
                -- print('pulseCount: ' .. pulseCount)
                -- print('pulseAverage: ' .. pulseTotal / pulseCount)
                -- -- END TESTBLOCK ------------------------
            end
        end
    end

    ticker:SetScript('OnEvent', function()
        if event == 'PLAYER_REGEN_DISABLED' then
            spark:SetAlpha(1)
        elseif event == 'PLAYER_REGEN_ENABLED' then
            spark:SetAlpha(.4)
        elseif event == 'PLAYER_AURAS_CHANGED' or event == 'UNIT_DISPLAYPOWER' or event == 'PLAYER_ENTERING_WORLD' then
            UnitFrames_UpdateResourceTicker()
            -- shifting form swaps what UnitMana reports, so the next change
            -- must not be read as a pulse
            lastPowerValue = UnitMana('player')
        else
            if arg1 == 'player' then
                currentPowerValue = UnitMana('player')
                if mode == 'ENERGY' then
                    if  currentPowerValue == lastPowerValue + 20 then
                        preLastPulseTime = lastPulseTime
                        lastPulseTime = GetTime()
                        syncNextUpdate = true
                        if ticker_enabled() then
                            ticker:Show()
                        end
                    end
                elseif mode == 'MANA' then
                    local diff = currentPowerValue - lastPowerValue
                    if diff < 0 then
                        manaRestart = 5
                    elseif diff > 0 then
                        -- gains during the five second rule are the trickle, not
                        -- a tick; remember the biggest so real ticks stand out
                        if manaPeriod ~= 5 and diff > (manaTrickle and manaTrickle * 1.2 or 5) then
                            manaRestart = 2
                        else
                            manaTrickle = diff
                        end
                    end
                end
                lastPowerValue = currentPowerValue
            end
        end
    end)

    ticker:SetScript('OnUpdate', ticker_OnUpdate)
    ticker:RegisterEvent'PLAYER_AURAS_CHANGED'
    ticker:RegisterEvent'PLAYER_ENTERING_WORLD'
    ticker:RegisterEvent'PLAYER_REGEN_DISABLED'
    ticker:RegisterEvent'PLAYER_REGEN_ENABLED'
    ticker:RegisterEvent'UNIT_DISPLAYPOWER'
    ticker:RegisterEvent'UNIT_ENERGY'
    ticker:RegisterEvent'UNIT_MANA'
