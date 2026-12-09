SCHEDULE = {[0]={}, [1]={}, [2]={}, [3]={}, [4]={}, [5]={}, [6]={}}
NOTES = {}
SYNC_STATUS = nil

RES_PATH = ""
NOTES_FILE = nil
VARS_FILE = nil
CREDS_FILE = nil
IS_DEMO_SCHEDULE = false
HAS_CREDENTIALS = false
IS_SYNCING = false
SYNC_TICKS = 0

DAYS_EN = {
    [0] = "SUNDAY",
    [1] = "MONDAY",
    [2] = "TUESDAY",
    [3] = "WEDNESDAY",
    [4] = "THURSDAY",
    [5] = "FRIDAY",
    [6] = "SATURDAY"
}

SELECTED_DAY = nil
LAST_TODAY = nil
EDITING_KEY = nil
HOVER_CARD = nil
HOVER_DAY = nil
HOVER_BTN = nil
EDU_SETUP = {subdomain = "", username = "", password = ""}

MAX_CARDS = 10

THEMES = {
    {
        name = "GLASS",
        CardBgDefault = "15,15,20,65",
        CardBgHover = "255,255,255,34",
        CardBgActive = "255,255,255,55",
        CardBorderDefault = "255,255,255,52",
        CardBorderHover = "255,255,255,155",
        CardBorderActive = "255,255,255,230",
        PillBgDefault = "15,15,20,78",
        PillBgHover = "255,255,255,44",
        PillBorderDefault = "255,255,255,68",
        PillBorderHover = "255,255,255,180",
        PillAccentBg = "255,255,255,48",
        PillAccentHover = "255,255,255,82",
        PillAccentBorder = "255,255,255,185",
        ThemeDotFill = "255,255,255,95",
        TextPrimary = "255,255,255,245",
        TextSecondary = "255,255,255,175",
        TextMuted = "255,255,255,120",
        ProgressBg = "255,255,255,45",
        ProgressFill = "255,255,255,245"
    },
    {
        name = "FROST",
        CardBgDefault = "255,255,255,38",
        CardBgHover = "255,255,255,65",
        CardBgActive = "255,255,255,90",
        CardBorderDefault = "255,255,255,98",
        CardBorderHover = "255,255,255,195",
        CardBorderActive = "255,255,255,250",
        PillBgDefault = "255,255,255,44",
        PillBgHover = "255,255,255,78",
        PillBorderDefault = "255,255,255,110",
        PillBorderHover = "255,255,255,220",
        PillAccentBg = "255,255,255,72",
        PillAccentHover = "255,255,255,108",
        PillAccentBorder = "255,255,255,230",
        ThemeDotFill = "255,255,255,220",
        TextPrimary = "255,255,255,250",
        TextSecondary = "255,255,255,198",
        TextMuted = "255,255,255,138",
        ProgressBg = "255,255,255,58",
        ProgressFill = "255,255,255,250"
    },
    {
        name = "SMOKE",
        CardBgDefault = "14,16,22,150",
        CardBgHover = "24,28,38,182",
        CardBgActive = "36,42,56,210",
        CardBorderDefault = "255,255,255,58",
        CardBorderHover = "255,255,255,160",
        CardBorderActive = "255,255,255,235",
        PillBgDefault = "14,16,22,165",
        PillBgHover = "30,35,48,205",
        PillBorderDefault = "255,255,255,72",
        PillBorderHover = "255,255,255,185",
        PillAccentBg = "255,255,255,42",
        PillAccentHover = "255,255,255,72",
        PillAccentBorder = "255,255,255,175",
        ThemeDotFill = "30,34,46,245",
        TextPrimary = "255,255,255,245",
        TextSecondary = "255,255,255,178",
        TextMuted = "255,255,255,122",
        ProgressBg = "255,255,255,45",
        ProgressFill = "255,255,255,245"
    }
}
CURRENT_THEME_IDX = 1

function FileExists(path)
    if not path then return false end
    local f = io.open(path, "r")
    if f then
        f:close()
        return true
    end
    return false
end

function SafeDoFile(path)
    if not FileExists(path) then return false end
    local ok = pcall(dofile, path)
    return ok
end

function Utf8Len(s)
    if not s then return 0 end
    local _, count = tostring(s):gsub("[^\128-\191]", "")
    return count
end

function LuaEscape(s)
    if not s then return "" end
    s = tostring(s):gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\r", " "):gsub("\n", " ")
    return s
end

function JsonEscape(s)
    if not s then return "" end
    s = tostring(s):gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\r", ""):gsub("\n", ""):gsub("\t", " ")
    return s
end

function CleanSubdomain(raw)
    local s = tostring(raw or ""):gsub("^%s*(.-)%s*$", "%1")
    s = s:gsub("^https?://", "")
    s = s:gsub("/.*$", "")
    local lowered = s:lower()
    local pos = lowered:find("%.edupage%.org")
    if pos then
        s = s:sub(1, pos - 1)
    end
    return s
end

function ScheduleInit()
    RES_PATH = SKIN:GetVariable("@") or ""
    VARS_FILE = RES_PATH .. "Variables.inc"
    NOTES_FILE = RES_PATH .. "notes_data.lua"
    CREDS_FILE = RES_PATH .. "credentials.json"

    HAS_CREDENTIALS = FileExists(CREDS_FILE)

    if SafeDoFile(RES_PATH .. "schedule_data.lua") then
        IS_DEMO_SCHEDULE = false
    elseif SafeDoFile(RES_PATH .. "schedule_data.example.lua") then
        IS_DEMO_SCHEDULE = true
    end

    SafeDoFile(NOTES_FILE)
    SafeDoFile(RES_PATH .. "sync_status.lua")

    local savedIdx = tonumber(SKIN:GetVariable("ThemeIndex"))
    if savedIdx and THEMES[savedIdx] then
        CURRENT_THEME_IDX = savedIdx
    else
        local curBg = SKIN:GetVariable("CardBgDefault")
        for idx, t in ipairs(THEMES) do
            if t.CardBgDefault == curBg then
                CURRENT_THEME_IDX = idx
                break
            end
        end
    end

    local today = tonumber(os.date("%w"))
    LAST_TODAY = today
    SELECTED_DAY = today
end

function PersistTheme(t)
    if not VARS_FILE then return end
    SKIN:Bang("!WriteKeyValue", "Variables", "ThemeIndex", tostring(CURRENT_THEME_IDX), VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "CardBgDefault", t.CardBgDefault, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "CardBgHover", t.CardBgHover, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "CardBgActive", t.CardBgActive, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "CardBorderDefault", t.CardBorderDefault, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "CardBorderHover", t.CardBorderHover, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "CardBorderActive", t.CardBorderActive, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "PillBgDefault", t.PillBgDefault, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "PillBgHover", t.PillBgHover, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "PillBorderDefault", t.PillBorderDefault, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "PillBorderHover", t.PillBorderHover, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "PillAccentBg", t.PillAccentBg, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "PillAccentHover", t.PillAccentHover, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "PillAccentBorder", t.PillAccentBorder, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "ThemeDotFill", t.ThemeDotFill, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "TextPrimary", t.TextPrimary, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "TextSecondary", t.TextSecondary, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "TextMuted", t.TextMuted, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "ProgressBg", t.ProgressBg, VARS_FILE)
    SKIN:Bang("!WriteKeyValue", "Variables", "ProgressFill", t.ProgressFill, VARS_FILE)
end

function CycleTheme()
    CURRENT_THEME_IDX = (CURRENT_THEME_IDX % #THEMES) + 1
    local t = THEMES[CURRENT_THEME_IDX]
    PersistTheme(t)
    Update()
end

function HoverCard(idx, isHover)
    HOVER_CARD = isHover and idx or nil
    Update()
end

function HoverDay(d, isHover)
    HOVER_DAY = isHover and d or nil
    Update()
end

function HoverBtn(name, isHover)
    HOVER_BTN = isHover and name or nil
    Update()
end

function SetDay(d)
    SELECTED_DAY = d
    Update()
end

function ResetToday()
    SELECTED_DAY = tonumber(os.date("%w"))
    Update()
end

function ToMin(t)
    if not t then return 0 end
    local h, m = tostring(t):match("(%d+):(%d+)")
    if not h or not m then return 0 end
    return tonumber(h) * 60 + tonumber(m)
end

function FormatDuration(totalMins)
    if totalMins <= 0 then return "0M" end
    local h = math.floor(totalMins / 60)
    local m = totalMins % 60
    if h > 0 and m > 0 then
        return h .. "H " .. m .. "M"
    elseif h > 0 then
        return h .. "H"
    else
        return m .. "M"
    end
end

function EditNote(cardIdx)
    local list = SCHEDULE[SELECTED_DAY] or {}
    local item = list[cardIdx]
    if not item then return end

    EDITING_KEY = item.name
    local currentNote = NOTES[EDITING_KEY] or ""

    local col = (cardIdx - 1) % 2
    local row = math.floor((cardIdx - 1) / 2)
    local posX = 56 + col * 220
    local posY = 182 + row * 92

    SKIN:Bang("!SetOption", "MeasureInput", "X", tostring(posX))
    SKIN:Bang("!SetOption", "MeasureInput", "Y", tostring(posY))
    SKIN:Bang("!SetOption", "MeasureInput", "DefaultValue", currentNote)
    SKIN:Bang("!CommandMeasure", "MeasureInput", "ExecuteBatch 1")
end

function SaveNote(text)
    if not EDITING_KEY or not NOTES_FILE then return end
    local clean = tostring(text or ""):gsub("^%s*(.-)%s*$", "%1"):gsub("[\r\n]+", " ")
    if clean == "" then
        NOTES[EDITING_KEY] = nil
    else
        NOTES[EDITING_KEY] = clean
    end

    local f = io.open(NOTES_FILE, "w")
    if f then
        f:write("NOTES = {\n")
        for k, v in pairs(NOTES) do
            f:write(string.format('    ["%s"] = "%s",\n', LuaEscape(k), LuaEscape(v)))
        end
        f:write("}\n")
        f:close()
    end

    EDITING_KEY = nil
    Update()
end

function TriggerEduSync()
    IS_SYNCING = true
    SYNC_TICKS = 0
    Update()
    SKIN:Bang('["pythonw" "' .. RES_PATH .. 'sync_edupage.py"]')
end

function ClickEduButton()
    HAS_CREDENTIALS = FileExists(CREDS_FILE)
    if HAS_CREDENTIALS then
        TriggerEduSync()
    else
        StartEduSetup()
    end
end

function StartEduSetup()
    EDU_SETUP = {subdomain = "", username = "", password = ""}
    SKIN:Bang("!SetOption", "MeasureEduInput", "DefaultValue", "school_subdomain (e.g. myschool)")
    SKIN:Bang("!SetOption", "MeasureEduInput", "Password", "0")
    SKIN:Bang("!CommandMeasure", "MeasureEduInput", "ExecuteBatch 1")
end

function EduSetupStep(step, val)
    local raw = tostring(val or "")
    local trimmed = raw:gsub("^%s*(.-)%s*$", "%1")
    if trimmed == "" then return end

    if step == 1 then
        if trimmed:find("school_subdomain") then return end
        local sub = CleanSubdomain(trimmed)
        if sub == "" then return end
        EDU_SETUP.subdomain = sub
        SKIN:Bang("!SetOption", "MeasureEduInput", "DefaultValue", "EduPage Username")
        SKIN:Bang("!SetOption", "MeasureEduInput", "Password", "0")
        SKIN:Bang("!CommandMeasure", "MeasureEduInput", "ExecuteBatch 2")
    elseif step == 2 then
        if trimmed == "EduPage Username" then return end
        EDU_SETUP.username = trimmed
        SKIN:Bang("!SetOption", "MeasureEduInput", "DefaultValue", "")
        SKIN:Bang("!SetOption", "MeasureEduInput", "Password", "1")
        SKIN:Bang("!CommandMeasure", "MeasureEduInput", "ExecuteBatch 3")
    elseif step == 3 then
        EDU_SETUP.password = raw
        local f = io.open(CREDS_FILE, "w")
        if f then
            f:write("{\n")
            f:write(string.format('  "subdomain": "%s",\n', JsonEscape(EDU_SETUP.subdomain)))
            f:write(string.format('  "username": "%s",\n', JsonEscape(EDU_SETUP.username)))
            f:write(string.format('  "password": "%s"\n', JsonEscape(EDU_SETUP.password)))
            f:write("}\n")
            f:close()
            HAS_CREDENTIALS = true
        end
        EDU_SETUP.password = ""
        TriggerEduSync()
    end
end

function GetHeroTitleSizing(text)
    local len = Utf8Len(text)
    if len <= 13 then
        return 28, 14
    elseif len <= 18 then
        return 23, 18
    else
        return 19, 22
    end
end

function GetCardTitleSizing(text, baseY)
    local len = Utf8Len(text)
    if len <= 14 then
        return 13, baseY
    elseif len <= 18 then
        return 11.5, baseY + 1
    else
        return 10, baseY + 2
    end
end

function GetEduDotColor()
    if IS_SYNCING then
        return "255,210,105,245"
    elseif not HAS_CREDENTIALS then
        return "255,255,255,110"
    elseif SYNC_STATUS and SYNC_STATUS.ok == false then
        return "255,115,115,240"
    else
        return "110,235,170,235"
    end
end

function ScheduleUpdate()
    local t = THEMES[CURRENT_THEME_IDX] or THEMES[1]
    local now = os.date("*t")
    local today = now.wday - 1

    if LAST_TODAY ~= today then
        LAST_TODAY = today
        SELECTED_DAY = today
    end
    if SELECTED_DAY == nil then SELECTED_DAY = today end

    local nowMin = now.hour * 60 + now.min
    local nowSec = nowMin * 60 + now.sec
    local todayList = SCHEDULE[today] or {}

    local activeIdx = nil
    local nextIdx = nil

    for i, item in ipairs(todayList) do
        local sM = ToMin(item.s)
        local eM = ToMin(item.e)
        if nowMin >= sM and nowMin < eM then
            activeIdx = i
            break
        elseif nowMin < sM and nextIdx == nil then
            nextIdx = i
        end
    end

    SKIN:Bang("!SetOption", "MeterSideDay", "Text", DAYS_EN[SELECTED_DAY] or "")
    SKIN:Bang("!SetOption", "MeterSideDay", "FontColor", t.TextPrimary)

    local heroRatio = 0
    local heroTitle = "FREE TIME"
    local classLabel = SKIN:GetVariable("ClassLabel")
    if not classLabel or classLabel == "" then classLabel = "SCHEDULE" end
    local heroSub = classLabel .. "  //  ALL LESSONS COMPLETED"

    if IS_SYNCING then
        SYNC_TICKS = SYNC_TICKS + 1
        if SYNC_TICKS > 6 then
            IS_SYNCING = false
            SYNC_TICKS = 0
            SafeDoFile(RES_PATH .. "sync_status.lua")
        end
    end

    if IS_SYNCING then
        heroTitle = "SYNCING..."
        heroSub = "EDUPAGE  //  FETCHING TIMETABLE"
        heroRatio = 0.5
    elseif activeIdx then
        local cur = todayList[activeIdx]
        local sSec = ToMin(cur.s) * 60
        local eSec = ToMin(cur.e) * 60
        heroRatio = math.max(0, math.min(1, (nowSec - sSec) / math.max(1, eSec - sSec)))
        local pct = math.floor(heroRatio * 100)
        local remStr = FormatDuration(ToMin(cur.e) - nowMin)

        heroTitle = cur.name
        heroSub = "NOW  //  " .. cur.s .. "-" .. cur.e .. "  //  ROOM " .. cur.room .. "  //  " .. remStr .. " LEFT (" .. pct .. "%)"
    elseif nextIdx then
        local nxt = todayList[nextIdx]
        local waitStr = FormatDuration(ToMin(nxt.s) - nowMin)

        if nextIdx > 1 then
            local prevEndSec = ToMin(todayList[nextIdx - 1].e) * 60
            local nextStartSec = ToMin(nxt.s) * 60
            heroRatio = math.max(0, math.min(1, (nowSec - prevEndSec) / math.max(1, nextStartSec - prevEndSec)))
        end

        heroTitle = nxt.name
        heroSub = "NEXT AT " .. nxt.s .. "  //  ROOM " .. nxt.room .. "  //  IN " .. waitStr
    else
        heroRatio = 1
        if IS_DEMO_SCHEDULE then
            heroSub = "DEMO MODE  //  CLICK EDUPAGE TO CONNECT"
        elseif SYNC_STATUS and SYNC_STATUS.ok == false then
            heroSub = "SYNC ERROR  //  CHECK @RESOURCES/SYNC.LOG"
        end
    end

    local hSize, hY = GetHeroTitleSizing(heroTitle)
    SKIN:Bang("!SetOption", "MeterHeroTitle", "Text", heroTitle)
    SKIN:Bang("!SetOption", "MeterHeroTitle", "FontSize", tostring(hSize))
    SKIN:Bang("!SetOption", "MeterHeroTitle", "Y", tostring(hY))
    SKIN:Bang("!SetOption", "MeterHeroTitle", "FontColor", t.TextPrimary)

    SKIN:Bang("!SetOption", "MeterHeroSub", "Text", heroSub)
    SKIN:Bang("!SetOption", "MeterHeroSub", "FontColor", t.TextPrimary)

    SKIN:Bang("!SetOption", "MeterDivider", "Shape", "Rectangle 0,0,430,2,1 | Fill Color " .. t.ProgressBg .. " | StrokeWidth 0")
    local progW = math.floor(430 * heroRatio)
    SKIN:Bang("!SetOption", "MeterHeroProgress", "Shape", "Rectangle 0,0," .. progW .. ",2,1 | Fill Color " .. t.ProgressFill .. " | StrokeWidth 0")

    -- Day tabs + active underline indicator
    for d = 1, 6 do
        local isSel = (d == SELECTED_DAY)
        local isHov = (HOVER_DAY == d)
        local c = isSel and t.TextPrimary or (isHov and t.TextPrimary or t.TextMuted)
        local bg = isHov and "255,255,255,24" or "0,0,0,1"
        SKIN:Bang("!SetOption", "MeterDay" .. d, "FontColor", c)
        SKIN:Bang("!SetOption", "MeterDayBg" .. d, "Shape", "Rectangle 0,0,33,20,4 | Fill Color " .. bg .. " | StrokeWidth 0")
    end

    if SELECTED_DAY >= 1 and SELECTED_DAY <= 6 then
        local indX = 46 + (SELECTED_DAY - 1) * 35 + 6
        SKIN:Bang("!ShowMeter", "MeterDayIndicator")
        SKIN:Bang("!SetOption", "MeterDayIndicator", "X", tostring(indX))
        SKIN:Bang("!SetOption", "MeterDayIndicator", "Shape", "Rectangle 0,0,21,2,1 | Fill Color " .. t.ProgressFill .. " | StrokeWidth 0")
    else
        SKIN:Bang("!HideMeter", "MeterDayIndicator")
    end

    -- Action Pills: TODAY, THEME, EDUPAGE
    if SELECTED_DAY ~= today then
        SKIN:Bang("!ShowMeterGroup", "BtnToday")
        local todayBg = (HOVER_BTN == "today") and t.PillAccentHover or t.PillAccentBg
        local todayBorder = (HOVER_BTN == "today") and t.TextPrimary or t.PillAccentBorder
        SKIN:Bang("!SetOption", "BtnTodayBg", "Shape", "Rectangle 0,0,62,20,4 | Fill Color " .. todayBg .. " | StrokeWidth 1 | Stroke Color " .. todayBorder)
        SKIN:Bang("!SetOption", "BtnTodayBg", "Shape2", "Path TodayArrow | StrokeWidth 1.5 | Stroke Color " .. t.TextPrimary .. " | Fill Color 0,0,0,0")
        SKIN:Bang("!SetOption", "BtnTodayTxt", "FontColor", t.TextPrimary)
    else
        SKIN:Bang("!HideMeterGroup", "BtnToday")
    end

    local themeBg = (HOVER_BTN == "theme") and t.PillBgHover or t.PillBgDefault
    local themeBorder = (HOVER_BTN == "theme") and t.PillBorderHover or t.PillBorderDefault
    SKIN:Bang("!SetOption", "BtnThemeBg", "Shape", "Rectangle 0,0,62,20,4 | Fill Color " .. themeBg .. " | StrokeWidth 1 | Stroke Color " .. themeBorder)
    SKIN:Bang("!SetOption", "BtnThemeBg", "Shape2", "Ellipse 11,10,3,3 | Fill Color " .. t.ThemeDotFill .. " | StrokeWidth 1 | Stroke Color " .. t.TextPrimary)
    SKIN:Bang("!SetOption", "BtnThemeTxt", "Text", t.name)
    SKIN:Bang("!SetOption", "BtnThemeTxt", "FontColor", t.TextPrimary)

    local eduBg = (HOVER_BTN == "edu") and t.PillBgHover or t.PillBgDefault
    local eduBorder = (HOVER_BTN == "edu") and t.PillBorderHover or t.PillBorderDefault
    local eduDot = GetEduDotColor()
    SKIN:Bang("!SetOption", "BtnEduBg", "Shape", "Rectangle 0,0,72,20,4 | Fill Color " .. eduBg .. " | StrokeWidth 1 | Stroke Color " .. eduBorder)
    SKIN:Bang("!SetOption", "BtnEduBg", "Shape2", "Ellipse 11,10,2.8,2.8 | Fill Color " .. eduDot .. " | StrokeWidth 0")
    SKIN:Bang("!SetOption", "BtnEduTxt", "Text", IS_SYNCING and "SYNCING" or "EDUPAGE")
    SKIN:Bang("!SetOption", "BtnEduTxt", "FontColor", t.TextPrimary)

    -- Lesson cards grid (up to 10 cards)
    local list = SCHEDULE[SELECTED_DAY] or {}
    if #list == 0 then
        SKIN:Bang("!ShowMeterGroup", "EmptyState")
        SKIN:Bang("!SetOption", "EmptyCardBg", "Shape", "Rectangle 0,0,430,82,3 | Fill Color " .. t.CardBgDefault .. " | StrokeWidth 1 | Stroke Color " .. t.CardBorderDefault)
        SKIN:Bang("!SetOption", "EmptyCardTitle", "FontColor", t.TextPrimary)
        SKIN:Bang("!SetOption", "EmptyCardSub", "FontColor", t.TextSecondary)
    else
        SKIN:Bang("!HideMeterGroup", "EmptyState")
    end

    for i = 1, MAX_CARDS do
        local item = list[i]
        if item then
            local isNow = (SELECTED_DAY == today and i == activeIdx)
            local isHov = (HOVER_CARD == i)
            local noteText = NOTES[item.name]

            local bgCol = isNow and t.CardBgActive or (isHov and t.CardBgHover or t.CardBgDefault)
            local borderCol = isNow and t.CardBorderActive or (isHov and t.CardBorderHover or t.CardBorderDefault)
            local mainCol = t.TextPrimary
            local subCol = (isNow or isHov) and t.TextPrimary or t.TextSecondary

            local botText = noteText and ("HW: " .. noteText) or (item.teacher or "")
            local botCol = noteText and t.TextPrimary or subCol

            local row = math.floor((i - 1) / 2)
            local titleBaseY = 158 + row * 92
            local titleSize, titleY = GetCardTitleSizing(item.name, titleBaseY)

            SKIN:Bang("!ShowMeterGroup", "Card" .. i)
            SKIN:Bang("!SetOption", "CardBg" .. i, "Shape", "Rectangle 0,0,210,82,3 | Fill Color " .. bgCol .. " | StrokeWidth 1 | Stroke Color " .. borderCol)
            SKIN:Bang("!SetOption", "CardTopL" .. i, "Text", item.s .. " · " .. item.group)
            SKIN:Bang("!SetOption", "CardTopL" .. i, "FontColor", subCol)
            SKIN:Bang("!SetOption", "CardTopR" .. i, "Text", item.room)
            SKIN:Bang("!SetOption", "CardTopR" .. i, "FontColor", mainCol)
            SKIN:Bang("!SetOption", "CardTitle" .. i, "Text", item.name)
            SKIN:Bang("!SetOption", "CardTitle" .. i, "FontSize", tostring(titleSize))
            SKIN:Bang("!SetOption", "CardTitle" .. i, "Y", tostring(titleY))
            SKIN:Bang("!SetOption", "CardTitle" .. i, "FontColor", mainCol)
            SKIN:Bang("!SetOption", "CardBot" .. i, "Text", botText)
            SKIN:Bang("!SetOption", "CardBot" .. i, "FontColor", botCol)

            if isNow then
                local cardProgW = math.floor(206 * heroRatio)
                SKIN:Bang("!ShowMeter", "CardProg" .. i)
                SKIN:Bang("!SetOption", "CardProg" .. i, "Shape", "Rectangle 0,0," .. cardProgW .. ",2,1 | Fill Color " .. t.ProgressFill .. " | StrokeWidth 0")
            else
                SKIN:Bang("!HideMeter", "CardProg" .. i)
            end
        else
            SKIN:Bang("!HideMeterGroup", "Card" .. i)
            SKIN:Bang("!HideMeter", "CardProg" .. i)
        end
    end

    SKIN:Bang("!UpdateMeter", "*")
    SKIN:Bang("!Redraw")
end

function Update()
    ScheduleUpdate()
end
