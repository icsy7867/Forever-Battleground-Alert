local _, F = ...

local S=F.state
S.active,S.carriers={},{}
local soundKeys={
    soundSent="IG_MAINMENU_OPTION_CHECKBOX_ON", soundIncoming="IG_MAINMENU_OPEN",
    soundClear="IG_MAINMENU_OPTION_CHECKBOX_ON", soundCancel="IG_MAINMENU_CLOSE",
    soundSilent="IG_MAINMENU_CLOSE"
}
function F.sound(key)
    if not F.db[key] or not PlaySound then return end
    local id=SOUNDKIT and SOUNDKIT[soundKeys[key]] or 856
    pcall(PlaySound,id)
end
function F.clearLocal()
    S.active={}
    S.carriers={}
    S.flashUntil,S.flashTarget=0,nil
end
function F.setAlert(i,count,received)
    local old=S.active[i]
    if count then
        S.active[i]={value=count,time=GetTime()}
        if received and (not old or old.value~=count) then F.sound("soundIncoming") end
    else
        S.active[i]=nil
        if received and old then F.sound("soundClear") end
    end
end
function F.duration()
    return F.maps[F.key].flagMode and F.db.wsgDuration or F.db.duration
end
function F.setCarrier(a,d,received)
    local old=S.carriers[a]
    S.carriers[a]={dest=d,time=GetTime()}
    if received and (not old or old.dest~=d) then F.sound("soundIncoming") end
end
function F.ageAlerts(now)
    local life=F.duration()
    for i,a in pairs(S.active) do
        if now-a.time>=life then S.active[i]=nil end
    end
    for a,report in pairs(S.carriers) do
        if now-report.time>=life then S.carriers[a]=nil end
    end
end
function F.currentMessage(a,d)
    return F.message(a,F.maps[F.key][d][1],F.key,F.faction)
end
