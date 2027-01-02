-- Offline harness. Run from the directory containing ForeverBattlegroundAlerts:
-- texlua ForeverBattlegroundAlerts/Tests.lua
local F={}
local checkCount=0
local function check(ok,label)
    checkCount=checkCount+1
    assert(ok,label or ("assertion "..checkCount))
end
local function eq(a,b,label) check(a==b,(label or "value")..": expected "..tostring(b)..", got "..tostring(a)) end
local function loadSnippet(code,args)
    local compiler=loadstring or load
    return assert(compiler("return function("..args..") "..code.." end"))()
end
local frames,events,macros,sounds,logs={},{},{},{},{}
local now,combat,secure=10,false,false
local cursorX,cursorY,left,right=0,0,false,false
local zone,kind,instance,uiMap,realZone="", "none",nil,nil,""
local group,raid=false,false
local faction="Horde"
UnitFactionGroup=function() return faction end
local secret={}
local originalPrint=print
print=function(...) logs[#logs+1]={...} end
issecretvalue=function(v) return v==secret end
GetTime=function() return now end
GetInstanceInfo=function() return zone,kind,nil,nil,nil,nil,nil,instance end
GetRealZoneText=function() return realZone end
GetCursorPosition=function() return cursorX,cursorY end
IsMouseButtonDown=function(b) return b=="LeftButton" and left or b=="RightButton" and right or false end
InCombatLockdown=function() return combat end
IsInGroup=function() return group end
IsInRaid=function() return raid end
UnitGUID=function() return "Player-self" end
C_Map={GetBestMapForUnit=function() return uiMap end,
    GetMapInfo=function(id) return {parentMapID=id==9999 and 2524 or 0} end}
C_Timer={After=function(_,fn) fn() end}
PlaySound=function(id) sounds[#sounds+1]=id; return true end
SOUNDKIT={IG_MAINMENU_OPTION_CHECKBOX_ON=856,IG_MAINMENU_OPEN=850,IG_MAINMENU_CLOSE=851}
UISpecialFrames,SlashCmdList={},{}
STANDARD_TEXT_FONT="Font"

local function protected(f)
    if f.name=="ForeverBattlegroundAlertsWheel" then check(not combat or secure,"illegal protected mutation in combat") end
end
local serial=0
local function newFrame(name)
    serial=serial+1
    local f={name=name,attrs={},scripts={},hooks={},show=true,scale=1,alpha=1,
        width=0,height=0,cx=960,cy=540,fonts={},textures={},enabled=true}
    frames[name or serial]=f
    function f:SetAttribute(k,v) protected(self); self.attrs[k]=v end
    function f:GetAttribute(k) return self.attrs[k] end
    function f:GetMousePosition()
        local x=(cursorX/self.scale-self:GetLeft())/self.width
        local y=(cursorY/self.scale-self:GetBottom())/self.height
        if x<0 or y<0 or x>1 or y>1 then return nil,nil end
        return x,y
    end
    function f:CallMethod(k,...)
        local was=secure; secure=false
        self[k](self,...)
        secure=was
    end
    function f:SetScript(k,fn) self.scripts[k]=fn end
    function f:HookScript(k,fn) self.hooks[k]=fn end
    function f:RegisterEvent(ev) events[ev]=self end
    function f:Show()
        protected(self)
        local was=self.show; self.show=true
        if not was and self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function f:Hide() protected(self); self.show=false end
    function f:SetShown(v) if v then self:Show() else self:Hide() end end
    function f:IsShown() return self.show end
    function f:SetSize(w,h) protected(self); self.width,self.height=w,h end
    function f:SetHeight(h) self.height=h end
    function f:GetCenter() return self.cx/self.scale,self.cy/self.scale end
    function f:GetLeft() return self.cx/self.scale-self.width/2 end
    function f:GetBottom() return self.cy/self.scale-self.height/2 end
    function f:GetEffectiveScale() return self.scale end
    function f:SetScale(v) protected(self); self.scale=v end
    function f:ClearAllPoints() protected(self) end
    function f:SetPoint(a,relative,b,x,y)
        protected(self)
        self.anchorX,self.anchorY=x or 0,y or 0
        if type(relative)=="table" and relative==UIParent then
            local cx,cy=0,0
            if b=="CENTER" then cx,cy=960,540 end
            self.cx,self.cy=cx+(x or 0)*self.scale,cy+(y or 0)*self.scale
        end
    end
    function f:GetFrameLevel() return 1 end
    function f:IsMouseOver()
        if not self.show then return false end
        local x,y=self:GetMousePosition()
        return x~=nil and y~=nil
    end
    function f:SetAlpha(a) check(type(a)=="number" and a>=0 and a<=1,"invalid alpha"); self.alpha=a end
    function f:SetText(s) self.text=s end
    function f:SetTexture(path) self.texture=path end
    function f:SetFont(_,size,style) self.fontSize,self.fontStyle=size,style end
    function f:GetStringWidth()
        -- Approximate common UI font widths; deliberately allow variable-width
        -- FC/EFC labels, so tests catch unsafe fixed-marker offsets.
        local longest=0
        for line in (self.text or ""):gmatch("[^\n]+") do
            local _,lower=line:gsub("%l","")
            longest=math.max(longest,#line-lower*.21)
        end
        return longest*(self.fontSize or 10)*.64
    end
    function f:GetStringHeight()
        local _,breaks=self.text:gsub("\n","")
        return self.fontSize*(1+breaks)
    end
    function f:SetVertexColor(r,g,b,a) self.color={r,g,b,a} end
    function f:GetName() return self.name end
    function f:Enable() self.enabled=true end
    function f:Disable() self.enabled=false end
    function f:SetChecked(v) self.checked=v end
    function f:GetChecked() return self.checked end
    function f:SetValue(v)
        local changed=self.value~=v; self.value=v
        if changed and self.scripts.OnValueChanged then self.scripts.OnValueChanged(self,v) end
    end
    function f:CreateTexture()
        local t=newFrame()
        self.textures[#self.textures+1]=t
        return t
    end
    function f:CreateFontString()
        local t=newFrame()
        self.fonts[#self.fonts+1]=t
        return t
    end
    function f:GetThumbTexture()
        if not self.thumb then self.thumb=newFrame() end
        return self.thumb
    end
    local noop=function() end
    for _,k in ipairs({"SetClampedToScreen","SetFrameStrata","EnableMouse","RegisterForClicks",
        "SetTextColor","SetDrawLayer","SetColorTexture","SetFrameLevel",
        "SetMovable","RegisterForDrag","StartMoving","StopMovingOrSizing","SetOrientation",
        "SetMinMaxValues","SetValueStep","SetObeyStepOnDrag","SetThumbTexture"}) do f[k]=noop end
    return f
end
UIParent=newFrame("UIParent"); UIParent.width,UIParent.height=1920,1080
function CreateFrame(_,name) return newFrame(name) end
function SecureHandlerWrapScript(f,script,header,pre,post)
    eq(script,"OnClick","wrapped script")
    f.securePre=loadSnippet(pre,"self,button,down")
    f.securePost=loadSnippet(post,"self,message,button,down")
end
for path in io.lines("ForeverBattlegroundAlerts/ForeverBattlegroundAlerts.toc") do
    path=path:gsub("%s+$","")
    if path:match("%.lua$") then
        if path=="UI/Options.lua" then
            F:RegisterTheme("sample",{name="Example",inherits="ornate",palette={normal={.2,.6,.9}}})
            eq(F.themes.sample.faces.AB,"OrnateAB","grandchild face")
            eq(F.themes.sample.palette.hover[2],.96,"grandchild palette")
            eq(F.themes.gold.palette.normal[1],.93,"parent unchanged")
            check(not pcall(F.RegisterTheme,F,"gold",{name="Duplicate"}))
            check(not pcall(F.RegisterTheme,F,"bad",{name="Bad",inherits="missing"}))
        end
        assert(loadfile("ForeverBattlegroundAlerts/"..path))("ForeverBattlegroundAlerts",F)
    end
end
local w=frames.ForeverBattlegroundAlertsWheel
local shield=frames[3]
local panel=frames.ForeverBattlegroundAlertsOptions
local function fire(ev,...) events[ev].scripts.OnEvent(events[ev],ev,...) end
local function slash(line) SlashCmdList.FOREVERBATTLEGROUNDALERTS(line) end
local function update(dt)
    now=now+dt
    if w:IsShown() then w.scripts.OnUpdate(w,dt) end
end
local function cursor(x,y)
    cursorX=(w:GetLeft()+w.width*x)*w.scale
    cursorY=(w:GetBottom()+w.height*y)*w.scale
end
local function click(down,button)
    button=button or "LeftButton"
    if button=="LeftButton" then left=down else right=down end
    local hook=w.hooks[down and "OnMouseDown" or "OnMouseUp"]
    if hook then hook(w,button) end
    if button~="LeftButton" then return end
    secure=true
    local allow,message=w.securePre(w,button,down)
    if allow~=false and w.attrs.type1=="macro" then macros[#macros+1]=w.attrs.macrotext1 end
    if allow~=false and message~=nil then w.securePost(w,message,button,down) end
    secure=false
end
local function at(n,i,r)
    local x,y=F.vector(n,i)
    r=r or (n==7 and .41 or i==5 and 0 or .21)
    cursor(.5+r*x,.5+r*y)
end
local function gesture(a,d)
    at(7,a);click(true)
    at(F.key=="di" and 4 or "ab",d)
    click(false)
end
local function badge(i) return w.fonts[9+2*i].text end
local function note() return w.fonts[2].text end
local function marker(a,i)
    return w.fonts[9+2*F.maxDestinations+(a-6)*F.maxDestinations+i]
end

-- Saved variable migration and bad values.
eq(F.settings().locked,false,"fresh install starts unlocked")
eq(F.settings({locked=true}).locked,true,"saved lock preserved")
eq(F.settings({locked=false}).locked,false,"saved unlock preserved")
local db=F.settings({scale=999, duration=-200, idle=0/0, locked="bad", soundSent=false})
eq(db.scale,1.8,"scale clamp");eq(db.duration,15,"duration clamp")
eq(db.idle,.7,"NaN migration");eq(db.locked,false,"invalid lock uses default");eq(db.soundSent,false,"preserve opt-out")
-- Simulate a user who copied the old SavedVariables file to the new filename.
local oldSettings={scale=1,idle=.55,locked=true,soundSent=false}
ForeverBattleAlertsDB=oldSettings
fire("PLAYER_LOGIN")
eq(ForeverBattlegroundAlertsDB,oldSettings,"legacy settings migrated")
eq(ForeverBattleAlertsDB,nil,"legacy global cleared")
eq(F.db.idle,.55,"legacy opacity preserved")
eq(F.db.soundSent,false,"legacy false setting preserved")
eq(F.settings({idle=.8},{idle=.4}).idle,.8,"new settings take priority")
eq(F.settings("invalid",{idle=.45}).idle,.45,"invalid new table falls back")
eq(SLASH_FOREVERBATTLEGROUNDALERTS1,"/fba","existing slash command preserved")
check(not w.show,"hidden outside BG")
group=true; raid=true
local completed=0
for _,style in ipairs(F.themeOrder) do
    panel.themeChoices[style].scripts.OnClick()
for _,key in ipairs({"ab","di"}) do
    for _,out in ipairs({"LOCAL","SAY","PARTY","RAID","INSTANCE_CHAT"}) do
        zone,kind,uiMap,instance="", "none",nil,nil
        group,raid=true,out=="RAID"
        if out=="INSTANCE_CHAT" then
            -- Localized names deliberately demonstrate primary UiMapID logic.
            zone,kind,uiMap="Localized name","pvp",F.maps[key].uiMap
            F.refresh(true)
        else slash("test "..key.." "..out) end
        check(w.show and F.key==key,"visible "..key)
        for a=1,7 do
            for d=1,5 do
                local before=#macros
                at(7,a);click(true);eq(#macros,before,"no macro on down")
                at(key=="di" and 4 or "ab",d);update(.01);click(false)
                if out=="LOCAL" then eq(#macros,before,"private preview")
                else
                    eq(#macros,before+1,"one macro on release")
                    eq(macros[#macros],F.prefix[out]..(out=="INSTANCE_CHAT" and "" or "[TEST] ")..F.message(a,F.maps[key][d][1]),"selected message")
                end
                eq(w.attrs.type1,nil,"no stale macro type")
                eq(w.attrs.macrotext1,nil,"no stale macro text")
                completed=completed+1
            end
        end
        gesture(3,1);eq(badge(1),"3","alert added")
        at(7,6);click(true);at(7,7)
        local before=#macros;click(false);eq(#macros,before,"silent reset");eq(badge(1),"","silent clears")
        at(7,3);click(true);at(7,2);click(false);eq(#macros,before,"invalid outer release")
        at(7,3);click(true);cursor(1.2,1.2);left=false;update(.1)
        check(note():find("Cancelled",1,true)~=nil,"off-widget release")
        at(7,2);click(true);at(key=="di" and 4 or "ab",1);click(false)
        eq(badge(1),"2","fresh press after missed secure release")
        update(.1)
    end
end

end
panel.themeChoices.gold.scripts.OnClick()
-- Exhaustive comparison across a 101x101 grid, including boundary positions.
local pre=loadSnippet(F.click,"self,button,down")
local g={attrs={ready=true},dest=nil}
function g:SetAttribute(k,v) self.attrs[k]=v end
function g:GetAttribute(k) return self.attrs[k] end
function g:GetMousePosition() return self.x,self.y end
function g:CallMethod(k,a,d) if k=="Commit" then self.dest=d end end
local grid=0
for _,key in ipairs({"ab","di","wsg"}) do
    local di,wsg=key~="ab",key=="wsg"
    g.attrs.diagonal=di
    g.attrs.isWSG=wsg
    g.attrs.flagReady=true
    for i=0,100 do for j=0,100 do
        g.x,g.y=i/100,j/100
        local h=F.hit(g.x,g.y,di,wsg)
        pre(g,"LeftButton",true)
        eq(g.attrs.held,h<=7 and h or 0,"press parity")
        g.attrs.held=3;g.dest=nil;pre(g,"LeftButton",false)
        eq(g.dest,h>7 and h-7 or nil,"release parity")
        grid=grid+2
    end end
end
eq(F.hit(.5,.20,false),10,"AB south sector")
eq(F.hit(.29,.71,false),0,"AB diagonal boundary dead zone")
eq(F.hit(.5,.5,false),12,"AB center")
eq(F.hit(.5,.605,false),0,"AB center boundary")
eq(F.hit(.5,.5,true),12,"DI center")
eq(F.hit(.5,.605,true),0,"DI center boundary")
eq(F.hit(.5,.825,false),0,"ring boundary dead zone")
eq(F.hit(.5,.72,true,true),13,"our roof")
eq(F.hit(.5,.28,true,true),14,"enemy roof")
eq(F.hit(.5,.5,true,true),12,"WSG middle")
eq(F.hit(.5,.59,true,true),12,"whole upper center is mid")
eq(F.hit(.5,.41,true,true),12,"whole lower center is mid")
eq(F.hit(.59,.5,true,true),12,"whole right center is mid")
eq(F.hit(.41,.5,true,true),12,"whole left center is mid")
eq(F.hit(.5,.605,true,true),0,"WSG center rim dead zone")
eq(F.hit(.625,.716506,true,true),0,"WSG our roof/ramp boundary")
eq(F.hit(.375,.716506,true,true),0,"WSG our roof/tunnel boundary")
eq(F.hit(.75,.5,true,true),0,"WSG our/enemy ramp boundary")
eq(F.hit(.25,.5,true,true),0,"WSG our/enemy tunnel boundary")
eq(F.hit(.625,.283494,true,true),0,"WSG enemy roof/ramp boundary")
eq(F.hit(.375,.283494,true,true),0,"WSG enemy roof/tunnel boundary")

-- Verify literal map coordinates, macro output and local alert index.
-- Independent of F.vector and the map array ordering.
zone,kind,uiMap,instance="", "none",nil,nil
for _,mapCase in ipairs({
    {"ab", {
        {.5,.71,"Stables",1},{.71,.5,"Gold Mine",2},{.5,.29,"Farm",3},
        {.29,.5,"Lumber Mill",4},{.5,.5,"Blacksmith",5}
    }},
    {"di", {
        {.65,.65,"Abandoned Tower",1},{.65,.35,"Ruins",2},
        {.35,.35,"Camp",3},{.35,.65,"Shipwreck Cove",4},{.5,.5,"Mid Flag",5}
    }}
}) do
    slash("test "..mapCase[1].." say")
    if mapCase[1]=="ab" then
        eq(w.textures[14].texture,"Interface\\AddOns\\ForeverBattlegroundAlerts\\Art\\Corn","Farm uses bundled corn icon")
    else
        eq(w.textures[14].texture,"Interface\\AddOns\\ForeverBattlegroundAlerts\\Art\\Campfire","Darkspear Camp uses campfire icon")
    end
    for _,dest in ipairs(mapCase[2]) do
        local x,y,name,idx=dest[1],dest[2],dest[3],dest[4]
        eq(F.hit(x,y,mapCase[1]=="di"),idx+7,"map hit: "..name)
        local before=#macros
        at(7,5);click(true);cursor(x,y);update(.01);click(false)
        eq(#macros,before+1,"map macro: "..name)
        eq(macros[#macros],"/s [TEST] 5+ incoming "..name.."!","map message: "..name)
        eq(badge(idx),"5+","map badge: "..name)
        at(7,6);click(true);cursor(x,y);click(false)
        eq(macros[#macros],"/s [TEST] "..name.." all clear!","map clear: "..name)
        eq(badge(idx),"","map badge cleared: "..name)
    end
end

-- Check actual texture assignments and visual transitions on both maps.
for _,key in ipairs({"ab","di"}) do
    slash("test "..key)
    for d,entry in ipairs(F.maps[key]) do
        local icon=w.textures[8+2*d]
        eq(icon.texture,"Interface\\AddOns\\ForeverBattlegroundAlerts\\Art\\"..entry[3])
        local f=assert(io.open("ForeverBattlegroundAlerts/Art/"..entry[3]..".tga","rb"))
        local h=f:read(18);f:close()
        eq(h:byte(18),8);eq(h:byte(17),32)
    end
    local icon=w.textures[14]
    cursor(0,0);update(.1);eq(icon.color[2],.75,"idle gold")
    at(key=="ab" and "ab" or 4,3);update(.1);eq(icon.color[2],.96,"parchment hover")
    at(7,3);click(true);at(key=="ab" and "ab" or 4,3);update(.1)
    eq(icon.color[2],.88,"selected gold")
    click(false);check(icon.color[2]<.3,"incoming red")
    update(5);check(icon.color[2]>.3 and icon.color[2]<.75,"incoming fades toward gold")
    gesture(7,3);eq(icon.color[3],1,"OMW blue")
    update(.6);check(icon.color[2]<.75,"incoming restored")
    gesture(6,3);eq(icon.color[2],1,"clear green")
    update(.6);eq(icon.color[2],.96,"hover restored")
end

-- Chat parser and secret/inaccessible values.
local cases={
    {"3 inc farm",3,"3"},{"3inc farm",3,"3"},{"farm inc3",3,"3"},
    {"inc farm 5 +",3,"5+"},{"GM is safe",2,false},{"farm all clear!",3,false},
    {"4 inc stables",1,"4"},{"3 inc LM",4,"3"},{"2 inc BS",5,"2"},
    {"inc farm",3,"!"},{"2-3 inc farm",3,"!"},{"farm clear?",nil,nil},
    {"farm not clear",nil,nil},{"no inc farm",nil,nil},{"not safe farm",nil,nil},
    {"inc farm but BS clear",nil,nil},{"3 inc farm LM",nil,nil},
    {"[TEST] 3 inc farm",nil,nil},{"any inc farm",nil,nil},{"is farm clear",nil,nil},
    {"OMW to farm",nil,nil},{"farm inc but farm clear",nil,nil}
}
for _,case in ipairs(cases) do local a,b=F.parse(F.maps.ab,case[1]);eq(a,case[2],case[1]);eq(b,case[3],case[1]) end
eq(F.parse(F.maps.ab,secret),nil,"secret ignored")
local i,c=F.parse(F.maps.di,"3 inc at tower");eq(i,1,"tower alias");eq(c,"3")
i,c=F.parse(F.maps.di,"cove safe");eq(i,4);eq(c,false)

-- Actual live event path, report fading and expiry, own echo filtering.
zone,kind,uiMap="Localized", "pvp",1461;F.refresh(true)
ForeverBattlegroundAlertsDB.duration=15
ForeverBattlegroundAlertsDB.soundIncoming=true
local n=#sounds
fire("CHAT_MSG_INSTANCE_CHAT","3 inc farm","Other")
eq(badge(3),"3");eq(#sounds,n+1,"incoming sound")
fire("CHAT_MSG_INSTANCE_CHAT","3 inc farm","Other")
eq(#sounds,n+1,"duplicate sound suppressed")
fire("CHAT_MSG_INSTANCE_CHAT",secret)
eq(badge(3),"3","secret report skipped")
update(7.5)
check(w.fonts[15].alpha<1 and w.fonts[15].alpha>.3,"alert fades")
update(7.6);eq(badge(3),"","alert expired")
gesture(2,3)
n=#sounds
fire("CHAT_MSG_INSTANCE_CHAT","2 incoming Farm!",nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,"Player-self")
eq(#sounds,n,"own echo no sound")
fire("CHAT_MSG_INSTANCE_CHAT","farm safe")
eq(badge(3),"","clear")

-- Real-group validation, map fallback, test simulation never calls a macro.
zone,kind,uiMap,instance="", "none",nil,nil
group,raid=false,false
slash("test ab party");eq(F.output,"LOCAL","solo party fallback")
group=true;slash("test ab party");eq(F.output,"PARTY")
local before=#macros
slash("sim multiple")
local active=0;for j=1,5 do if badge(j)~="" then active=active+1 end end
eq(active,3,"multiple fake reports")
slash("sim clear")
active=0;for j=1,5 do if badge(j)~="" then active=active+1 end end
eq(active,2,"sim clear")
slash("sim reset");eq(#macros,before,"no simulation chat")
for j=1,5 do eq(badge(j),"","sim reset") end
group=false;fire("GROUP_ROSTER_UPDATE");eq(F.output,"LOCAL","channel returns local")
zone,kind,uiMap,instance="Unknown localization","pvp",9999,nil
F.refresh(true);eq(F.key,"di","parent map")
uiMap=nil;instance=529;F.refresh();eq(F.key,"ab","instance fallback")
instance=nil;zone="Battle for the Darkspear Islands";F.refresh();eq(F.key,"di","name fallback")
zone="Alterac Valley";F.refresh();check(not w.show,"unsupported BG hidden")

-- Position lock, manual move, combat transition, pending stale map.
zone,kind="", "none";slash("test ab")
at(7,3);click(true,"RightButton");cursorX=cursorX+50;update(.1);click(false,"RightButton")
eq(F.db.x,290,"locked position")
F.db.locked=false
at(7,3);click(true,"RightButton");cursorX=cursorX+60;update(.1)
eq(F.db.x,350,"manual movement")
combat=true;fire("PLAYER_REGEN_DISABLED")
check(F.pending,"movement paused on combat")
eq(w.alpha,0,"suspended wheel invisible")
right=false
combat=false;fire("PLAYER_REGEN_ENABLED")
check(w.show and w.attrs.ready,"wheel restored")
zone,kind,uiMap="Arathi Basin","pvp",1461;F.refresh(true)
combat=true
-- normal secure callout in combat is simulated by the protected mock.
before=#macros;gesture(3,1);eq(#macros,before+1,"secure combat action")
zone,uiMap="Darkspear Islands",2524;fire("ZONE_CHANGED_NEW_AREA")
check(F.pending and w.alpha==0,"stale layout suppressed")
check(shield.show,"mouse shield shown")
combat=false;fire("PLAYER_REGEN_ENABLED")
eq(F.key,"di","pending map applied");check(not shield.show,"mouse shield removed")
zone,kind,uiMap="","none",nil;fire("PLAYER_LEAVING_WORLD");fire("PLAYER_ENTERING_WORLD")
check(not w.show,"world exit hide")

-- WSG: map detection, literal coordinate orientation, both factions and all
-- output modes. Independent expected messages guard against swapping flags.
local wsgPositions={
    {.70,.615,"our ramp",1},{.70,.385,"enemy ramp",2},
    {.30,.385,"enemy tunnel",3},{.30,.615,"our tunnel",4},{.5,.5,"middle",5},
    {.5,.72,"our roof",6},{.5,.28,"enemy roof",7}
}
eq(F.db.wsgDuration,15,"WSG default duration")
-- Verify the report rows fit in the actual wedge/center hit areas, with
-- enough room for the count background and both carrier strings together.
local function assertReportLayout()
    eq(w.fonts[18].fontSize,13,"larger Mid label")
    eq(w.fonts[18].anchorX,0,"MID label horizontally centered")
    eq(w.fonts[18].anchorY,0,"MID label vertically centered")
    local function box(f,wid,hei)
        return {f.anchorX-wid/2,f.anchorY-hei/2,f.anchorX+wid/2,f.anchorY+hei/2}
    end
    local function inside(b,d)
        for _,x in ipairs({b[1],b[3]}) do
            for _,y in ipairs({b[2],b[4]}) do
                eq(F.hit(.5+x/240,.5+y/240,true,true),d+7,"report bounds inside WSG destination "..d.." at "..x..","..y)
            end
        end
    end
    local function separated(a,b)
        return a[3]<=b[1] or b[3]<=a[1] or a[4]<=b[2] or b[4]<=a[2]
    end
    for a=6,7 do
        local flag=w.textures[#w.textures-F.maxDestinations-7+a]
        local word=w.fonts[a+2]
        local icon=box(flag,flag.width,flag.height)
        local label=box(word,word:GetStringWidth()+2,word.fontSize+2)
        check(separated(icon,label),"flag clear of caption")
        for _,bounds in ipairs({icon,label}) do
            for _,x in ipairs({bounds[1],bounds[3]}) do
                for _,y in ipairs({bounds[2],bounds[4]}) do
                    eq(F.hit(.5+x/240,.5+y/240,true,true),a,"flag action within wedge")
                end
            end
        end
    end
    for i=1,7 do
        local back=w.textures[#w.textures-F.maxDestinations+i]
        local count=box(back,back.width,back.height)
        local red,blue=marker(6,i),marker(7,i)
        local rb=box(red,red:GetStringWidth()+2,red.fontSize+2)
        local bb=box(blue,blue:GetStringWidth()+2,blue.fontSize+2)
        local name=w.fonts[8+2*i]
        local caption=box(name,name:GetStringWidth()+2,name.fontSize*(i==5 and 1 or 2))
        if i~=5 then
            local full=w.fonts[9+4*F.maxDestinations+i-(i>5 and 1 or 0)]
            eq(full.text,name.text,"same route in both layouts")
            check(full.fontSize>=12,"larger idle route")
            inside(box(full,full:GetStringWidth()+2,full:GetStringHeight()+2),i)
            local quiet=not back.show and not red.show and not blue.show
            eq(full.show,quiet,"full caption only when quiet")
            eq(name.show,not quiet,"compact caption only for reports")
        end
        inside(caption,i)
        check(separated(caption,count) and separated(caption,rb) and separated(caption,bb),"caption clear of reports "..i)
        inside(count,i);inside(rb,i);inside(bb,i)
        check(separated(rb,bb),"carrier markers separated")
        check(separated(count,rb) and separated(count,bb),"count and carrier rows separated")
    end
end
local wsgCombinations=0
for _,style in ipairs(F.themeOrder) do
    panel.themeChoices[style].scripts.OnClick()
for _,side in ipairs({"Alliance","Horde"}) do
    faction=side
    for _,out in ipairs({"LOCAL","SAY","PARTY","RAID","INSTANCE_CHAT"}) do
        zone,kind,uiMap,instance="", "none",nil,nil
        group,raid=true,out=="RAID"
        if out=="INSTANCE_CHAT" then
            zone,kind,uiMap="Localized WSG","pvp",1460
            F.refresh(true)
        else slash("test wsg "..out) end
        eq(F.key,"wsg","WSG detection");eq(F.faction,side)
        eq(w.attrs.isWSG,true);eq(w.attrs.diagonal,true)
        local enemyAction=side=="Horde" and 6 or 7
        eq(w.fonts[8].text,enemyAction==6 and "EFC" or "FC","red flag label")
        eq(w.fonts[9].text,enemyAction==7 and "EFC" or "FC","blue flag label")
        assertReportLayout()
        for a=1,7 do
            for _,location in ipairs(wsgPositions) do
                local x,y,name,d=location[1],location[2],location[3],location[4]
                local expected=a<=5 and F.actions[a].." incoming "..name.."!" or
                    (a==enemyAction and "Enemy flag carrier" or "Our flag carrier")..
                    (d==5 and " in " or d>=6 and " on " or " going via ")..name.."!"
                eq(F.hit(x,y,true,true),d+7,"WSG position "..name)
                local before=#macros
                at(7,a);click(true);eq(#macros,before,"no WSG macro on down")
                cursor(x,y);update(.01);click(false)
                if out=="LOCAL" then eq(#macros,before,"WSG private preview")
                else
                    eq(#macros,before+1,"WSG one macro on release")
                    eq(macros[#macros],F.prefix[out]..(out=="INSTANCE_CHAT" and "" or "[TEST] ")..expected,"WSG exact message")
                end
                eq(w.attrs.type1,nil);eq(w.attrs.macrotext1,nil)
                if a<=5 then eq(badge(d),F.actions[a],"WSG incoming badge")
                else
                    check(marker(a,d).show,"WSG carrier marker")
                    eq(marker(a,d).text,a==enemyAction and "EFC" or "FC")
                    for i=1,7 do
                        if i~=d then check(not marker(a,i).show,"old carrier position cleared") end
                    end
                end
                wsgCombinations=wsgCombinations+1
            end
        end
        -- CLEAR-to-SILENT only belongs to AB/DI. A drag between flags cancels.
        local before=#macros
        at(7,6);click(true);at(7,7);click(false)
        eq(#macros,before,"flag-to-flag release cancelled")
        check(marker(6,7).show and marker(7,7).show,"flag-to-flag does not reset reports")
        if out=="LOCAL" then
            -- Reproduce the screenshot: 5+, FC, and EFC simultaneously in
            -- each possible sector, including Mid, for both factions.
            local before=#macros
            for _,location in ipairs(wsgPositions) do
                local x,y,d=location[1],location[2],location[4]
                for _,a in ipairs({5,6,7}) do
                    at(7,a);click(true);cursor(x,y);click(false)
                end
                eq(badge(d),"5+");check(marker(6,d).show and marker(7,d).show,"three reports coexist")
                assertReportLayout()
            end
            eq(#macros,before,"visual regression test remains private")
        end
    end
end
end
panel.themeChoices.gold.scripts.OnClick()
-- Reports are independent, short lived, and do not change AB/DI duration.
zone,kind,uiMap,instance="Warsong Gulch","pvp",1460,nil
faction="Horde";F.refresh(true)
fire("CHAT_MSG_INSTANCE_CHAT","4 incoming our tunnel!")
eq(badge(4),"4","WSG incoming parsed")
fire("CHAT_MSG_INSTANCE_CHAT","Enemy flag carrier going our tunnel")
check(marker(6,4).show,"enemy report parsed")
fire("CHAT_MSG_INSTANCE_CHAT","Our FC at enemy ramp")
check(marker(7,2).show,"friendly report parsed")
fire("CHAT_MSG_INSTANCE_CHAT","EFC mid")
check(marker(6,5).show and not marker(6,4).show,"updated carrier report replaces old")
eq(badge(4),"4","carrier update preserves incoming")
fire("CHAT_MSG_INSTANCE_CHAT","enemy flag carrier going ramp")
check(marker(6,5).show,"ambiguous route ignored")
fire("CHAT_MSG_INSTANCE_CHAT","our tunnel clear")
eq(badge(4),"","incoming clear from teammate")
assertReportLayout()
check(marker(6,5).show and marker(7,2).show,"clear doesn't remove unrelated flags")
local p,c,a=F.parse(F.maps.wsg,"4 inc alliance tunnel","Horde")
eq(p,3,"faction-specific enemy tunnel");eq(c,"4");eq(a,nil)
p,c,a=F.parse(F.maps.wsg,"EFC horde ramp","Horde")
eq(p,1,"faction-specific own ramp");eq(a,6)
p,c,a=F.parse(F.maps.wsg,"enemy flag carrier in middle","Alliance")
eq(p,5);eq(a,7,"Alliance enemy carrier")
eq(F.parse(F.maps.wsg,"enemy fc our ramp?","Alliance"),nil)
eq(F.parse(F.maps.wsg,"inc tunnel","Alliance"),nil)
eq(F.parse(F.maps.wsg,secret,"Alliance"),nil)
eq(F.parse(F.maps.wsg,"our FC at our ramp",nil),nil)
p,c,a=F.parse(F.maps.wsg,"4 inc alliance roof","Horde")
eq(p,7);eq(c,"4");eq(a,nil)
p,c,a=F.parse(F.maps.wsg,"EFC horde roof","Horde")
eq(p,6);eq(a,6)
p,c,a=F.parse(F.maps.wsg,"our flag carrier on enemy roof","Alliance")
eq(p,7);eq(a,6)
eq(F.parse(F.maps.wsg,"EFC roof","Horde"),nil)
eq(F.parse(F.maps.wsg,"4 inc our roof or enemy roof","Horde"),nil)
fire("CHAT_MSG_INSTANCE_CHAT","Enemy flag carrier on our roof!")
fire("CHAT_MSG_INSTANCE_CHAT","Our FC on enemy roof")
fire("CHAT_MSG_INSTANCE_CHAT","3 incoming our roof!")
check(marker(6,6).show and marker(7,7).show,"received roof carrier reports")
check(not marker(6,5).show and not marker(7,2).show,"old positions removed")
eq(badge(6),"3","incoming roof report coexists with flag")
update(14.9);check(marker(6,6).show and marker(7,7).show,"roof reports active before 15 seconds")
update(.2);check(not marker(6,6).show and not marker(7,7).show,"roof flags expire")
eq(badge(6),"","roof incoming expires")
fire("CHAT_MSG_INSTANCE_CHAT","5+ incoming middle!")
eq(badge(5),"5+")
update(15.1);eq(badge(5),"","WSG incoming expires")
eq(F.db.duration,15,"AB/DI duration preserved")
-- Verify macro selection in combat, and faction-unavailable fail-safe.
combat=true
local before=#macros
at(7,6);click(true);cursor(.35,.65);click(false)
eq(#macros,before+1)
eq(macros[#macros],"/i Enemy flag carrier going via our tunnel!")
at(7,6);click(true);cursor(.5,.72);click(false)
eq(macros[#macros],"/i Enemy flag carrier on our roof!")
at(7,7);click(true);cursor(.5,.28);click(false)
eq(macros[#macros],"/i Our flag carrier on enemy roof!")
before=#macros
for _,xy in ipairs({{.5,.605},{.625,.716506},{.75,.5},{.375,.283494}}) do
    at(7,3);click(true);cursor(xy[1],xy[2]);click(false)
    eq(#macros,before,"no callout at center rim or sector border")
end
combat=false
faction=nil;F.refresh()
eq(w.attrs.flagReady,false,"no faction, flags disabled")
before=#macros
at(7,6);click(true);cursor(.35,.65);click(false)
eq(#macros,before,"no ambiguous flag macro")
at(7,4);click(true);cursor(.35,.65);click(false)
eq(macros[#macros],"/i 4 incoming our tunnel!","numbers usable without faction")
-- Map fallback, test simulations and no public output from simulation.
faction="Alliance";zone,uiMap,instance="Unknown",nil,489;F.refresh()
eq(F.key,"wsg","WSG instance fallback")
instance=nil;zone="Warsong Gulch";F.refresh()
eq(F.key,"wsg","WSG name fallback")
zone,kind="", "none";slash("test wsg say")
before=#macros
slash("sim enemyfc");slash("sim ourfc");slash("sim incoming")
local flags=0
for i=1,7 do for a=6,7 do if marker(a,i).show then flags=flags+1 end end end
eq(flags,2,"two local flag reports")
eq(#macros,before,"simulation no chat")
slash("sim reset")
for i=1,7 do
    eq(badge(i),"");check(not marker(6,i).show and not marker(7,i).show)
end
-- Switching back restores the tested AB/DI action labels and hides markers.
slash("test ab")
eq(w.fonts[8].text,"CLEAR");eq(w.fonts[9].text,"OMW")
for i=6,7 do
    check(not w.fonts[8+2*i].show and not w.fonts[9+2*i].show,"roof labels and counts hidden outside WSG")
    check(not marker(6,i).show and not marker(7,i).show,"roof flags hidden outside WSG")
    for a=1,7 do eq(w.attrs["line"..a.."_"..i],nil,"stale roof macro cleared") end
end
slash("off");check(not w.show,"WSG test ends")

-- Settings show/sync without triggering saved-setting changes.
slash("");check(panel.show,"settings open");eq(F.db.scale,1,"settings sync")
eq(F.settings({theme="missing"}).theme,"gold","invalid theme fallback")
eq(F.settings({theme="ornate"}).theme,"ornate","saved theme")
eq(panel.theme.text,"Engraved Gold","theme default")
for _,key in ipairs({"ab","di","wsg"}) do
    slash("test "..key)
    local suffix=key=="ab" and "AB" or key=="di" and "4" or "WSG"
    if key~="wsg" then gesture(3,3) end
    local count=#macros
    for _,theme in ipairs(F.themeOrder) do
        panel.theme.scripts.OnClick()
        panel.themeChoices[theme].scripts.OnClick()
        for i=1,(key=="di" and 4 or 0) do
            local f=w.fonts[8+2*i]
            for _,dx in ipairs({-1,1}) do
                for _,dy in ipairs({-1,1}) do
                    local x=f.anchorX+dx*(f:GetStringWidth()/2+1)
                    local y=f.anchorY+dy*(f.fontSize/2+1)
                    eq(F.hit(.5+x/240,.5+y/240,true,false),7+i,"caption in wedge")
                    check(x*x+y*y<74^2,"caption clears rim")
                end
            end
        end
        eq(F.db.theme,theme,"selected theme")
        if key=="ab" then
            local logs=theme=="classic" and "INV_TradeskillItem_03" or "Logs"
            check(w.textures[16].texture:find(logs,1,true),"Lumber Mill artwork for "..theme)
        end
        eq(panel.theme.text,F.themes[theme].name,"theme label")
        local variant=F.themes[theme].factionSuffixes and faction or ""
        eq(w.textures[1].texture,F.art..F.themes[theme].faces[suffix]..variant)
        if key~="wsg" then
            eq(badge(3),"3","theme preserves reports")
            if theme=="classic" then
                eq(w.textures[14].color[2],1,"classic neutral tint")
                check(w.textures[14].texture:find(key=="ab" and "FarmCorn" or "Spell_Fire_Fire",1,true))
            else check(w.textures[14].color[2]<.5,"active report tinted") end
        else check(not w.textures[14].show,"no WSG objective icons") end
    end
    eq(#macros,count,"theme change silent")
    if key~="wsg" then
        cursor(0,0);update(.1)
        eq(w.textures[10].color[1],.2,"test theme rendered")
    end
end
-- Each variant must be a complete face, including the center and both halves.
for _,key in ipairs({"ab","di","wsg"}) do
    for _,side in ipairs({"Alliance","Horde",false}) do
        faction=side or nil
        slash("test "..key)
        panel.themeChoices.ornate.scripts.OnClick()
        local suffix=F.maps[key].suffix
        local name="Ornate"..suffix..(side or "")
        eq(w.textures[1].texture,F.art..name,"single face "..key)
        local file=assert(io.open("ForeverBattlegroundAlerts/Art/"..name..".tga","rb"))
        eq(file:seek("end"),18+512*512*4,"complete TGA")
        for _,x in ipairs({-95,0,95}) do
            file:seek("set",18+4*(256*512+math.floor(256+x*512/240)))
            local b,g,r,a=file:read(4):byte(1,4)
            eq(a,255,"opaque face pixel")
            if x~=0 then
                local blue=side=="Alliance" or (not side and x<0)
                eq(b>r,blue,"enamel hue "..name)
            end
        end
        file:close()
        for _,color in ipairs({"Horde","Alliance"}) do
            local id="ornate"..color
            panel.themeChoices[id].scripts.OnClick()
            eq(panel.theme.text,color.." Ornate","fixed theme menu label")
            eq(F.settings({theme=id}).theme,id,"fixed theme persists")
            eq(w.textures[1].texture,F.art.."Ornate"..suffix..color,"fixed face "..key)
        end
        for _,id in ipairs({"classic","gold"}) do
            panel.themeChoices[id].scripts.OnClick()
            eq(w.textures[1].texture,F.art..F.themes[id].faces[suffix],"restore "..id)
        end
    end
end
panel.themeChoices.gold.scripts.OnClick()
combat=true;fire("PLAYER_REGEN_DISABLED")
check(not panel.theme.enabled,"theme disabled in combat")
panel.themeChoices.ornate.scripts.OnClick();eq(F.db.theme,"gold")
combat=false;fire("PLAYER_REGEN_ENABLED")
panel.themeChoices.ornate.scripts.OnClick()
F.db.locked=true
panel.defaults.scripts.OnClick()
eq(F.db.locked,false,"restore defaults unlocks position")
eq(F.db.theme,"gold","default theme restored")
print=originalPrint
print("PASS: "..(completed+wsgCombinations).." callout combinations ("..wsgCombinations.." WSG); "..grid.." geometry checks; "..checkCount.." assertions.")
