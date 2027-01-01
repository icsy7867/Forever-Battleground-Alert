local _, F = ...

F.actions = {"1", "2", "3", "4", "5+", "CLEAR", "OMW"}
F.prefix = {LOCAL="", SAY="/s ", PARTY="/p ", RAID="/raid ", INSTANCE_CHAT="/i "}
function F.public(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

F.maps,F.mapOrder={},{}
F.maxDestinations=0
function F:RegisterBattleground(id,map)
    assert(not self.maps[id] and map.geometry and map.suffix and #map>0,"Invalid battleground "..id)
    map.flagMode=map.flagMode==true
    self.maps[id]=map
    self.mapOrder[#self.mapOrder+1]=id
    self.maxDestinations=math.max(self.maxDestinations,#map)
end
F.state={hover=0,noteUntil=0,flashUntil=0,ownUntil=0}
