local _, F = ...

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
]]..F.secureGeometry..[[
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

function F.clearSecure(wheel)
    -- Called only while out of combat.
    wheel:SetAttribute("held",0)
    wheel:SetAttribute("type1",nil)
    wheel:SetAttribute("macrotext1",nil)
    wheel:SetAttribute("commitA",nil)
    wheel:SetAttribute("commitD",nil)
end

function F.prepareActions(wheel,key,out,live)
    wheel:SetAttribute("diagonal",F.maps[key].geometry~="ab")
    wheel:SetAttribute("isWSG",F.maps[key].flagMode==true)
    wheel:SetAttribute("flagReady",F.faction~=nil)
    for i=1,F.maxDestinations do
        local b=F.maps[key][i]
        for a=1,7 do
            local msg=b and F.message(a,b[1],key,F.faction)
            local line=out~="LOCAL" and msg and F.prefix[out]..(live and "" or "[TEST] ")..msg or nil
            wheel:SetAttribute("line"..a.."_"..i,line)
        end
    end
    wheel:SetAttribute("ready",true)
end
