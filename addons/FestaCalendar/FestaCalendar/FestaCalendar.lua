-- 페스타 캘린더 (Festa Calendar) — @hyveo
-- 와우 포에버 게임 달력의 축제를 읽어 다음 축제까지 D-day를 보여 주고, 축제 기간에는 화면을 살짝 꾸민다.
-- 전투와 상관없는 화면 꾸미기만 하고, 액션바·유닛 프레임 같은 보호된 것은 건드리지 않는다.

local ADDON_NAME, ns = ...

local DEFAULTS = {
	version = 1,
	shown = true, locked = true,
	alert = true, muteChat = false,
	props = true, snow = "little", -- "off" | "little" | "normal"
	fireworks = true,
	minimapHide = false, minimapAngle = 220,
	language = "auto",
}

-- 언어: 설정에서 고른 언어 → hyveo 애드온 센터에서 고른 언어 → 게임 언어
function ns.ApplyLanguage()
	local choice = ns.db and ns.db.language
	if not choice or choice == "auto" then
		choice = HyveoCenter_GetLanguage and HyveoCenter_GetLanguage() or nil
	end
	ns.ApplyLocale(choice)
	-- 날짜표에서 온 축제 이름은 언어를 따라가야 한다
	for _, e in ipairs(ns.Cal.events) do
		if e.nameKey then e.title = ns.L[e.nameKey] end
	end
end

-- 달력을 새로 읽었을 때
function ns.OnCalendarChanged()
	ns.Refresh()
end

-- 다른 애드온(hyveo 애드온 센터)이 부르는 함수
FestaCalendar = {
	ToggleOptions = function() ns.ToggleOptions() end,
	IsLineShown   = function() return ns.db and ns.db.shown and true or false end,
	SetLineShown  = function(v) if ns.db then ns.db.shown = v and true or false; ns.Refresh() end end,
	ArePropsOn    = function() return ns.db and ns.db.props and true or false end,
	SetProps      = function(v) if ns.db then ns.db.props = v and true or false; ns.Refresh() end end,
	GetSummary    = function(n) if ns.db then return ns.Summary(n) end end,
}

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 ~= ADDON_NAME then return end
		if type(FestaCalendarDB) ~= "table" then FestaCalendarDB = {} end
		for k, v in pairs(DEFAULTS) do
			if FestaCalendarDB[k] == nil then FestaCalendarDB[k] = v end
		end
		ns.db = FestaCalendarDB

	elseif event == "PLAYER_LOGIN" then
		if not ns.db then return end
		ns.ApplyLanguage()
		ns.Cal.LoadFallback()
		ns.ApplyLanguage() -- 날짜표에서 온 이름에 언어 적용
		ns.UpdateMinimapButton()
		ns.Refresh()
		ns.Cal.Read()
		C_Timer.NewTicker(60, function() ns.Refresh() end)
		self:RegisterEvent("PLAYER_REGEN_DISABLED")
		self:RegisterEvent("PLAYER_REGEN_ENABLED")
		self:RegisterEvent("PLAYER_UPDATE_RESTING")
		self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
		self:RegisterEvent("PLAYER_ENTERING_WORLD")

	elseif event == "PLAYER_REGEN_DISABLED" then
		ns.SetCombat(true)
	elseif event == "PLAYER_REGEN_ENABLED" then
		ns.SetCombat(false)
	else
		-- 휴식 상태나 지역이 바뀜: 눈을 보일지 다시 판단
		ns.Refresh()
	end
end)
