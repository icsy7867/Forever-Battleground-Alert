local _, F = ...
local art="Interface\\AddOns\\ForeverBattlegroundAlerts\\Art\\"
local SIZE=240
local MAX_DEST=F.maxDestinations
local wheel=CreateFrame("Button","ForeverBattlegroundAlertsWheel",UIParent,
    "SecureActionButtonTemplate,SecureHandlerBaseTemplate")
wheel:Hide()
wheel:SetSize(SIZE,SIZE)
wheel:SetClampedToScreen(true)
wheel:SetFrameStrata("MEDIUM")
wheel:EnableMouse(true)
wheel:RegisterForClicks("LeftButtonDown","LeftButtonUp")
wheel:SetAttribute("useOnKeyDown",false)
wheel:SetAttribute("ready",false)
SecureHandlerWrapScript(wheel,"OnClick",wheel,F.click,F.clickPost)

-- Independent, unprotected mouse shield. It is only used when the old secure
-- wheel must wait for combat to end before it can be hidden/reconfigured.
-- Do not parent or anchor it to the secure button.
local shield=CreateFrame("Frame",nil,UIParent)
shield:SetFrameStrata("MEDIUM")
shield:SetFrameLevel(wheel:GetFrameLevel()+10)
shield:EnableMouse(true)
shield:Hide()

local function text(size,x,y)
    local t=wheel:CreateFontString(nil,"OVERLAY")
    t:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE")
    t:SetPoint("CENTER",wheel,"CENTER",x,y)
    t:SetTextColor(1,.9,.66)
    return t
end
local function texture(layer,size)
    local t=wheel:CreateTexture(nil,layer)
    t:SetSize(size,size)
    t:SetPoint("CENTER")
    return t
end
local face=texture("BACKGROUND",SIZE)
local title=text(12,0,131)
local note=text(14,0,-134)
local words,mask,icons,names,badges={},{},{},{},{}
for i=1,7+MAX_DEST do
    mask[i]=texture("BORDER",SIZE)
    mask[i]:Hide()
    if i<=7 then
        local x,y=F.vector(7,i)
        words[i]=text(i<=5 and 24 or 13,x*97,y*97)
        words[i]:SetText(F.actions[i])
        mask[i]:SetTexture(art.."O"..i)
    else
        local j=i-7
        icons[j]=texture("ARTWORK",26)
        names[j]=text(12,0,0)
        badges[j]=text(15,0,0)
        badges[j]:SetTextColor(1,.75,.28)
    end
end
local center=texture("BORDER",51)
local focusMasks={}
for i=1,MAX_DEST do
    focusMasks[i]=texture("BORDER",SIZE)
    focusMasks[i]:SetDrawLayer("BORDER",3)
    focusMasks[i]:Hide()
end
center:SetDrawLayer("BORDER",1)
mask[12]:SetDrawLayer("BORDER",2)
center:SetTexture(art.."Center")
local function place(obj,x,y)
    obj:ClearAllPoints()
    obj:SetPoint("CENTER",wheel,"CENTER",x,y)
end
-- WSG flag buttons and temporary carrier markers are visual regions only.
local flagIcons, flagMarkers, countBacks = {}, {[6]={},[7]={}}, {}
local flagColors={[6]={1,.46,.35},[7]={.40,.78,1}}
for a=6,7 do
    local t=texture("ARTWORK",27)
    t:SetTexture(art.."Flag"..F.flagFaction[a])
    t:Hide()
    flagIcons[a]=t
    for i=1,MAX_DEST do
        local marker=text(10,0,0)
        marker:SetFont(STANDARD_TEXT_FONT,10,"THICKOUTLINE")
        local c=flagColors[a]; marker:SetTextColor(c[1],c[2],c[3])
        marker:Hide()
        flagMarkers[a][i]=marker
    end
end
for i=1,MAX_DEST do
    local bg=texture("ARTWORK",26)
    bg:SetSize(28,18)
    bg:SetColorTexture(.05,.04,.03,.95)
    bg:Hide()
    countBacks[i]=bg
end
-- Reserve a compact, centered row for both carrier labels. Measure the
-- actual glyphs (the wider EFC label changes sides with faction); no fixed
-- offsets into the neighboring wedge, and no anchor changes during combat.
local function layoutCarrierPair(i,x,y,maxWidth)
    local left,right=flagMarkers[7][i],flagMarkers[6][i]
    local size=9
    local function measure(marker,a)
        local label=F.flagName(a,F.faction)=="Our flag carrier" and "FC" or "EFC"
        marker:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE")
        marker:SetText(label)
        local width=marker:GetStringWidth()
        if not width or width<=0 then width=#label*size*.65 end
        return math.ceil(width)+2 -- outline padding
    end
    local lw,rw=measure(left,7),measure(right,6)
    while lw+rw+1>maxWidth and size>7 do
        size=size-.5
        lw,rw=measure(left,7),measure(right,6)
    end
    local total=lw+rw+1
    place(left,x-total/2+lw/2,y)
    place(right,x+total/2-rw/2,y)
end

local configuredTheme
local function layout(key)
    local wsg=key=="wsg"
    local pattern=wsg and "wsg" or key=="ab" and "ab" or 4
    local suffix=wsg and "WSG" or key=="ab" and "AB" or "4"
    configuredTheme=F.db.theme
    local ornate=configuredTheme=="ornate"
    face:SetTexture(art..(ornate and "Ornate" or "Wheel")..suffix)
    local centerSize=51
    center:SetSize(centerSize,centerSize)
    center:SetTexture(art..(ornate and "OrnateCenter" or "Center"))
    center:Show()
    for a=6,7 do
        local x,y=F.vector(7,a)
        place(flagIcons[a],x*97,y*97+7)
        flagIcons[a]:SetShown(wsg)
        place(words[a],x*97,y*97+(wsg and -13 or 0))
        words[a]:SetFont(STANDARD_TEXT_FONT,wsg and 11 or 13,"OUTLINE")
        words[a]:SetText(wsg and (F.flagName(a,F.faction)=="Enemy flag carrier" and "EFC" or F.faction and "FC" or "?") or F.actions[a])
        words[a]:SetTextColor(1,.9,.66)
        for i=1,MAX_DEST do
            flagMarkers[a][i]:Hide()
        end
    end
    local map=F.maps[key]
    -- Hide the WSG-only destinations when returning to AB or DI.
    for i=#map+1,MAX_DEST do
        names[i]:Hide(); icons[i]:Hide(); badges[i]:Hide()
        countBacks[i]:Hide(); mask[i+7]:Hide(); focusMasks[i]:Hide()
        for a=6,7 do flagMarkers[a][i]:Hide() end
    end
    for i,b in ipairs(map) do
        local x,y=F.vector(pattern,i)
        x,y=x*50,y*50
        if i==5 then x,y=0,0 end
        place(icons[i],x,y+5)
        icons[i]:SetShown(not wsg)
        if not wsg then
            local path=art..b[3]
            if configuredTheme=="classic" then
                local icon=F.classicIcons[key][i]
                path=icon=="FarmCorn" and art..icon or "Interface\\Icons\\"..icon
            end
            icons[i]:SetTexture(path)
            icons[i]:SetVertexColor(1,1,1,1)
        end
        names[i]:SetFont(STANDARD_TEXT_FONT,wsg and 10 or 12,"OUTLINE")
        names[i]:SetText(b[2])
        names[i]:Show()
        badges[i]:Show()
        badges[i]:SetFont(STANDARD_TEXT_FONT,wsg and (i==5 and 12 or 13) or 15,wsg and "THICKOUTLINE" or "OUTLINE")
        if wsg then
            badges[i]:SetTextColor(1,1,1)
            local labelX,labelY,badgeX,badgeY,flagX,flagY
            if i==5 then
                -- Keep MID centered even while the count and both carriers
                -- are present; the upper and lower rows live inside its rim.
                labelX,labelY=0,0
                badgeX,badgeY=0,13
                flagX,flagY=0,-12
            elseif i==6 or i==7 then
                local sy=y>0 and 1 or -1
                labelX,labelY=0,sy*49
                badgeX,badgeY=0,sy*32
                flagX,flagY=0,sy*65
            else
                -- Use separate count and carrier rows. The old three-across
                -- arrangement pushed FC/EFC over the radial and inner borders.
                local sx=x>0 and 1 or -1
                local sy=y>0 and 1 or -1
                labelX,labelY=sx*43,sy*37
                badgeX,badgeY=sx*49,sy*20.5
                flagX,flagY=sx*49,sy*8.5
            end
            place(names[i],labelX,labelY)
            place(badges[i],badgeX,badgeY)
            countBacks[i]:SetSize(i==5 and 24 or 26,12)
            place(countBacks[i],badgeX,badgeY)
            layoutCarrierPair(i,flagX,flagY,i==5 and 32 or 36)
        else
            place(names[i],x,y-13)
            place(badges[i],x+13,y+12)
            badges[i]:SetTextColor(1,.75,.28)
            countBacks[i]:Hide()
        end
        local m=mask[i+7]
        if i==5 then
            m:SetSize(centerSize,centerSize)
            m:SetTexture(art.."CenterHighlight")
            focusMasks[i]:SetSize(centerSize,centerSize)
            focusMasks[i]:SetTexture(art.."CenterFocus")
        else
            local maskSuffix=wsg and "WSG" or suffix
            m:SetSize(SIZE,SIZE)
            m:SetTexture(art.."I"..maskSuffix..i)
            focusMasks[i]:SetSize(SIZE,SIZE)
            focusMasks[i]:SetTexture(art.."F"..maskSuffix..i)
        end
    end
end

local active,held,hover,channel,mode={ },nil,0,nil,nil
local carriers={} -- keyed by physical flag action, one last location per flag
local noteUntil,flashUntil,flashTarget,flashAction=0,0,nil,nil
local moving,suspended,leaving=false,false,false
local lastOwn,ownUntil=nil,0
local lastAlpha=nil
local soundKeys={
    soundSent="IG_MAINMENU_OPTION_CHECKBOX_ON", soundIncoming="IG_MAINMENU_OPEN",
    soundClear="IG_MAINMENU_OPTION_CHECKBOX_ON", soundCancel="IG_MAINMENU_CLOSE",
    soundSilent="IG_MAINMENU_CLOSE"
}
local function sound(key)
    if not F.db[key] or not PlaySound then return end
    local id=SOUNDKIT and SOUNDKIT[soundKeys[key]] or 856
    pcall(PlaySound,id)
end
local function setNote(msg,seconds)
    noteUntil=GetTime()+seconds
    note:SetText(msg)
end
local function clearLocal()
    active={}
    carriers={}
    flashUntil,flashTarget=0,nil
end
local function setAlert(i,count,received)
    local old=active[i]
    if count then
        active[i]={value=count,time=GetTime()}
        if received and (not old or old.value~=count) then sound("soundIncoming") end
    else
        active[i]=nil
        if received and old then sound("soundClear") end
    end
end
local function duration()
    return F.key=="wsg" and F.db.wsgDuration or F.db.duration
end
local function setCarrier(a,d,received)
    local old=carriers[a]
    carriers[a]={dest=d,time=GetTime()}
    if received and (not old or old.dest~=d) then sound("soundIncoming") end
end
local function ageAlerts(now)
    local life=duration()
    for i,a in pairs(active) do
        if now-a.time>=life then active[i]=nil end
    end
    for a,report in pairs(carriers) do
        if now-report.time>=life then carriers[a]=nil end
    end
end
local function currentMessage(a,d)
    return F.message(a,F.maps[F.key][d][1],F.key,F.faction)
end
local function highlight(t,r,g,b,a)
    t:SetVertexColor(r,g,b,a)
    t:Show()
end
-- Tint the grayscale artwork independently of the count and wedge.
local function tintObjective(icon,selected,flash,alert,strength,over)
    local r,g,b=.93,.75,.44
    if selected then r,g,b=1,.88,.32
    elseif flash and flashAction==6 then r,g,b=.39,1,.58
    elseif flash and flashAction==7 then r,g,b=.40,.82,1
    elseif alert then
        local amount=held==6 and 1 or strength
        r,g,b=r+.07*amount,g-.47*amount,b-.31*amount
    elseif held then r,g,b=.68,.52,.34
    elseif over then r,g,b=1,.96,.79 end
    icon:SetVertexColor(r,g,b,1)
end
local function paint(now)
    if not F.key or suspended then return end
    now=now or GetTime()
    ageAlerts(now)
    local wsg=F.key=="wsg"
    local life=duration()
    local silent=not wsg and held==6 and hover==7
    if not wsg then words[7]:SetText(held==6 and "SILENT" or "OMW") end
    for i=1,7 do
        local choice=i==held or silent and i==7 or not held and hover==i
        if choice then
            if wsg and flagColors[i] then local c=flagColors[i]; highlight(mask[i],c[1],c[2],c[3],1)
            else highlight(mask[i],1,.83,.33,1) end
        elseif not wsg and held==6 and i==7 then highlight(mask[i],.7,.78,.85,.75)
        elseif held then highlight(mask[i],.10,.08,.06,.55)
        else mask[i]:Hide() end
        words[i]:SetAlpha((not held or choice or not wsg and held==6 and i==7) and 1 or .55)
        if wsg and flagIcons[i] then
            flagIcons[i]:SetAlpha(F.faction and ((not held or choice) and 1 or .45) or .25)
        end
    end
    for i=1,#F.maps[F.key] do
        local t=mask[i+7]
        local focus=focusMasks[i]
        focus:Hide()
        local selected=held and hover==i+7
        local flash=flashTarget==i and now<flashUntil
        local a=active[i]
        local strength=a and (F.db.fade and math.max(.3,1-(now-a.time)/life*.7) or 1)
        local carrierHere=false
        for flag=6,7 do
            local report=carriers[flag]
            local here=wsg and report and report.dest==i
            local marker=flagMarkers[flag][i]
            if here then
                carrierHere=true
                marker:SetText(F.flagName(flag,F.faction)=="Enemy flag carrier" and "EFC" or "FC")
                marker:SetAlpha(F.db.fade and math.max(.65,1-(now-report.time)/life*.35) or 1)
                marker:Show()
            else marker:Hide() end
        end
        if selected or flash then
            t:Hide()
            local action=selected and held or flashAction
            if wsg and flagColors[action] then
                local c=flagColors[action]; highlight(focus,c[1],c[2],c[3],1)
            elseif action==6 then highlight(focus,.35,1,.60,1)
            elseif action==7 then highlight(focus,.35,.78,1,1)
            else highlight(focus,1,.76,.26,1) end
        elseif a then
            if wsg then highlight(focus,1,.55,.22,math.max(.65,strength))
            else highlight(t,1,.32,.16,held==6 and 1 or strength*.86) end
            if wsg then t:Hide() end
        elseif carrierHere then
            -- Independent text markers disambiguate when both carriers share a sector.
            highlight(t,.80,.82,.89,.75)
        elseif held then highlight(t,.10,.08,.06,.55)
        else t:Hide() end
        badges[i]:SetText(a and a.value or "")
        badges[i]:SetAlpha(wsg and 1 or (held==6 or selected) and 1 or strength or 1)
        countBacks[i]:SetShown(wsg and a~=nil)
        if not wsg and configuredTheme~="classic" then tintObjective(icons[i],selected,flash,a,strength,hover==i+7) end
        icons[i]:SetAlpha((not held or selected or a) and 1 or .55)
        names[i]:SetAlpha((not held or selected or a or carrierHere) and 1 or .55)
        names[i]:SetTextColor(1,selected and 1 or .9,selected and 1 or .66)
    end
    if held then
        if silent then note:SetText("Clear all locally")
        elseif hover>7 then note:SetText(currentMessage(held,hover-7) or "Faction unavailable")
        elseif hover==0 then note:SetText("Release here to cancel")
        else note:SetText(wsg and "Drag to a location" or "Drag to an objective") end
    elseif now>=noteUntil then
        local a=hover>7 and active[hover-7]
        if hover>7 then
            local detail=F.maps[F.key][hover-7][1]
            if a then detail=detail.."  |  "..math.max(0,math.ceil(life-(now-a.time))).."s" end
            for flag=6,7 do
                local report=carriers[flag]
                if report and report.dest==hover-7 then
                    local short=F.flagName(flag,F.faction)=="Enemy flag carrier" and "EFC" or "FC"
                    detail=detail.."  |  "..short.." "..math.max(0,math.ceil(life-(now-report.time))).."s"
                end
            end
            note:SetText(detail)
        elseif wsg and flagIcons[hover] then
            note:SetText(F.flagName(hover,F.faction) or "Faction unavailable")
        else note:SetText("") end
    end
end
local function applyAlpha(over)
    if suspended then
        if lastAlpha~=0 then wheel:SetAlpha(0); lastAlpha=0 end
        return
    end
    local alpha=held and F.db.drag or over and F.db.hover or F.db.idle
    if next(active) or next(carriers) then alpha=math.max(alpha,F.db.alertOpacity) end
    if alpha~=lastAlpha then wheel:SetAlpha(alpha); lastAlpha=alpha end
end
local function resetGesture()
    held,hover=nil,0
end
function wheel:Begin(a)
    if suspended or moving or a==0 then
        resetGesture()
    else
        held,hover=a,a
        noteUntil=0
    end
    paint()
end
function wheel:Cancel()
    if not held then return end
    resetGesture()
    setNote("Cancelled",.8)
    sound("soundCancel")
    paint()
end
function wheel:Commit(a,d,attempted)
    resetGesture()
    if suspended or moving or not F.key then return end
    if d==0 then
        if F.key=="wsg" then return end
        clearLocal()
        setNote("Local alerts cleared",1.8)
        sound("soundSilent")
    else
        local msg=currentMessage(a,d)
        if not msg then return end
        if a<=5 then setAlert(d,F.actions[a],false)
        elseif F.key=="wsg" then setCarrier(a,d,false)
        elseif a==6 then setAlert(d,nil,false) end
        flashAction,flashTarget,flashUntil=a,d,GetTime()+.55
        if channel=="LOCAL" then
            print("|cffffce79FBA preview|r  "..msg)
            setNote("Preview: "..msg,2)
        elseif attempted then
            -- The post-handler means the macro was invoked. Chat delivery
            -- still depends on the client/server and group restrictions.
            lastOwn,ownUntil=msg,GetTime()+1.5
            setNote("Callout: "..msg,2)
        end
        sound("soundSent")
    end
    paint()
    applyAlpha(wheel:IsMouseOver())
end

local function cursor()
    local x,y=GetCursorPosition()
    local left,bottom=wheel:GetLeft(),wheel:GetBottom()
    if not left or not bottom then return 0 end
    local s=wheel:GetEffectiveScale()
    return F.hit((x/s-left)/SIZE,(y/s-bottom)/SIZE,F.key~="ab",F.key=="wsg")
end
local function clearSecure()
    -- Called only while out of combat.
    wheel:SetAttribute("held",0)
    wheel:SetAttribute("type1",nil)
    wheel:SetAttribute("macrotext1",nil)
    wheel:SetAttribute("commitA",nil)
    wheel:SetAttribute("commitD",nil)
end
local function syncOptions()
    if F.syncOptions then F.syncOptions() end
end
local function showShield()
    if not wheel:IsShown() then return end
    local x,y=wheel:GetCenter()
    if not x or not y then return end
    local scale=wheel:GetEffectiveScale()/UIParent:GetEffectiveScale()
    shield:ClearAllPoints()
    shield:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x*scale,y*scale)
    shield:SetSize(SIZE*scale,SIZE*scale)
    shield:Show()
end
local function suspend()
    F.pending=true
    suspended=true
    resetGesture()
    showShield()
    applyAlpha(false)
end
local function savePosition()
    local x,y=wheel:GetCenter()
    local u,v=UIParent:GetCenter()
    if x and y and u and v then
        local scale=wheel:GetEffectiveScale()/UIParent:GetEffectiveScale()
        F.db.x,F.db.y=x*scale-u,y*scale-v
    end
end
local configuredScale,configuredX,configuredY
local function moveTo(x,y)
    local scale=F.db.scale
    wheel:ClearAllPoints()
    wheel:SetPoint("CENTER",UIParent,"CENTER",x/scale,y/scale)
end
local function stopMove()
    if not moving then return end
    moving=false
    if InCombatLockdown() then
        -- No StartMoving/StopMovingOrSizing on a protected frame. The last
        -- legal manual position is already saved by the update loop.
        suspend()
    else
        savePosition()
        configuredX,configuredY=F.db.x,F.db.y
        clearSecure()
        wheel:SetAttribute("ready",not suspended)
    end
end
local moveX,moveY,originX,originY
wheel:HookScript("OnMouseDown",function(_,button)
    if button~="RightButton" or held or suspended or moving or not F.db or
        F.db.locked or InCombatLockdown() or IsMouseButtonDown("LeftButton") then return end
    savePosition()
    moveX,moveY=GetCursorPosition()
    originX,originY=F.db.x,F.db.y
    moving=true
    clearSecure()
    wheel:SetAttribute("ready",false)
end)
wheel:HookScript("OnMouseUp",function(_,button)
    if button=="RightButton" then stopMove() end
end)

local elapsed=0
wheel:SetScript("OnUpdate",function(self,dt)
    if moving then
        if InCombatLockdown() or not IsMouseButtonDown("RightButton") or F.db.locked then
            stopMove()
        else
            local x,y=GetCursorPosition()
            local scale=UIParent:GetEffectiveScale()
            moveTo(originX+(x-moveX)/scale,originY+(y-moveY)/scale)
            savePosition()
        end
    end
    if suspended then return end
    elapsed=elapsed+dt
    if not held and elapsed<.08 then return end
    elapsed=0
    -- When release is outside the button, the secure OnClick may not fire.
    -- The next down always replaces the secure held attribute.
    if held and not IsMouseButtonDown("LeftButton") then
        self:Cancel()
        if not InCombatLockdown() then clearSecure() end
    end
    local over=self:IsMouseOver()
    hover=(held or over) and cursor() or 0
    paint()
    applyAlpha(over)
end)

function F.redraw()
    if F.db and F.key and not suspended then
        paint()
        applyAlpha(wheel:IsMouseOver())
    end
end
function F.refresh(force)
    if not F.db or leaving then return end
    local live,kind=F.context()
    if kind=="pvp" or kind==nil then F.test=nil; F.output="LOCAL" end
    if F.test and not F.canOutput(F.output) then
        F.output="LOCAL"
        print("FBA  Group unavailable. Test output returned to Local.")
    end
    local key=live or F.test
    local out=live and "INSTANCE_CHAT" or F.output
    local nextMode=live and "live" or F.test and "test" or nil
    local nextFaction=key=="wsg" and F.playerFaction() or nil
    local db=F.db
    local changed=force or F.pending or F.key~=key or F.faction~=nextFaction or channel~=out or
        mode~=nextMode or configuredScale~=db.scale or configuredX~=db.x or configuredY~=db.y
    if not changed then syncOptions(); return end
    if InCombatLockdown() then
        stopMove()
        suspend()
        syncOptions()
        return
    end
    stopMove()
    suspended=false
    F.pending=nil
    shield:Hide()
    if F.key~=key or mode~=nextMode or F.faction~=nextFaction then
        clearLocal()
        noteUntil=0
        note:SetText("")
        lastOwn,ownUntil=nil,0
    end
    local oldKey,oldFaction=F.key,F.faction
    F.key,F.faction,channel,mode=key,nextFaction,out,nextMode
    resetGesture()
    clearSecure()
    wheel:SetAttribute("ready",false)
    if not key then
        wheel:Hide()
        lastAlpha=nil
        syncOptions()
        return
    end
    wheel:SetScale(db.scale)
    moveTo(db.x,db.y)
    savePosition()
    configuredScale,configuredX,configuredY=db.scale,db.x,db.y
    if oldKey~=key or oldFaction~=F.faction or configuredTheme~=db.theme then layout(key) end
    local titleText=live and F.maps[key].name or "TEST  /  "..F.maps[key].name.."  /  "..out
    if key=="wsg" then titleText=titleText.."  /  "..(F.faction or "Faction unavailable") end
    title:SetText(titleText)
    wheel:SetAttribute("diagonal",key~="ab")
    wheel:SetAttribute("isWSG",key=="wsg")
    wheel:SetAttribute("flagReady",F.faction~=nil)
    for i=1,MAX_DEST do
        local b=F.maps[key][i]
        for a=1,7 do
            local msg=b and F.message(a,b[1],key,F.faction)
            local line=out~="LOCAL" and msg and F.prefix[out]..(live and "" or "[TEST] ")..msg or nil
            wheel:SetAttribute("line"..a.."_"..i,line)
        end
    end
    wheel:SetAttribute("ready",true)
    wheel:Show()
    paint()
    applyAlpha(false)
    syncOptions()
end
function F.testMode(key,out)
    if InCombatLockdown() then print("FBA  Change test mode after combat."); return end
    local _,kind=F.context()
    if key and (kind=="pvp" or kind==nil) then
        print("FBA  Test mode is available outside battlegrounds.")
        return
    end
    if key and not F.canOutput(out) then
        print("FBA  Join the selected group before enabling its test output.")
        out="LOCAL"
    end
    F.test,F.output=key,out or "LOCAL"
    F.refresh()
end
function F.simulate(which)
    if not F.test or mode~="test" or suspended or not F.key then
        print("FBA  Select a test map first.")
        return
    end
    if which=="reset" then
        clearLocal()
        setNote("Simulated alerts cleared",1.5)
    elseif which=="enemyfc" or which=="ourfc" then
        if F.key~="wsg" or not F.faction then print("FBA  Carrier simulation requires a WSG test and known faction."); return end
        local map=F.maps[F.key]
        local a=F.flagAction(which=="enemyfc",F.faction)
        local msg=F.message(a,map[math.random(#map)][1],F.key,F.faction)
        local d,_,flag=F.parse(map,msg,F.faction)
        if d and flag then setCarrier(flag,d,true) end
        setNote("Simulated report (local only)",1.5)
    else
        local map=F.maps[F.key]
        local i=math.random(#map)
        if which=="clear" then
            local options={}
            for k in pairs(active) do options[#options+1]=k end
            if #options==0 then print("FBA  No active test alerts to clear."); return end
            i=options[math.random(#options)]
            local msg=map.flagMode and (map[i][1].." clear!") or F.message(6,map[i][1])
            local d,count=F.parse(map,msg,F.faction)
            if d then setAlert(d,count,true) end
        else
            local num=which=="multiple" and 3 or 1
            for _=1,num do
                local msg=F.message(math.random(5),map[i][1],F.key,F.faction)
                local d,count=F.parse(map,msg,F.faction)
                if d then setAlert(d,count,true) end
                i=i%#map+1
            end
        end
        setNote("Simulated report (local only)",1.5)
    end
    F.redraw()
end

local events=CreateFrame("Frame")
for _,ev in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD",
    "ZONE_CHANGED_NEW_AREA","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","GROUP_ROSTER_UPDATE",
    "CHAT_MSG_INSTANCE_CHAT","CHAT_MSG_INSTANCE_CHAT_LEADER",
    "CHAT_MSG_RAID","CHAT_MSG_RAID_LEADER","CHAT_MSG_PARTY","CHAT_MSG_PARTY_LEADER"}) do
    events:RegisterEvent(ev)
end
events:SetScript("OnEvent",function(_,ev,...)
    if ev=="PLAYER_LOGIN" then
        F.init()
        F.refresh(true)
    elseif ev:find("^CHAT_MSG") then
        local msg,_,_,_,_,_,_,_,_,_,_,guid=...
        msg,guid=F.public(msg),F.public(guid)
        if F.key and mode=="live" and not suspended and type(msg)=="string" then
            local own=guid and F.public(UnitGUID("player"))==guid
            if not own and not (msg==lastOwn and GetTime()<ownUntil) then
                local i,count,flag=F.parse(F.maps[F.key],msg,F.faction)
                if i then
                    if flag then setCarrier(flag,i,true) else setAlert(i,count,true) end
                    F.redraw()
                end
            end
        end
    elseif ev=="PLAYER_LEAVING_WORLD" then
        leaving=true
        stopMove()
        clearLocal()
        resetGesture()
        if InCombatLockdown() then suspend()
        else
            clearSecure()
            wheel:SetAttribute("ready",false)
            wheel:Hide()
            shield:Hide()
            F.pending=true
        end
    elseif ev=="PLAYER_ENTERING_WORLD" then
        leaving=false
        clearLocal()
        noteUntil=0
        lastOwn,ownUntil=nil,0
        F.refresh(true)
        C_Timer.After(1,function() F.refresh() end)
    elseif ev=="PLAYER_REGEN_DISABLED" then
        stopMove()
        syncOptions()
    elseif ev=="PLAYER_REGEN_ENABLED" then
        if F.pending then F.refresh(true) else syncOptions() end
    else
        F.refresh()
    end
end)
