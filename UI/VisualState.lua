local _, F = ...

-- Priority matches the gesture lifecycle. The renderer supplies the palette.
function F.iconState(selected,confirmation,alert,held,over)
    if selected then return "selected" end
    if confirmation==6 then return "clear" end
    if confirmation==7 then return "omw" end
    if alert then return "incoming" end
    if held then return "dimmed" end
    if over then return "hover" end
    return "normal"
end
function F.tintObjective(icon,palette,state,strength)
    local c=palette[state]
    if state=="incoming" and strength<1 then
        local base=palette.normal
        icon:SetVertexColor(base[1]+(c[1]-base[1])*strength,
            base[2]+(c[2]-base[2])*strength,base[3]+(c[3]-base[3])*strength,1)
    else icon:SetVertexColor(c[1],c[2],c[3],1) end
end
