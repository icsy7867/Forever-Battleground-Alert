local _, F = ...

F.defaults = {
    theme="gold",
    scale=1, idle=.7, hover=1, drag=1, alertOpacity=1, duration=45, wsgDuration=15,
    fade=true, locked=false, x=290, y=0,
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
