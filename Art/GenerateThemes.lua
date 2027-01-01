-- Offline only. Run texlua ForeverBattlegroundAlerts/Art/GenerateThemes.lua
local dir="ForeverBattlegroundAlerts/Art/"
local abs,min,max,sqrt,pi=math.abs,math.min,math.max,math.sqrt,math.pi
local drawing=dofile(dir.."Drawing.lua")
local byte=drawing.byte
local function draw(name,size,pixel)
    local f=drawing.open(dir,name,size)
    for j=1,size do
        local row={}
        for i=1,size do
            local r,g,b,a=pixel((2*i-1)/size-1,(2*j-1)/size-1)
            row[i]=string.char(byte(b),byte(g),byte(r),a or 255)
        end
        f:write(table.concat(row))
    end
    f:close()
end
-- Restore the pre-engraving colored corn for Classic.
local ca,sa=math.cos(.43),math.sin(.43)
local function corn(x,y)
    local light=max(0,1-.65*(x*x+y*y))
    local r,g,b=17+18*light,18+15*light,15+9*light
    if max(abs(x),abs(y))>.93 then r,g,b=55,47,32 end
    if max(abs(x),abs(y))>.98 then r,g,b=26,24,20 end
    local u,v=x*ca-y*sa,x*sa+y*ca
    local q=(v-.17)/.70
    if abs(q)<1 then
        local dx=u/(.34*sqrt(1-q*q)*(1-.13*q))
        if abs(dx)<1 then
            if abs(dx)>.93 or abs(q)>.965 then r,g,b=103,66,18
            else
                local row=(v+.53)*6.8
                local fy,fx=row%1,((dx+1)*2.25+(math.floor(row)%2)*.23)%1
                local shine=1.08-.24*dx-.20*(fx-.28)^2-.15*(fy-.68)^2
                if min(fx,1-fx,fy,1-fy)<.08 then shine=shine*.69 end
                r,g,b=238*shine,178*shine,41*shine
            end
        end
    end
    local function leaf(lo,hi,c0,c1,w,red,green,blue)
        local t=(v-lo)/(hi-lo)
        if t<=0 or t>=1 then return end
        local d=abs((u-c0-(c1-c0)*t)/(w*math.sin(pi*t)^.76))
        if d<1 then
            local sh=(.78+.34*(1-d)+.12*t)*(d>.90 and .55 or d<.065 and 1.24 or 1)
            r,g,b=red*sh,green*sh,blue*sh
        end
    end
    leaf(-.82,.33,-.015,-.56,.22,77,129,40)
    leaf(-.82,.48,.01,.57,.24,107,160,49)
    leaf(-.87,.08,.03,-.18,.26,47,101,31)
    return r,g,b
end
draw("FarmCorn",64,function(x,y)
    local r,g,b=0,0,0
    for i=-1,1 do for j=-1,1 do
        local a,c,d=corn(x+i/96,y+j/96)
        r,g,b=r+a,g+c,b+d
    end end
    return r/9,g/9,b/9
end)
-- Work in wheel units. The bezels are centered on the existing hit boundaries.
local function brass(v) return v,v*.74+v*v/2900,v*.39+v*v/1700 end
local sector=drawing.sector
local function face(n,offset,side)
    return function(x,y)
        x,y=x*120,y*120
        local r,a=sqrt(x*x+y*y),math.atan(x,y)
        if r>120 then return 0,0,0,0 end
        local outer=r>78
        local d=sector(a,n,offset,r)
        local s=outer and sector(a,7,0,r) or d
        local light=1+.0016*(y-x)
        local bevel=abs(d)+abs(r-78)
        local jewel=abs(sector(a,4,.5,r))+abs(r-114)
        if jewel<6 then
            if jewel>5 then return 34,20,12 end
            if jewel>3.6 then return brass(y%114>57 and 155 or 230) end
            local v=(r>114 and 1 or .57)*(1.3-.12*jewel)
            if side=="Alliance" or (not side and x+y<0) then return 52*v,175*v,255*v else return 255*v,72*v,37*v end
        end
        if bevel<5 then
            if bevel>4.2 then return 35,18,9 end
            if bevel>2.7 then return brass(r>78 and 245 or 138) end
            return brass(242-42*sqrt(d*d+(r-78.8)^2))
        end
        local rim=min(abs(r-78),abs(r-117))
        if rim<3 then
            if rim>2.5 then return 33,17,11 end
            return brass((rim<.55 and 116 or rim<1.6 and 231 or 158)*light)
        end
        if r>109 then
            if r<110 then return brass(169*light) end
            local stud=abs(sector(a,28,0,r))+abs(r-112)
            if stud<1.6 then return brass(245-stud*55) end
            return 56,36,25
        end
        if abs(s)<1.7 then
            return brass((abs(s)>1.3 and 39 or s<0 and 232 or 123)*light)
        end
        if outer then
            local u,v=abs(s)-3.6,min(r-82,108-r)
            if min(u,v)>=0 and u+v<8 and (min(u,v)<.85 or u+v>6.9 or abs(u-2.4)+abs(v-2.4)<1.15) then
                return brass(183*light)
            end
        end
        local noise=math.sin(x*.47+math.sin(y*.26))*2+math.sin(x*23+y*31)*2
        local l=light*(.7+.3*min(1,abs(s)/12))*(1-.2*math.cos((r-78)*.19))
        if not outer then return 59*l+noise,45*l+noise,31*l+noise end
        local t=side=="Alliance" and 0 or side=="Horde" and 1 or min(1,max(0,.5+x/19))
        return (29+70*t)*l+noise,(55-22*t)*l+noise,(91-64*t)*l+noise
    end
end
-- Both sides share the seven-action ring across all maps. Emit just the
-- colored enamel and jewel inlays, leaving map-specific brasswork exposed.
for _,side in ipairs({"Alliance","Horde"}) do
    local paint=face(4,0,side)
    draw("Ring"..side,512,function(x,y)
        local r=sqrt(x*x+y*y)*120
        local a=math.atan(x,y)
        local jewel=abs(sector(a,4,.5,r))+abs(r-114)
        if jewel<=3.6 or (r>=81 and r<=109) then
            -- Exclude the ends of map-specific studs.
            if r<83 then
                for _,spec in ipairs({{4,0},{4,.5},{6,0}}) do
                    if abs(sector(a,spec[1],spec[2],r))+abs(r-78)<5 then return 0,0,0,0 end
                end
            end
            return paint(x,y)
        end
        return 0,0,0,0
    end)
end
draw("OrnateAB",512,face(4,0))
draw("Ornate4",512,face(4,.5))
draw("OrnateWSG",512,face(6,0))
draw("OrnateCenter",128,function(x,y)
    local r=sqrt(x*x+y*y)
    if r>.99 then return 0,0,0,0 end
    if r>.87 then return brass((.8+.22*(y-x))*(r>.96 and 89 or r>.91 and 247 or 161)) end
    return 35+10*y,26+9*y,21+5*y
end)
