-- Developer-only texture generator. From the parent directory:
-- texlua ForeverBattlegroundAlerts/Art/GenerateArt.lua
local out="ForeverBattlegroundAlerts/Art/"
local pi=math.pi
math.randomseed(32481)
local function byte(v) return math.floor(math.max(0,math.min(255,v))) end
local function render(name,n,idx,off,focus,cutout)
    local size=idx and 256 or 512
    local f=assert(io.open(out..name..".tga","wb"))
    f:write(string.char(0,0,2,0,0,0,0,0,0,0,0,0,0,size/256,0,size/256,32,8))
    for j=1,size do
        local row={}
        for i=1,size do
            local x,y=(2*i-1)/size-1,(2*j-1)/size-1
            local r=math.sqrt(x*x+y*y)
            local a=math.atan(x,y)
            local outer=r>.65
            local k=outer and 7 or n
            local u=(a/(2*pi)*k-(outer and -2 or off)+.5)%k
            local d=math.min(u%1,1-u%1)*r*2*pi/k
            local edge=math.min(d,math.abs(.65-r),.986-r)
            if cutout then edge=math.min(edge,r-cutout) end
            local b,g,h,alpha=0,0,0,0
            if idx then
                if (outer and name:sub(1,1)=="O" or not outer and name:sub(1,1)~="O")
                    and math.floor(u)+1==idx and edge>0 then
                    b,g,h=255,255,255
                    if focus then
                        alpha=edge<.042 and 255 or 30+85*math.exp(-edge*18)
                    else
                        alpha=edge<.026 and 255 or 65+100*math.exp(-edge*18)
                    end
                end
            elseif r<.99 then
                local light=.85+.25*y-.14*x
                local v=(outer and 85 or 55)+20*math.cos((r-.82)*14)+math.random(-6,6)
                local gold=false
                if edge<.024 then v=edge<.005 and 32 or (edge<.014 and 210 or 105); gold=true end
                for _,p in ipairs({.972,.654,.626}) do
                    local t=math.abs(r-p)
                    if t<.014 then gold=true;v=t>.011 and 26 or 225-110*t/.011 end
                end
                h=v*light;g=h*(gold and .76 or .83);b=h*(gold and .43 or .68);alpha=255
            end
            row[i]=string.char(byte(b),byte(g),byte(h),byte(alpha))
        end
        f:write(table.concat(row))
    end
    f:close()
end
for _,n in ipairs({4,5}) do
    local off=n==4 and .5 or 0
    render("Wheel"..n,n,nil,off)
    for i=1,n do
        render("I"..n..i,n,i,off)
        render("F"..n..i,n,i,off,true)
    end
end
for i=1,7 do render("O"..i,5,i,0) end
-- Round center artwork/masks for both maps. Keep its corners transparent.
for _,name in ipairs({"Center","CenterHighlight","CenterFocus"}) do
    local size=64
    local f=assert(io.open(out..name..".tga","wb"))
    f:write(string.char(0,0,2,0,0,0,0,0,0,0,0,0,size,0,size,0,32,8))
    for j=1,size do
        local row={}
        for i=1,size do
            local x,y=(2*i-1)/size-1,(2*j-1)/size-1
            local r=math.sqrt(x*x+y*y)
            local b,g,h,a=0,0,0,0
            if r<.98 then
                local edge=.98-r
                if name=="Center" then
                    if edge<.10 then b,g,h=55,119,165 else b,g,h=18,25,31 end
                    a=255
                else
                    b,g,h=255,255,255
                    local thickness=name=="CenterFocus" and .20 or .12
                    a=edge<thickness and 255 or 90
                end
            end
            row[i]=string.char(b,g,h,a)
        end
        f:write(table.concat(row))
    end
    f:close()
end

-- Map-oriented AB: four cardinal sectors and a shared round center.
-- Render last to retain the exact original DI/outer artwork.
render("WheelAB",4,nil,0)
for i=1,4 do
    render("IAB"..i,4,i,0)
    render("FAB"..i,4,i,0,true)
end

-- Small original flag symbols. The pole and border provide contrast even
-- for players who cannot easily distinguish the two faction colors.
for _,spec in ipairs({{"FlagHorde",220,62,47},{"FlagAlliance",53,140,240}}) do
    local size=64
    local f=assert(io.open(out..spec[1]..".tga","wb"))
    f:write(string.char(0,0,2,0,0,0,0,0,0,0,0,0,size,0,size,0,32,8))
    for j=1,size do
        local row={}
        for i=1,size do
            local x,y=i/size,j/size
            local r,g,b,a=0,0,0,0
            -- Pennant with a shallow fork and an ivory pole.
            local upper=.90-.035*math.sin((x-.20)*8)
            local lower=.38-.035*math.sin((x-.20)*8)
            local endX=.86-.12*(1-math.abs(y-(upper+lower)/2)/((upper-lower)/2))
            if x>=.23 and x<=endX and y>=lower and y<=upper then
                local edge=math.min(x-.23,endX-x,y-lower,upper-y)
                if edge<.035 then r,g,b=246,227,188
                else
                    local light=.84+.16*(y-lower)/(upper-lower)
                    r,g,b=byte(spec[2]*light),byte(spec[3]*light),byte(spec[4]*light)
                end
                a=255
            end
            if x>=.13 and x<=.23 and y>=.07 and y<=.94 then
                r,g,b,a=223,207,169,255
                if x<.15 or x>.21 then r,g,b=79,65,42 end
            end
            row[i]=string.char(b,g,r,a)
        end
        f:write(table.concat(row))
    end
    f:close()
end


-- WSG: original-size single center plus six full-width surrounding sectors.
-- The destination-index mapping is shared with the secure and visual hit tests.
local model={}
assert(loadfile("ForeverBattlegroundAlerts/Model.lua"))("ForeverBattlegroundAlerts",model)
render("WheelWSG",6,nil,0)
for sector,dest in ipairs(model.wsgSectorDest) do
    render("IWSG"..dest,6,sector,0,false,.21)
    render("FWSG"..dest,6,sector,0,true,.21)
end
