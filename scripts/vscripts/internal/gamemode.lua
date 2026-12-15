mode = nil

-- This function is called as the first player loads and sets up the GameMode parameters
function GameMode:CaptureGameMode()
    if mode == nil then
        -- Set GameMode parameters
        mode = GameRules:GetGameModeEntity()        
        mode:SetRecommendedItemsDisabled( RECOMMENDED_BUILDS_DISABLED )
        mode:SetCameraDistanceOverride( CAMERA_DISTANCE_OVERRIDE )
        mode:SetCustomBuybackCostEnabled( CUSTOM_BUYBACK_COST_ENABLED )
        mode:SetCustomBuybackCooldownEnabled( CUSTOM_BUYBACK_COOLDOWN_ENABLED )
        mode:SetBuybackEnabled( BUYBACK_ENABLED )
        mode:SetTopBarTeamValuesOverride ( USE_CUSTOM_TOP_BAR_VALUES )
        mode:SetTopBarTeamValuesVisible( TOP_BAR_VISIBLE )
        mode:SetUseCustomHeroLevels ( USE_CUSTOM_HERO_LEVELS )
        mode:SetCustomXPRequiredToReachNextLevel( XP_PER_LEVEL_TABLE )

        mode:SetBotThinkingEnabled( USE_STANDARD_DOTA_BOT_THINKING )
        mode:SetTowerBackdoorProtectionEnabled( ENABLE_TOWER_BACKDOOR_PROTECTION )

        mode:SetFogOfWarDisabled(DISABLE_FOG_OF_WAR_ENTIRELY)
        mode:SetGoldSoundDisabled( DISABLE_GOLD_SOUNDS )
        mode:SetRemoveIllusionsOnDeath( REMOVE_ILLUSIONS_ON_DEATH )

        mode:SetAlwaysShowPlayerInventory( SHOW_ONLY_PLAYER_INVENTORY )
        mode:SetAnnouncerDisabled( DISABLE_ANNOUNCER )
        if FORCE_PICKED_HERO ~= nil then
            mode:SetCustomGameForceHero( FORCE_PICKED_HERO )
        end
        mode:SetFixedRespawnTime( FIXED_RESPAWN_TIME )
        mode:SetFountainConstantManaRegen( FOUNTAIN_CONSTANT_MANA_REGEN )
        mode:SetFountainPercentageHealthRegen( FOUNTAIN_PERCENTAGE_HEALTH_REGEN )
        mode:SetFountainPercentageManaRegen( FOUNTAIN_PERCENTAGE_MANA_REGEN )
        mode:SetLoseGoldOnDeath( LOSE_GOLD_ON_DEATH )
        mode:SetMaximumAttackSpeed( MAXIMUM_ATTACK_SPEED )
        mode:SetMinimumAttackSpeed( MINIMUM_ATTACK_SPEED )
        mode:SetStashPurchasingDisabled ( DISABLE_STASH_PURCHASING )

        for rune, spawn in pairs(ENABLED_RUNES) do
            mode:SetRuneEnabled(rune, spawn)
        end
        
        mode:SetUnseenFogOfWarEnabled(USE_UNSEEN_FOG_OF_WAR)
    end 
end


