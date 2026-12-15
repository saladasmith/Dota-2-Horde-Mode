LinkLuaModifier("modifier_primal_beast_horde_uproar", 	    "heroes/hero_primal_beast/primal_beast_horde_uproar", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_primal_beast_horde_uproar_slow", 	"heroes/hero_primal_beast/primal_beast_horde_uproar", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_primal_beast_horde_roared_self", 	"heroes/hero_primal_beast/primal_beast_horde_uproar", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

primal_beast_horde_uproar = class({})

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:Precache(context)
	PrecacheResource("particle", "particles/units/heroes/hero_primal_beast/primal_beast_uproar_magic_resist.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_primal_beast/primal_beast_status_effect_slow.vpcf", context)
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:Spawn()
    if not self.sCurrentTexture then
        self.sCurrentTexture = "primal_beast_uproar_none"
    else
        local nStacks = self:GetCaster():GetModifierStackCount("modifier_primal_beast_horde_uproar", self:GetCaster())
        self.sCurrentTexture = 
            nStacks == 0 and "primal_beast_uproar_none" or
            nStacks == self:GetSpecialValueFor("stack_limit") and "primal_beast_uproar_max" or
            "primal_beast_uproar_mid"
    end
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:IsRefreshable()
    return false
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:GetIntrinsicModifierName()
	return "modifier_primal_beast_horde_uproar"
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:CastFilterResult()
	return self.sCurrentTexture == "primal_beast_uproar_none" and UF_FAIL_CUSTOM or UF_SUCCESS
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:GetCustomCastError(...)
    return self.sCurrentTexture == "primal_beast_uproar_none" and "#dota_hud_error_no_uproar_stacks" or ""
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:UpdateTexture(nStacks)
    self.sCurrentTexture = 
        nStacks == 0 and "primal_beast_uproar_none" or
        nStacks == self:GetSpecialValueFor("stack_limit") and "primal_beast_uproar_max" or
        "primal_beast_uproar_mid"
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:GetAbilityTextureName()
    return self.sCurrentTexture
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:OnSpellStart()
    local hCaster = self:GetCaster()
    local flDuration = self:GetSpecialValueFor("roar_duration")
    local flSlowDuration = self:GetSpecialValueFor("slow_duration")
    local nRadius = self:GetSpecialValueFor("radius")
    local bDispell = ParseBool(self:GetSpecialValueFor("should_dispell"))
    local hModifier = hCaster:FindModifierByName("modifier_primal_beast_horde_uproar")
    local nStacks = hModifier:GetStackCount()

    hCaster:AddNewModifier(hCaster, self, "modifier_primal_beast_horde_roared_self", {duration = flDuration, nStacks = nStacks})

    local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
    for _, hEnemy in pairs(hEnemies) do
        hEnemy:AddNewModifier(hCaster, self, "modifier_primal_beast_horde_uproar_slow", {duration = flSlowDuration * (1 - hEnemy:GetStatusResistance()), nStacks = nStacks})
    end

    if bDispell then
        hCaster:Purge(false, true, false, false, false)
    end

    local nRoarFX = ParticleManager:CreateParticle("particles/units/heroes/hero_primal_beast/primal_beast_roar.vpcf", PATTACH_POINT_FOLLOW, hCaster)
    ParticleManager:SetParticleControlEnt(nRoarFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_jaw_fx", hCaster:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(nRoarFX)

    local nRoarAreaFX = ParticleManager:CreateParticle("particles/units/heroes/hero_primal_beast/primal_beast_roar_aoe.vpcf", PATTACH_ABSORIGIN, hCaster)
	ParticleManager:SetParticleControl(nRoarAreaFX, 1, Vector(nRadius, 0, 0))
	ParticleManager:ReleaseParticleIndex(nRoarAreaFX)

    EmitSoundOn(hCaster:HasScepter() and "Hero_PrimalBeast.Uproar.Scepter" or "Hero_PrimalBeast.Uproar.Cast", hCaster)

    hModifier:StartIntervalThink(-1)
    hModifier:SetStackCount(0)
    self:StartCooldown(flDuration)
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:OnProjectileThink_ExtraData(vLocation, hExtraData)
	local hSoundEnt = EntIndexToHScript(hExtraData.nSoundID)
	if not hSoundEnt or hSoundEnt:IsNull() then return end

	hSoundEnt:SetOrigin(vLocation)
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:OnProjectileHit_ExtraData(hTarget, vLocation, hExtraData)
    if hTarget then
        local hCaster = self:GetCaster()

        ApplyDamage({
            attacker = hCaster,
            victim = hTarget,
            damage = self:GetSpecialValueFor("projectile_damage") + hCaster:GetStrength() * self:GetSpecialValueFor("projectile_damage_strength") / 100,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })

        hTarget:AddNewModifier(hCaster, self, "modifier_break", {duration = self:GetSpecialValueFor("projectile_break_duration")})
        EmitSoundOn("Hero_PrimalBeast.Uproar.Target", hTarget)
    else
        local hSoundEnt = EntIndexToHScript(hExtraData.nSoundID)

        if hExtraData.nSplitCount > 0 then
            local vOldOrigin = Vector(hExtraData.x, hExtraData.y, hExtraData.z)
            local vStartingPoint = vLocation + (vOldOrigin - vLocation):Normalized() * 1000
            local nAngle = self:GetSpecialValueFor("splinter_angle")
            local vRightPoint = RotatePosition(vStartingPoint, QAngle(0, -nAngle, 0), vLocation)
            local vLeftPoint = RotatePosition(vStartingPoint, QAngle(0, nAngle, 0), vLocation)

            local vDirection = vRightPoint - vStartingPoint
            vDirection.z = 0
            vDirection = vDirection:Normalized()
            self:CreateSplinter(vDirection, vLocation, hExtraData.nSplitCount - 1)

            vDirection = vLeftPoint - vStartingPoint
            vDirection.z = 0
            vDirection = vDirection:Normalized()
            self:CreateSplinter(vDirection, vLocation, hExtraData.nSplitCount - 1)

            hSoundEnt:EmitSoundParams("Hero_PrimalBeast.Uproar.Projectile.Split", 1, 0.5, 0)
        end
        
        if hSoundEnt and not hSoundEnt:IsNull() then
            hSoundEnt:StopSound("Hero_PrimalBeast.Uproar.Projectile")
            hSoundEnt:Destroy()
        end
    end
end

--------------------------------------------------------------------------------

function primal_beast_horde_uproar:CreateSplinter(vDirection, vOrigin, nSplitCount)
    local hSoundEnt = CreateModifierThinker(self:GetCaster(), self, "", {}, vOrigin, self:GetCaster():GetTeamNumber(), false)
    hSoundEnt:EmitSoundParams("Hero_PrimalBeast.Uproar.Projectile", 1, 0.25, 0)

    ProjectileManager:CreateLinearProjectile({
        Ability				= self,
        EffectName			= "particles/units/heroes/hero_primal_beast/primal_beast_tectonic_shift_projectile_fix.vpcf",
        vSpawnOrigin		= vOrigin,
        fDistance			= self:GetSpecialValueFor("projectile_distance"),
        fStartRadius		= self:GetSpecialValueFor("projectile_width"),
        fEndRadius			= self:GetSpecialValueFor("projectile_width"),
        Source				= self:GetCaster(),
        bHasFrontalCone		= true,
        bReplaceExisting	= false,
        iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        fExpireTime         = GameRules:GetGameTime() + self:GetSpecialValueFor("split_delay"),
        bDeleteOnHit		= false,
        vVelocity           = vDirection * self:GetSpecialValueFor("projectile_speed"),
        bProvidesVision		= false,
        ExtraData           = {
            nSplitCount = nSplitCount,
            nSoundID = hSoundEnt:entindex()
        }
    })
end

--------------------------------------------------------------------------------

modifier_primal_beast_horde_uproar = class({})

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar:IsHidden()          return self:GetStackCount() < 1 end
function modifier_primal_beast_horde_uproar:IsPurgable()        return false end
function modifier_primal_beast_horde_uproar:RemoveOnDeath()     return false end
function modifier_primal_beast_horde_uproar:DestroyOnExpire()   return false end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar:OnCreated(kv)
    local hAbility = self:GetAbility()

    self.nMaxStacks = hAbility:GetSpecialValueFor("stack_limit")
    self.flStackDuration = hAbility:GetSpecialValueFor("stack_duration")
    self.nMinDamage = hAbility:GetSpecialValueFor("damage_limit")
    self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar:OnRefresh(kv)
    self:OnCreated(kv)
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar:OnIntervalThink()
    self:StartIntervalThink(-1)
    self:SetStackCount(0)
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar:DeclareFunctions()
	return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar:GetModifierPreAttack_BonusDamage()
    return self.nDamage
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar:OnTakeDamage(params)
    if IsServer() then
        local hUnit = params.unit
        local hAbility = self:GetAbility()
        local flDamage = params.damage

        if not hUnit or hUnit ~= self:GetParent() or hUnit:PassivesDisabled() or flDamage < self.nMinDamage or hUnit:HasModifier("modifier_primal_beast_horde_roared_self") then
            return 0
        end

        if self:GetStackCount() < self.nMaxStacks then
            self:IncrementStackCount()

            if self:GetStackCount() == self.nMaxStacks then
                EmitSoundOn("Hero_PrimalBeast.Uproar.MaxStacks", hUnit)
            end
        end

        self:SetDuration(self.flStackDuration, true)
        self:StartIntervalThink(self.flStackDuration)
    end
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar:OnStackCountChanged(nStackCount)
    self:GetAbility():UpdateTexture(self:GetStackCount())
end

--------------------------------------------------------------------------------

modifier_primal_beast_horde_roared_self = class({})

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_roared_self:OnCreated(kv)
    local hAbility = self:GetAbility()
    local hParent = self:GetParent()

    self.nDamagePerStack = hAbility:GetSpecialValueFor("bonus_damage_per_stack")
    self.nArmorPerStack = hAbility:GetSpecialValueFor("roared_bonus_armor")
    self.nBonusAoePerStack = hAbility:GetSpecialValueFor("roared_bonus_aoe_pct")

    if IsServer() then
        self:SetStackCount(kv.nStacks)

        local nUproarFX = ParticleManager:CreateParticle("particles/units/heroes/hero_primal_beast/primal_beast_uproar_magic_resist.vpcf", PATTACH_OVERHEAD_FOLLOW, hParent)
        ParticleManager:SetParticleControlEnt(nUproarFX, 2, hParent, PATTACH_OVERHEAD_FOLLOW, nil, hParent:GetAbsOrigin(), true)
        self:AddParticle(nUproarFX, false, false, -1, false, true)

        if hParent:HasScepter() then
            self:InitializeScepter()
        end

        if self.nBonusAoePerStack > 0 then
            hParent:AddAoEBonus(self.nBonusAoePerStack * self:GetStackCount(), self:GetDuration())
        end
    end

    local nStacks = self:GetStackCount()

    self.sCurrentTexture = 
        nStacks == 0 and "primal_beast_uproar_none" or
        nStacks == hAbility:GetSpecialValueFor("stack_limit") and "primal_beast_uproar_max" or
        "primal_beast_uproar_mid"
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_roared_self:OnDestroy()
    if IsClient() then return end
    if self:GetElapsedTime() + 0.1 < self:GetDuration() then
        hParent:RemoveAoEBonus(self.nBonusAoePerStack * self:GetStackCount())
    end
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_roared_self:InitializeScepter()
    local hAbility = self:GetAbility()

    self.nDelay = hAbility:GetSpecialValueFor("split_delay")
    self.nSpeed = hAbility:GetSpecialValueFor("projectile_speed")
    self.nWaves = hAbility:GetSpecialValueFor("projectile_waves")

    self.hProjectile = {
        Ability				= hAbility,
        EffectName			= "particles/units/heroes/hero_primal_beast/primal_beast_tectonic_shift_projectile_fix.vpcf",
        fDistance			= hAbility:GetSpecialValueFor("projectile_distance"),
        fStartRadius		= hAbility:GetSpecialValueFor("projectile_width"),
        fEndRadius			= hAbility:GetSpecialValueFor("projectile_width"),
        Source				= self:GetParent(),
        bHasFrontalCone		= true,
        bReplaceExisting	= false,
        iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        bDeleteOnHit		= false,
        bProvidesVision		= false,
        ExtraData           = {
            nSplitCount = hAbility:GetSpecialValueFor("max_split_amount") - 1
        }
    }

    self:StartIntervalThink(self.nDelay)
    self:OnIntervalThink()
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_roared_self:OnIntervalThink()
    local hParent = self:GetParent()
    local hAbility = self:GetAbility()
    local vOrigin = hParent:GetAbsOrigin()
    local vStartingPoint = vOrigin + hParent:GetForwardVector() * 1000
    local nProjectileCount = self:GetStackCount()
    local nAngle = 360 / nProjectileCount
    
    self.hProjectile.vSpawnOrigin = vOrigin
    self.hProjectile.fExpireTime = GameRules:GetGameTime() + self.nDelay    

    for i = 0, nProjectileCount do
        local vPos = RotatePosition(hParent:GetAbsOrigin(), QAngle(0, i * nAngle, 0), vStartingPoint)
        local vDirection = vPos - hParent:GetAbsOrigin()

        vDirection.z = 0
        vDirection = vDirection:Normalized()

        self.hProjectile.vVelocity = vDirection * self.nSpeed

        self.hProjectile.ExtraData.x = vOrigin.x
        self.hProjectile.ExtraData.y = vOrigin.y
        self.hProjectile.ExtraData.z = vOrigin.z

        local hSoundEnt = CreateModifierThinker(hParent, hAbility, "", {}, vOrigin, hParent:GetTeamNumber(), false)
        hSoundEnt:EmitSoundParams("Hero_PrimalBeast.Uproar.Projectile", 1, 0.25, 0)

        self.hProjectile.ExtraData.nSoundID = hSoundEnt:entindex()

        ProjectileManager:CreateLinearProjectile(self.hProjectile)    
    end

    self.nWaves = self.nWaves - 1

    if self.nWaves < 1 then
        self:StartIntervalThink(-1)
    end
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_roared_self:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_roared_self:GetModifierPreAttack_BonusDamage()
    return self.nDamagePerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_roared_self:GetModifierPhysicalArmorBonus()
    return self.nArmorPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_roared_self:GetTexture()
    return self.sCurrentTexture
end

--------------------------------------------------------------------------------

modifier_primal_beast_horde_uproar_slow = class({})

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar_slow:IsPurgable() return true end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar_slow:OnCreated(kv)
    local hAbility = self:GetAbility()

    self.nSlowPerStack = -self:GetAbility():GetSpecialValueFor("move_slow_per_stack")

    if IsServer() then
        self:SetStackCount(kv.nStacks)
    end

    local nStacks = self:GetStackCount()

    self.sCurrentTexture = 
        nStacks == 0 and "primal_beast_uproar_none" or
        nStacks == hAbility:GetSpecialValueFor("stack_limit") and "primal_beast_uproar_max" or
        "primal_beast_uproar_mid"
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar_slow:DeclareFunctions()
    return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.nSlowPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar_slow:GetStatusEffectName()
	return "particles/units/heroes/hero_primal_beast/primal_beast_status_effect_slow.vpcf"
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar_slow:StatusEffectPriority()
	return MODIFIER_PRIORITY_NORMAL
end

--------------------------------------------------------------------------------

function modifier_primal_beast_horde_uproar_slow:GetTexture()
    return self.sCurrentTexture
end