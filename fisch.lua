local Players, UIS, RS, HttpService = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService"), game:GetService("HttpService")
local Lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/neaxusxgod-png/INS-ui/main/uilib.min.lua"))() or INSui

-- ==========================================
-- SECTION 1: SYSTEM CONTROLLERS & THREAD TERMINATOR
-- ==========================================
-- Safely terminate any previous executions of this script running in the background
if _G.SOLAR_Kill then
    pcall(function() return _G.SOLAR_Kill() end)
end

local MAIN, Macro, Phases, controller, controllerR, ROD, ROD_KIND, DreambreakerActive, mouseHeld, lastActionAt, mouse2Held, KILL

-- Initialize thread killer
KILL = false
_G.SOLAR_Kill = function()
    KILL = true
end

-- ==========================================
-- SECTION 2: INITIALIZATION OF STATES
-- ==========================================
MAIN = {
    master_enabled = false, auto_cast_enabled = true, cast_mode = "perfect", auto_shake_enabled = true, auto_reel_enabled = true, insta_catch_enabled = false,
    tracker_mode = "predict", cast_power_custom = 96.0, cast_timeout_ms = 15000, pre_cast_delay_ms = 0, post_cast_delay_ms = 150, cast_on_timeout = 1,
    fishing_action_delay_ms = 0, completion_threshold = 99.7, shake_interval_ms = 25, watchdog_enabled = 1, watchdog_stall_sec = 20, lullaby_mode = "prismatic",
}

Macro = {
    phase = "OFF", powerPercent = "", progressPercent = "", castThreshold = 96.0, randomThreshold = nil, castWaitTimeoutMs = 15000, fishingEndGraceMs = 100,
    castStartedAt = 0, castReleasedAt = 0, castBarSeen = false, fishingLostAt = 0, completionReached = false, outcomeResolved = false, fishCaughtCount = 0,
    fishLostCount = 0, castTimeoutCount = 0, shakingIntervalMs = 25, lastShakedAt = 0, ActivatedUiNav = false, cycleEnabled = false, wdSig = "", wdSignalAt = 0,
    wdRecoveryAt = 0, wdRodCheckAt = 0, wdRodStreak = 0, wdRodEquipAt = 0, fhHoldStartedAt = 0, fhMotionAt = 0, fhLastFish = nil, fhLastBar = nil, fhLastProg = nil,
    hadMetricsLastTick = false, fishInputReadyAt = 0, startupActive = false, startupStartedAt = 0, startupStartFish = nil, reelGui = nil, reelBar = nil,
    fishInst = nil, playerbar = nil, progressBar = nil, powerBar = nil, reelVerifiedAt = 0, castChargeLastPct = nil, castChargeMotionAt = 0,
}

TUNE = {
    predict = {
        Kp = 1.25, Ki = 0.06, Kd = 1.85, PdClamp = 34.0, IntegralClamp = 130.0, BarRatioFromSide = 0.6, CenterZoneRatio = 0.05,
        CenterPulsePeriodS = 0.024, CenterPulseHoldS = 0.1, CenterReleaseBlipS = 0.006, CenterWeakPeriodS = 0.026, CenterWeakHoldS = 0.006,
        OnThreshold = 7.0, OffThreshold = 3.5, UsePrediction = true, FishPredT = 0.165, BarPredT = 0.028, RightMoveLeadT = 0.085,
        FishVelAlpha = 0.82, BarVelAlpha = 0.78, PositionAlpha = 0.9, ControlAlpha = 0.94
    },
    hybrid = {
        EdgeBoundary = 0.1, CloseThreshold = 0.0055, PredictionStrength = 13.0, Resilience = 0.0, EnableHardCorrection = true,
        Kp = 2.7, Ki = 0.08, Kd = 3.6, PdClamp = 48.0, IntegralClamp = 130.0, BarRatioFromSide = 0.6, CenterZoneRatio = 0.05,
        CenterPulsePeriodS = 0.016, CenterPulseHoldS = 0.013, CenterReleaseBlipS = 0.006, CenterWeakPeriodS = 0.017, CenterWeakHoldS = 0.01,
        OnThreshold = 3.5, OffThreshold = 1.4, UsePrediction = false, FishPredT = 0.23, BarPredT = 0.045, RightMoveLeadT = 0.16,
        HoldAcceleration = 0.62, ReleaseAcceleration = -0.3, MaxVelocity = 1.05, FishVelAlpha = 0.9, BarVelAlpha = 0.86, PositionAlpha = 0.98, ControlAlpha = 0.99
    },
    spam = { CloseThreshold = 0.01, DerivativeGain = 0.55, EdgeBoundary = 0.1, NeutralDutyCycle = 0.5, PredictionStrength = 7.5, ProportionalGain = 0.42, Resilience = 0.0, VelocityDamping = 38 }
}

OFFSETS = {
    FakeDataModelPointer       = 126874152,
    FakeDataModelToDataModel   = 464,
    VisualEnginePointer        = 134340528,
    VisualEngineToDataModel1   = 2704,
    VisualEngineToDataModel2   = 464,
    LocalPlayer                = 312,
    Name                       = 176,
    ClassDescriptor            = 24,
    ClassDescriptorToClassName = 8,
    Children                   = 120,
    Parent                     = 112,
    StringLength               = 16,
    TextLabelText              = 3488,
    TextLabelVisible           = 1453,
    FrameVisible               = 1453,
    ScreenGuiEnabled           = 1220,
    FramePositionX             = 1296,
    FrameSizeX                 = 1328,
    GuiObjectRotation          = 392,
}

VK = {
    F1 = 0x70, Enter = 0x0D, Space = 0x20, Backslash = 0xDC, D1 = 0x31, D2 = 0x32, D3 = 0x33, D4 = 0x34,
    D5 = 0x35, D6 = 0x36, D7 = 0x37, D8 = 0x38, D9 = 0x39, D0 = 0x30, T = 0x54, A = 0x41, S = 0x53, D = 0x44, F = 0x46, Shift = 0x10,
}

local KNOWN_RODS = {
    "Pinion's Aria", "Tranquility Rod", "Rod Of The Depths", "Rod Of Time", "Flimsy Rod", "Training Rod",
    "Plastic Rod", "Steady Rod", "Reinforced Rod", "Phoenix Rod",
    "Mythical Rod", "No-Life Rod", "Sunken Rod", "Trident Rod",
    "Kings Rod", "Wisdom Rod", "Toxinburst Rod", "The Lost Rod",
    "Riptide Rod", "Lucid Rod", "Celestial Rod", "Seasons Rod",
    "Krampus's Rod", "Precision Rod", "Resourceful Rod", "Toxic Spire Rod",
    "Gardenkeeper Rod", "Voyager Rod", "Vineweaver Rod", "Dreambreaker Rod",
    "Bellona's Waraxe", "Masterline Rod", "Requiem", "Splitbranch Twig", "MiguRod",
    "Lullaby",
}

local LullabyBoxes = {
    prismatic = { {-10, 10}, {110, 130}, {230, 250} },
}
local Pinion = { notesCaught = 0, noteCounted = false, resonanceActive = false }
local Lullaby = { inside = { false, false, false }, lastClickAt = 0 }
local Migu = { wasVisible = false, fired = false, fireAt = 0 }
local Split = { lastClickAt = 0 }
ROD, ROD_KIND, DreambreakerActive, mouseHeld, lastActionAt, mouse2Held = "", "default", false, false, 0, false
Phases = {}

-- ==========================================
-- SECTION 3: CORE UTILITIES & CHARACTER HELPERS
-- ==========================================
local function getLP() return Players.LocalPlayer end
local function getCharacter() local lp = getLP() return lp and lp.Character end
local function getHRP() local c = getCharacter() return c and c:FindFirstChild("HumanoidRootPart") end
local function getWorkspaceRoot() return game:GetService("Workspace") end
local function getPlayerGui() local lp = getLP() return lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")) end

local function findChild(parent, name)
    if not parent then return nil end
    local ok, v = pcall(function() return parent:FindFirstChild(name) end)
    return ok and v or nil
end

local function findDesc(root, name, depth)
    if not root or (depth or 0) > 8 then return nil end
    local ok, ch = pcall(function() return root:GetChildren() end)
    if not ok or not ch then return nil end
    for _, c in ipairs(ch) do if c.Name == name then return c end end
    for _, c in ipairs(ch) do
        local d = findDesc(c, name, (depth or 0) + 1)
        if d then return d end
    end
    return nil
end

local function getCharacterModel() local lp = getLP() if not lp then return nil end local ws = getWorkspaceRoot() return ws and findChild(ws, lp.Name) or lp.Character end
local function getHotbarGui() local pg = getPlayerGui() if not pg then return nil end local bp = findChild(pg, "backpack") return bp and findChild(bp, "hotbar") or nil end

local function getEquippedToolName()
    local char = getCharacterModel(); if not char then return "" end
    local ok, kids = pcall(function() return char:GetChildren() end)
    if not ok or not kids then return "" end
    for _, c in ipairs(kids) do if c.ClassName == "Tool" then return c.Name end end
    return ""
end

local function isAnythingEquipped() return getEquippedToolName() ~= "" end

-- ==========================================
-- SECTION 4: SAFE MEMORY PRIMITIVES
-- ==========================================
local function instAddr(inst) if not inst then return nil end local ok, a = pcall(function() return inst.Address end) return (ok and a) and tonumber(a) or nil end

local function readPtr(addr)
    if not addr or addr <= 4096 or type(memory_read) ~= "function" then return nil end
    local ok, v = pcall(function() return memory_read("uintptr_t", addr) end)
    return (ok and v and v > 4096) and v or nil
end

local function readFloat(addr)
    if not addr or addr <= 4096 or type(memory_read) ~= "function" then return 0.0 end
    local ok, v = pcall(function() return memory_read("float", addr) end)
    return (ok and v) or 0.0
end

local function readInt(addr)
    if not addr or addr <= 4096 or type(memory_read) ~= "function" then return 0 end
    local ok, v = pcall(function() return memory_read("int", addr) end)
    return (ok and v) or 0
end

local function readByte(addr)
    if not addr or addr <= 4096 or type(memory_read) ~= "function" then return 0 end
    local ok, v = pcall(function() return memory_read("byte", addr) end)
    return (ok and v) or 0
end

-- ==========================================
-- SECTION 5: GUI READERS & POSITION ANALYZERS
-- ==========================================
local function readFramePos(frame) local a = instAddr(frame); if not a then return 0,0,0,0 end local b = a + OFFSETS.FramePositionX return readFloat(b), readInt(b+4), readFloat(b+8), readInt(b+12) end
local function readFrameSize(frame) local a = instAddr(frame); if not a then return 0,0,0,0 end local b = a + OFFSETS.FrameSizeX return readFloat(b), readInt(b+4), readFloat(b+8), readInt(b+12) end

local function isScreenGuiEnabled(gui)
    if not gui then return false end
    local ok, v = pcall(function() return gui.Enabled end)
    if ok and type(v) == "boolean" then return v end
    local a = instAddr(gui); if not a then return true end
    return readByte(a + OFFSETS.ScreenGuiEnabled) ~= 0
end

local function isGuiVisible(inst)
    if not inst then return false end
    local ok, v = pcall(function() return inst.Visible end)
    if ok and type(v) == "boolean" then return v end
    local a = instAddr(inst); if not a then return true end
    return readByte(a + OFFSETS.FrameVisible) ~= 0
end

local function readGuiText(inst)
    if not inst then return "" end
    local ok, v = pcall(function() return inst.Text end)
    if ok and type(v) == "string" and v ~= "" then return v end
    local ok2, v2 = pcall(function() return inst.Value end)
    return (ok2 and type(v2) == "string") and v2 or ""
end

local function readAbsCenter(inst)
    if not inst then return nil end
    local okP, pos = pcall(function() return inst.AbsolutePosition end)
    local okS, size = pcall(function() return inst.AbsoluteSize end)
    if not (okP and pos and okS and size) then return nil end
    if size.X <= 1 or size.Y <= 1 then return nil end
    return math.floor(pos.X + size.X / 2 + 0.5), math.floor(pos.Y + size.Y / 2 + 0.5)
end

-- ==========================================
-- SECTION 6: INVENTORY & TOOL CONTROL
-- ==========================================
local function normalizeRodText(s) s = s or ""; s = s:gsub("\r", "\n"):gsub("<[^>]+>", ""):gsub("<[^>]*$", ""):gsub("[ \t]+", " "):gsub("\n+", "\n") return (s:gsub("^%s*(.-)%s*$", "%1")) end

local function extractPureRodName(text)
    text = normalizeRodText(text); if text == "" then return "" end
    for _, r in ipairs(KNOWN_RODS) do if text:find(r, 1, true) then return r end end
    for line in text:gmatch("[^\n]+") do
        line = line:gsub("^%s*(.-)%s*$", "%1")
        if line:lower():find("%f[%w]rod%f[%W]") or line == "Pinion's Aria" then return line end
    end
    return ""
end

local function getHotbarRodName()
    local hotbar = getHotbarGui(); if not hotbar then return "" end
    local fallback = ""
    local ok, kids = pcall(function() return hotbar:GetChildren() end)
    if not ok or not kids then return "" end
    for _, slot in ipairs(kids) do
        if slot.ClassName == "ImageButton" and slot.Name == "ItemTemplate" then
            local nameInst = findChild(slot, "ItemName")
            if nameInst then
                local t = normalizeRodText(readGuiText(nameInst))
                local pure = extractPureRodName(t)
                if pure ~= "" then return pure end
                if t ~= "" and fallback == "" then fallback = t end
            end
        end
    end
    return fallback
end

local function isTranquilityRod(t) return (t or ""):lower():find("tranquility", 1, true) ~= nil end

local function classifyRod(text)
    text = (text or ""):lower(); if text == "" then return "default" end
    if text:find("bellona", 1, true) and text:find("waraxe", 1, true) then return "bellona" end
    if text:find("masterline",   1, true) then return "masterline" end
    if text:find("tranquility",  1, true) then return "tranquility" end
    if text:find("pinion",       1, true) then return "pinion" end
    if text:find("dreambreaker", 1, true) then return "dreambreaker" end
    if text:find("requiem",      1, true) then return "requiem" end
    if text:find("splitbranch",  1, true) and text:find("twig", 1, true) then return "splitbranch" end
    if text:find("migu",         1, true) then return "migu" end
    if text:find("lullaby",      1, true) then return "lullaby" end
    return "default"
end

local function isRodEquipped()
    local equipped = getEquippedToolName(); if equipped == "" then return false end
    local el = equipped:lower()
    if el:find("rod", 1, true) or el:find("aria", 1, true) or el:find("castbound", 1, true) then return true end
    if ROD ~= "" then
        local sel = normalizeRodText(ROD):lower()
        if sel ~= "" and (sel == el or el:find(sel, 1, true) or sel:find(el, 1, true)) then return true end
    end
    return false
end

local function toolNameLooksLikeRod(name)
    name = (name or ""):lower(); if name == "" then return false end
    if name:find("rod", 1, true) then return true end
    for _, r in ipairs(KNOWN_RODS) do
        if name == r:lower() then return true end
    end
    return false
end

local function equipFishingRod()
    local player = game.Players.LocalPlayer
    local char = player and player.Character; if not char then return nil end
    local held = char:FindFirstChildOfClass("Tool")
    if held and toolNameLooksLikeRod(held.Name) then return held end
    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then return nil end
    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and toolNameLooksLikeRod(tool.Name) then
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if humanoid then
                local ok = pcall(function() return humanoid:EquipTool(tool) end)
                if ok then return tool end
            end
            return nil
        end
    end
    return nil
end

local function ensureRodEquipped() return equipFishingRod() ~= nil end

-- ==========================================
-- SECTION 7: MINIGAME DETECTORS & PINION
-- ==========================================
local function shakeButtonInst()
    local pg = getPlayerGui(); if not pg then return nil end
    local gui = findChild(pg, "shakeui")
    if not gui or not isScreenGuiEnabled(gui) then return nil end
    local safe = findChild(gui, "safezone") or findDesc(gui, "safezone") or gui
    local btn  = findChild(safe, "button")  or findDesc(safe, "button")
    if not btn or btn.ClassName ~= "ImageButton" then return nil end
    return isGuiVisible(btn) and btn or nil
end

local function shakeButtonVisible() return shakeButtonInst() ~= nil end

local function resolvePowerBar()
    local char = getCharacterModel(); if not char then return nil end
    local hrp  = findChild(char, "HumanoidRootPart"); if not hrp then return nil end
    local powerGui = findChild(hrp, "power"); if not powerGui then return nil end
    local queue = { powerGui }
    while #queue > 0 do
        local cur = table.remove(queue, 1)
        local ok, children = pcall(function() return cur:GetChildren() end)
        if ok and children then
            for _, c in ipairs(children) do
                if c.Name == "bar" and c.ClassName == "Frame" then return c end
                table.insert(queue, c)
            end
        end
    end
    return nil
end

local function readPowerBarPercent(frame)
    local a = instAddr(frame); if not a then return nil end
    local scaleY = readFloat(a + OFFSETS.FrameSizeX + 0x8)
    if scaleY ~= scaleY or scaleY < -0.05 or scaleY > 1.5 then return nil end
    return math.max(0.0, math.min(100.0, scaleY * 100.0))
end

local function getReelGui()
    local pg = getPlayerGui(); if not pg then return nil end
    return findChild(pg, "reel")
end

local function reelGuiVisible(reel)
    reel = reel or getReelGui()
    return reel and isScreenGuiEnabled(reel) or false
end

local function getReelProgressContext()
    local reel = getReelGui(); if not reel then Macro.progressBar = nil; return nil end
    local controlBar = Macro.reelBar or findChild(reel, "bar"); if not controlBar then return nil end
    local progressFrame = findChild(controlBar, "progress"); if not progressFrame then return nil end
    local progressBar   = findChild(progressFrame, "bar");   if not progressBar then return nil end
    return { reel = reel, controlBar = controlBar, progressBar = progressBar }
end

local function readProgressBarPercent(frame) local x = readFrameSize(frame); if x ~= x or x < -0.05 or x > 1.5 then return nil end return math.max(0.0, math.min(100.0, x * 100.0)) end

local function getTranquilityGui() local pg = getPlayerGui() return pg and findChild(pg, "TranquilityRodRhythmGame") or nil end
local function getTranquilityRoot() local g = getTranquilityGui() return g and findChild(g, "RhythmGame") or nil end
local function getTranquilityLaneContainer(root) root = root or getTranquilityRoot() return root and findChild(root, "LaneContainer") or nil end
local function getTranquilityHealthFill(root) root = root or getTranquilityRoot(); if not root then return nil end local hb = findChild(root, "HealthBar") return hb and findChild(hb, "Fill") or nil end
local function readTranquilityProgressPercent(root) local fill = getTranquilityHealthFill(root); return fill and readProgressBarPercent(fill) or nil end
local function readNotePosition(frame) local x, ox, y, oy = readFramePos(frame) return { sx = x, ox = ox, sy = y, oy = oy } end
local function getFishingCompletionPercent() local ctx = getReelProgressContext(); return (ctx and ctx.progressBar) and readProgressBarPercent(ctx.progressBar) or nil end

local function getReelBarContext()
    local reel = getReelGui()
    if not reel or not isScreenGuiEnabled(reel) then
        Macro.reelBar = nil; Macro.fishInst = nil; Macro.playerbar = nil
        Macro.progressBar = nil; Macro.reelVerifiedAt = 0
        return nil
    end
    if Macro.reelBar and Macro.fishInst and Macro.playerbar then
        local nowMs = tick() * 1000
        if nowMs - Macro.reelVerifiedAt >= 500 then
            if Macro.reelBar.Name == "bar" and Macro.fishInst.Name == "fish" and Macro.playerbar.Name == "playerbar" then
                Macro.reelVerifiedAt = nowMs
            else
                Macro.reelBar = nil; Macro.fishInst = nil; Macro.playerbar = nil
                Macro.progressBar = nil
            end
        end
        if Macro.reelBar then
            return { bar = Macro.reelBar, fish = Macro.fishInst, playerbar = Macro.playerbar }
        end
    end
    local barFrame = findChild(reel, "bar"); if not barFrame then return nil end
    Macro.reelBar   = barFrame
    Macro.fishInst  = findChild(barFrame, "fish")
    Macro.playerbar = findChild(barFrame, "playerbar")
    if not (Macro.fishInst and Macro.playerbar) then
        Macro.reelBar = nil; return nil
    end
    Macro.reelVerifiedAt = tick() * 1000
    return { bar = barFrame, fish = Macro.fishInst, playerbar = Macro.playerbar }
end

local function hasActiveFishingContext(ctx)
    ctx = ctx or getReelBarContext()
    return ctx and ctx.fish and ctx.playerbar and true or false
end

local function reelMetricsSane(ctx)
    if not ctx or not ctx.fish or not ctx.playerbar then return false end
    if not isGuiVisible(ctx.fish) or not isGuiVisible(ctx.playerbar) then return false end
    local fc = (readFramePos(ctx.fish)) + (readFrameSize(ctx.fish)) / 2.0
    local bc = (readFramePos(ctx.playerbar))
    local bw = (readFrameSize(ctx.playerbar))
    if fc ~= fc or fc < -0.5 or fc > 1.5 then return false end
    if bc ~= bc or bc < -0.5 or bc > 1.5 then return false end
    if bw ~= bw or bw > 2.0 then return false end
    return true
end

local function getAllReelContexts()
    local pg = getPlayerGui(); if not pg then return {} end
    local out = {}
    local ok, kids = pcall(function() return pg:GetChildren() end)
    if not ok or not kids then return out end
    for _, ch in ipairs(kids) do
        if ch.Name == "reel" and isScreenGuiEnabled(ch) then
            local bar = findChild(ch, "bar")
            if bar and isGuiVisible(bar) then
                local fish = findChild(bar, "fish")
                local pbar = findChild(bar, "playerbar")
                if fish and pbar and isGuiVisible(fish) and isGuiVisible(pbar) then
                    local x = 0
                    local okP, pos = pcall(function() return bar.AbsolutePosition end)
                    if okP and pos then x = pos.X end
                    table.insert(out, { bar = bar, fish = fish, playerbar = pbar, x = x })
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.x < b.x end)
    return out
end

local function handleMiguShift()
    if ROD_KIND ~= "migu" then
        Migu.wasVisible = false; Migu.fired = false; Migu.fireAt = 0
        return
    end
    local reel = getReelGui()
    local ca = reel and findChild(reel, "counterAttack") or nil
    local visible = (ca and isGuiVisible(ca)) and true or false
    local now = tick() * 1000
    if visible and not Migu.wasVisible then
        Migu.wasVisible = true; Migu.fired = false; Migu.fireAt = now + 480
        return
    end
    if (not visible) and Migu.wasVisible then
        Migu.wasVisible = false; Migu.fired = false; Migu.fireAt = 0
        return
    end
    if not visible then return end
    if (not Migu.fired) and Migu.fireAt ~= 0 and now >= Migu.fireAt then
        tapKey(VK.Shift, 30)
        Migu.fired = true
    end
end

local function findSplitbranchTarget()
    local pg = getPlayerGui(); if not pg then return nil end
    local fs = findChild(pg, "FishSelection"); if not fs then return nil end
    local queue = { fs }
    while #queue > 0 do
        local cur = table.remove(queue, 1)
        if cur.ClassName:find("Button", 1, true) and isGuiVisible(cur) then
            local ok, desc = pcall(function() return cur:GetDescendants() end)
            if ok and desc then
                for _, d in ipairs(desc) do
                    if d.ClassName:find("Text", 1, true) then
                        local t = (readGuiText(d) or ""):gsub("%s+", "")
                        if t ~= "" then return cur end
                    end
                end
            end
        end
        local ok2, ch = pcall(function() return cur:GetChildren() end)
        if ok2 and ch then for _, c in ipairs(ch) do table.insert(queue, c) end end
    end
    return nil
end

local function handleSplitbranch()
    if ROD_KIND ~= "splitbranch" then return end
    local now = tick() * 1000
    if now - Split.lastClickAt < 700 then return end
    local target = findSplitbranchTarget(); if not target then return end
    local cx, cy = readAbsCenter(target); if not cx then return end
    reliableScreenClick(cx, cy)
    Split.lastClickAt = now
end

local function readRotation(inst)
    local a = instAddr(inst); if not a then return nil end
    local ok, v = pcall(function() return memory_read("float", a + OFFSETS.GuiObjectRotation) end)
    return (ok and type(v) == "number") and v or nil
end

local function getMetronomeTicker()
    local reel = getReelGui();            if not reel then return nil end
    local bar = findChild(reel, "bar");   if not bar then return nil end
    local det = findChild(bar, "Details");if not det then return nil end
    local met = findChild(det, "Metronome"); if not met then return nil end
    return findChild(met, "Ticker")
end

local function handleLullaby()
    local ticker = getMetronomeTicker()
    if not ticker then
        Lullaby.inside[1] = false; Lullaby.inside[2] = false; Lullaby.inside[3] = false
        return
    end
    local r = readRotation(ticker); if not r then return end
    local boxes = LullabyBoxes[MAIN.lullaby_mode] or LullabyBoxes.prismatic
    local now = tick() * 1000
    for i = 1, 3 do
        local b = boxes[i]
        if b then
            local inside = (r >= b[1] and r <= b[2])
            if inside and not Lullaby.inside[i] and (now - Lullaby.lastClickAt) >= 90 then
                mouse1press(); task.wait(0.03); mouse1release()
                Lullaby.lastClickAt = tick() * 1000
            end
            Lullaby.inside[i] = inside
        else
            Lullaby.inside[i] = false
        end
    end
end

-- ==========================================
-- SECTION 8: PERIPHERAL & DIRECT EMULATORS
-- ==========================================
local function tapKey(vk, holdMs)
    if type(keypress) == "function" and type(keyrelease) == "function" then
        pcall(function() return keypress(vk) end)
        task.wait((holdMs or 30) / 1000)
        pcall(function() return keyrelease(vk) end)
    end
end

local function sendEnter() tapKey(VK.Enter, 20) end
local function sendT() tapKey(VK.T, 30) end
local function activateUiNav() tapKey(VK.Backslash, 20) end
local function actionDelay() local b = MAIN.fishing_action_delay_ms or 0 return (ROD_KIND == "requiem" and b < 160) and 160 or b end

local function holdMouse(force)
    if mouseHeld then return end
    local delay = actionDelay(); if not force and delay > 0 and lastActionAt ~= 0 and (tick()*1000 - lastActionAt) < delay then return end
    if type(mouse1press) == "function" then pcall(function() return mouse1press() end) mouseHeld = true; lastActionAt = tick() * 1000 end
end

local function releaseMouse(force)
    if not mouseHeld then return end
    local delay = actionDelay(); if not force and delay > 0 and lastActionAt ~= 0 and (tick()*1000 - lastActionAt) < delay then return end
    if type(mouse1release) == "function" then pcall(function() return mouse1release() end) mouseHeld = false; lastActionAt = tick() * 1000 end
end

local function holdMouse2() if not mouse2Held and type(mouse2press) == "function" then pcall(function() return mouse2press() end) mouse2Held = true end end
local function releaseMouse2() if mouse2Held and type(mouse2release) == "function" then pcall(function() return mouse2release() end) mouse2Held = false end end
local function clickOnce() if type(mouse1press) == "function" and type(mouse1release) == "function" then pcall(function() return mouse1press() end) task.wait(0.04) pcall(function() return mouse1release() end) end end
local function reliableScreenClick(x, y) if type(mousemoveabs) == "function" then pcall(function() return mousemoveabs(0, math.floor(x + 0.5), math.floor(y + 0.5)) end) end task.wait(0.03) clickOnce() end

local function robloxActive()
    if type(isrbxactive) ~= "function" then return true end
    local ok, v = pcall(function() return isrbxactive() end)
    return (not ok) or (v ~= false)
end

local function isIndicatorSafe(ctx)
    ctx = ctx or getReelBarContext(); if not (ctx and ctx.playerbar and ctx.fish) then return nil end
    local ppx = readFramePos(ctx.playerbar); local fpx = readFramePos(ctx.fish); local fsx = readFrameSize(ctx.fish)
    local fishCenter, halfWidth = fpx + (fsx / 2), (readFrameSize(ctx.playerbar)) / 2
    return fishCenter >= (ppx - halfWidth) and fishCenter <= (ppx + halfWidth)
end

local function clampn(v, lo, hi) if v < lo then return lo elseif v > hi then return hi else return v end end
local function posmod(v, m) m = math.max(0.001, m); local r = v % m return r < 0 and r + m or r end

local function getNoteContainer() local ctx = getReelBarContext() return (ctx and ctx.bar) and findChild(ctx.bar, "noteContainer") or nil end

local function getActiveNoteTarget()
    local nc = getNoteContainer(); if not nc then return nil end
    local best, bestY = nil, -999999.0
    for _, nm in ipairs({"note1", "note2"}) do
        local n = findChild(nc, nm)
        if n then
            local p = readNotePosition(n)
            if p.sy <= 0.55 and p.sy >= -30 and p.sy > bestY then bestY = p.sy; best = { sx = p.sx, sy = p.sy } end
        end
    end
    return best
end

local function pinionAdjust(fishCenter, barCenter, barWidth)
    local note = getActiveNoteTarget(); if not note or note.sy < -19.5 then return fishCenter end
    if not Pinion.noteCounted and note.sy >= -0.8 and note.sy <= 0.53 then
        local hw = barWidth / 2
        if note.sx >= barCenter - hw - 0.1 and note.sx <= barCenter + hw + 0.1 then
            Pinion.noteCounted = true; Pinion.notesCaught = Pinion.notesCaught + 1
        else
            Pinion.noteCounted = true; Pinion.notesCaught = 0; Pinion.resonanceActive = false
        end
    end
    if note.sy < -8 then Pinion.noteCounted = false end
    if Pinion.notesCaught >= 7 then Pinion.resonanceActive = true end
    if Pinion.resonanceActive then return note.sx end
    return (math.abs(note.sx - fishCenter) > barWidth) and note.sx or (fishCenter + note.sx) / 2
end

Controller = {}
Controller.__index = Controller
Controller.new = function()
    return setmetatable({
        lastPlayerbarPos = nil, lastFishPos = nil, pwmAccumulator = 0.0, kind = "default", button = "lmb", hasLastFrame = false, lastTime = 0.0, prevFishX = 0.0,
        prevBarCenter = 0.0, fishVelEma = 0.0, barVelEma = 0.0, smoothFishX = 0.0, smoothBarCenter = 0.0, smoothControl = 0.0, errorIntegral = 0.0,
        centerPulseReleaseUntil = 0.0, wasInStableZone = false, stableHybridUntil = 0.0, trackingWarmupUntil = 0.0, lastBarRaw = nil, lastFishRaw = nil,
    }, Controller)
end

Controller.Reset = function(self)
    self.lastPlayerbarPos, self.lastFishPos, self.pwmAccumulator, self.hasLastFrame, self.lastTime, self.prevFishX, self.prevBarCenter, self.fishVelEma, self.barVelEma, self.smoothFishX, self.smoothBarCenter, self.smoothControl, self.errorIntegral, self.centerPulseReleaseUntil, self.wasInStableZone, self.stableHybridUntil, self.trackingWarmupUntil, self.lastBarRaw, self.lastFishRaw = nil, nil, 0.0, false, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, 0.0, os.clock() + 0.2, nil, nil
end

Controller.GetFishPosition = function(self, ctx)
    ctx = ctx or getReelBarContext(); if not ctx or not ctx.fish then return nil end
    local px = readFramePos(ctx.fish); local sx = readFrameSize(ctx.fish); local fishCenter = px + (sx / 2)
    if ROD_KIND == "pinion" and ctx.playerbar then
        local bc = readFramePos(ctx.playerbar); local bw = readFrameSize(ctx.playerbar); bw = bw < 0.001 and 0.001 or bw
        fishCenter = pinionAdjust(fishCenter, bc, bw)
    end
    return fishCenter
end

Controller.GetPlayerbarPosition = function(self, ctx) ctx = ctx or getReelBarContext() return ctx and ctx.playerbar and (readFramePos(ctx.playerbar)) or nil end
Controller.IsInverted = function(self) if not DreambreakerActive then return false end local p = getFishingCompletionPercent() return p and p >= 40.0 or false end

Controller.Hold = function(self)
    local inv = self:IsInverted()
    if self.button == "rmb" then if inv then releaseMouse2() else holdMouse2() end else if inv then releaseMouse() else holdMouse() end end
end

Controller.Release = function(self)
    local inv = self:IsInverted()
    if self.button == "rmb" then if inv then holdMouse2() else releaseMouse2() end else if inv then holdMouse() else releaseMouse() end end
end

Controller.UpdateSpam = function(self, ctx)
    ctx = ctx or getReelBarContext(); local safe = isIndicatorSafe(ctx); if safe == nil then self:Release(); return end
    local fishPos, playerbarPos = self:GetFishPosition(ctx), self:GetPlayerbarPosition(ctx); if not (fishPos and playerbarPos) then return end
    if self.lastPlayerbarPos == nil then self.lastPlayerbarPos = playerbarPos end
    if self.lastFishPos == nil then self.lastFishPos = fishPos end
    local playerbarVel = playerbarPos - self.lastPlayerbarPos; self.lastPlayerbarPos = playerbarPos
    local fishVel = fishPos - self.lastFishPos; self.lastFishPos = fishPos
    local err, edge = fishPos - playerbarPos, TUNE.spam.EdgeBoundary
    if playerbarPos < edge then self:Hold(); return elseif playerbarPos > 1 - edge then self:Release(); return end
    local predicted = playerbarPos + (playerbarVel * (TUNE.spam.PredictionStrength * (1.0 - TUNE.spam.Resilience)))
    local predictedErr, close = fishPos - predicted, TUNE.spam.CloseThreshold
    local remaining = math.max(0.0, math.abs(err) - close)
    local brake = math.abs(playerbarVel) * 8
    local needsPreSlow = (err * playerbarVel) > 0 and (brake >= remaining)
    if math.abs(err) > close and (err * predictedErr) > 0 and not needsPreSlow then if err > 0 then self:Hold() else self:Release() end return end
    local neutral, targetDuty = TUNE.spam.NeutralDutyCycle
    if needsPreSlow and brake > 0 then
        local urgency = 1.0 - math.min(1.0, remaining / brake)
        targetDuty = err > 0 and (neutral * (1.0 - urgency)) or (neutral + ((1.0 - neutral) * urgency))
    else
        local adj = (TUNE.spam.ProportionalGain * err) + (TUNE.spam.DerivativeGain * fishVel) - (TUNE.spam.VelocityDamping * playerbarVel)
        targetDuty = math.max(0.0, math.min(1.0, neutral + adj))
    end
    self.pwmAccumulator = self.pwmAccumulator + targetDuty
    if self.pwmAccumulator >= 1.0 then self.pwmAccumulator = self.pwmAccumulator - 1.0; self:Hold() else self:Release() end
end

Controller._metrics = function(self, ctx)
    ctx = ctx or getReelBarContext(); if not (ctx and ctx.fish and ctx.playerbar) then return nil end
    local fpx = readFramePos(ctx.fish); local fsx = readFrameSize(ctx.fish); local fishCenter = fpx + (fsx / 2)
    local barCenter = readFramePos(ctx.playerbar); local barWidth = readFrameSize(ctx.playerbar)
    if fishCenter ~= fishCenter or barCenter ~= barCenter then return nil end
    barWidth = (barWidth ~= barWidth or barWidth < 0.001) and 0.001 or barWidth
    if ROD_KIND == "pinion" then fishCenter = pinionAdjust(fishCenter, barCenter, barWidth) end
    return fishCenter, barCenter, barWidth
end

Controller.UpdatePredict = function(self, ctx)
    ctx = ctx or getReelBarContext(); local fishCenter, barCenter, barWidth01 = self:_metrics(ctx); if not fishCenter then self:Release(); return end
    local s, now = TUNE.predict, os.clock()
    local dt = self.hasLastFrame and math.max(0.001, now - self.lastTime) or 0.016
    local fishX, bar, barWidth = fishCenter * 1000.0, barCenter * 1000.0, math.max(1.0, barWidth01 * 1000.0)
    if not self.hasLastFrame then
        self.smoothFishX, self.smoothBarCenter, self.prevFishX, self.prevBarCenter, self.lastTime, self.hasLastFrame = fishX, bar, fishX, bar, now, true
    else
        local alpha = clampn(s.PositionAlpha, 0.2, 0.92)
        self.smoothFishX = alpha * fishX + (1.0 - alpha) * self.smoothFishX
        self.smoothBarCenter = alpha * bar + (1.0 - alpha) * self.smoothBarCenter
    end
    local fishVel = (self.smoothFishX - self.prevFishX) / dt
    local barVel  = (self.smoothBarCenter - self.prevBarCenter) / dt
    self.fishVelEma = s.FishVelAlpha * fishVel + (1.0 - s.FishVelAlpha) * self.fishVelEma
    self.barVelEma  = s.BarVelAlpha  * barVel  + (1.0 - s.BarVelAlpha)  * self.barVelEma
    self.prevFishX, self.prevBarCenter, self.lastTime = self.smoothFishX, self.smoothBarCenter, now
    local err
    if s.UsePrediction then
        local baseError = self.smoothFishX - self.smoothBarCenter
        local fishLead = clampn(self.fishVelEma * s.FishPredT, -math.max(2.0, barWidth * 0.18), math.max(2.0, barWidth * 0.18))
        local barLead  = clampn(self.barVelEma  * s.BarPredT,  -math.max(2.0, barWidth * 0.12), math.max(2.0, barWidth * 0.12))
        local predictedError = self.smoothFishX + 0.5 * fishLead - (self.smoothBarCenter + 0.35 * barLead)
        err = 0.65 * baseError + 0.35 * predictedError
    else
        err = self.smoothFishX - self.smoothBarCenter
    end
    if self.fishVelEma > 0 and err > -barWidth * 0.1 then err = err + clampn(self.fishVelEma * s.RightMoveLeadT, 0, math.max(2.0, barWidth * 0.22)) end
    err = err + clampn(barWidth * 0.035, 1.5, 5.0)
    self.errorIntegral = clampn(self.errorIntegral + err * dt, -s.IntegralClamp, s.IntegralClamp)
    local sideMargin, clampV = barWidth * s.BarRatioFromSide, math.max(s.PdClamp > 0 and s.PdClamp or 30.0, s.OnThreshold + 1.0)
    local rawControl
    if self.smoothFishX < sideMargin then rawControl = -clampV elseif self.smoothFishX > 1000.0 - sideMargin then rawControl = clampV
    else rawControl = s.Kp * err + s.Ki * self.errorIntegral + s.Kd * (self.fishVelEma - self.barVelEma)
        if s.PdClamp > 0 then rawControl = clampn(rawControl, -s.PdClamp, s.PdClamp) end
    end
    self.smoothControl = s.ControlAlpha * rawControl + (1.0 - s.ControlAlpha) * self.smoothControl
    local control, hold = self.smoothControl, false
    local centerZone = math.max(2.0, barWidth * s.CenterZoneRatio)
    if math.abs(err) <= centerZone then
        if now < self.centerPulseReleaseUntil then hold = false
        elseif control > s.OnThreshold then
            hold = posmod(now, s.CenterPulsePeriodS) < math.max(0.001, s.CenterPulseHoldS)
            if hold then self.centerPulseReleaseUntil = now + math.max(0, s.CenterReleaseBlipS) end
        elseif control < -s.OnThreshold then hold = false
        elseif control > 0 then hold = posmod(now, s.CenterWeakPeriodS) < math.max(0.001, s.CenterWeakHoldS)
        else hold = false end
    else hold = control > s.OnThreshold end
    if hold then self:Hold() else self:Release() end
end

Controller._hybridEma = function(self, fishCenter, barCenter, now, s)
    local fishX, barC, dt = fishCenter * 1000.0, barCenter * 1000.0, self.hasLastFrame and math.max(0.001, now - self.lastTime) or 0.016
    if not self.hasLastFrame then
        self.smoothFishX, self.smoothBarCenter, self.prevFishX, self.prevBarCenter, self.lastTime, self.hasLastFrame = fishX, barC, fishX, barC, now, true
        return
    end
    local alpha = clampn(s.PositionAlpha, 0.2, 0.92)
    self.smoothFishX = alpha * fishX + (1.0 - alpha) * self.smoothFishX
    self.smoothBarCenter = alpha * barC  + (1.0 - alpha) * self.smoothBarCenter
    local fishVel = (self.smoothFishX - self.prevFishX) / dt
    local barVel  = (self.smoothBarCenter - self.prevBarCenter) / dt
    self.fishVelEma = s.FishVelAlpha * fishVel + (1.0 - s.FishVelAlpha) * self.fishVelEma
    self.barVelEma  = s.BarVelAlpha  * barVel  + (1.0 - s.BarVelAlpha)  * self.barVelEma
    local maxv = math.max(1.0, s.MaxVelocity * 1000.0)
    self.barVelEma = clampn(self.barVelEma, -maxv, maxv)
    self.prevFishX, self.prevBarCenter, self.lastTime = self.smoothFishX, self.smoothBarCenter, now
end

Controller._hybridComputeFine = function(self, fishCenter, barCenter, barWidth01, now, s)
    local fishX, barC, barWidth = fishCenter * 1000.0, barCenter * 1000.0, math.max(1.0, barWidth01 * 1000.0)
    local dt = self.hasLastFrame and math.max(0.001, now - self.lastTime) or 0.016
    if not self.hasLastFrame then
        self.smoothFishX, self.smoothBarCenter, self.prevFishX, self.prevBarCenter, self.lastTime, self.hasLastFrame = fishX, barC, fishX, barC, now, true
    else
        local alpha = clampn(s.PositionAlpha, 0.2, 0.92)
        self.smoothFishX = alpha * fishX + (1.0 - alpha) * self.smoothFishX
        self.smoothBarCenter = alpha * barC  + (1.0 - alpha) * self.smoothBarCenter
    end
    local fishVelRaw = (self.smoothFishX - self.prevFishX) / dt
    local barVelRaw  = (self.smoothBarCenter - self.prevBarCenter) / dt
    self.fishVelEma = s.FishVelAlpha * fishVelRaw + (1.0 - s.FishVelAlpha) * self.fishVelEma
    self.barVelEma  = s.BarVelAlpha  * barVelRaw  + (1.0 - s.BarVelAlpha)  * self.barVelEma
    local maxv = math.max(1.0, s.MaxVelocity * 1000.0)
    self.barVelEma = clampn(self.barVelEma, -maxv, maxv)
    self.prevFishX, self.prevBarCenter, self.lastTime = self.smoothFishX, self.smoothBarCenter, now
    local err
    if s.UsePrediction then
        local baseError = self.smoothFishX - self.smoothBarCenter
        local fishLead = clampn(self.fishVelEma * s.FishPredT, -math.max(2.0, barWidth * 0.18), math.max(2.0, barWidth * 0.18))
        local predictedBarVel = clampn(self.barVelEma + (self.smoothControl > 0 and s.HoldAcceleration or s.ReleaseAcceleration) * 1000.0 * s.BarPredT, -maxv, maxv)
        local barLead = clampn(predictedBarVel * s.BarPredT, -math.max(2.0, barWidth * 0.12), math.max(2.0, barWidth * 0.12))
        err = 0.65 * baseError + 0.35 * (self.smoothFishX + 0.25 * fishLead - (self.smoothBarCenter + 0.175 * barLead))
    else err = self.smoothFishX - self.smoothBarCenter end
    if self.fishVelEma > 0 and err > -barWidth * 0.1 then err = err + clampn(self.fishVelEma * s.RightMoveLeadT, 0, math.max(2.0, barWidth * 0.22)) end
    err = err + clampn(barWidth * 0.035, 1.5, 5.0)
    self.errorIntegral = clampn(self.errorIntegral + err * dt, -s.IntegralClamp, s.IntegralClamp)
    local sideMargin, clampV = barWidth * s.BarRatioFromSide, math.max(s.PdClamp > 0 and s.PdClamp or 30.0, s.OnThreshold + 1.0)
    local rawControl
    if self.smoothFishX < sideMargin then rawControl = -clampV elseif self.smoothFishX > 1000.0 - sideMargin then rawControl = clampV
    else rawControl = s.Kp * err + s.Ki * self.errorIntegral + s.Kd * (self.fishVelEma - self.barVelEma)
        if s.PdClamp > 0 then rawControl = clampn(rawControl, -s.PdClamp, s.PdClamp) end
    end
    self.smoothControl = s.ControlAlpha * rawControl + (1.0 - s.ControlAlpha) * self.smoothControl
    local control, centerZone, desiredHold = self.smoothControl, math.max(2.0, barWidth * s.CenterZoneRatio), false
    if math.abs(err) <= centerZone then
        local enteringStable = not self.wasInStableZone; self.wasInStableZone = true
        if enteringStable then self.stableHybridUntil = now + 3.0 end
        if now < self.stableHybridUntil then desiredHold = control > s.OnThreshold
        else
            if now < self.centerPulseReleaseUntil then desiredHold = false
            elseif control > s.OnThreshold then
                local h = posmod(now, s.CenterPulsePeriodS) < math.max(0.001, s.CenterPulseHoldS)
                if h then self.centerPulseReleaseUntil = now + math.max(0, s.CenterReleaseBlipS) end
                desiredHold = h
            elseif control < -s.OnThreshold then desiredHold = false
            else desiredHold = (control > 0) and (posmod(now, s.CenterWeakPeriodS) < math.max(0.001, s.CenterWeakHoldS)) end
        end
    else self.wasInStableZone = false; desiredHold = control > s.OnThreshold end
    return desiredHold
end

Controller.UpdateHybrid = function(self, ctx)
    ctx = ctx or getReelBarContext(); local fishCenter, barCenter, barWidth01 = self:_metrics(ctx); if not fishCenter then self:Release(); return end
    local s, now = TUNE.hybrid, os.clock()
    if self.lastBarRaw == nil then self.lastBarRaw = barCenter end
    if self.lastFishRaw == nil then self.lastFishRaw = fishCenter end
    local playerbarVelocity = barCenter - self.lastBarRaw; self.lastBarRaw, self.lastFishRaw = barCenter, fishCenter
    local err = fishCenter - barCenter
    if now < self.trackingWarmupUntil then self:_hybridEma(fishCenter, barCenter, now, s); if err > math.max(0.015, barWidth01 * 0.04) then self:Hold() else self:Release() end return end
    if barCenter < s.EdgeBoundary then self:_hybridEma(fishCenter, barCenter, now, s); self:Hold(); return end
    if barCenter > 1.0 - s.EdgeBoundary then self:_hybridEma(fishCenter, barCenter, now, s); self:Release(); return end
    if s.EnableHardCorrection and math.abs(err) > s.CloseThreshold then
        local remaining = math.max(0.0, math.abs(err) - s.CloseThreshold)
        if (err * (fishCenter - (barCenter + playerbarVelocity * s.PredictionStrength * (1.0 - s.Resilience)))) > 0 and not ((err * playerbarVelocity) > 0 and (math.abs(playerbarVelocity) * 8.0 >= remaining)) then
            self:_hybridEma(fishCenter, barCenter, now, s); if err > 0 then self:Hold() else self:Release() end return
        end
    end
    local hold = self:_hybridComputeFine(fishCenter, barCenter, barWidth01, now, s); if hold then self:Hold() else self:Release() end
end

Controller.Update = function(self, ctx)
    local mode = MAIN.tracker_mode
    if mode == "predict" then return self:UpdatePredict(ctx) elseif mode == "hybrid" then return self:UpdateHybrid(ctx) end
    return self:UpdateSpam(ctx)
end

controller = Controller.new()
controllerR = Controller.new()
controllerR.button = "rmb"

local function resolveCastThreshold()
    local mode = MAIN.cast_mode
    if mode == "perfect" then return 100.0
    elseif mode == "random" then
        if not Macro.randomThreshold then Macro.randomThreshold = math.random(30, 95) end
        return Macro.randomThreshold
    end
    return 96.0
end

startMacroCycle = function()
    DreambreakerActive = (ROD_KIND == "dreambreaker"); releaseMouse(); releaseMouse2(); controller:Reset(); controllerR:Reset(); Pinion.notesCaught = 0; Pinion.noteCounted = false; Pinion.resonanceActive = false
    if not Macro.ActivatedUiNav then activateUiNav(); Macro.ActivatedUiNav = true; task.wait(0.05) end
    Macro.powerPercent, Macro.progressPercent, Macro.castStartedAt, Macro.castReleasedAt, Macro.castBarSeen, Macro.hadMetricsLastTick, Macro.fishInputReadyAt, Macro.startupActive, Macro.fishingLostAt, Macro.completionReached, Macro.outcomeResolved, Macro.lastShakedAt, Macro.powerBar, Macro.castChargeLastPct, Macro.castChargeMotionAt, Macro.castThreshold, Macro.randomThreshold, Macro.castWaitTimeoutMs, Macro.fishingEndGraceMs, Macro.shakingIntervalMs = "", "", tick() * 1000, 0, false, false, 0, false, 0, false, false, 0, nil, nil, 0, resolveCastThreshold(), nil, math.max(5000, MAIN.cast_timeout_ms), 100, MAIN.shake_interval_ms
    Macro.phase = not MAIN.auto_cast_enabled and "REELWATCH" or "CASTING"
end

stopMacroCycle = function(nextPhase)
    nextPhase = nextPhase or "OFF"; releaseMouse(); releaseMouse2(); controller:Reset(); controllerR:Reset()
    Macro.powerPercent, Macro.castStartedAt, Macro.castReleasedAt, Macro.castBarSeen, Macro.progressPercent, Macro.fishingLostAt, Macro.completionReached, Macro.outcomeResolved, Macro.lastShakedAt = "", 0, 0, false, "", 0, false, false, 0
    clearMacroPhaseCache(); Macro.phase = nextPhase
end

clearMacroPhaseCache = function() Macro.reelBar, Macro.fishInst, Macro.playerbar, Macro.progressBar, Macro.powerBar = nil, nil, nil, nil, nil end
updateReelWatchPhase = function() Macro.powerPercent, Macro.progressPercent = "", ""; releaseMouse() end

Phases = {
    Casting = function()
        Macro.progressPercent = ""
        if math.max(0, MAIN.pre_cast_delay_ms) > 0 and (tick()*1000 - Macro.castStartedAt) < MAIN.pre_cast_delay_ms then return end
        if not equipFishingRod() then Macro.powerPercent = "Equip Rod" return end
        holdMouse()
        if Macro.castStartedAt == 0 then Macro.castStartedAt = tick() * 1000 end
        local bar = resolvePowerBar(); if not bar then local t0 = tick()*1000 repeat task.wait(0.002); bar = resolvePowerBar() until bar or (tick()*1000 - t0) >= 12 end
        if not bar then
            Macro.powerPercent = "---"; local castAgeMs = tick()*1000 - Macro.castStartedAt
            if not Macro.castBarSeen and castAgeMs >= 2000 then Macro.castTimeoutCount = Macro.castTimeoutCount + 1; if MAIN.cast_on_timeout == 1 then startMacroCycle() else stopMacroCycle("OFF") end return end
            if castAgeMs >= Macro.castWaitTimeoutMs then Macro.castTimeoutCount = Macro.castTimeoutCount + 1; if MAIN.cast_on_timeout == 1 then startMacroCycle() else stopMacroCycle("OFF") end end
            return
        end
        Macro.castBarSeen = true; local percent = readPowerBarPercent(bar)
        if percent and percent < Macro.castThreshold and percent >= Macro.castThreshold - 15 then
            local t0, peak = tick() * 1000, percent
            repeat task.wait(0.002); local p = readPowerBarPercent(bar); if p then percent = p; if p > peak then peak = p end; if p >= Macro.castThreshold or p <= peak - 3 then break end end until (tick()*1000 - t0) >= 45
        end
        local nowMs = tick() * 1000
        if percent then Macro.powerPercent = string.format("%.1f", percent); if percent >= Macro.castThreshold then releaseMouse(); Macro.castReleasedAt = tick() * 1000; Macro.phase = "CASTED"; return end else Macro.powerPercent = "---" end
        local moved = (percent ~= nil) and (Macro.castChargeLastPct == nil or math.abs(percent - Macro.castChargeLastPct) >= 0.5)
        if moved then Macro.castChargeMotionAt = nowMs end
        Macro.castChargeLastPct = percent
        if Macro.castChargeMotionAt == 0 then Macro.castChargeMotionAt = nowMs end
        if Macro.castBarSeen and (nowMs - Macro.castChargeMotionAt) >= 1200 then Macro.castTimeoutCount = Macro.castTimeoutCount + 1; if MAIN.cast_on_timeout == 1 then startMacroCycle() else stopMacroCycle("OFF") end return end
        if (nowMs - Macro.castStartedAt) >= Macro.castWaitTimeoutMs then Macro.castTimeoutCount = Macro.castTimeoutCount + 1; if MAIN.cast_on_timeout == 1 then startMacroCycle() else stopMacroCycle("OFF") end end
    end,

    Casted = function()
        Macro.powerPercent, Macro.progressPercent = "", ""; releaseMouse()
        if Macro.castReleasedAt == 0 then Macro.castReleasedAt = tick() * 1000 end
        if (tick()*1000 - Macro.castReleasedAt) < MAIN.post_cast_delay_ms then return end
        Macro.lastShakedAt, Macro.phase = 0, "SHAKE"
    end,

    Shake = function()
        Macro.powerPercent, Macro.progressPercent = "", ""; releaseMouse()
        if isTranquilityRod(ROD) and getTranquilityLaneContainer() then Macro.lastShakedAt, Macro.fishingLostAt, Macro.phase = 0, 0, "TRANQUILITY" return end
        if hasActiveFishingContext() then Macro.lastShakedAt, Macro.fishingLostAt, Macro.phase = 0, 0, "FISHING" return end
        if MAIN.auto_shake_enabled then
            if Macro.lastShakedAt == 0 or (tick()*1000 - Macro.lastShakedAt) >= Macro.shakingIntervalMs then
                sendEnter()
                Macro.lastShakedAt = tick() * 1000
            end
        end
        if Macro.castReleasedAt > 0 and (tick()*1000 - Macro.castReleasedAt) >= Macro.castWaitTimeoutMs then startMacroCycle() end
    end,

    ReelWatch = function()
        Macro.powerPercent, Macro.progressPercent = "", ""; releaseMouse()
    end,

    Fishing = function()
        Macro.powerPercent = ""; local visible = reelGuiVisible(); local ctx = visible and getReelBarContext() or nil; local prog = getFishingCompletionPercent()
        Macro.progressPercent = prog and tostring(math.floor(prog + 0.5)) or ""
        if prog and prog >= MAIN.completion_threshold then Macro.completionReached = true end
        if Macro.completionReached then releaseMouse(true); releaseMouse2(); controller:Reset(); controllerR:Reset(); if visible then Macro.fishingLostAt = 0; return end ctx = nil end
        if ctx and ROD_KIND ~= "bellona" then
            if reelMetricsSane(ctx) then Macro.reelInsaneStreak = 0 else Macro.reelInsaneStreak = (Macro.reelInsaneStreak or 0) + 1; if Macro.reelInsaneStreak >= 2 then Macro.reelBar, Macro.fishInst, Macro.playerbar, Macro.progressBar, Macro.reelVerifiedAt, ctx = nil, nil, nil, nil, 0, nil end end
        else Macro.reelInsaneStreak = 0 end
        if ctx then
            Macro.fishingLostAt = 0
            if MAIN.auto_reel_enabled then
                if ROD_KIND == "lullaby" then handleLullaby() return end
                if ROD_KIND == "bellona" then
                    local reels = getAllReelContexts()
                    if #reels >= 2 then Macro.bellonaMidX = (reels[1].x + reels[#reels].x) / 2; controller:Update(reels[1]); controllerR:Update(reels[#reels])
                    elseif #reels == 1 then local r = reels[1]; if Macro.bellonaMidX and r.x > Macro.bellonaMidX then controllerR:Update(r); releaseMouse(); controller:Reset() else controller:Update(r); releaseMouse2(); controllerR:Reset() end
                    else releaseMouse(); releaseMouse2() end
                    return
                end
                if hasActiveFishingContext(ctx) then
                    local nowMs = tick() * 1000
                    if not Macro.hadMetricsLastTick then
                        Macro.hadMetricsLastTick, Macro.fishInputReadyAt, Macro.startupActive, Macro.startupStartedAt, Macro.startupStartFish = true, nowMs + 125, (MAIN.tracker_mode == "predict"), nowMs, controller:GetFishPosition(ctx)
                        controller:Reset()
                    end
                    if nowMs < Macro.fishInputReadyAt then releaseMouse() return end
                    if Macro.startupActive then
                        local fc = controller:GetFishPosition(ctx)
                        if (Macro.startupStartFish and fc and math.abs(fc - Macro.startupStartFish) >= 0.0125) or (nowMs - Macro.startupStartedAt) >= 800 then Macro.startupActive = false; controller:Reset() else controller:UpdateSpam(ctx) return end
                    end
                    controller:Update(ctx)
                    local f, b = controller.obsFish, controller.obsBar
                    if (Macro.fhLastFish == nil or Macro.fhLastBar == nil or (f and math.abs(f - Macro.fhLastFish) >= 0.0015) or (b and math.abs(b - Macro.fhLastBar) >= 0.0015)) or (prog ~= nil and (Macro.fhLastProg == nil or math.abs(prog - Macro.fhLastProg) >= 2.0)) then Macro.fhMotionAt = nowMs end
                    Macro.fhLastFish, Macro.fhLastBar, Macro.fhLastProg = f, b, prog
                    if not mouseHeld then Macro.fhHoldStartedAt = 0
                    else
                        if Macro.fhHoldStartedAt == 0 then Macro.fhHoldStartedAt = nowMs end
                        if Macro.fhMotionAt == 0 then Macro.fhMotionAt = nowMs end
                        if (nowMs - Macro.fhHoldStartedAt) >= 1200 and (nowMs - Macro.fhMotionAt) >= 3000 then releaseMouse(true); releaseMouse2(); controller:Reset(); controllerR:Reset(); Macro.fhHoldStartedAt, Macro.fhMotionAt = 0, nowMs end
                    end
                else releaseMouse() end
            else releaseMouse(); releaseMouse2() end
            return
        end
        releaseMouse(); releaseMouse2(); controller:Reset(); controllerR:Reset(); Macro.hadMetricsLastTick = false
        if Macro.fishingLostAt == 0 then Macro.fishingLostAt = tick() * 1000 end
        if (tick()*1000 - Macro.fishingLostAt) >= (Macro.completionReached and Macro.fishingEndGraceMs or 2500) then
            if not Macro.outcomeResolved then Macro.outcomeResolved = true; if Macro.completionReached then Macro.fishCaughtCount = Macro.fishCaughtCount + 1 else Macro.fishLostCount = Macro.fishLostCount + 1 end end
            stopMacroCycle("DONE")
        end
    end,

    Tranquility = function()
        Macro.powerPercent = ""; local root = getTranquilityRoot(); local prog = readTranquilityProgressPercent(root)
        Macro.progressPercent = prog and tostring(math.floor(prog + 0.5)) or ""
        if prog and prog >= MAIN.completion_threshold then Macro.completionReached = true end
        local container = root and getTranquilityLaneContainer(root) or nil
        if container then
            Macro.fishingLostAt = 0
            if MAIN.auto_reel_enabled then
                local lanes, fallbackKeys = { "Lane1", "Lane2", "Lane3", "Lane4" }, { "A", "S", "D", "F" }
                for i, name in ipairs(lanes) do
                    local lane = findChild(container, name)
                    if lane and isGuiVisible(lane) then
                        local key = fallbackKeys[i]; local kl = root and findChild(root, "KeyLabel" .. i) or nil
                        if kl then local t = (readGuiText(kl) or ""):gsub("^%s*(.-)%s*$", "%1"); if #t == 1 then key = t:upper() end end
                        local ok, kids = pcall(function() return lane:GetChildren() end)
                        if ok and kids then
                            for _, n in ipairs(kids) do
                                if n.Name == "Note" and n.ClassName == "ImageLabel" and isGuiVisible(n) then
                                    local p = readNotePosition(n); if p.sy >= 0.78 and p.sy <= 0.90 then local vk = key:byte(); if vk then tapKey(vk, 20) end end
                                end
                            end
                        end
                    end
                end
            end
            return
        end
        if Macro.fishingLostAt == 0 then Macro.fishingLostAt = tick() * 1000 end
        if (tick()*1000 - Macro.fishingLostAt) >= Macro.fishingEndGraceMs then
            if not Macro.outcomeResolved then Macro.outcomeResolved = true; if Macro.completionReached then Macro.fishCaughtCount = Macro.fishCaughtCount + 1 else Macro.fishLostCount = Macro.fishLostCount + 1 end end
            stopMacroCycle("DONE")
        end
    end
}

local function fishingMinigameActive()
    if isTranquilityRod(ROD) and getTranquilityLaneContainer() then return "TRANQUILITY" end
    if reelGuiVisible() and hasActiveFishingContext() then return "FISHING" end
    return nil
end

macroTick = function()
    if not robloxActive() then releaseMouse(true); return end
    if Macro.cycleEnabled then
        local ph = Macro.phase
        if ph == "CASTING" or ph == "CASTED" or ph == "SHAKE" or ph == "REELWATCH" then
            local mg = fishingMinigameActive()
            if mg and mg ~= ph then releaseMouse(true); Macro.lastShakedAt, Macro.fishingLostAt, Macro.completionReached, Macro.outcomeResolved, Macro.phase = 0, 0, false, false, mg
            elseif (ph == "CASTING" or ph == "CASTED") and shakeButtonVisible() then releaseMouse(true); Macro.lastShakedAt, Macro.fishingLostAt, Macro.phase = 0, 0, "SHAKE" end
        end
    end
    if Macro.cycleEnabled then handleMiguShift(); handleSplitbranch() end
    if MAIN.watchdog_enabled == 1 and Macro.cycleEnabled then
        local wp = Macro.phase
        if wp ~= "OFF" and wp ~= "REELWATCH" then
            local wnow = tick() * 1000; local sig = wp .. Macro.powerPercent .. Macro.progressPercent .. Macro.fishCaughtCount .. Macro.fishLostCount
            if sig ~= Macro.wdSig then Macro.wdSig = sig; Macro.wdSignalAt = wnow end
            if Macro.wdSignalAt == 0 then Macro.wdSignalAt = wnow end
            if (wp == "FISHING" or wp == "TRANQUILITY") and fishingMinigameActive() then Macro.wdSignalAt = wnow end
            if (wp == "CASTING" or wp == "CASTED" or wp == "SHAKE") and wnow - Macro.wdRodCheckAt >= 1200 then
                Macro.wdRodCheckAt = wnow
                if not isAnythingEquipped() then
                    Macro.wdRodStreak = Macro.wdRodStreak + 1
                    if Macro.wdRodStreak >= 3 and wnow - Macro.wdRodEquipAt >= 1500 then ensureRodEquipped(); Macro.wdRodEquipAt = wnow end
                else Macro.wdRodStreak = 0 end
            end
            if (wnow - Macro.wdSignalAt) >= math.max(8, MAIN.watchdog_stall_sec) * 1000 and (wnow - Macro.wdRecoveryAt) >= 10000 then
                Macro.wdRecoveryAt, Macro.wdSignalAt = wnow, wnow; releaseMouse(true); releaseMouse2(); controller:Reset(); controllerR:Reset(); clearMacroPhaseCache(); ensureRodEquipped(); startMacroCycle()
                Lib:Notify("Watchdog", "Recovered from a stall.", 3, "warning")
                return
            end
        end
    end
    local p = Macro.phase
    if     p == "CASTING"     then if type(Phases.Casting) == "function" then Phases.Casting() end
    elseif p == "CASTED"      then if type(Phases.Casted) == "function" then Phases.Casted() end
    elseif p == "SHAKE"       then if type(Phases.Shake) == "function" then Phases.Shake() end
    elseif p == "REELWATCH"   then if type(Phases.ReelWatch) == "function" then Phases.ReelWatch() end
    elseif p == "FISHING"     then if type(Phases.Fishing) == "function" then Phases.Fishing() end
    elseif p == "TRANQUILITY" then if type(Phases.Tranquility) == "function" then Phases.Tranquility() end
    elseif p == "DONE"        then if Macro.cycleEnabled then startMacroCycle() else stopMacroCycle("OFF") end end
end

task.spawn(function()
    while not KILL do
        local ok, err = pcall(macroTick)
        if not ok then warn("[SOLAR tick]", err) end
        local mode = MAIN.tracker_mode
        task.wait(((mode == "hybrid") and 10 or (mode == "predict") and 20 or 21) / 1000)
    end
end)

task.spawn(function()
    while not KILL do
        local okR, r = pcall(getHotbarRodName); if okR and type(r) == "string" and r ~= "" then ROD = r end
        local kind, okT, toolName = "default", pcall(getEquippedToolName)
        if okT and toolName and toolName ~= "" then local okK, k = pcall(classifyRod, toolName); if okK and k then kind = k end end
        if kind == "default" then local okH, k2 = pcall(classifyRod, ROD); if okH and k2 then kind = k2 end end
        if kind == "masterline" then
            local pg = getPlayerGui(); local hud = pg and findChild(pg, "hud"); local sf = hud and (findChild(hud, "Frame") and findChild(findChild(hud, "Frame"), "safezone") or findChild(hud, "safezone"))
            local statuses, mline = sf and findChild(sf, "statuses") or nil, nil
            if statuses then
                local ok, kids = pcall(function() return statuses:GetChildren() end)
                if ok and kids then for _, c in ipairs(kids) do if c.Name:lower():sub(1, 10) == "masterline" then mline = c; break end end end
            end
            if mline then
                local tooltip = findChild(mline, "tooltip")
                local text = normalizeRodText(readGuiText(tooltip))
                for line in text:gmatch("[^\n]+") do
                    line = line:gsub("^%s*•?%s*(.-)%s*$", "%1")
                    local k = classifyRod(line); if k ~= "default" and k ~= "masterline" then kind = k break end
                end
            end
        end
        ROD_KIND, DreambreakerActive = kind, (kind == "dreambreaker")
        task.wait(1.5)
    end
end)

win = Lib:CreateWindow({ title = "Fisch Automated", subtitle = "SOLAR v1.7", size = Vector2.new(500, 420), menuKey = "p", autoSave = true, rowLines = true })
mainTab = win:Tab("Main Options", "target")
mainSec = mainTab:Section("Fisch Controls", "Left", "Master macro settings")

mainSec:Toggle("Start Macroing", false, function(state)
    MAIN.master_enabled = state
    if state then
        if not equipFishingRod() then Lib:Notify("Warning", "No fishing rod detected in hand or inventory.", 3, "warning") end
        Macro.cycleEnabled = true; startMacroCycle(); Lib:Notify("Status", "Automation started", 2, "success")
    else Macro.cycleEnabled = false; stopMacroCycle("OFF"); Lib:Notify("Status", "Automation stopped", 2, "info") end
end):AddKeybind("f3", "Toggle")

mainSec:Toggle("Auto Cast", true, function(state)
    MAIN.auto_cast_enabled = state
    if Macro.cycleEnabled then if state then if Macro.phase == "REELWATCH" then Macro.phase = "CASTING" end else if Macro.phase == "CASTING" then releaseMouse(); Macro.phase = "REELWATCH" end end end
end)

mainSec:Dropdown("Cast Mode", {"Perfect (100%)"}, {"Perfect (100%)", "Random"}, false, function(v) MAIN.cast_mode = v[1] == "Perfect (100%)" and "perfect" or "random" end)

mainSec:Toggle("Auto Shake", true, function(state) MAIN.auto_shake_enabled = state end)

mainSec:Toggle("Auto Reel", true, function(state) MAIN.auto_reel_enabled = state end)

mainSec:Toggle("Insta Catch", false, function(state)
    MAIN.insta_catch_enabled = state
    if state then
        local SPEED = 1000
        if type(setgc) == "function" then
            pcall(function() return setgc({ progressefficiency = SPEED, progressLossMultiplier = -SPEED }) end)
            Lib:Notify("Insta Catch", "Enabled (setgc speed applied)", 2, "success")
        else Lib:Notify("Warning", "setgc is not supported on this Matcha build.", 3, "warning") end
    else
        if type(setgc) == "function" then
            pcall(function() return setgc({ progressefficiency = 1.0, progressLossMultiplier = 1.0 }) end)
            Lib:Notify("Insta Catch", "Disabled (setgc speed reset)", 2, "info")
        end
    end
end)

win:AddSettingsTab("cog")

if type(setrobloxinput) == "function" then
    pcall(function() return setrobloxinput(true) end)
end

if type(VK) ~= "table" then
    VK = {
        F1 = 0x70, Enter = 0x0D, Space = 0x20, Backslash = 0xDC, D1 = 0x31, D2 = 0x32, D3 = 0x33, D4 = 0x34,
        D5 = 0x35, D6 = 0x36, D7 = 0x37, D8 = 0x38, D9 = 0x39, D0 = 0x30, T = 0x54, A = 0x41, S = 0x53, D = 0x44, F = 0x46, Shift = 0x10,
    }
end

ROD = getHotbarRodName()
print(string.format("[SOLAR Fisch] Successfully initialized with INS-ui. Detected Rod: %s", ROD ~= "" and ROD or "None"))
