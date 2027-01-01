local _, F = ...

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

F.secureGeometry=geometry
