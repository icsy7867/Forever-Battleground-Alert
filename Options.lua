local _,F=...
local panel=CreateFrame("Frame","ForeverBattlegroundAlertsOptions",UIParent,"BasicFrameTemplateWithInset")
panel:SetSize(446,665)
panel:SetPoint("LEFT",UIParent,"LEFT",24,0)
panel:SetClampedToScreen(true)
panel:SetFrameStrata("DIALOG")
panel:EnableMouse(true)
panel:SetMovable(true)
panel:Hide()
table.insert(UISpecialFrames,panel:GetName())
local function label(x,y,s,template)
    local l=panel:CreateFontString(nil,"OVERLAY",template or "GameFontNormal")
    l:SetPoint("TOPLEFT",x,y)
    l:SetText(s)
    return l
end
label(12,-5,"Forever Battleground Alerts")
local handle=CreateFrame("Frame",nil,panel)
handle:SetPoint("TOPLEFT",0,0)
handle:SetPoint("TOPRIGHT",-30,0)
handle:SetHeight(24)
handle:EnableMouse(true)
handle:RegisterForDrag("LeftButton")
handle:SetScript("OnDragStart",function() panel:StartMoving() end)
handle:SetScript("OnDragStop",function() panel:StopMovingOrSizing() end)
local function button(x,y,w,s,fn)
    local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
    b:SetSize(w,24)
    b:SetPoint("TOPLEFT",x,y)
    b:SetText(s)
    b:SetScript("OnClick",fn)
    return b
end
local sliders,checks,mapButtons,outButtons,simButtons={},{},{},{},{}
local syncing=false
local status=label(18,-636,"","GameFontHighlightSmall")
local function formatValue(key,value)
    if key=="duration" or key=="wsgDuration" then return math.floor(value+.5).."s" end
    return math.floor(value*100+.5).."%"
end
local function enable(control,enabled)
    if enabled then control:Enable() else control:Disable() end
end
-- Small self-contained dropdown using the same templates as the settings.
local themeMenu=CreateFrame("Frame",nil,panel)
themeMenu:SetSize(240,78)
themeMenu:SetFrameLevel(panel:GetFrameLevel()+10)
themeMenu:EnableMouse(true)
themeMenu:Hide()
label(18,-575,"Wheel theme")
panel.theme=button(186,-570,240,"",function()
    if not InCombatLockdown() then themeMenu:SetShown(not themeMenu:IsShown()) end
end)
themeMenu:SetPoint("BOTTOMLEFT",panel.theme,"TOPLEFT",0,1)
local arrow=panel.theme:CreateTexture(nil,"OVERLAY")
arrow:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
arrow:SetSize(20,20)
arrow:SetPoint("RIGHT",panel.theme,"RIGHT",-4,0)
local background=themeMenu:CreateTexture(nil,"BACKGROUND")
background:SetSize(240,78)
background:SetPoint("CENTER")
background:SetColorTexture(.055,.045,.035,1)
panel.themeChoices={}
for i,id in ipairs({"classic","gold","ornate"}) do
    local key=id
    local choice=CreateFrame("Button",nil,themeMenu,"UIPanelButtonTemplate")
    choice:SetSize(238,25)
    choice:SetPoint("TOPLEFT",themeMenu,"TOPLEFT",1,-1-(i-1)*25)
    choice:SetText(F.themes[key])
    choice:SetScript("OnClick",function()
        themeMenu:Hide()
        if InCombatLockdown() or not F.db or F.db.theme==key then return end
        F.db.theme=key
        F.refresh(true)
    end)
    panel.themeChoices[key]=choice
end
panel:SetScript("OnHide",function() themeMenu:Hide() end)
local function sync()
    if syncing or not F.db then return end
    syncing=true
    local combat=InCombatLockdown()
    for k,row in pairs(sliders) do
        row.slider:SetValue(F.db[k])
        row.value:SetText(formatValue(k,F.db[k]))
        enable(row.slider,k~="scale" or not combat)
    end
    for k,check in pairs(checks) do check:SetChecked(F.db[k]) end
    local _,kind=F.context()
    local canTest=not combat and kind~=nil and kind~="pvp"
    for key,b in pairs(mapButtons) do
        enable(b,canTest and ((key=="off" and F.test~=nil) or (key~="off" and F.test~=key)))
    end
    for key,b in pairs(outButtons) do
        enable(b,canTest and F.test and F.output~=key and F.canOutput(key))
    end
    for key,b in pairs(simButtons) do
        local carrier=key=="enemyfc" or key=="ourfc"
        enable(b,F.test and not F.pending and (not carrier or F.test=="wsg" and F.faction~=nil))
    end
    themeMenu:Hide()
    panel.theme:SetText(F.themes[F.db.theme])
    enable(panel.theme,not combat)
    enable(panel.reset,not combat)
    enable(panel.defaults,not combat)
    if F.pending then
        status:SetText("Layout update waiting for combat to end")
    elseif F.test then
        status:SetText("TEST  |  "..F.maps[F.test].name.."  |  "..F.output)
    elseif F.key then
        status:SetText("LIVE  |  "..F.maps[F.key].name.."  |  Instance chat")
    else status:SetText("Automatic battleground detection") end
    syncing=false
end
F.syncOptions=sync
local function slider(y,key,name)
    local range=F.ranges[key]
    label(18,y-5,name)
    local value=label(381,y-5,"","GameFontHighlight")
    local s=CreateFrame("Slider",nil,panel)
    s:SetOrientation("HORIZONTAL")
    s:SetSize(184,18)
    s:SetPoint("TOPLEFT",186,y)
    s:SetMinMaxValues(range[1],range[2])
    s:SetValueStep((key=="duration" or key=="wsgDuration") and 5 or .05)
    if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
    local track=s:CreateTexture(nil,"BACKGROUND")
    track:SetPoint("LEFT",5,0)
    track:SetPoint("RIGHT",-5,0)
    track:SetHeight(5)
    track:SetColorTexture(.23,.20,.16,1)
    s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    local thumb=s:GetThumbTexture()
    if thumb then thumb:SetSize(16,22) end
    s:EnableMouse(true)
    s:SetScript("OnValueChanged",function(_,v)
        if syncing or not F.db then return end
        if key=="scale" and InCombatLockdown() then sync(); return end
        if key=="duration" or key=="wsgDuration" then v=math.floor(v+.5) else v=math.floor(v*100+.5)/100 end
        if F.db[key]==v then return end
        F.db[key]=v
        value:SetText(formatValue(key,v))
        if key=="scale" then F.refresh(true) else F.redraw() end
    end)
    sliders[key]={slider=s,value=value}
end
for i,row in ipairs({{"scale","Wheel scale"},{"idle","Idle opacity"},{"hover","Hover opacity"},
    {"drag","Dragging opacity"},{"alertOpacity","Alert min. opacity"},{"duration","AB / DI alert time"},{"wsgDuration","WSG alert time"}}) do
    slider(-37-(i-1)*27,row[1],row[2])
end
local function checkbox(x,y,key,name)
    local b=CreateFrame("CheckButton",nil,panel,"UICheckButtonTemplate")
    b:SetSize(24,24)
    b:SetPoint("TOPLEFT",x,y)
    local l=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    l:SetPoint("LEFT",b,"RIGHT",2,0)
    l:SetText(name)
    b:SetScript("OnClick",function()
        if not F.db then return end
        F.db[key]=b:GetChecked() and true or false
        F.redraw()
    end)
    checks[key]=b
end
checkbox(16,-226,"fade","Fade older alerts")
checkbox(224,-226,"locked","Lock wheel position")
label(18,-254,"Sounds")
checkbox(16,-273,"soundSent","Completed gesture")
checkbox(224,-273,"soundIncoming","Incoming report")
checkbox(16,-297,"soundClear","All-clear report")
checkbox(224,-297,"soundCancel","Cancelled gesture")
checkbox(16,-321,"soundSilent","Silent reset")
label(18,-352,"Test map")
mapButtons.ab=button(18,-371,96,"Arathi Basin",function() F.testMode("ab",F.output or "LOCAL") end)
mapButtons.di=button(118,-371,122,"Darkspear Islands",function() F.testMode("di",F.output or "LOCAL") end)
mapButtons.wsg=button(244,-371,104,"Warsong Gulch",function() F.testMode("wsg",F.output or "LOCAL") end)
mapButtons.off=button(352,-371,74,"Auto / Off",function() F.testMode(nil,"LOCAL") end)
label(18,-401,"Test output")
for i,c in ipairs({"LOCAL","SAY","PARTY","RAID"}) do
    outButtons[c]=button(18+103*(i-1),-420,100,c,function()
        if F.test then F.testMode(F.test,c) end
    end)
end
label(18,-450,"Simulated reports (always local)")
for i,row in ipairs({{"incoming","Incoming"},{"multiple","Multiple"},{"clear","All clear"},{"reset","Reset"}}) do
    local key,title=row[1],row[2]
    simButtons[key]=button(18+103*(i-1),-469,100,title,function() F.simulate(key) end)
end
simButtons.enemyfc=button(18,-497,198,"Enemy carrier (WSG)",function() F.simulate("enemyfc") end)
simButtons.ourfc=button(222,-497,204,"Our carrier (WSG)",function() F.simulate("ourfc") end)
local function changeLayout(fn)
    if InCombatLockdown() then print("FBA  Change the layout after combat."); return end
    fn()
    F.refresh(true)
end
panel.reset=button(18,-539,198,"Reset position",function()
    changeLayout(function() F.db.x,F.db.y=F.defaults.x,F.defaults.y end)
end)
panel.defaults=button(222,-539,204,"Restore defaults",function()
    changeLayout(function()
        for k,v in pairs(F.defaults) do F.db[k]=v end
        F.test,F.output=nil,"LOCAL"
    end)
end)
label(18,-604,"Unlock position to move the wheel with right-drag.","GameFontHighlightSmall")
panel:SetScript("OnShow",sync)

function F.init()
    ForeverBattlegroundAlertsDB=F.settings(ForeverBattlegroundAlertsDB,ForeverBattleAlertsDB)
    ForeverBattleAlertsDB=nil
    F.db=ForeverBattlegroundAlertsDB
    F.output="LOCAL"
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local page=CreateFrame("Frame")
        page.name="Forever Battleground Alerts"
        local b=CreateFrame("Button",nil,page,"UIPanelButtonTemplate")
        b:SetPoint("TOPLEFT",20,-25)
        b:SetSize(240,28)
        b:SetText("Open Forever Battleground Alerts")
        b:SetScript("OnClick",function()
            if SettingsPanel then SettingsPanel:Hide() end
            panel:Show()
        end)
        local category=Settings.RegisterCanvasLayoutCategory(page,page.name)
        Settings.RegisterAddOnCategory(category)
    end
end
SLASH_FOREVERBATTLEGROUNDALERTS1="/fba"
SlashCmdList.FOREVERBATTLEGROUNDALERTS=function(line)
    line=line:lower():match("^%s*(.-)%s*$")
    if line=="" then panel:SetShown(not panel:IsShown()); return end
    if line=="off" then F.testMode(nil,"LOCAL"); return end
    if line=="status" then
        local map,kind,name,instance,ui=F.context()
        print("FBA 0.5.0 | instance:",name or "unavailable","type:",kind or "unavailable",
            "instanceID:",instance or "-", "uiMapID:",ui or "-",
            "detected:",map or "-", "wheel:",F.key or "hidden",
            F.test and F.output or "auto",F.pending and "pending combat end" or "")
        return
    end
    local sim=line:match("^sim%s+(%a+)$")
    if sim and simButtons[sim] then F.simulate(sim); return end
    local k,out=line:match("^test%s+(%a+)%s*(%a*)$")
    if k=="dsi" then k="di" end
    if F.maps[k] then
        out=out=="" and "LOCAL" or out:upper()
        if F.prefix[out] and out~="INSTANCE_CHAT" then F.testMode(k,out); return end
    end
    print("/fba  |  /fba test ab|di|wsg [local|say|party|raid]  |  /fba off  |  /fba status")
    print("/fba sim incoming|multiple|clear|reset|enemyfc|ourfc (local test only)")
end
