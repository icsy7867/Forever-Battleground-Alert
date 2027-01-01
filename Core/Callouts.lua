local _, F = ...

-- Action 6 is the red Horde flag, action 7 the blue Alliance flag.
-- A character's own flag can only be carried by the opposing team.
F.flagFaction = {[6]="Horde",[7]="Alliance"}
function F.playerFaction()
    local faction=UnitFactionGroup and F.public(UnitFactionGroup("player"))
    if faction=="Horde" or faction=="Alliance" then return faction end
end
function F.flagName(a,faction)
    if not F.flagFaction[a] or not (faction=="Horde" or faction=="Alliance") then return end
    return F.flagFaction[a]==faction and "Enemy flag carrier" or "Our flag carrier"
end
function F.flagAction(enemy,faction)
    if faction~="Horde" and faction~="Alliance" then return end
    if (faction=="Horde")==enemy then return 6 end
    return 7
end
function F.message(a, base, key, faction)
    if F.maps[key] and F.maps[key].flagMode then
        local location=base:lower()
        if a<=5 then return F.actions[a].." incoming "..location.."!" end
        local carrier=F.flagName(a,faction)
        if not carrier then return nil end
        return carrier..(base=="Middle" and " in " or base:find("Roof",1,true) and " on " or " going via ")..location.."!"
    end
    if a == 6 then return base.." all clear!" end
    if a == 7 then return "OMW to "..base.."!" end
    return F.actions[a].." incoming "..base.."!"
end

function F.parse(map,msg,faction)
    msg=F.public(msg)
    if type(msg)~="string" or type(map)~="table" then return end
    local raw=msg:lower()
    if raw:find("?",1,true) or raw:find("[test]",1,true) then return end
    -- Normalize compact callouts and counts, without stripping the + in 5+.
    raw=raw:gsub("(%d)(%a)","%1 %2"):gsub("(%a)(%d)","%1 %2")
    raw=raw:gsub("(%d)%s+%+","%1+")
    local s=" "..raw:gsub("[^%w+]"," "):gsub("%s+"," ").." "
    for _,word in ipairs({"no","not","never","none","isnt","isn","aren","dont","don","any","maybe","think","was","were","can","could","should","if","need","omw"}) do
        if s:find(" "..word.." ",1,true) then return end
    end
    if s:match("^ is ") or s:match("^ are ") then return end
    if not map.flagMode and (s:find(" going ",1,true) or s:find(" coming ",1,true)) then return end
    local flag
    if map.flagMode then
        local function has(phrase) return s:find(" "..phrase.." ",1,true) end
        local enemy=has("enemy flag carrier") or has("enemy fc") or has("efc") or has("their flag carrier") or has("their fc")
        local friendly=has("our flag carrier") or has("our fc") or has("friendly flag carrier") or has("friendly fc") or has("ffc")
        if enemy and friendly then return end
        if enemy or friendly then
            flag=F.flagAction(not not enemy,faction)
            if not flag then return end
        end
        -- Faction-qualified bases are unambiguous when our faction is known.
        if faction=="Horde" or faction=="Alliance" then
            local ours=faction:lower()
            local theirs=ours=="horde" and "alliance" or "horde"
            for _,route in ipairs({"ramp","tunnel","roof"}) do
                s=s:gsub(" "..ours.." "..route.." "," our "..route.." ")
                s=s:gsub(" "..theirs.." "..route.." "," enemy "..route.." ")
            end
        end
    end
    local clear=s:find(" clear ",1,true) or s:find(" safe ",1,true)
    local incoming=s:find(" inc ",1,true) or s:find(" incoming ",1,true)
    if not flag and not clear and not incoming or clear and (incoming or flag) then return end
    local found
    for i,b in ipairs(map) do
        for j=1,#b do
            if j~=3 and (not map.flagMode or j~=2) and s:find(" "..b[j]:lower().." ",1,true) then
                if found and found~=i then return end
                found=i
            end
        end
    end
    if not found then return end
    if flag then return found,nil,flag end
    if clear then return found,false end
    -- Take one unambiguous count; use a warning mark if it is unclear.
    local count
    for token in s:gmatch("%S+") do
        if token:match("^%d%d?%+?$") then
            if count and count~=token then return found,"!" end
            count=token
        end
    end
    return found,count or "!"
end

function F.context()
    local name,kind,_,_,_,_,_,instance=GetInstanceInfo()
    name,kind,instance=F.public(name),F.public(kind),F.public(instance)
    local ui
    if C_Map and C_Map.GetBestMapForUnit then
        ui=F.public(C_Map.GetBestMapForUnit("player"))
    end
    if kind=="pvp" then
        local id=ui
        for _=1,4 do
            if type(id)~="number" then break end
            for key,map in pairs(F.maps) do
                if map.uiMap==id then return key,kind,name,instance,ui end
            end
            local info=C_Map.GetMapInfo and F.public(C_Map.GetMapInfo(id))
            local parent=info and F.public(info.parentMapID)
            if not parent or parent==id or parent==0 then break end
            id=parent
        end
        if instance then
            for key,map in pairs(F.maps) do
                if map.instance and map.instance==instance then return key,kind,name,instance,ui end
            end
        end
        local zone=F.public(GetRealZoneText())
        for _,value in ipairs({name or "",zone or ""}) do
            if type(value)=="string" then
                for key,map in pairs(F.maps) do
                    if value:find(map.match or map.name,1,true) then return key,kind,name,instance,ui end
                end
            end
        end
    end
    return nil,kind,name,instance,ui
end

function F.canOutput(out)
    if out=="PARTY" then
        return F.public(IsInGroup()) and not F.public(IsInRaid())
    elseif out=="RAID" then return F.public(IsInRaid()) and true or false end
    return out=="LOCAL" or out=="SAY"
end
