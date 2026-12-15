-- 페스타 캘린더: 설정 창, 미니맵 버튼, /fs 명령 — @hyveo

local _, ns = ...
local L = ns.L

local SNOW_ORDER = { "off", "little", "normal" }
local SNOW_LABEL = { off = "SNOW_OFF", little = "SNOW_LITTLE", normal = "SNOW_NORMAL" }

---------------------------------------------------------------------------
-- 설정 창
---------------------------------------------------------------------------
local win = CreateFrame("Frame", "FestaCalendarOptions", UIParent, "BackdropTemplate")
win:SetSize(320, 400)
win:SetPoint("CENTER", 0, 40)
win:SetFrameStrata("DIALOG")
win:SetClampedToScreen(true)
win:SetMovable(true)
win:EnableMouse(true)
win:RegisterForDrag("LeftButton")
win:SetScript("OnDragStart", win.StartMoving)
win:SetScript("OnDragStop", win.StopMovingOrSizing)
if win.SetBackdrop then
	win:SetBackdrop({
		bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		edgeSize = 16, tile = true, tileSize = 16,
		insets = { top = 4, bottom = 4, left = 4, right = 4 },
	})
	win:SetBackdropColor(0.05, 0.05, 0.08, 0.96)
end
win:Hide()
tinsert(UISpecialFrames, "FestaCalendarOptions") -- Esc로 닫기

win.icon = win:CreateTexture(nil, "ARTWORK")
win.icon:SetSize(22, 22)
win.icon:SetPoint("TOPLEFT", 14, -12)
win.icon:SetTexture("Interface\\AddOns\\FestaCalendar\\icon")

win.title = win:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
win.title:SetPoint("LEFT", win.icon, "RIGHT", 8, 0)

win.close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
win.close:SetPoint("TOPRIGHT", -2, -2)

local rows, y = {}, -46

-- 체크 상자 한 줄. key = 저장 변수 이름, labelKey = 문구, after = 바꾼 뒤 할 일
local function Check(key, labelKey, after, invert)
	local cb = CreateFrame("CheckButton", nil, win, "UICheckButtonTemplate")
	cb:SetSize(24, 24)
	cb:SetPoint("TOPLEFT", 14, y)
	cb.label = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	cb.label:SetPoint("LEFT", cb, "RIGHT", 4, 0)
	cb.label:SetPoint("RIGHT", win, "RIGHT", -14, 0)
	cb.label:SetJustifyH("LEFT")
	cb.label:SetWordWrap(true)
	cb:SetScript("OnClick", function(self)
		local v = self:GetChecked() and true or false
		if invert then v = not v end
		ns.db[key] = v
		if after then after(v) end
		ns.Refresh()
	end)
	cb.key, cb.labelKey, cb.invert = key, labelKey, invert
	rows[#rows + 1] = cb
	y = y - 30
	return cb
end

-- 눌러서 값을 돌려 가며 고르는 버튼 한 줄
local function Cycle(labelKey, getText, onClick)
	local label = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	label:SetPoint("TOPLEFT", 20, y - 5)
	local btn = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	btn:SetSize(150, 22)
	btn:SetPoint("TOPRIGHT", -16, y - 1)
	btn:SetScript("OnClick", function() onClick(); ns.Refresh() end)
	btn.title, btn.labelKey, btn.getText = label, labelKey, getText
	rows[#rows + 1] = btn
	y = y - 30
	return btn
end

Check("shown", "OPT_SHOW")
Check("locked", "OPT_LOCK")
Check("alert", "OPT_ALERT")
Check("muteChat", "OPT_MUTE")
Check("props", "OPT_PROPS")

Cycle("OPT_SNOW", function() return L[SNOW_LABEL[ns.db.snow] or "SNOW_LITTLE"] end, function()
	local i = 1
	for n, v in ipairs(SNOW_ORDER) do if v == ns.db.snow then i = n end end
	ns.db.snow = SNOW_ORDER[i % #SNOW_ORDER + 1]
end)

win.snowNote = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
win.snowNote:SetPoint("TOPLEFT", 20, y)
win.snowNote:SetPoint("RIGHT", win, "RIGHT", -16, 0)
win.snowNote:SetJustifyH("LEFT")
win.snowNote:SetWordWrap(true)
y = y - 30

Check("fireworks", "OPT_FIREWORKS")
Check("minimapHide", "OPT_MINIMAP", function() ns.UpdateMinimapButton() end, true)

Cycle("OPT_LANG", function()
	local code = ns.db.language or "auto"
	if code == "auto" then return L.LANG_AUTO end
	return ns.LANG_NAMES[code] or code
end, function()
	local i = 1
	for n, v in ipairs(ns.LANG_ORDER) do if v == (ns.db.language or "auto") then i = n end end
	ns.db.language = ns.LANG_ORDER[i % #ns.LANG_ORDER + 1]
	ns.ApplyLanguage()
end)

win:SetHeight(-y + 16)

function ns.RefreshOptions()
	if not ns.db or not win:IsShown() then return end
	win.title:SetText(L.TITLE)
	win.snowNote:SetText(L.OPT_SNOW_NOTE)
	for _, row in ipairs(rows) do
		if row.key then
			local v = ns.db[row.key] and true or false
			if row.invert then v = not v end
			row:SetChecked(v)
			row.label:SetText(L[row.labelKey])
		else
			row.title:SetText(L[row.labelKey])
			row:SetText(row.getText())
		end
	end
end

function ns.ToggleOptions()
	if win:IsShown() then
		win:Hide()
	else
		win:Show()
		ns.RefreshOptions()
	end
end

---------------------------------------------------------------------------
-- 미니맵 버튼: 왼쪽 클릭 = 설정, 오른쪽 클릭 = 한 줄 잠금, 드래그 = 위치
---------------------------------------------------------------------------
local mm = CreateFrame("Button", "FestaCalendarMinimapButton", Minimap)
mm:SetSize(32, 32)
mm:SetFrameStrata("MEDIUM")
mm:SetFrameLevel(8)
mm:RegisterForClicks("LeftButtonUp", "RightButtonUp")
mm:RegisterForDrag("LeftButton")
mm:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
mm.bg = mm:CreateTexture(nil, "BACKGROUND")
mm.bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
mm.bg:SetSize(20, 20)
mm.bg:SetPoint("CENTER", 0, 0)
mm.icon = mm:CreateTexture(nil, "ARTWORK")
mm.icon:SetTexture("Interface\\AddOns\\FestaCalendar\\icon")
mm.icon:SetSize(18, 18)
mm.icon:SetPoint("CENTER", 0, 0)
mm.border = mm:CreateTexture(nil, "OVERLAY")
mm.border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
mm.border:SetSize(52, 52)
mm.border:SetPoint("TOPLEFT", 0, 0)
mm:Hide()

function ns.UpdateMinimapButton()
	if not ns.db then return end
	mm:SetShown(not ns.db.minimapHide)
	local a = math.rad(ns.db.minimapAngle or 220)
	local r = (Minimap:GetWidth() or 140) / 2 + 5
	mm:ClearAllPoints()
	mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

mm:SetScript("OnDragStart", function(self)
	self:SetScript("OnUpdate", function()
		local mx, my = Minimap:GetCenter()
		local cx, cy = GetCursorPosition()
		local s = Minimap:GetEffectiveScale()
		ns.db.minimapAngle = math.deg(math.atan2(cy / s - my, cx / s - mx))
		ns.UpdateMinimapButton()
	end)
end)
mm:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
mm:SetScript("OnClick", function(_, button)
	if button == "RightButton" then ns.SetLocked(not ns.db.locked) else ns.ToggleOptions() end
end)
mm:SetScript("OnEnter", function(self)
	GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	GameTooltip:AddLine(L.TITLE, 1, 0.82, 0)
	local text = ns.Compose(ns.Cal.Now())
	if text then GameTooltip:AddLine(text, 1, 1, 1) end
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine(L.MM_LEFT, 0.7, 0.7, 0.7)
	GameTooltip:AddLine(L.MM_RIGHT, 0.7, 0.7, 0.7)
	GameTooltip:AddLine(L.MM_DRAG, 0.7, 0.7, 0.7)
	GameTooltip:Show()
end)
mm:SetScript("OnLeave", function() GameTooltip:Hide() end)

---------------------------------------------------------------------------
-- /fs 명령
---------------------------------------------------------------------------
SLASH_FESTACALENDAR1 = "/fs"
SLASH_FESTACALENDAR2 = "/festa"
SLASH_FESTACALENDAR3 = "/festacalendar"
SlashCmdList.FESTACALENDAR = function(msg)
	msg = (msg or ""):lower():match("^%s*(.-)%s*$")
	if msg == "" then
		ns.ToggleOptions()
	elseif msg == "lock" or msg == "잠금" then
		ns.SetLocked(not ns.db.locked)
	elseif msg == "reset" or msg == "초기화" then
		ns.ResetLinePoint()
		ns.Print(L.MSG_RESET)
	elseif msg == "minimap" or msg == "미니맵" then
		ns.db.minimapHide = not ns.db.minimapHide
		ns.UpdateMinimapButton()
		ns.RefreshOptions()
		ns.Print(ns.db.minimapHide and L.MSG_MM_OFF or L.MSG_MM_ON)
	elseif msg == "errors" or msg == "error" or msg == "오류" then
		ns.ShowErrorLog()
	elseif msg == "info" or msg == "정보" then
		-- 문제를 살필 때 쓰는 정보: 축제 날짜를 어디서 가져왔는지, 무엇을 읽었는지 (조용히 설정과 상관없이 보여 준다)
		local Cal = ns.Cal
		local p = "|cffffd100[Festa Calendar]|r "
		local raw = "?"
		if C_Calendar and C_Calendar.GetNumDayEvents then
			local t = Cal.Now and date("*t", Cal.Now()) or date("*t")
			local ok, n = pcall(C_Calendar.GetNumDayEvents, 0, t.day)
			raw = ok and tostring(n) or "error"
		end
		print(p .. "source: " .. tostring(Cal.source) .. "  |  events: " .. #Cal.events .. "  |  calendar today: " .. raw)
		for i, e in ipairs(Cal.events) do
			if i > 8 then break end
			print(("  %d. %s  [id %s, %s]  %s ~ %s"):format(i, tostring(Cal.Name(e)), tostring(e.eventID or "-"), tostring(e.theme or "no theme"),
				date("%Y-%m-%d %H:%M", e.start), date("%Y-%m-%d %H:%M", e.finish)))
		end
	elseif msg == "test" then
		-- 새해 불꽃 미리 보기 (겨울맞이 축제 기간에만)
		if ns.ThemeEnabled("winter") then ns.Themes.winter.Fireworks() end
	else
		print("|cffffd100[Festa Calendar]|r " .. L.MSG_HELP)
	end
end
