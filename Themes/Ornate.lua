local _, F = ...

F:RegisterTheme("ornate",{
    name="Ornate (Auto)",inherits="gold",
    faces={AB="OrnateAB",["4"]="Ornate4",WSG="OrnateWSG"},
    factionSuffixes={Alliance="Alliance",Horde="Horde"},
    center="OrnateCenter"
})

-- Pin only the artwork. Flag ownership still follows the player's faction.
for _,side in ipairs({"Horde","Alliance"}) do
    local faces={}
    for key,base in pairs(F.themes.ornate.faces) do
        faces[key]=base..side
    end
    F:RegisterTheme("ornate"..side,{
        name=side.." Ornate",inherits="ornate",faces=faces,factionSuffixes=false
    })
end
