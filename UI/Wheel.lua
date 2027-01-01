local _, F = ...

local S,wheel,shield,SIZE=F.state,F.wheel,F.shield,F.size
local title,note=F.title,F.note
local configuredTheme,lastAlpha
local function setNote(msg,seconds)
    S.noteUntil=GetTime()+seconds
    note:SetText(msg)
end
local function applyAlpha(over)
    if S.suspended then
        if lastAlpha~=0 then wheel:SetAlpha(0); lastAlpha=0 end
        return
    end
    local alpha=S.held and F.db.drag or over and F.db.hover or F.db.idle
    if next(S.active) or next(S.carriers) then alpha=math.max(alpha,F.db.alertOpacity) end
    if alpha~=lastAlpha then wheel:SetAlpha(alpha); lastAlpha=alpha end
end
local function resetGesture()
    S.held,S.hover=nil,0
end
function wheel:Begin(a)
    if S.suspended or S.moving or a==0 then
        resetGesture()
    else
        S.held,S.hover=a,a
        S.noteUntil=0
    end
    F.paint()
end
function wheel:Cancel()
    if not S.held then return end
    resetGesture()
    setNote("Cancelled",.8)
    F.sound("soundCancel")
    F.paint()
end
function wheel:Commit(a,d,attempted)
    resetGesture()
    if S.suspended or S.moving or not F.key then return end
    if d==0 then
        if F.maps[F.key].flagMode then return end
        F.clearLocal()
        setNote("Local alerts cleared",1.8)
        F.sound("soundSilent")
    else
        local msg=F.currentMessage(a,d)
        if not msg then return end
        if a<=5 then F.setAlert(d,F.actions[a],false)
        elseif F.maps[F.key].flagMode then F.setCarrier(a,d,false)
        elseif a==6 then F.setAlert(d,nil,false) end
        S.flashAction,S.flashTarget,S.flashUntil=a,d,GetTime()+.55
        if S.channel=="LOCAL" then
            print("|cffffce79FBA preview|r  "..msg)
            setNote("Preview: "..msg,2)
        elseif attempted then
            -- The post-handler means the macro was invoked. Chat delivery
            -- still depends on the client/server and group restrictions.
            S.lastOwn,S.ownUntil=msg,GetTime()+1.5
            setNote("Callout: "..msg,2)
        end
        F.sound("soundSent")
    end
    F.paint()
    applyAlpha(wheel:IsMouseOver())
end

local function cursor()
    local x,y=GetCursorPosition()
    local left,bottom=wheel:GetLeft(),wheel:GetBottom()
    if not left or not bottom then return 0 end
    local s=wheel:GetEffectiveScale()
    return F.hit((x/s-left)/SIZE,(y/s-bottom)/SIZE,F.maps[F.key].geometry~="ab",F.maps[F.key].flagMode)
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
    S.suspended=true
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
    if not S.moving then return end
    S.moving=false
    if InCombatLockdown() then
        -- No StartMoving/StopMovingOrSizing on a protected frame. The last
        -- legal manual position is already saved by the update loop.
        suspend()
    else
        savePosition()
        configuredX,configuredY=F.db.x,F.db.y
        F.clearSecure(wheel)
        wheel:SetAttribute("ready",not S.suspended)
    end
end
local moveX,moveY,originX,originY
wheel:HookScript("OnMouseDown",function(_,button)
    if button~="RightButton" or S.held or S.suspended or S.moving or not F.db or
        F.db.locked or InCombatLockdown() or IsMouseButtonDown("LeftButton") then return end
    savePosition()
    moveX,moveY=GetCursorPosition()
    originX,originY=F.db.x,F.db.y
    S.moving=true
    F.clearSecure(wheel)
    wheel:SetAttribute("ready",false)
end)
wheel:HookScript("OnMouseUp",function(_,button)
    if button=="RightButton" then stopMove() end
end)

local elapsed=0
wheel:SetScript("OnUpdate",function(self,dt)
    if S.moving then
        if InCombatLockdown() or not IsMouseButtonDown("RightButton") or F.db.locked then
            stopMove()
        else
            local x,y=GetCursorPosition()
            local scale=UIParent:GetEffectiveScale()
            moveTo(originX+(x-moveX)/scale,originY+(y-moveY)/scale)
            savePosition()
        end
    end
    if S.suspended then return end
    elapsed=elapsed+dt
    if not S.held and elapsed<.08 then return end
    elapsed=0
    -- When release is outside the button, the secure OnClick may not fire.
    -- The next down always replaces the secure held attribute.
    if S.held and not IsMouseButtonDown("LeftButton") then
        self:Cancel()
        if not InCombatLockdown() then F.clearSecure(wheel) end
    end
    local over=self:IsMouseOver()
    S.hover=(S.held or over) and cursor() or 0
    F.paint()
    applyAlpha(over)
end)

function F.redraw()
    if F.db and F.key and not S.suspended then
        F.paint()
        applyAlpha(wheel:IsMouseOver())
    end
end
function F.refresh(force)
    if not F.db or S.leaving then return end
    local live,kind=F.context()
    if kind=="pvp" or kind==nil then F.test=nil; F.output="LOCAL" end
    if F.test and not F.canOutput(F.output) then
        F.output="LOCAL"
        print("FBA  Group unavailable. Test output returned to Local.")
    end
    local key=live or F.test
    local out=live and "INSTANCE_CHAT" or F.output
    local nextMode=live and "live" or F.test and "test" or nil
    local nextFaction=key and F.maps[key].flagMode and F.playerFaction() or nil
    local db=F.db
    local changed=force or F.pending or F.key~=key or F.faction~=nextFaction or S.channel~=out or
        S.mode~=nextMode or configuredScale~=db.scale or configuredX~=db.x or configuredY~=db.y
    if not changed then syncOptions(); return end
    if InCombatLockdown() then
        stopMove()
        suspend()
        syncOptions()
        return
    end
    stopMove()
    S.suspended=false
    F.pending=nil
    shield:Hide()
    if F.key~=key or S.mode~=nextMode or F.faction~=nextFaction then
        F.clearLocal()
        S.noteUntil=0
        note:SetText("")
        S.lastOwn,S.ownUntil=nil,0
    end
    local oldKey,oldFaction=F.key,F.faction
    F.key,F.faction,S.channel,S.mode=key,nextFaction,out,nextMode
    resetGesture()
    F.clearSecure(wheel)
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
    if oldKey~=key or oldFaction~=F.faction or configuredTheme~=db.theme then configuredTheme=db.theme; F.layout(key) end
    local titleText=live and F.maps[key].name or "TEST  /  "..F.maps[key].name.."  /  "..out
    if key and F.maps[key].flagMode then titleText=titleText.."  /  "..(F.faction or "Faction unavailable") end
    title:SetText(titleText)
    F.prepareActions(wheel,key,out,live)
    wheel:Show()
    F.paint()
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
    if not F.test or S.mode~="test" or S.suspended or not F.key then
        print("FBA  Select a test map first.")
        return
    end
    if which=="reset" then
        F.clearLocal()
        setNote("Simulated alerts cleared",1.5)
    elseif which=="enemyfc" or which=="ourfc" then
        if not F.maps[F.key].flagMode or not F.faction then print("FBA  Carrier simulation requires a WSG test and known faction."); return end
        local map=F.maps[F.key]
        local a=F.flagAction(which=="enemyfc",F.faction)
        local msg=F.message(a,map[math.random(#map)][1],F.key,F.faction)
        local d,_,flag=F.parse(map,msg,F.faction)
        if d and flag then F.setCarrier(flag,d,true) end
        setNote("Simulated report (local only)",1.5)
    else
        local map=F.maps[F.key]
        local i=math.random(#map)
        if which=="clear" then
            local options={}
            for k in pairs(S.active) do options[#options+1]=k end
            if #options==0 then print("FBA  No active test alerts to clear."); return end
            i=options[math.random(#options)]
            local msg=map.flagMode and (map[i][1].." clear!") or F.message(6,map[i][1])
            local d,count=F.parse(map,msg,F.faction)
            if d then F.setAlert(d,count,true) end
        else
            local num=which=="multiple" and 3 or 1
            for _=1,num do
                local msg=F.message(math.random(5),map[i][1],F.key,F.faction)
                local d,count=F.parse(map,msg,F.faction)
                if d then F.setAlert(d,count,true) end
                i=i%#map+1
            end
        end
        setNote("Simulated report (local only)",1.5)
    end
    F.redraw()
end


F.stopMove,F.suspend,F.resetGesture,F.syncPanel=stopMove,suspend,resetGesture,syncOptions
