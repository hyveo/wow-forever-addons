-- 페스타 캘린더: 축제 날짜 — @hyveo
-- 축제 날짜는 게임 달력 → 지난번에 저장해 둔 값 → 애드온 안 날짜표 순서로 정한다.
-- 시각은 모두 "서버 시각을 time()으로 바꾼 값"으로 다룬다. 같은 방식으로 바꾼 값끼리만 비교하므로 시간대는 상관없다.

local _, ns = ...

local Cal = { events = {}, source = "none" }
ns.Cal = Cal

local MONTHS_AHEAD = 4   -- 이번 달부터 몇 달을 훑을지
local READ_TIMEOUT = 10  -- 달력 응답을 기다리는 시간(초)

-- 축제 번호 → 꾸미기 테마. 141 = 리테일의 겨울맞이 축제 번호.
-- 와우 포에버에서 번호가 다르면 이름으로 가려낸다 (아래 ThemeFor).
local THEME_BY_ID = { [141] = "winter" }

-- 달력을 못 읽고 저장값도 없을 때 쓰는 날짜표 (서버 시각, 서버가 최종 결정)
local BUILTIN = {
	{ key = "winter",    nameKey = "FEST_WINTER",    theme = "winter",
	  start = { 2026, 12, 15, 6, 0 }, finish = { 2027, 1, 2, 6, 0 } },
	{ key = "fireworks", nameKey = "FEST_FIREWORKS",
	  start = { 2027, 7, 4, 6, 0 },   finish = { 2027, 7, 5, 0, 0 } },
}

local function Stamp(y, m, d, h, min)
	return time({ year = y, month = m, day = d, hour = h or 0, min = min or 0, sec = 0 })
end
Cal.Stamp = Stamp

local function FromCalendarTime(t)
	if type(t) ~= "table" or not t.year or not t.month or not t.monthDay then return nil end
	return Stamp(t.year, t.month, t.monthDay, t.hour, t.minute)
end

-- 지금의 서버 시각
function Cal.Now()
	if C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime then
		local ok, t = pcall(C_DateAndTime.GetCurrentCalendarTime)
		local s = ok and FromCalendarTime(t)
		if s then return s end
	end
	return time()
end

-- 날짜만 본 차이 (오늘 → 그날까지 며칠). 같은 날이면 0.
function Cal.DaysUntil(now, target)
	local a, b = date("*t", now), date("*t", target)
	local da = Stamp(a.year, a.month, a.day, 12, 0)
	local db = Stamp(b.year, b.month, b.day, 12, 0)
	return math.floor((db - da) / 86400 + 0.5)
end

local function ThemeFor(eventID, title)
	if eventID and THEME_BY_ID[eventID] then return THEME_BY_ID[eventID] end
	if type(title) == "string" then
		local low = title:lower()
		for name in pairs(ns.WINTER_TITLES) do
			if low:find(name, 1, true) then return "winter" end
		end
	end
end

local function SortAndKeep(list, now)
	local out = {}
	for _, e in ipairs(list) do
		if e.start and e.finish and e.finish > now then out[#out + 1] = e end
	end
	table.sort(out, function(a, b)
		if a.start ~= b.start then return a.start < b.start end
		return tostring(a.key) < tostring(b.key)
	end)
	return out
end

local function Builtin(now)
	local list = {}
	for _, b in ipairs(BUILTIN) do
		list[#list + 1] = {
			key = b.key, title = ns.L[b.nameKey], nameKey = b.nameKey, theme = b.theme,
			start = Stamp(unpack(b.start)), finish = Stamp(unpack(b.finish)),
		}
	end
	return SortAndKeep(list, now)
end

-- 게임 달력에서 축제를 읽는다. 읽은 게 있으면 true.
local function Scan()
	if not (C_Calendar and C_Calendar.GetNumDayEvents and C_Calendar.GetDayEvent and C_Calendar.GetMonthInfo) then return false end
	-- 달력 창을 보고 있으면 건드리지 않는다 (보고 있는 달이 바뀌면 안 되므로)
	if CalendarFrame and CalendarFrame:IsShown() then return false end
	local now = Cal.Now()
	local today = date("*t", now)
	-- 달력이 다른 달을 가리키고 있을 때만 이번 달로 맞춘다 (맞출 때마다 달력 신호가 다시 오므로)
	local okCur, cur = pcall(C_Calendar.GetMonthInfo, 0)
	if C_Calendar.SetAbsMonth and okCur and type(cur) == "table" and (cur.month ~= today.month or cur.year ~= today.year) then
		pcall(C_Calendar.SetAbsMonth, today.month, today.year)
	end

	local found = {}
	for offset = 0, MONTHS_AHEAD - 1 do
		local okInfo, info = pcall(C_Calendar.GetMonthInfo, offset)
		local days = okInfo and type(info) == "table" and info.numDays or 31
		for day = 1, days do
			local okNum, num = pcall(C_Calendar.GetNumDayEvents, offset, day)
			for i = 1, (okNum and tonumber(num)) or 0 do
				local okEv, ev = pcall(C_Calendar.GetDayEvent, offset, day, i)
				if okEv and type(ev) == "table" and ev.calendarType == "HOLIDAY" and ev.title then
					local start, finish = FromCalendarTime(ev.startTime), FromCalendarTime(ev.endTime)
					if start and finish and finish > start then
						local key = tostring(ev.eventID or ev.title) .. ":" .. start
						if not found[key] then
							found[key] = {
								key = key, eventID = ev.eventID, title = ev.title,
								start = start, finish = finish,
								theme = ThemeFor(ev.eventID, ev.title), icon = ev.iconTexture,
							}
						end
					end
				end
			end
		end
	end

	local list = {}
	for _, e in pairs(found) do list[#list + 1] = e end
	if #list == 0 then return false end
	Cal.events = SortAndKeep(list, now)
	Cal.source = "calendar"
	if ns.db then ns.db.cache = { at = now, events = Cal.events } end
	return true
end

-- 저장값이나 날짜표로 목록을 채운다 (달력을 아직 못 읽었을 때)
function Cal.LoadFallback()
	local now = Cal.Now()
	local cache = ns.db and ns.db.cache
	if type(cache) == "table" and type(cache.events) == "table" then
		local list = SortAndKeep(cache.events, now)
		if #list > 0 then
			Cal.events, Cal.source = list, "cache"
			return
		end
	end
	Cal.events, Cal.source = Builtin(now), "builtin"
end

-- 지금 진행 중인 축제(먼저 끝나는 순)와 다가오는 축제(시작 순)
function Cal.Split(now)
	now = now or Cal.Now()
	local active, upcoming = {}, {}
	for _, e in ipairs(Cal.events) do
		if e.finish > now then
			if e.start <= now then active[#active + 1] = e else upcoming[#upcoming + 1] = e end
		end
	end
	table.sort(active, function(a, b) return a.finish < b.finish end)
	return active, upcoming
end

function Cal.Name(e)
	return e.title or (e.nameKey and ns.L[e.nameKey]) or "?"
end

---------------------------------------------------------------------------
-- 달력 읽기 흐름: 달력을 열어 달라고 하고, 목록이 채워졌다는 신호를 기다린다
---------------------------------------------------------------------------
local reader = CreateFrame("Frame")
local waiting, lastScan = false, -10

local function Finish()
	waiting = false
	if ns.OnCalendarChanged then ns.OnCalendarChanged() end
end

local function TryScan()
	-- 방금 읽는 데 성공했으면 건너뛴다 (같은 신호가 여러 번 온다). 못 읽었을 때는 다음 신호에서 다시 본다.
	if GetTime() - lastScan < 2 then return end
	if Scan() then
		lastScan = GetTime()
		Finish()
	end
end

function Cal.Read()
	if InCombatLockdown() then
		reader:RegisterEvent("PLAYER_REGEN_ENABLED") -- 전투가 끝난 뒤에 읽는다
		return
	end
	if not (C_Calendar and C_Calendar.OpenCalendar) then return end
	waiting = true
	pcall(C_Calendar.OpenCalendar)
	C_Timer.After(1, TryScan) -- 이미 채워져 있으면 신호가 다시 오지 않으므로 한 번 직접 본다
	C_Timer.After(READ_TIMEOUT, function()
		if waiting then waiting = false end -- 못 읽음: 저장값·날짜표를 그대로 쓴다
	end)
end

reader:RegisterEvent("CALENDAR_UPDATE_EVENT_LIST")
reader:SetScript("OnEvent", function(self, event)
	if event == "PLAYER_REGEN_ENABLED" then
		self:UnregisterEvent("PLAYER_REGEN_ENABLED")
		Cal.Read()
	elseif not InCombatLockdown() then
		TryScan()
	end
end)
