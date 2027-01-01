local _, F = ...

F:RegisterBattleground("wsg",{
    buttonWidth=104, geometry="wsg", suffix="WSG", name="Warsong Gulch", uiMap=1460, instance=489, flagMode=true,
    {"Our Ramp","OUR\nRAMP","","home ramp","own ramp"},
    {"Enemy Ramp","ENEMY\nRAMP","","their ramp"},
    {"Enemy Tunnel","ENEMY\nTUNNEL","","their tunnel"},
    {"Our Tunnel","OUR\nTUNNEL","","home tunnel","own tunnel"},
    {"Middle","MID","","mid","midfield","center","centre"},
    {"Our Roof","OUR\nROOF","","home roof","own roof"},
    {"Enemy Roof","ENEMY\nROOF","","their roof"}
})
