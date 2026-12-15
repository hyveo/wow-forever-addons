# 게임 기능을 흉내 낸 가짜 환경에서 페스타 캘린더를 돌려 보는 시나리오.
# 날짜별 한 줄 문구, 달력 읽기, 알림, 눈이 보이는 조건을 확인한다.
# 출력이 tests/expected/festacalendar.txt 와 같아야 한다 (tests/run_tests.py 가 비교).
import os
import lupa.lua51 as lupa
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
L = lupa.LuaRuntime(unpack_returned_tuples=True)
L.execute(r"""
printed={} function print(...) local t={} for i=1,select("#",...) do t[#t+1]=tostring((select(i,...))) end table.insert(printed, table.concat(t," ")) end
function tinsert(t,v) table.insert(t,v) end function wipe(t) for k in pairs(t) do t[k]=nil end end
UISpecialFrames={} SlashCmdList={}
frames={}
local function newframe(name)
  local f={scripts={},events={},shown=true,name=name}
  setmetatable(f,{__index=function(t,k) return function() end end})
  f.SetScript=function(self,k,v) self.scripts[k]=v end
  f.GetScript=function(self,k) return self.scripts[k] end
  f.RegisterEvent=function(self,e) self.events[e]=true end
  f.UnregisterEvent=function(self,e) self.events[e]=nil end
  f.Show=function(self) self.shown=true end f.Hide=function(self) self.shown=false end
  f.SetShown=function(self,v) self.shown=v and true or false end f.IsShown=function(self) return self.shown end
  f.SetText=function(self,t) self.text=t end f.GetText=function(self) return self.text end
  f.SetAlpha=function(self,a) self.alpha=a end
  f.SetChecked=function(self,v) self.checked=v end f.GetChecked=function(self) return self.checked end
  f.CreateFontString=function() return newframe() end f.CreateTexture=function() return newframe() end
  f.CreateLine=function() return newframe() end
  f.CreateAnimationGroup=function() local g=newframe() g.playing=false g.Play=function(s) s.playing=true end g.Stop=function(s) s.playing=false end g.IsPlaying=function(s) return s.playing end g.CreateAnimation=function() return newframe() end return g end
  table.insert(frames,f) return f
end
function CreateFrame(kind,name) local f=newframe(name) if name then _G[name]=f end return f end
UIParent=newframe("UIParent") Minimap=newframe("Minimap") GameTooltip=newframe("GameTooltip")
function fire(e,...) for _,f in ipairs(frames) do if f.events[e] and f.scripts.OnEvent then f.scripts.OnEvent(f,e,...) end end end
gameLocale="koKR" function GetLocale() return gameLocale end
clock=0 function GetTime() return clock end
combat=false function InCombatLockdown() return combat end
resting=true function IsResting() return resting end
instance=false function IsInInstance() return instance end
timers={} C_Timer={After=function(t,f) table.insert(timers,f) end, NewTicker=function(t,f) ticker=f end}
function runtimers() local t=timers timers={} for _,f in ipairs(t) do clock=clock+3 f() end end
-- 서버 시각 (가짜)
server={year=2026,month=12,monthDay=9,hour=10,minute=0}
C_DateAndTime={GetCurrentCalendarTime=function() return server end}
-- date(): 테스트에서는 컴퓨터 시각 = 서버 시각으로 둔다
local realdate=os.date
function date(fmt,t) if not t then t=os.time({year=server.year,month=server.month,day=server.monthDay,hour=server.hour,min=server.minute,sec=0}) end return realdate(fmt,t) end
time=os.time
-- 가짜 게임 달력: 12/15~1/2 겨울맞이 축제(번호 9999, 이름으로 테마 판단), 1/20~1/27 다른 축제
calendarOn=true
local function ct(y,m,d,h) return {year=y,month=m,monthDay=d,hour=h,minute=0} end
local HOLIDAYS={ {eventID=9999,title="겨울맞이 축제",s=ct(2026,12,15,6),e=ct(2027,1,2,6)}, {eventID=7,title="달의 축제",s=ct(2027,1,20,6),e=ct(2027,1,27,6)}, }
local function stamp(c) return os.time({year=c.year,month=c.month,day=c.monthDay,hour=c.hour,min=0,sec=0}) end
local function monthOf(off) local m=server.month+off local y=server.year while m>12 do m=m-12 y=y+1 end return y,m end
C_Calendar={
  OpenCalendar=function() opened=(opened or 0)+1 end,
  SetAbsMonth=function() end,
  GetMonthInfo=function(off) local y,m=monthOf(off) return {year=y,month=m,numDays=31} end,
  GetNumDayEvents=function(off,day) if not calendarOn then return 0 end local y,m=monthOf(off) local t=os.time({year=y,month=m,day=day,hour=12,min=0,sec=0}) local n=0 for _,h in ipairs(HOLIDAYS) do if t>=stamp(h.s)-43200 and t<=stamp(h.e)+43200 then n=n+1 end end return n end,
  GetDayEvent=function(off,day,i) local y,m=monthOf(off) local t=os.time({year=y,month=m,day=day,hour=12,min=0,sec=0}) local n=0 for _,h in ipairs(HOLIDAYS) do if t>=stamp(h.s)-43200 and t<=stamp(h.e)+43200 then n=n+1 if n==i then return {calendarType="HOLIDAY",eventID=h.eventID,title=h.title,startTime=h.s,endTime=h.e,iconTexture=123} end end end end,
}
NS={}
""")
base=ROOT+"/addons/FestaCalendar/FestaCalendar/"
for f in ["Locales.lua","ErrorLog.lua","Calendar.lua","Display.lua","Themes/WinterVeil.lua","Options.lua","FestaCalendar.lua"]:
    L.globals().SRC=open(base+f,encoding="utf-8").read()
    L.execute("local fn,err=loadstring(SRC,'"+f+"') if not fn then error(err) end fn('FestaCalendar',NS)")
L.execute(r"""
local function at(y,m,d,h,min) server={year=y,month=m,monthDay=d,hour=h or 10,minute=min or 0} end
local function line() NS.Refresh() return tostring(FestaCalendarLine.text.text).." || "..tostring(FestaCalendarLine.sub.text) end
local function snowOn() return tostring(NS.ThemeEnabled("winter")) end
-- 1) 달력을 못 읽음: 내장 날짜표
calendarOn=false
fire("ADDON_LOADED","FestaCalendar") fire("PLAYER_LOGIN")
print("defaults:", tostring(FestaCalendarDB.shown), tostring(FestaCalendarDB.locked), FestaCalendarDB.snow, FestaCalendarDB.language)
print("source", NS.Cal.source, "| 12/09", line())
runtimers()
print("after failed read source", NS.Cal.source, "opened", tostring(opened))
-- 2) 달력을 읽음
calendarOn=true clock=clock+10 fire("CALENDAR_UPDATE_EVENT_LIST")
print("source", NS.Cal.source, "events", #NS.Cal.events, "theme", tostring(NS.Cal.events[1].theme), "cached", #FestaCalendarDB.cache.events)
print("12/09", line(), "| winter theme", snowOn())
at(2026,12,14) print("12/14", line())
at(2026,12,15,5) print("12/15 05:00", line(), "| alerts", #printed)
at(2026,12,15,7) print("12/15 07:00", line(), "| winter theme", snowOn())
print("alert:", printed[#printed])
local n=#printed NS.Refresh() print("alert again?", #printed-n)
at(2026,12,20) print("12/20", line())
at(2026,12,20) print("summary 12/20:", table.concat(FestaCalendar.GetSummary(3), " / "))
at(2026,12,9) print("summary 12/09:", table.concat(FestaCalendar.GetSummary(3), " / "))
at(2026,12,25) print("12/25", line())
at(2026,12,28) print("12/28", line())
at(2027,1,1,0,1) print("01/01 00:01", line(), "| firedYear", tostring(FestaCalendarDB.firedYear))
at(2027,1,2,5) print("01/02 05:00", line())
at(2027,1,2,7) print("01/02 07:00", line(), "| winter theme", snowOn())
at(2027,1,19) print("01/19", line())
at(2027,2,1) print("02/01 (지난 축제뿐)", line())
-- 3) 꾸미기 조건
at(2026,12,20) NS.Refresh()
local W=FestaCalendarWinter
local function snowShown() local f for _,x in ipairs(frames) do end return end
print("props on:", tostring(FestaCalendar.ArePropsOn()), "line shown:", tostring(FestaCalendar.IsLineShown()))
FestaCalendar.SetProps(false) print("props off:", tostring(FestaCalendarDB.props))
FestaCalendar.SetProps(true)
FestaCalendar.SetLineShown(false) print("line hidden:", tostring(FestaCalendarLine.shown)) FestaCalendar.SetLineShown(true)
-- 4) 언어
FestaCalendarDB.language="enUS" NS.ApplyLanguage() print("en:", line())
FestaCalendarDB.language="auto" function HyveoCenter_GetLanguage() return "deDE" end NS.ApplyLanguage() print("center de:", line())
HyveoCenter_GetLanguage=nil NS.ApplyLanguage()
-- 5) 명령
SlashCmdList.FESTACALENDAR("lock") print("lock ->", tostring(FestaCalendarDB.locked), printed[#printed])
SlashCmdList.FESTACALENDAR("lock")
SlashCmdList.FESTACALENDAR("minimap") print("minimap ->", tostring(FestaCalendarDB.minimapHide)) SlashCmdList.FESTACALENDAR("minimap")
FestaCalendarDB.muteChat=true local n2=#printed SlashCmdList.FESTACALENDAR("lock") SlashCmdList.FESTACALENDAR("lock") print("muted prints:", #printed-n2) FestaCalendarDB.muteChat=false
SlashCmdList.FESTACALENDAR("help") print(printed[#printed])
local n3=#printed SlashCmdList.FESTACALENDAR("info") for i=n3+1,#printed do print("info>", printed[i]) end
-- 6) 저장값으로 시작 (달력 못 읽음) — 새 접속 흉내
print("cache kept:", #FestaCalendarDB.cache.events)
""")
for p in L.globals().printed.values(): print(p)
