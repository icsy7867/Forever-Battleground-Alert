local _, F = ...

F:RegisterBattleground("wsg",{
    buttonWidth=104, geometry="wsg", suffix="WSG", name="Warsong Gulch", uiMap=1460, instance=489, flagMode=true,
    {"Our Ramp","Our\nRamp","","home ramp","own ramp"},
    {"Enemy Ramp","Enemy\nRamp","","their ramp"},
    {"Enemy Tunnel","Enemy\nTunnel","","their tunnel"},
    {"Our Tunnel","Our\nTunnel","","home tunnel","own tunnel"},
    {"Middle","MID","","mid","midfield","center","centre"},
    {"Our Roof","Our\nRoof","","home roof","own roof"},
    {"Enemy Roof","Enemy\nRoof","","their roof"}
})
