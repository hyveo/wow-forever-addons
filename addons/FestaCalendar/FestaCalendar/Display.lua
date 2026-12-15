-- 페스타 캘린더: D-day 한 줄, 툴팁, 축제 시작 알림 — @hyveo

local _, ns = ...
local L, Cal = ns.L, ns.Cal
ns.Themes = ns.Themes or {}

local DEFAULT_POINT = { "TOPRIGHT", "Minimap", "BOTTOMRIGHT", 0, -12 }
local ICON_FALLBACK = "Interface\\AddOns\\FestaCalendar\\icon"

function ns.Print(msg)
	if ns.db and ns.db.muteChat then return end
	print("|cffffd100[Festa Calendar]|r " .. tostring(msg))
end

---------------------------------------------------------------------------
-- 한 줄
---------------------------------------------------------------------------
local line = CreateFrame("Button", "FestaCalendarLine", UIParent)
ns.line = line
line:SetSize(200, 20)
line:SetFrameStrata("LOW")
line:SetClampedToScreen(true)
line:SetMovable(true)
line:RegisterForDrag("LeftButton")
line:RegisterForClicks("RightButtonUp")
line:Hide()

line.icon = line:CreateTexture(nil, "ARTWORK")
line.icon:SetSize(16, 16)
line.icon:SetPoint("RIGHT", line, "RIGHT", 0, 0)
line.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

line.text = line:CreateFontString(nil, "OVERLAY", "GameFontNormal")
line.text:SetPoint("RIGHT", line.icon, "LEFT", -5, 0)
line.text:SetJustifyH("RIGHT")

line.sub = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
line.sub:SetPoint("TOPRIGHT", line, "BOTTOMRIGHT", 0, -1)
line.sub:SetJustifyH("RIGHT")

local function ApplyPoint()
	local p = ns.db.point or DEFAULT_POINT
	local rel = (type(p[2]) == "string" and _G[p[2]]) or UIParent
	line:ClearAllPoints()
	line:SetPoint(p[1] or "CENTER", rel, p[3] or p[1] or "CENTER", p[4] or 0, p[5] or 0)
end

function ns.ResetLinePoint()
	ns.db.point = { unpack(DEFAULT_POINT) }
	ApplyPoint()
end

line:SetScript("OnDragStart", function(self)
	if ns.db.locked or InCombatLockdown() then return end
	self.moving = true
	self:StartMoving()
end)
line:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing()
	self.moving = nil
	-- 끌어 놓은 자리를 화면 기준으로 적어 둔다 (오른쪽 끝을 기준으로 해야 글자가 길어져도 그 자리에 있다)
	local right, top = self:GetRight(), self:GetTop()
	if right and top then
		local scale = self:GetEffectiveScale() / UIParent:GetEffectiveScale()
		ns.db.point = { "TOPRIGHT", "UIParent", "BOTTOMLEFT", right * scale, top * scale }
		ApplyPoint()
	end
end)

function ns.SetLocked(v, quiet)
	ns.db.locked = v and true or false
	if not quiet then ns.Print(ns.db.locked and L.MSG_LOCKED or L.MSG_UNLOCKED) end
	if ns.RefreshOptions then ns.RefreshOptions() end
end

line:SetScript("OnClick", function(_, button)
	if button == "RightButton" then ns.SetLocked(not ns.db.locked) end
end)

---------------------------------------------------------------------------
-- 지금 상태를 한 줄 문구로
---------------------------------------------------------------------------
-- 겨울맞이 축제 기간의 크리스마스·새해 카운트다운 (컴퓨터 날짜 기준)
local function WinterSub()
	local t = date("*t")
	local today = Cal.Stamp(t.year, t.month, t.day, 12, 0)
	local newYearYear = (t.month == 12) and t.year + 1 or t.year
	local toNewYear = Cal.DaysUntil(today, Cal.Stamp(newYearYear, 1, 1, 12, 0))
	if t.month == 1 and t.day == 1 then return L.SUB_NEWYEAR_0 end
	if t.month ~= 12 then return nil end
	local toXmas = Cal.DaysUntil(today, Cal.Stamp(t.year, 12, 25, 12, 0))
	if toXmas > 0 then return L.SUB_WINTER:format(toXmas, toNewYear) end
	if toXmas == 0 then return L.SUB_CHRISTMAS:format(toNewYear) end
	return L.SUB_NEWYEAR:format(toNewYear)
end
ns.WinterSub = WinterSub

-- 돌려주는 값: 문구, 보조 문구, 아이콘, 한 줄에 보여 준 축제
local function Compose(now)
	local active, upcoming = Cal.Split(now)
	local e = active[1]
	if e then
		local sub = (e.theme == "winter") and WinterSub() or nil
		local startedToday = Cal.DaysUntil(e.start, now) == 0
		local left = Cal.DaysUntil(now, e.finish)
		if startedToday then return L.LINE_TODAY:format(Cal.Name(e)), sub, e.icon, e end
		if left <= 0 then return L.LINE_LAST_DAY:format(Cal.Name(e)), sub, e.icon, e end
		return L.LINE_ACTIVE:format(Cal.Name(e), left), sub, e.icon, e
	end
	e = upcoming[1]
	if e then
		local days = Cal.DaysUntil(now, e.start)
		if days <= 0 then return L.LINE_TODAY:format(Cal.Name(e)), nil, e.icon, e end
		if days == 1 then return L.LINE_TOMORROW:format(Cal.Name(e)), nil, e.icon, e end
		return L.LINE_BEFORE:format(Cal.Name(e), days), nil, e.icon, e
	end
	return L.LINE_UNKNOWN, nil, nil, nil
end
ns.Compose = Compose

-- 다른 창(hyveo 애드온 센터)에서 보여 줄 축제 요약. 색 코드가 들어간 글줄 목록을 돌려준다.
function ns.Summary(maxUpcoming)
	local now = Cal.Now()
	local text, sub = Compose(now)
	local out = { "|cffffd100" .. text .. "|r" }
	if sub then out[#out + 1] = "|cffb3e6b3" .. sub .. "|r" end
	local active, upcoming = Cal.Split(now)
	for i = 2, #active do
		local e = active[i]
		local left = Cal.DaysUntil(now, e.finish)
		out[#out + 1] = Cal.Name(e) .. "  |cffaaaaaa~" .. date("%m/%d", e.finish) .. " · "
			.. ((left <= 0) and L.TIP_TODAY or L.TIP_LEFT:format(left)) .. "|r"
	end
	local from = (#active == 0) and 2 or 1   -- 진행 중인 축제가 없으면 첫 줄이 이미 다음 축제다
	local shown = 0
	for i = from, #upcoming do
		if shown >= (maxUpcoming or 3) then break end
		local e = upcoming[i]
		local days = Cal.DaysUntil(now, e.start)
		if shown == 0 then out[#out + 1] = "|cff99ccff" .. L.TIP_UPCOMING .. "|r" end
		out[#out + 1] = Cal.Name(e) .. "  |cffaaaaaa" .. date("%m/%d", e.start) .. " · "
			.. ((days <= 0) and L.TIP_TODAY or L.TIP_DDAY:format(days)) .. "|r"
		shown = shown + 1
	end
	return out
end

---------------------------------------------------------------------------
-- 축제 시작 알림: 시작한 날 처음 접속했을 때 한 번 (계정 기준)
---------------------------------------------------------------------------
local function MaybeAlert(now)
	if not ns.db.alert or ns.db.muteChat then return end
	local active = Cal.Split(now)
	for _, e in ipairs(active) do
		if Cal.DaysUntil(e.start, now) == 0 then
			local mark = date("%Y-%m-%d", e.start) .. ":" .. tostring(e.eventID or e.nameKey or e.title)
			if ns.db.lastAlert ~= mark then
				ns.db.lastAlert = mark
				local until_ = date("%m/%d", e.finish)
				ns.Print(L.ALERT_START:format("|cffffffff" .. Cal.Name(e) .. "|r", until_))
			end
			return
		end
	end
end

---------------------------------------------------------------------------
-- 테마(꾸미기) 켜고 끄기
---------------------------------------------------------------------------
local enabledThemes = {}

local function UpdateThemes(now)
	local want = {}
	local active = Cal.Split(now)
	for _, e in ipairs(active) do
		if e.theme and ns.Themes[e.theme] then want[e.theme] = true end
	end
	local ctx = { anchor = line, db = ns.db }
	for name, theme in pairs(ns.Themes) do
		if want[name] then
			if not enabledThemes[name] then
				enabledThemes[name] = true
				theme.Enable(ctx)
			else
				theme.Refresh(ctx)
			end
		elseif enabledThemes[name] then
			enabledThemes[name] = nil
			theme.Disable()
		end
	end
end

function ns.SetCombat(inCombat)
	for name in pairs(enabledThemes) do ns.Themes[name].SetCombat(inCombat) end
end

function ns.ThemeEnabled(name) return enabledThemes[name] and true or false end

---------------------------------------------------------------------------
-- 화면 다시 그리기 (1분마다, 설정이 바뀔 때, 달력을 읽었을 때)
---------------------------------------------------------------------------
function ns.Refresh()
	if not ns.db then return end
	local now = Cal.Now()
	local text, sub, icon = Compose(now)
	line.text:SetText(text)
	line.sub:SetText(sub or "")
	line.sub:SetShown(sub ~= nil)
	line.icon:SetTexture(icon or ICON_FALLBACK)
	line:SetWidth(math.max(60, (line.text:GetStringWidth() or 100) + 22))
	line:SetShown(ns.db.shown)
	if not line.moving then ApplyPoint() end
	MaybeAlert(now)
	UpdateThemes(now)
	if ns.RefreshOptions then ns.RefreshOptions() end
end

---------------------------------------------------------------------------
-- 툴팁: 지금 진행 중인 축제와 다가오는 축제
---------------------------------------------------------------------------
line:SetScript("OnEnter", function(self)
	local now = Cal.Now()
	local active, upcoming = Cal.Split(now)
	GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
	GameTooltip:AddLine(L.TITLE, 1, 0.82, 0)
	if #active > 0 then
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L.TIP_NOW, 0.6, 0.8, 1)
		for _, e in ipairs(active) do
			local left = Cal.DaysUntil(now, e.finish)
			local right = (left <= 0) and L.TIP_TODAY or L.TIP_LEFT:format(left)
			GameTooltip:AddDoubleLine(Cal.Name(e), "~" .. date("%m/%d", e.finish) .. "  " .. right, 1, 1, 1, 0.8, 0.8, 0.8)
			if e.theme == "winter" then
				local sub = WinterSub()
				if sub then GameTooltip:AddLine("  " .. sub, 0.7, 0.9, 0.7) end
			end
		end
	end
	if #upcoming > 0 then
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L.TIP_UPCOMING, 0.6, 0.8, 1)
		for i = 1, math.min(4, #upcoming) do
			local e = upcoming[i]
			local days = Cal.DaysUntil(now, e.start)
			local right = (days <= 0) and L.TIP_TODAY or L.TIP_DDAY:format(days)
			GameTooltip:AddDoubleLine(Cal.Name(e), date("%m/%d", e.start) .. "  " .. right, 1, 1, 1, 0.8, 0.8, 0.8)
		end
	end
	if #active == 0 and #upcoming == 0 then
		GameTooltip:AddLine(L.LINE_UNKNOWN, 0.8, 0.8, 0.8)
	end
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine(ns.db.locked and L.TIP_LOCKED or L.TIP_HINT, 0.5, 0.5, 0.5, true)
	GameTooltip:Show()
end)
line:SetScript("OnLeave", function() GameTooltip:Hide() end)
