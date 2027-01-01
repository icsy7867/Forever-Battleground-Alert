local _, F = ...

local SIZE=240
local wheel=CreateFrame("Button","ForeverBattlegroundAlertsWheel",UIParent,
    "SecureActionButtonTemplate,SecureHandlerBaseTemplate")
wheel:Hide()
wheel:SetSize(SIZE,SIZE)
wheel:SetClampedToScreen(true)
wheel:SetFrameStrata("MEDIUM")
wheel:EnableMouse(true)
wheel:RegisterForClicks("LeftButtonDown","LeftButtonUp")
wheel:SetAttribute("useOnKeyDown",false)
wheel:SetAttribute("ready",false)
SecureHandlerWrapScript(wheel,"OnClick",wheel,F.click,F.clickPost)

-- Independent, unprotected mouse shield. It is only used when the old secure
-- wheel must wait for combat to end before it can be hidden/reconfigured.
-- Do not parent or anchor it to the secure button.
local shield=CreateFrame("Frame",nil,UIParent)
shield:SetFrameStrata("MEDIUM")
shield:SetFrameLevel(wheel:GetFrameLevel()+10)
shield:EnableMouse(true)
shield:Hide()


F.wheel,F.shield,F.size=wheel,shield,SIZE
