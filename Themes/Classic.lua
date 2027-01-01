local _, F = ...

local game="Interface\\Icons\\"
F:RegisterTheme("classic",{
    name="Classic",
    icons={
        Horseshoe=game.."Ability_Mount_RidingHorse", Picks=game.."INV_Pick_02",
        Corn=F.art.."FarmCorn", Logs=game.."INV_TradeskillItem_03", Anvil=game.."Trade_BlackSmithing",
        Tower=game.."INV_Misc_Key_03", Ruins=game.."INV_Misc_StoneTablet_01",
        Campfire=game.."Spell_Fire_Fire", Anchor=game.."INV_Misc_Map_01", Flag=game.."INV_BannerPVP_01",
    }
})
