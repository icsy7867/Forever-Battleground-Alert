local _, F = ...

F.actions = {"1", "2", "3", "4", "5+", "CLEAR", "OMW"}
F.maps = {
    ab = {name="Arathi Basin", uiMap=1461, instance=529,
        {"Stables","ST","Horseshoe","stable","stab"},
        {"Gold Mine","GM","Picks","mine","mines"},
        {"Farm","Farm","Corn"},
        {"Lumber Mill","LM","Saw","lumber","mill"},
        {"Blacksmith","BS","Anvil","smith"}},
    di = {name="Darkspear Islands", uiMap=2524,
        {"Abandoned Tower","Tower","Tower"},
        {"Ruins","Ruins","Ruins","ruin"},
        {"Camp","Camp","Campfire"},
        {"Shipwreck Cove","Cove","Anchor","shipwreck","sc"},
        {"Mid Flag","Mid","Flag","flag","middle","center","centre"}},
    wsg = {name="Warsong Gulch", uiMap=1460, instance=489, flagMode=true,
        {"Our Ramp","OUR\nRAMP","","home ramp","own ramp"},
        {"Enemy Ramp","ENEMY\nRAMP","","their ramp"},
        {"Enemy Tunnel","ENEMY\nTUNNEL","","their tunnel"},
        {"Our Tunnel","OUR\nTUNNEL","","home tunnel","own tunnel"},
        {"Middle","MID","","mid","midfield","center","centre"},
        {"Our Roof","OUR\nROOF","","home roof","own roof"},
        {"Enemy Roof","ENEMY\nROOF","","their roof"}}
}
F.maxDestinations = 7
F.prefix = {LOCAL="", SAY="/s ", PARTY="/p ", RAID="/raid ", INSTANCE_CHAT="/i "}

F.themes={classic="Classic",gold="Engraved Gold",ornate="Ornate"}
F.classicIcons={
    ab={"Ability_Mount_RidingHorse","INV_Pick_02","FarmCorn","INV_TradeskillItem_03","Trade_BlackSmithing"},
    di={"INV_Misc_Key_03","INV_Misc_StoneTablet_01","Spell_Fire_Fire","INV_Misc_Map_01","INV_BannerPVP_01"}
}
F.defaults = {
    theme="gold",
    scale=1, idle=.7, hover=1, drag=1, alertOpacity=1, duration=45, wsgDuration=15,
    fade=true, locked=true, x=290, y=0,
    soundSent=true, soundIncoming=false, soundClear=false,
    soundCancel=false, soundSilent=false,
}
F.ranges = {scale={.6,1.8}, idle={.1,1}, hover={.1,1}, drag={.1,1},
    alertOpacity={.1,1}, duration={15,120}, wsgDuration={5,30}, x={-10000,10000}, y={-10000,10000}}
function F.settings(saved, legacy)
    -- Prefer the new settings table. A copied pre-rename SavedVariables file
    -- may still contain the old global; migrate it when no new table exists.
    local db = type(saved) == "table" and saved or type(legacy) == "table" and legacy or {}
    for k, v in pairs(F.defaults) do
        local value = db[k]
        if type(value) ~= type(v) or type(v) == "number" and
            (value ~= value or value == math.huge or value == -math.huge) then value = v end
        local range = F.ranges[k]
        if range then value = math.max(range[1], math.min(range[2], value)) end
        if k == "duration" or k == "wsgDuration" then value = math.floor(value + .5) end
        db[k] = value
    end
    if not F.themes[db.theme] then db.theme=F.defaults.theme end
    return db
end
function F.public(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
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
    if key=="wsg" then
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

-- Integer unit vectors are shared by normal Lua and the secure snippet.
-- The literal integers avoid rounding disagreements at sector boundaries.
local UNIT = 1000000
local vectors, gaps = {}, {}
for _, n in ipairs({4,6,7}) do
    vectors[n] = {}
    for i=1,n do
        local t = (i-1+(n==7 and -2 or n==4 and .5 or 0))*2*math.pi/n
        vectors[n][i] = {
            math.floor(math.sin(t)*UNIT+.5), math.floor(math.cos(t)*UNIT+.5)
        }
    end
    local gap = math.floor(2*math.sin(math.pi/n)*math.sin(2*math.pi/180)*UNIT+.5)
    gaps[n] = gap*gap
end
-- AB: cardinal sectors; DI: diagonal quadrants; WSG: six 60-degree
-- wedges with a single center. Retain stable destination IDs for all callouts.
vectors.ab = {{0,UNIT},{UNIT,0},{0,-UNIT},{-UNIT,0}}
gaps.ab = gaps[4]
-- Six-sector art/hit order clockwise: our roof, our ramp, enemy ramp,
-- enemy roof, enemy tunnel, our tunnel.
F.wsgSectorDest = {6,1,2,7,3,4}
F.wsgDestSector = {}
for sector,dest in ipairs(F.wsgSectorDest) do F.wsgDestSector[dest]=sector end
function F.vector(n,i)
    if n=="wsg" then
        i=F.wsgDestSector[i]
        n=6
    end
    local v = i and vectors[n][i]
    if not v then return 0,0 end
    return v[1]/UNIT,v[2]/UNIT
end
local function selectSector(n,x,y,r)
    local best, second, hit = -1000000000,-1000000000,0
    for i,v in ipairs(vectors[n]) do
        local dot=x*v[1]+y*v[2]
        if dot>best then second,best,hit=best,dot,i
        elseif dot>second then second=dot end
    end
    if (best-second)*(best-second)<=r*gaps[n] then return 0 end
    return hit
end
function F.hit(x,y,diagonal,wsg)
    if x==nil or y==nil then return 0 end
    x,y=x*2-1,y*2-1
    local r=x*x+y*y
    if r>=.66*.66 and r<=.99*.99 then return selectSector(7,x,y,r) end
    if r>=.64*.64 then return 0 end
    if r<=.20*.20 then return 12 end
    if r<.22*.22 then return 0 end
    local h=selectSector(wsg and 6 or diagonal and 4 or "ab",x,y,r)
    if wsg and h>0 then h=F.wsgSectorDest[h] end
    return h>0 and h+7 or 0
end
local function sectorSnippet(n,destinations)
    local code={"local best,second=-1000000000,-1000000000"}
    for i,v in ipairs(vectors[n]) do
        code[#code+1]=("do local dot=x*(%d)+y*(%d) if dot>best then second,best,hit=best,dot,%d elseif dot>second then second=dot end end"):format(v[1],v[2],destinations and destinations[i] or i)
    end
    code[#code+1]=("if (best-second)*(best-second)<=r*%.0f then hit=0 end"):format(gaps[n])
    return table.concat(code,"\n")
end
local geometry=[[
local hit=0
if x and y then
    x,y=x*2-1,y*2-1
    local r=x*x+y*y
    if r>=.66*.66 and r<=.99*.99 then
        OUTER
    elseif r<.64*.64 then
        if r<=.20*.20 then hit=5
        elseif r>=.22*.22 then
            if wsg then
                SIX
            elseif diagonal then
                FOUR
            else
                CARDINAL
            end
        end
        if hit>0 then hit=hit+7 end
    end
end
]]
geometry=geometry:gsub("OUTER",sectorSnippet(7)):gsub("SIX",sectorSnippet(6,F.wsgSectorDest))
    :gsub("FOUR",sectorSnippet(4)):gsub("CARDINAL",sectorSnippet("ab"))
-- The wrapper's pre-body suppresses all original clicks except a valid, live
-- release. Its post-body clears action attributes and reports the attempted
-- callout. It never uses insecure SendChatMessage or synthesizes a click.
F.click=[[
self:SetAttribute("type1",nil)
self:SetAttribute("macrotext1",nil)
self:SetAttribute("commitA",nil)
self:SetAttribute("commitD",nil)
if button~="LeftButton" or not self:GetAttribute("ready") then
    self:SetAttribute("held",0)
    return false
end
local x,y=self:GetMousePosition()
local diagonal=self:GetAttribute("diagonal")
local wsg=self:GetAttribute("isWSG")
]]..geometry..[[
if down then
    local a=hit<=7 and hit or 0
    if wsg and a>=6 and not self:GetAttribute("flagReady") then a=0 end
    self:SetAttribute("held",a)
    self:CallMethod("Begin",a)
    return false
end
local a=self:GetAttribute("held") or 0
self:SetAttribute("held",0)
if a==6 and hit==7 and not wsg then
    self:CallMethod("Commit",6,0,false)
elseif a>0 and hit>7 then
    local d=hit-7
    local line=self:GetAttribute("line"..a.."_"..d)
    if line then
        self:SetAttribute("commitA",a)
        self:SetAttribute("commitD",d)
        self:SetAttribute("macrotext1",line)
        self:SetAttribute("type1","macro")
        return nil,"commit"
    end
    self:CallMethod("Commit",a,d,false)
elseif a>0 then
    self:CallMethod("Cancel")
end
return false
]]
F.clickPost=[[
local a,d=self:GetAttribute("commitA"),self:GetAttribute("commitD")
self:SetAttribute("type1",nil)
self:SetAttribute("macrotext1",nil)
self:SetAttribute("commitA",nil)
self:SetAttribute("commitD",nil)
if a and d then self:CallMethod("Commit",a,d,true) end
]]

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
                if value:find("Arathi Basin",1,true) then return "ab",kind,name,instance,ui end
                if value:find("Darkspear Island",1,true) then return "di",kind,name,instance,ui end
                if value:find("Warsong Gulch",1,true) then return "wsg",kind,name,instance,ui end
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
