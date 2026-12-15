LinkLuaModifier("modifier_pugna_horde_life_drain",              "heroes/hero_pugna/pugna_horde_life_drain", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pugna_horde_life_drain_spell_amp",    "heroes/hero_pugna/pugna_horde_life_drain", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

pugna_horde_life_drain = class({})

--------------------------------------------------------------------------------

function pugna_horde_life_drain:Precache(context)
	PrecacheResource("particle", "particles/units/heroes/hero_pugna/pugna_life_give.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_pugna/pugna_life_drain.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_pugna/pugna_shard_life_give.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_pugna/pugna_shard_life_drain.vpcf", context)
end

--------------------------------------------------------------------------------

function pugna_horde_life_drain:Spawn()
    if IsServer() then
        self.hTargets = {}
    end
end

--------------------------------------------------------------------------------

function pugna_horde_life_drain:CastFilterResultTarget(hTarget)
    local hCaster = self:GetCaster()

    if hCaster:HasShard() and hTarget:GetUnitName() == "npc_dota_pugna_nether_ward_1_horde" then
        return UF_SUCCESS
    end

	local nResult = UnitFilter(
		hTarget,
		DOTA_UNIT_TARGET_TEAM_BOTH,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE,
		hCaster:GetTeamNumber()
	)

	if nResult ~= UF_SUCCESS then
		return nResult
	end

    if hTarget == hCaster then
        return UF_FAIL_NOT_PLAYER_CONTROLLED
    end

	return UF_SUCCESS
end

--------------------------------------------------------------------------------

function pugna_horde_life_drain:OnSpellStart()
    local hCaster = self:GetCaster()
    local hTarget = self:GetCursorTarget()

    if hTarget:TriggerSpellAbsorb(self) then
        return
    end

    hTarget:AddNewModifier(hCaster, self, "modifier_pugna_horde_life_drain", {duration = -1, bShard = 0, nOriginID = hCaster:entindex()})

    EmitSoundOn("Hero_Pugna.LifeDrain.Cast", hCaster)
    EmitSoundOn("Hero_Pugna.LifeDrain.Loop", hCaster)

    self.hTarget = hTarget
end

--------------------------------------------------------------------------------

function pugna_horde_life_drain:OnChannelFinish(bInterrupted)
    StopSoundOn("Hero_Pugna.LifeDrain.Cast", self:GetCaster())
    StopSoundOn("Hero_Pugna.LifeDrain.Loop", self:GetCaster())

    if self.hTarget and self.hTarget:HasModifier("modifier_pugna_horde_life_drain") then
        self.hTarget:RemoveModifierByName("modifier_pugna_horde_life_drain")
    end

    self.hTarget = nil
end

--------------------------------------------------------------------------------

modifier_pugna_horde_life_drain = class({})

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain:IsPurgable()   return false end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain:OnCreated(kv)
    if not IsServer() then return end

    local hCaster = self:GetCaster()
    local hParent = self:GetParent()
    local hAbility = self:GetAbility()
    self.hOrigin = EntIndexToHScript(kv.nOriginID)
    self.bShard = ParseBool(kv.bShard)

    local nCastRange = hAbility:GetEffectiveCastRange(hParent:GetAbsOrigin(), hParent)
    local nDamage = hAbility:GetSpecialValueFor("health_drain")
    self.nBreakRange = nCastRange + hAbility:GetSpecialValueFor("drain_buffer")
    self.flTickRate = hAbility:GetSpecialValueFor("tick_rate")

    self.hTargets = {}
    self.bShardCast = hParent:GetUnitName() == "npc_dota_pugna_nether_ward_1_horde"
    self.bAlly = hParent:GetTeamNumber() == hCaster:GetTeamNumber() and not self.bShardCast
    self.hReceptor = self.bAlly and hParent or hCaster
    self.hEmitter = self.bAlly and self.hOrigin or hParent
    local sDrainFX = self.bAlly and "particles/units/heroes/hero_pugna/pugna_life_give.vpcf" or "particles/units/heroes/hero_pugna/pugna_life_drain.vpcf"
    
    local vType = self.hReceptor:GetHealthPercent() == 100 and Vector(1, 0, 0) or Vector(0, 0, 0)

    if hParent:IsIllusion() and not self.bAlly then
        hParent:Kill(hAbility, hCaster)
        self:Destroy()
        return
    end

    if self.bShardCast then
        local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hParent:GetAbsOrigin(), nil, nCastRange, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
        for _, hEnemy in pairs(hEnemies) do
            hEnemy:AddNewModifier(hCaster, hAbility, "modifier_pugna_horde_life_drain", {duration = -1, bShard = 1, nOriginID = hParent:entindex()})
            table.insert(self.hTargets, hEnemy)
        end
    end

    if self.hOrigin:GetUnitName() == "npc_dota_pugna_nether_ward_1_horde" then
        nDamage = nDamage * hAbility:GetSpecialValueFor("shard_damage_pct") / 100
    end

    self.hDamageTable = {
        attacker = hCaster,
        victim = self.hEmitter,
        damage = nDamage * self.flTickRate,
        damage_type = hAbility:GetAbilityDamageType(),
        ability = hAbility
    }

    self:StartIntervalThink(self.flTickRate)
    
    self.nDrainFX = ParticleManager:CreateParticle(sDrainFX, PATTACH_ABSORIGIN_FOLLOW, hCaster)
    ParticleManager:SetParticleControlEnt(self.nDrainFX, 0, self.hOrigin, PATTACH_POINT_FOLLOW, "attach_hitloc", self.hOrigin:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(self.nDrainFX, 1, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(self.nDrainFX, 2, self.hOrigin, PATTACH_POINT_FOLLOW, "attach_hitloc", self.hOrigin:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(self.nDrainFX, 2, self.hOrigin, PATTACH_POINT_FOLLOW, "attach_hitloc", self.hOrigin:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(self.nDrainFX, 11, vType)
    self:AddParticle(self.nDrainFX, false, false, -1, false, false)

    EmitSoundOn("Hero_Pugna.LifeDrain.Target", hParent)
end

function modifier_pugna_horde_life_drain:OnDestroy()
    if IsServer() then
        StopSoundOn("Hero_Pugna.LifeDrain.Target", self:GetParent())

        for _, hTarget in pairs(self.hTargets) do
            if hTarget:HasModifier("modifier_pugna_horde_life_drain") then
                hTarget:RemoveModifierByName("modifier_pugna_horde_life_drain")
            end
        end

        if self.bShardCast and not self:GetParent():IsAlive() then
            self:GetCaster():Interrupt()
        end
    end
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain:OnIntervalThink()
    if self.hEmitter:IsOutOfGame() or self.hEmitter:IsInvulnerable() or self:IsOutOfRange() then
        self:Destroy()
        return
    end

    local vType = self.hReceptor:GetHealthPercent() == 100 and Vector(1, 0, 0) or Vector(0, 0, 0)
    ParticleManager:SetParticleControl(self.nDrainFX, 11, vType)

    self:HandleScepter()

    if not self.bShardCast then
        ApplyDamage(self.hDamageTable)
    end
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain:HandleScepter()
    local hCaster = self:GetCaster()
    local hAbility = self:GetAbility()

    if hCaster == self:GetParent() or not hCaster:HasScepter() or self.bAlly or self.bShardCast then return end

    local flDuration = hAbility:GetSpecialValueFor("spell_amp_drain_duration")

    local nCount = hAbility:GetSpecialValueFor("spell_amp_drain_rate")

    if self.bShard then
        nCount = hAbility:GetSpecialValueFor("spell_amp_drain_rate_ward")
    end

    nCount = nCount * self.flTickRate

    hCaster:AddNewModifier(hCaster, hAbility, "modifier_pugna_horde_life_drain_spell_amp", {duration = flDuration, nCount = nCount})
    self.hEmitter:AddNewModifier(hCaster, hAbility, "modifier_pugna_horde_life_drain_spell_amp", {duration = flDuration * (1 - self.hEmitter:GetStatusResistance()), nCount = nCount})
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain:IsOutOfRange()
    return (self.hOrigin:GetAbsOrigin() - self.hEmitter:GetAbsOrigin()):Length2D() > self.nBreakRange
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain:DeclareFunctions()
    return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain:CheckState()
    return {
        [MODIFIER_STATE_INVISIBLE] = false,
        [MODIFIER_STATE_PROVIDES_VISION] = true,
    }
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain:OnTakeDamage(params)
    if IsServer() then
        local hUnit = params.unit
        local flDamage = params.damage
        local hInflictor = params.inflictor

        if not hUnit or hUnit ~= self.hEmitter or not hInflictor or not self:GetAbility() or hInflictor ~= self:GetAbility() then
            return 0
        end

        if self.hReceptor:GetHealthPercent() == 100 then
            self.hReceptor:GiveMana(flDamage)
        else
            self.hReceptor:HealWithParams(hInflictor:GetSpecialValueFor("health_drain") * self.flTickRate, hInflictor, false, true, self.hEmitter, false)
        end
    end
end

--------------------------------------------------------------------------------

modifier_pugna_horde_life_drain_spell_amp = class({})

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain_spell_amp:OnCreated(kv)
    local hAbility = self:GetAbility()
    local hParent = self:GetParent()

    self.nUnitRate = hAbility:GetSpecialValueFor("spell_amp_drain_rate")
    self.nWardRate = hAbility:GetSpecialValueFor("spell_amp_drain_rate_ward")
    self.nMultiplier = 1

    if hParent == self:GetCaster() then
        self.nMaxSpellAmp = hAbility:GetSpecialValueFor("max_spell_amp_gain")
    else
        self.nMaxSpellAmp = hAbility:GetSpecialValueFor("max_spell_amp_drain")
        self.nMultiplier = -1
    end

    if not IsServer() then return end
    self.flStacks = kv.nCount
    self:SetStackCount(math.floor(math.min(self.nMaxSpellAmp, self.flStacks)))
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain_spell_amp:OnRefresh(kv)
    if not IsServer() then return end
    self.flStacks = self.flStacks + kv.nCount
    self:SetStackCount(math.floor(math.min(self.nMaxSpellAmp, self.flStacks)))
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain_spell_amp:DeclareFunctions()
    return {MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_life_drain_spell_amp:GetModifierSpellAmplify_Percentage()
    return self:GetStackCount() * self.nMultiplier
end
