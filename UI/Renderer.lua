local _, F = ...

local S,wheel,art,SIZE,MAX_DEST=F.state,F.wheel,F.art,F.size,F.maxDestinations
local function text(size,x,y)
    local t=wheel:CreateFontString(nil,"OVERLAY")
    t:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE")
    t:SetPoint("CENTER",wheel,"CENTER",x,y)
    t:SetTextColor(1,.9,.66)
    return t
end
local function texture(layer,size)
    local t=wheel:CreateTexture(nil,layer)
    t:SetSize(size,size)
    t:SetPoint("CENTER")
    return t
end
local face=texture("BACKGROUND",SIZE)
local title=text(12,0,131)
local note=text(14,0,-134)
local words,mask,icons,names,badges={},{},{},{},{}
for i=1,7+MAX_DEST do
    mask[i]=texture("BORDER",SIZE)
    mask[i]:Hide()
    if i<=7 then
        local x,y=F.vector(7,i)
        words[i]=text(i<=5 and 24 or 13,x*97,y*97)
        words[i]:SetText(F.actions[i])
        mask[i]:SetTexture(art.."O"..i)
    else
        local j=i-7
        icons[j]=texture("ARTWORK",26)
        names[j]=text(12,0,0)
        badges[j]=text(15,0,0)
        badges[j]:SetTextColor(1,.75,.28)
    end
end
local center=texture("BORDER",51)
local ring=texture("BACKGROUND",SIZE)
ring:SetDrawLayer("BACKGROUND",1)
ring:Hide()
local focusMasks={}
for i=1,MAX_DEST do
    focusMasks[i]=texture("BORDER",SIZE)
    focusMasks[i]:SetDrawLayer("BORDER",3)
    focusMasks[i]:Hide()
end
center:SetDrawLayer("BORDER",1)
mask[12]:SetDrawLayer("BORDER",2)
center:SetTexture(art.."Center")
local function place(obj,x,y)
    obj:ClearAllPoints()
    obj:SetPoint("CENTER",wheel,"CENTER",x,y)
end
-- WSG flag buttons and temporary carrier markers are visual regions only.
local flagIcons, flagMarkers, countBacks = {}, {[6]={},[7]={}}, {}
local flagColors={[6]={1,.46,.35},[7]={.40,.78,1}}
for a=6,7 do
    local t=texture("ARTWORK",21)
    t:SetTexture(art.."Flag"..F.flagFaction[a])
    t:Hide()
    flagIcons[a]=t
    for i=1,MAX_DEST do
        local marker=text(10,0,0)
        marker:SetFont(STANDARD_TEXT_FONT,10,"THICKOUTLINE")
        local c=flagColors[a]; marker:SetTextColor(c[1],c[2],c[3])
        marker:Hide()
        flagMarkers[a][i]=marker
    end
end
for i=1,MAX_DEST do
    local bg=texture("ARTWORK",26)
    bg:SetSize(28,18)
    bg:SetColorTexture(.05,.04,.03,.95)
    bg:Hide()
    countBacks[i]=bg
end
-- Reserve a compact, centered row for both carrier labels. Measure the
-- actual glyphs (the wider EFC label changes sides with faction); no fixed
-- offsets into the neighboring wedge, and no anchor changes during combat.
local function layoutCarrierPair(i,x,y,maxWidth)
    local left,right=flagMarkers[7][i],flagMarkers[6][i]
    local size=9
    local function measure(marker,a)
        local label=F.flagName(a,F.faction)=="Our flag carrier" and "FC" or "EFC"
        marker:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE")
        marker:SetText(label)
        local width=marker:GetStringWidth()
        if not width or width<=0 then width=#label*size*.65 end
        return math.ceil(width)+2 -- outline padding
    end
    local lw,rw=measure(left,7),measure(right,6)
    while lw+rw+1>maxWidth and size>7 do
        size=size-.5
        lw,rw=measure(left,7),measure(right,6)
    end
    local total=lw+rw+1
    place(left,x-total/2+lw/2,y)
    place(right,x+total/2-rw/2,y)
end

-- Fit the longest rendered line, including when the client uses a wider font.
-- Only measure at layout time, never in the per-frame update.
local function fitLabel(label,value,size,limit,height)
    label:SetText(value)
    label:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE")
    while limit and size>8 and (label:GetStringWidth()>limit or (height and label:GetStringHeight()>height)) do
        size=size-1
        label:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE")
    end
end

-- A quiet route can use the whole wedge. Pre-position both captions so a
-- report only toggles visibility, even if it arrives during combat.
local fullNames={}
for i=1,MAX_DEST do
    if i~=5 then
        fullNames[i]=text(12,0,0)
        fullNames[i]:Hide()
    end
end

local theme
function F.layout(key)
    local map=F.maps[key]
    local wsg=map.flagMode
    local pattern,suffix=map.geometry,map.suffix
    for _,label in pairs(fullNames) do label:Hide() end
    theme=F.themes[F.db.theme]
    face:SetTexture(art..theme.faces[suffix])
    local side=theme.factionRings and (wsg and F.faction or F.playerFaction())
    local overlay=side and theme.factionRings[side]
    if overlay then ring:SetTexture(art..overlay) end
    ring:SetShown(not not overlay)
    local centerSize=51
    center:SetSize(centerSize,centerSize)
    center:SetTexture(art..theme.center)
    for i=1,7 do words[i]:SetTextColor(theme.colors.text[1],theme.colors.text[2],theme.colors.text[3]) end
    center:Show()
    for a=6,7 do
        local x,y=F.vector(7,a)
        -- Follow the arc so the flagpole and caption have separate space.
        local sign=x>0 and 1 or -1
        place(flagIcons[a],sign*56,-78)
        flagIcons[a]:SetShown(wsg)
        place(words[a],wsg and sign*31 or x*97,wsg and -92 or y*97)
        words[a]:SetFont(STANDARD_TEXT_FONT,wsg and 12 or 13,"OUTLINE")
        words[a]:SetText(wsg and (F.flagName(a,F.faction)=="Enemy flag carrier" and "EFC" or F.faction and "FC" or "?") or F.actions[a])

        for i=1,MAX_DEST do
            flagMarkers[a][i]:Hide()
        end
    end
    -- Hide the WSG-only destinations when returning to AB or DI.
    for i=#map+1,MAX_DEST do
        names[i]:Hide(); icons[i]:Hide(); badges[i]:Hide()
        countBacks[i]:Hide(); mask[i+7]:Hide(); focusMasks[i]:Hide()
        for a=6,7 do flagMarkers[a][i]:Hide() end
    end
    for i,b in ipairs(map) do
        local x,y=F.vector(pattern,i)
        x,y=x*50,y*50
        if i==5 then x,y=0,0 end
        local limit
        if wsg and i~=5 then
            local side=i<=4
            limit=side and 30 or 36
            local full=fullNames[i]
            fitLabel(full,b[2],13,side and 40 or 37,26)
            place(full,side and (x>0 and 46 or -46) or 0,(y>0 and 1 or -1)*(side and 23.5 or 51))
        elseif pattern==4 and i~=5 then
            -- Give the lower captions room at the rim and clear Mid above.
            local upper=y>0
            x=(x>0 and 1 or -1)*(upper and 39 or 33)
            y=upper and 37 or -31
            limit=36
        end
        place(icons[i],x,y+5)
        icons[i]:SetShown(not wsg)
        if not wsg then
            icons[i]:SetSize(theme.iconSize,theme.iconSize)
            icons[i]:SetTexture(F.iconPath(theme,b))
            icons[i]:SetVertexColor(1,1,1,1)
        end
        fitLabel(names[i],b[2],wsg and (i==5 and 13 or 10) or theme.labelSize,limit,wsg and 20)
        names[i]:Show()
        badges[i]:Show()
        badges[i]:SetFont(STANDARD_TEXT_FONT,wsg and (i==5 and 12 or 13) or 15,wsg and "THICKOUTLINE" or "OUTLINE")
        if wsg then
            badges[i]:SetTextColor(1,1,1)
            local labelX,labelY,badgeX,badgeY,flagX,flagY
            if i==5 then
                -- Keep MID centered even while the count and both carriers
                -- are present; the upper and lower rows live inside its rim.
                labelX,labelY=0,0
                badgeX,badgeY=0,13
                flagX,flagY=0,-12
            elseif i==6 or i==7 then
                local sy=y>0 and 1 or -1
                labelX,labelY=0,sy*49
                badgeX,badgeY=0,sy*32
                flagX,flagY=0,sy*65
            else
                -- Use separate count and carrier rows. The old three-across
                -- arrangement pushed FC/EFC over the radial and inner borders.
                local sx=x>0 and 1 or -1
                local sy=y>0 and 1 or -1
                labelX,labelY=sx*44.75,sy*35.5
                badgeX,badgeY=sx*49,sy*19.5
                flagX,flagY=sx*49,sy*8
            end
            place(names[i],labelX,labelY)
            place(badges[i],badgeX,badgeY)
            countBacks[i]:SetSize(i==5 and 24 or 26,12)
            place(countBacks[i],badgeX,badgeY)
            layoutCarrierPair(i,flagX,flagY,i==5 and 32 or 36)
        else
            place(names[i],x,y-13)
            place(badges[i],x+13,y+12)
            badges[i]:SetTextColor(1,.75,.28)
            countBacks[i]:Hide()
        end
        local m=mask[i+7]
        if i==5 then
            m:SetSize(centerSize,centerSize)
            m:SetTexture(art.."CenterHighlight")
            focusMasks[i]:SetSize(centerSize,centerSize)
            focusMasks[i]:SetTexture(art.."CenterFocus")
        else
            local maskSuffix=wsg and "WSG" or suffix
            m:SetSize(SIZE,SIZE)
            m:SetTexture(art.."I"..maskSuffix..i)
            focusMasks[i]:SetSize(SIZE,SIZE)
            focusMasks[i]:SetTexture(art.."F"..maskSuffix..i)
        end
    end
end

local function highlight(t,r,g,b,a)
    t:SetVertexColor(r,g,b,a)
    t:Show()
end
local function colorize(t,c,a) highlight(t,c[1],c[2],c[3],a) end
function F.paint(now)
    local colors=theme and theme.colors
    if not F.key or S.suspended then return end
    now=now or GetTime()
    F.ageAlerts(now)
    local wsg=F.maps[F.key].flagMode
    local life=F.duration()
    local silent=not wsg and S.held==6 and S.hover==7
    if not wsg then words[7]:SetText(S.held==6 and "SILENT" or "OMW") end
    for i=1,7 do
        local choice=i==S.held or silent and i==7 or not S.held and S.hover==i
        if choice then
            if wsg and flagColors[i] then local c=flagColors[i]; highlight(mask[i],c[1],c[2],c[3],1)
            else colorize(mask[i],colors.pressed,1) end
        elseif not wsg and S.held==6 and i==7 then colorize(mask[i],colors.silent,.75)
        elseif S.held then colorize(mask[i],colors.dimmed,.55)
        else mask[i]:Hide() end
        words[i]:SetAlpha((not S.held or choice or not wsg and S.held==6 and i==7) and 1 or .55)
        if wsg and flagIcons[i] then
            flagIcons[i]:SetAlpha(F.faction and ((not S.held or choice) and 1 or .45) or .25)
        end
    end
    for i=1,#F.maps[F.key] do
        local t=mask[i+7]
        local focus=focusMasks[i]
        focus:Hide()
        local selected=S.held and S.hover==i+7
        local flash=S.flashTarget==i and now<S.flashUntil
        local a=S.active[i]
        local strength=a and (F.db.fade and math.max(.3,1-(now-a.time)/life*.7) or 1)
        local carrierHere=false
        for flag=6,7 do
            local report=S.carriers[flag]
            local here=wsg and report and report.dest==i
            local marker=flagMarkers[flag][i]
            if here then
                carrierHere=true
                marker:SetText(F.flagName(flag,F.faction)=="Enemy flag carrier" and "EFC" or "FC")
                marker:SetAlpha(F.db.fade and math.max(.65,1-(now-report.time)/life*.35) or 1)
                marker:Show()
            else marker:Hide() end
        end
        if selected or flash then
            t:Hide()
            local action=selected and S.held or S.flashAction
            if wsg and flagColors[action] then
                local c=flagColors[action]; highlight(focus,c[1],c[2],c[3],1)
            elseif action==6 then colorize(focus,colors.clear,1)
            elseif action==7 then colorize(focus,colors.omw,1)
            else colorize(focus,colors.selected,1) end
        elseif a then
            if wsg then colorize(focus,colors.flagIncoming,math.max(.65,strength))
            else colorize(t,colors.incoming,S.held==6 and 1 or strength*.86) end
            if wsg then t:Hide() end
        elseif carrierHere then
            -- Independent text markers disambiguate when both carriers share a sector.
            colorize(t,colors.carrier,.75)
        elseif S.held then colorize(t,colors.dimmed,.55)
        else t:Hide() end
        badges[i]:SetText(a and a.value or "")
        badges[i]:SetAlpha(wsg and 1 or (S.held==6 or selected) and 1 or strength or 1)
        countBacks[i]:SetShown(wsg and a~=nil)
        if not wsg and theme.tint then
            local visual=F.iconState(selected,flash and S.flashAction,a,S.held,S.hover==i+7)
            F.tintObjective(icons[i],theme.palette,visual,S.held==6 and 1 or strength)
        end
        icons[i]:SetAlpha((not S.held or selected or a) and 1 or .55)
        local caption=names[i]
        if wsg and fullNames[i] then
            local quiet=not a and not carrierHere
            if fullNames[i]:IsShown()~=quiet then
                caption:SetShown(not quiet)
                fullNames[i]:SetShown(quiet)
            end
            if quiet then caption=fullNames[i] end
        end
        caption:SetAlpha((not S.held or selected or a or carrierHere) and 1 or .55)
        local c=colors.text
        caption:SetTextColor(selected and 1 or c[1],selected and 1 or c[2],selected and 1 or c[3])
    end
    if S.held then
        if silent then note:SetText("Clear all locally")
        elseif S.hover>7 then note:SetText(F.currentMessage(S.held,S.hover-7) or "Faction unavailable")
        elseif S.hover==0 then note:SetText("Release here to cancel")
        else note:SetText(wsg and "Drag to a location" or "Drag to an objective") end
    elseif now>=S.noteUntil then
        local a=S.hover>7 and S.active[S.hover-7]
        if S.hover>7 then
            local detail=F.maps[F.key][S.hover-7][1]
            if a then detail=detail.."  |  "..math.max(0,math.ceil(life-(now-a.time))).."s" end
            for flag=6,7 do
                local report=S.carriers[flag]
                if report and report.dest==S.hover-7 then
                    local short=F.flagName(flag,F.faction)=="Enemy flag carrier" and "EFC" or "FC"
                    detail=detail.."  |  "..short.." "..math.max(0,math.ceil(life-(now-report.time))).."s"
                end
            end
            note:SetText(detail)
        elseif wsg and flagIcons[S.hover] then
            note:SetText(F.flagName(S.hover,F.faction) or "Faction unavailable")
        else note:SetText("") end
    end
end

F.note,F.title=note,title
