if Confrontation == nil then Confrontation = class({}) end

GhostCreeps = {
	["npc_dota_ghost"] = true,
	["npc_dota_ghost_meele"] = true,
	["npc_dota_ghost_meele_small"] = true
}

DragonCreeps = {
    ["npc_dota_toxic_dragon"] = "particles/units/heroes/hero_dragon_knight/dragon_knight_transform_green.vpcf",
    ["npc_dota_fire_dragon"] = "particles/units/heroes/hero_dragon_knight/dragon_knight_transform_red.vpcf",
    ["npc_dota_ice_dragon"] = "particles/units/heroes/hero_dragon_knight/dragon_knight_transform_blue.vpcf",
}

hBossKillLines = {
    ["npc_dota_creature_fuck_you"] = "SK_Kill",
    ["npc_dota_creature_map_boss_legion"] = "JC_Kill",
    ["npc_dota_creature_map_boss_2"] = "ID_Kill",
}

PL_Taunt = {
    ["npc_dota_hero_axe"] = "PL_KillAxe",
    ["npc_dota_hero_dazzle"] = "PL_KillDazzle",
    ["npc_dota_hero_dragon_knight"] = "PL_KillDragonKnight",
    ["npc_dota_hero_drow_ranger"] = "PL_KillDrowRanger",
    ["npc_dota_hero_gyrocopter"] = "PL_KillGyrocopter",
    ["npc_dota_hero_jakiro"] = "PL_KillJakiro",
    ["npc_dota_hero_legion_commander"] = "PL_KillLegionCommander",
    ["npc_dota_hero_leshrac"] = "PL_KillLeshrac",
    ["npc_dota_hero_lina"] = "PL_KillLina",
    ["npc_dota_hero_luna"] = "PL_KillLuna",
    ["npc_dota_hero_medusa"] = "PL_KillMedusa",
    ["npc_dota_hero_omniknight"] = "PL_KillOmniknight",
    ["npc_dota_hero_phantom_assassin"] = "PL_KillPhantomAssassin",
    ["npc_dota_hero_nevermore"] = "PL_KillShadowFiend",
    ["npc_dota_hero_sniper"] = "PL_KillSniper",
    ["npc_dota_hero_sven"] = "PL_KillSven",
    ["npc_dota_hero_templar_assassin"] = "PL_KillTemplarAssassin",
    ["npc_dota_hero_tidehunter"] = "PL_KillTideHunter",
    ["npc_dota_hero_tiny"] = "PL_KillTiny",
    ["npc_dota_hero_treant"] = "PL_KillTreant",
    ["npc_dota_hero_troll_warlord"] = "PL_KillTrollWarlord",
    ["npc_dota_hero_viper"] = "PL_KillViper",
    ["npc_dota_hero_witch_doctor"] = "PL_KillWitchDoctor",
    ["npc_dota_hero_weaver"] = "PL_KillWeaver",
    ["npc_dota_hero_windrunner"] = "PL_KillWindrunner",
    ["npc_dota_hero_zuus"] = "PL_KillZeus",
}

function Confrontation:Start()
    ListenToGameEvent('npc_spawned', Dynamic_Wrap(Confrontation, 'DelaySpawn'), self)
    ListenToGameEvent('entity_killed', Dynamic_Wrap(Confrontation, 'HandleKill'), self)
    Confrontation.bDeadChaos = false

    print("[Confrontation] Started!")
end

function Confrontation:DelaySpawn(keys)
    Timers:CreateTimer(FrameTime(), function() Confrontation:HandleSpawn(keys) end)
end

function Confrontation:HandleSpawn(keys)
    local hUnit = EntIndexToHScript(keys.entindex)

    if not hUnit or hUnit:IsNull() or not hUnit.GetUnitName or hUnit:IsIllusion() or hUnit:IsControllableByAnyPlayer() then
        return 0
    end
    
    local sName = hUnit:GetUnitName()

    -----------------------------------------------------------------
    if sName == "npc_dota_creature_fuck_you" then
        EmitGlobalSound("SK_PreSpawn")
        Timers:CreateTimer(2, function()
            EmitGlobalSound("SK_Spawn")
        end)
        GameRules:SendCustomMessage("#Spooky_Skeleton_Spawn_Notification",0,0)
    -----------------------------------------------------------------
    elseif sName == "npc_dota_creature_primordial_lifeform" then
        EmitGlobalSound("PL_PreSpawn")
        Timers:CreateTimer(3, function()
            EmitGlobalSound("PL_Spawn")
        end)
        GameRules:SendCustomMessage("#Lifeform_Spawn_Notification",0,0)
    -----------------------------------------------------------------
    elseif sName == "npc_dota_creature_map_boss_legion" then
        if self.LcAlreadySpawned ~= nil then
            EmitGlobalSound("JC_Respawn")
        else
            self.LcAlreadySpawned = true
        end
    -----------------------------------------------------------------
    elseif sName == "npc_dota_creature_map_boss_2" then
        if self.IdAlreadySpawned ~= nil then
            EmitGlobalSound("ID_Respawn")
        else
            self.IdAlreadySpawned = true
        end
    end
end

function Confrontation:HandleKill(keys)
    local hDeadUnit = EntIndexToHScript( keys.entindex_killed )
    local hKillerUnit = nil

    if not hDeadUnit or hDeadUnit:IsNull() or not hDeadUnit.GetUnitName or hDeadUnit:IsIllusion() or hDeadUnit:IsControllableByAnyPlayer() then
        return 0
    end

    if keys.entindex_attacker ~= nil then
        hKillerUnit = EntIndexToHScript( keys.entindex_attacker )
    end


    ------------------------------------------------------------
    local name = hDeadUnit:GetUnitName()
    if name == "npc_dota_creature_fuck_you" then
        EmitSoundOn("SK_Death", hDeadUnit)
    ------------------------------------------------------------
    elseif name == "npc_dota_creature_primordial_lifeform" then
        EmitSoundOn("PL_Death", hDeadUnit)
        Confrontation.bDeadChaos = true
    ------------------------------------------------------------
    elseif name == "npc_dota_creature_map_boss_legion" then
        EmitSoundOn("JC_Death", hDeadUnit)
    ------------------------------------------------------------
    elseif name == "npc_dota_creature_map_boss_2" then
        EmitSoundOn("ID_Death", hDeadUnit)
    end

    if GhostCreeps[name] then
        EmitSoundOn("GhostDeath", hDeadUnit)
        ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/frostivus_gameplay/frostivus_last_hit_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, hDeadUnit))
    end

    ------------------------------------------------------------
    ------------------------------------------------------------

    if not hKillerUnit or hKillerUnit:IsNull() or not hKillerUnit.GetUnitName or hKillerUnit:IsIllusion() or hKillerUnit:IsControllableByAnyPlayer() then
        return 0
    end

    ------------------------------------------------------------

    local sKillerName = hKillerUnit:GetUnitName()

    ------------------------------------------------------------

    if DragonCreeps[name] ~= nil then
        local vLoc = hDeadUnit:GetAbsOrigin()
        hDeadUnit:AddNoDraw()
        EmitSoundOnLocationWithCaster(vLoc, "DragonDeath", hKillerUnit)
        local nDragonDeathFX = ParticleManager:CreateParticle(DragonCreeps[name], PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(nDragonDeathFX, 0, vLoc)
        ParticleManager:ReleaseParticleIndex(nDragonDeathFX)
    end

    ------------------------------------------------------------
    ------------------------------------------------------------

    if not hDeadUnit:IsRealHero() then
        return 0
    end

    ------------------------------------------------------------

    if sKillerName == "npc_dota_creature_primordial_lifeform" then
        if PL_Taunt[hDeadUnit:GetName()] ~= nil then
            EmitSoundOn(PL_Taunt[hDeadUnit:GetName()], hKillerUnit)
        else
            EmitSoundOn("PL_Kill", hKillerUnit)
        end
    elseif hBossKillLines[sKillerName] then
        EmitSoundOn(hBossKillLines[sKillerName],  hKillerUnit)
    end
end