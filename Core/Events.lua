local _, F = ...

local S,wheel,shield=F.state,F.wheel,F.shield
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
        if F.key and S.mode=="live" and not S.suspended and type(msg)=="string" then
            local own=guid and F.public(UnitGUID("player"))==guid
            if not own and not (msg==S.lastOwn and GetTime()<S.ownUntil) then
                local i,count,flag=F.parse(F.maps[F.key],msg,F.faction)
                if i then
                    if flag then F.setCarrier(flag,i,true) else F.setAlert(i,count,true) end
                    F.redraw()
                end
            end
        end
    elseif ev=="PLAYER_LEAVING_WORLD" then
        S.leaving=true
        F.stopMove()
        F.clearLocal()
        F.resetGesture()
        if InCombatLockdown() then F.suspend()
        else
            F.clearSecure(wheel)
            wheel:SetAttribute("ready",false)
            wheel:Hide()
            shield:Hide()
            F.pending=true
        end
    elseif ev=="PLAYER_ENTERING_WORLD" then
        S.leaving=false
        F.clearLocal()
        S.noteUntil=0
        S.lastOwn,S.ownUntil=nil,0
        F.refresh(true)
        C_Timer.After(1,function() F.refresh() end)
    elseif ev=="PLAYER_REGEN_DISABLED" then
        F.stopMove()
        F.syncPanel()
    elseif ev=="PLAYER_REGEN_ENABLED" then
        if F.pending then F.refresh(true) else F.syncPanel() end
    else
        F.refresh()
    end
end)
