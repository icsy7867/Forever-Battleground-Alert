local _, F = ...

F.art="Interface\\AddOns\\ForeverBattlegroundAlerts\\Art\\"
F.themes,F.themeOrder={},{}
-- Resolve once at load. Copy nested overrides so child styles cannot mutate parents.
local function merge(target,source)
    for key,value in pairs(source) do
        if type(value)=="table" then
            local child=type(target[key])=="table" and target[key] or {}
            target[key]=merge(child,value)
        else target[key]=value end
    end
    return target
end
local base={
    faces={AB="WheelAB",["4"]="Wheel4",WSG="WheelWSG"},center="Center",
    icons={},tint=false,iconSize=26,labelSize=12,
    colors={text={1,.9,.66},pressed={1,.83,.33},selected={1,.76,.26},
        clear={.35,1,.60},omw={.35,.78,1},incoming={1,.32,.16},
        dimmed={.10,.08,.06},silent={.7,.78,.85},carrier={.80,.82,.89},
        flagIncoming={1,.55,.22}}
}
function F:RegisterTheme(id,definition)
    assert(type(id)=="string" and not self.themes[id] and type(definition.name)=="string","Invalid or duplicate theme")
    local parent=base
    if definition.inherits then
        parent=assert(self.themes[definition.inherits],"Register parent theme first")
    end
    self.themes[id]=merge(merge({},parent),definition)
    self.themeOrder[#self.themeOrder+1]=id
end
function F.iconPath(theme,objective)
    return theme.icons[objective[3]] or F.art..objective[3]
end
