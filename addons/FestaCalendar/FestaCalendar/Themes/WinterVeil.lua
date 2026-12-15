-- 페스타 캘린더: 겨울맞이 축제 꾸미기 — @hyveo
-- 위쪽 조명 줄, 한 줄 옆 트리, 눈, 새해 불꽃. 전부 2D 화면 위 그림이고 클릭을 막지 않는다.
-- 움직이는 것(눈·불꽃)은 OnUpdate 하나로 돌리고, 보이는 것이 없으면 OnUpdate를 해제한다.
-- 전구·트리 반짝임은 AnimationGroup으로 해서 OnUpdate를 쓰지 않는다.

local _, ns = ...
ns.Themes = ns.Themes or {}

local DOT  = "Interface\\AddOns\\FestaCalendar\\Media\\dot"
local TREE = "Interface\\AddOns\\FestaCalendar\\Media\\tree"

local SNOW_COUNT   = { off = 0, little = 25, normal = 50 }
local SNOW_MAX     = 50
local SNOW_AREA    = 0.35  -- 화면 위쪽 이만큼에만 눈이 보인다
local SNOW_FADE_IN = 2     -- 전투가 끝난 뒤 다시 나타나는 데 걸리는 시간(초)
local COMBAT_ALPHA = 0.35  -- 전투 중 조명·트리의 투명도
local BULB_COLORS  = { { 1, 0.30, 0.25 }, { 1, 0.80, 0.25 }, { 0.35, 0.90, 0.45 }, { 0.40, 0.65, 1 } }

local db, anchor
local enabled, inCombat = false, false
local root, lights, tree, snow, sky
local blinkers = {}   -- 반짝이는 것들의 AnimationGroup
local flakes, sparks = {}, {}
local snowAlpha, snowWanted, snowActive = 0, false, 0
local fireworksUntil = 0
local driver = CreateFrame("Frame")
local UpdateDriver -- 아래에서 정의

local function Passive(f, strata)
	f:SetFrameStrata(strata or "BACKGROUND")
	f:EnableMouse(false)
	if f.SetMouseClickEnabled then f:SetMouseClickEnabled(false) end
	return f
end

-- 천천히 밝아졌다 어두워지는 반짝임. delay로 시작 때를 엇갈리게 한다.
local function AddBlink(region, low, high, duration, delay)
	local group = region:CreateAnimationGroup()
	group:SetLooping("BOUNCE")
	local a = group:CreateAnimation("Alpha")
	a:SetFromAlpha(high)
	a:SetToAlpha(low)
	a:SetDuration(duration)
	a:SetStartDelay(delay or 0)
	a:SetSmoothing("IN_OUT")
	blinkers[#blinkers + 1] = group
	return group
end

local function SetBlinking(on)
	for _, g in ipairs(blinkers) do
		if on then
			if not g:IsPlaying() then g:Play() end
		else
			g:Stop()
		end
	end
end

---------------------------------------------------------------------------
-- 위쪽 조명 줄
---------------------------------------------------------------------------
local function BuildLights()
	lights = Passive(CreateFrame("Frame", nil, root))
	lights:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
	lights:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", 0, 0)
	lights:SetHeight(40)

	local width = UIParent:GetWidth() or 1280
	local usable = width - 280          -- 오른쪽 미니맵 쪽은 비운다
	local span, perSpan = 150, 5        -- 고리 사이 간격, 그 사이 전구 수
	local spans = math.max(1, math.floor(usable / span))
	local prevX, prevY
	local n = 0
	for s = 0, spans - 1 do
		for i = 0, perSpan do
			if not (s > 0 and i == 0) then -- 이어지는 고리 자리는 한 번만
				local frac = i / perSpan
				local x = 12 + (s + frac) * span
				local y = -4 - math.sin(frac * math.pi) * 14 -- 가운데가 아래로 늘어진다
				if prevX and lights.CreateLine then
					local wire = lights:CreateLine(nil, "BACKGROUND")
					wire:SetColorTexture(0.10, 0.10, 0.10, 0.75)
					wire:SetThickness(1.5)
					wire:SetStartPoint("TOPLEFT", lights, prevX, prevY)
					wire:SetEndPoint("TOPLEFT", lights, x, y)
				end
				prevX, prevY = x, y
				n = n + 1
				local c = BULB_COLORS[(n - 1) % #BULB_COLORS + 1]
				local glow = lights:CreateTexture(nil, "ARTWORK")
				glow:SetTexture(DOT)
				glow:SetBlendMode("ADD")
				glow:SetSize(22, 22)
				glow:SetPoint("CENTER", lights, "TOPLEFT", x, y - 5)
				glow:SetVertexColor(c[1], c[2], c[3], 0.9)
				local core = lights:CreateTexture(nil, "OVERLAY")
				core:SetTexture(DOT)
				core:SetSize(9, 9)
				core:SetPoint("CENTER", glow, "CENTER", 0, 0)
				core:SetVertexColor(math.min(1, c[1] + 0.3), math.min(1, c[2] + 0.3), math.min(1, c[3] + 0.3), 1)
				-- 전구마다 반짝이는 때를 엇갈리게
				AddBlink(glow, 0.25, 0.95, 1.1 + (n % 3) * 0.35, (n * 0.37) % 1.6)
			end
		end
	end
end

---------------------------------------------------------------------------
-- 한 줄 옆 트리
---------------------------------------------------------------------------
local function BuildTree()
	tree = Passive(CreateFrame("Frame", nil, root), "LOW")
	tree:SetSize(34, 34)
	tree.art = tree:CreateTexture(nil, "ARTWORK")
	tree.art:SetTexture(TREE)
	tree.art:SetAllPoints()

	local star = tree:CreateTexture(nil, "OVERLAY")
	star:SetTexture(DOT)
	star:SetBlendMode("ADD")
	star:SetSize(14, 14)
	star:SetPoint("CENTER", tree, "TOP", 0, -4)
	star:SetVertexColor(1, 0.85, 0.3, 1)
	AddBlink(star, 0.45, 1, 0.9, 0)

	local spots = { { -5, -13, 1 }, { 5, -17, 4 }, { -7, -22, 2 }, { 2, -24, 3 }, { 8, -26, 1 } }
	for i, s in ipairs(spots) do
		local c = BULB_COLORS[s[3]]
		local ball = tree:CreateTexture(nil, "OVERLAY")
		ball:SetTexture(DOT)
		ball:SetSize(7, 7)
		ball:SetPoint("CENTER", tree, "TOP", s[1], s[2])
		ball:SetVertexColor(c[1], c[2], c[3], 1)
		AddBlink(ball, 0.35, 1, 1.2 + (i % 2) * 0.4, i * 0.45)
	end
end

local function PlaceTree()
	if not tree or not anchor then return end
	tree:ClearAllPoints()
	tree:SetPoint("RIGHT", anchor, "LEFT", -4, 0)
end

---------------------------------------------------------------------------
-- 눈
---------------------------------------------------------------------------
local function ResetFlake(f, anywhere)
	local w, h = snow:GetWidth() or 1280, snow:GetHeight() or 300
	f.x = math.random() * w
	f.y = anywhere and (math.random() * h) or (-4)
	f.speed = 14 + math.random() * 20
	f.drift = (math.random() - 0.5) * 14
	f.sway = math.random() * 6.28
	local size = 3 + math.random() * 4
	f.tex:SetSize(size, size)
	f.base = 0.25 + math.random() * 0.35
end

local function BuildSnow()
	snow = Passive(CreateFrame("Frame", nil, root))
	snow:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
	snow:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", 0, 0)
	snow:SetHeight((UIParent:GetHeight() or 768) * SNOW_AREA)
	snow:SetAlpha(0)
	snow:Hide()
	for i = 1, SNOW_MAX do
		local f = { tex = snow:CreateTexture(nil, "ARTWORK") }
		f.tex:SetTexture(DOT)
		f.tex:Hide()
		flakes[i] = f
	end
end

-- 눈을 보여도 되는 때인지: 설정이 켜져 있고, 휴식 상태(도시·여관)이고, 인스턴스가 아니고, 전투 중이 아닐 때
local function SnowAllowed()
	if not enabled or not db or inCombat then return false end
	if (SNOW_COUNT[db.snow] or 0) == 0 then return false end
	if not IsResting() then return false end
	local inInstance = IsInInstance()
	if inInstance then return false end
	return true
end

local function UpdateSnow(elapsed)
	if snowWanted and snowAlpha < 1 then
		snowAlpha = math.min(1, snowAlpha + elapsed / SNOW_FADE_IN)
		snow:SetAlpha(snowAlpha)
	end
	local h = snow:GetHeight() or 300
	for i = 1, snowActive do
		local f = flakes[i]
		f.sway = f.sway + elapsed
		f.y = f.y + f.speed * elapsed
		f.x = f.x + (f.drift + math.sin(f.sway) * 6) * elapsed
		if f.y > h then ResetFlake(f, false) end
		-- 아래로 갈수록 옅어져서 영역 끝에서 자연스럽게 사라진다
		f.tex:SetAlpha(f.base * math.max(0, 1 - (f.y / h) ^ 2))
		f.tex:SetPoint("CENTER", snow, "TOPLEFT", f.x, -f.y)
	end
end

---------------------------------------------------------------------------
-- 새해 불꽃
---------------------------------------------------------------------------
local FIREWORK_SECONDS = 5
local SPARKS_PER_BURST, BURSTS = 22, 6
local burstsLeft, nextBurst = 0, 0

local function BuildSky()
	sky = Passive(CreateFrame("Frame", nil, root), "LOW")
	sky:SetAllPoints(UIParent)
	sky:Hide()
	for i = 1, SPARKS_PER_BURST * BURSTS do
		local s = { tex = sky:CreateTexture(nil, "ARTWORK"), life = 0 }
		s.tex:SetTexture(DOT)
		s.tex:SetBlendMode("ADD")
		s.tex:Hide()
		sparks[i] = s
	end
end

local function Burst()
	local w, h = sky:GetWidth() or 1280, sky:GetHeight() or 768
	local cx = w * (0.2 + math.random() * 0.6)
	local cy = h * (0.12 + math.random() * 0.25)
	local c = BULB_COLORS[math.random(#BULB_COLORS)]
	local made = 0
	for _, s in ipairs(sparks) do
		if s.life <= 0 then
			local angle = math.random() * 6.28
			local speed = 60 + math.random() * 110
			s.x, s.y = cx, cy
			s.vx, s.vy = math.cos(angle) * speed, math.sin(angle) * speed
			s.life, s.max = 1.3 + math.random() * 0.6, 1.9
			s.tex:SetVertexColor(c[1], c[2], c[3], 1)
			s.tex:SetSize(8, 8)
			s.tex:Show()
			made = made + 1
			if made >= SPARKS_PER_BURST then break end
		end
	end
end

local function UpdateFireworks(elapsed)
	local now = GetTime()
	if burstsLeft > 0 and now >= nextBurst then
		burstsLeft = burstsLeft - 1
		nextBurst = now + 0.7
		Burst()
	end
	local alive = false
	for _, s in ipairs(sparks) do
		if s.life > 0 then
			s.life = s.life - elapsed
			if s.life <= 0 then
				s.tex:Hide()
			else
				alive = true
				s.vy = s.vy + 70 * elapsed -- 아래로 살짝 떨어진다
				s.x, s.y = s.x + s.vx * elapsed, s.y + s.vy * elapsed
				s.tex:SetAlpha(math.min(1, s.life / 0.8))
				s.tex:SetPoint("CENTER", sky, "TOPLEFT", s.x, -s.y)
			end
		end
	end
	if not alive and burstsLeft <= 0 and now > fireworksUntil then
		fireworksUntil = 0
		sky:Hide()
		UpdateDriver()
	end
end

---------------------------------------------------------------------------
-- OnUpdate 하나: 눈이나 불꽃이 보일 때만 돈다
---------------------------------------------------------------------------
local function OnUpdate(_, elapsed)
	if elapsed > 0.1 then elapsed = 0.1 end -- 화면이 멈췄다 돌아왔을 때 튀지 않게
	if snowWanted then UpdateSnow(elapsed) end
	if fireworksUntil > 0 then UpdateFireworks(elapsed) end
end

UpdateDriver = function()
	local need = snowWanted or fireworksUntil > 0
	driver:SetScript("OnUpdate", need and OnUpdate or nil)
end

local function ApplySnow()
	local allowed = SnowAllowed()
	if allowed then
		local want = math.min(SNOW_MAX, SNOW_COUNT[db.snow] or 0)
		for i = 1, SNOW_MAX do
			local f = flakes[i]
			if i <= want then
				if i > snowActive or not snowWanted then ResetFlake(f, true) end
				f.tex:Show()
			else
				f.tex:Hide()
			end
		end
		snowActive = want
		if not snowWanted then
			snowWanted = true
			snowAlpha = 0
			snow:SetAlpha(0)
			snow:Show()
		end
	elseif snowWanted or snow:IsShown() then
		-- 전투 시작 등: 바로 사라진다
		snowWanted = false
		snowActive = 0
		snow:Hide()
		for i = 1, SNOW_MAX do flakes[i].tex:Hide() end
	end
	UpdateDriver()
end

local function ApplyProps()
	local show = enabled and db.props
	lights:SetShown(show)
	tree:SetShown(show and db.shown)
	PlaceTree()
	local alpha = inCombat and COMBAT_ALPHA or 1
	lights:SetAlpha(alpha)
	tree:SetAlpha(alpha)
	SetBlinking(show and not inCombat)
end

-- 1/1 0:00(컴퓨터 시간)에 접속해 있으면 한 번 터뜨린다
local function CheckNewYear()
	if not enabled or not db.fireworks or inCombat then return end
	local t = date("*t")
	if t.month == 1 and t.day == 1 and t.hour == 0 and t.min < 2 and db.firedYear ~= t.year then
		db.firedYear = t.year
		ns.Themes.winter.Fireworks()
	end
end

local function Build()
	if root then return end
	root = Passive(CreateFrame("Frame", "FestaCalendarWinter", UIParent))
	root:SetAllPoints(UIParent)
	BuildLights()
	BuildTree()
	BuildSnow()
	BuildSky()
end

ns.Themes.winter = {
	Enable = function(ctx)
		db, anchor = ctx.db, ctx.anchor
		Build()
		enabled = true
		inCombat = InCombatLockdown() and true or false
		root:Show()
		ApplyProps()
		ApplySnow()
		CheckNewYear()
	end,

	Disable = function()
		enabled = false
		if not root then return end
		SetBlinking(false)
		snowWanted, snowActive, fireworksUntil = false, 0, 0
		burstsLeft = 0
		for _, s in ipairs(sparks) do s.life = 0; s.tex:Hide() end
		driver:SetScript("OnUpdate", nil)
		root:Hide()
	end,

	SetCombat = function(combat)
		inCombat = combat and true or false
		if not enabled then return end
		ApplyProps()
		ApplySnow()
	end,

	-- 설정이 바뀌었을 때, 휴식 상태·지역이 바뀌었을 때, 1분마다
	Refresh = function(ctx)
		if ctx then db, anchor = ctx.db, ctx.anchor end
		if not enabled then return end
		ApplyProps()
		ApplySnow()
		CheckNewYear()
	end,

	-- 불꽃을 지금 한 번 터뜨린다 (새해 0시, 그리고 /fs test 로 미리 보기)
	Fireworks = function()
		if not root or inCombat then return end
		burstsLeft, nextBurst = BURSTS, GetTime()
		fireworksUntil = GetTime() + FIREWORK_SECONDS
		sky:Show()
		UpdateDriver()
	end,
}
