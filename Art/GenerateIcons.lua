-- Original objective silhouettes in a 64-unit drawing space. Offline only.
-- Run with texlua from the directory containing ForeverBattlegroundAlerts.
local dir="ForeverBattlegroundAlerts/Art/"
local shapes={
Horseshoe='M7 6H23V14H20L18 32C16 53 48 53 46 32L44 14H41V6H57L59 33C61 69 3 69 5 33Z M10 19H15V24H10Z M9 31H14V36H9Z M14 43H19V48H14Z M29 51H35V56H29Z M49 19H54V24H49Z M50 31H55V36H50Z M45 43H50V48H45Z',
Anvil='M4 13H27V9H60V22H54L49 30H42Q34 41 51 45V51H55V56H13V51H17V45Q34 42 25 30C12 29 5 22 4 13Z M28 16H55V19H28Z M23 47H45V50H23Z',
Tower='M10 6H20V14H27V6H37V14H44V6H54V21L49 26L52 52H56V58H8V52H12L15 26L10 21Z M17 21H47V24H17Z M29 28H35V36H29Z M25 54V46A7 7 0 0 1 39 46V54Z',
Ruins='M4 54H60V59H4Z M8 50V46H11V21H27V46H30V50Z M16 25H20V43H16Z M6 17V10L30 4V17Z M35 50V46H38V34L44 27L48 32L54 26V46H57V50Z M43 35H47V44H43Z M38 10L56 16V22H38Z',
Anchor='M29 22A10 10 0 1 1 35 22V26H46V32H35V49Q45 47 50 40L44 38L59 32L58 49L54 45Q48 54 32 60Q16 54 10 45L6 49L5 32L20 38L14 40Q19 47 29 49V32H18V26H29Z M27 13A5 5 0 1 0 37 13A5 5 0 1 0 27 13Z',
Flag='M10 11A5 5 0 1 1 16 11V58H10Z M20 13C37 4 40 23 59 11L53 26L59 36C41 47 37 29 20 38Z',
Campfire='M24 43Q7 35 19 17Q20 26 25 25Q22 15 34 3Q33 14 41 20L45 14Q57 36 40 43H36Q43 36 32 25Q33 32 27 35Q24 39 29 43Z',
Corn='M28 53C4 48 15 29 5 20Q25 26 29 43Q35 24 59 19C47 30 56 48 35 53L35 60H28Z',
Picks='',Logs=''
}
local function path(d,attr)
    return '<path fill-rule="evenodd" d="'..d..'" '..(attr or '')..'/>'
end
local temp=os.tmpname()
for name,d in pairs(shapes) do
    local body=d~="" and path(d) or ""
    if name=="Logs" then
        -- Two exposed bark faces and three cut ends with growth rings.
        body=path("M18 15L36 5C46 0 56 12 51 21L36 30Q39 17 18 15Z M39 36L55 26Q66 34 57 43L46 50Q49 40 39 36Z")
        local endGrain="M-10 0A10 10 0 1 0 10 0A10 10 0 1 0 -10 0Z M-6 0A6 6 0 1 0 6 0A6 6 0 1 0 -6 0Z M-3 0A3 3 0 1 0 3 0A3 3 0 1 0 -3 0Z"
        for _,p in ipairs({{12,47},{35,47},{23.5,27}}) do
            body=body..path(endGrain,'transform="translate('..p[1]..' '..p[2]..')"')
        end
    elseif name=="Campfire" then
        for _,a in ipairs({14,-14}) do body=body..path("M8 48H56V54H8Z",'transform="rotate('..a..' 32 51)"') end
    elseif name=="Picks" then
        for _,a in ipairs({-44,44}) do body=body..path("M28 1H36V5Q50 6 57 19Q46 13 36 14V64H28V14Q18 13 7 19Q14 6 28 5Z",'transform="rotate('..a..' 32 34)"') end
    elseif name=="Corn" then
        for row=0,4 do
            for col=-1,1 do
                if (row>0 or col==0) and (row<3 or col==0) then
                    body=body..('<rect x="%d" y="%d" width="8" height="6" rx="2"/>'):format(28+10*col,3+row*8)
                end
            end
        end
        body='<g transform="rotate(22 32 32)">'..body..'</g>'
    end
    local f=assert(io.open(temp..".svg","w"))
    f:write('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><defs><linearGradient id="metal" x2=".25" y2="1"><stop stop-color="white"/><stop offset=".6" stop-color="#ededed"/><stop offset="1" stop-color="#bababa"/></linearGradient><g id="symbol">',body,'</g></defs><use xmlns:xlink="http://www.w3.org/1999/xlink" xlink:href="#symbol" stroke="#101010" stroke-linejoin="round" stroke-width="4"/><use xmlns:xlink="http://www.w3.org/1999/xlink" xlink:href="#symbol" fill="url(#metal)"/></svg>')
    f:close()
    assert(os.execute(('inkscape "%s.svg" -w 256 -o "%s.png" && convert "%s.png" -resize 64x64 -depth 8 -type TrueColorAlpha -flip -compress none "%s%s.tga"'):format(temp,temp,temp,dir,name)))
    -- ImageMagick writes a top-origin descriptor. The rows were flipped
    -- above for the bottom-origin format used by the other game textures.
    local t=assert(io.open(dir..name..".tga","r+b"))
    t:seek("set",17);t:write(string.char(8));t:close()
end
os.remove(temp);os.remove(temp..".svg");os.remove(temp..".png")
