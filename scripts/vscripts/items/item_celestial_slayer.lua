LinkLuaModifier("modifier_item_celestial_slayer", 			"items/item_celestial_slayer.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_celestial_slayer_active", 	"items/item_celestial_slayer.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_celestial_slayer_debuff", 	"items/item_celestial_slayer.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_celestial_slayer_slow",	 	"items/item_celestial_slayer.lua", LUA_MODIFIER_MOTION_NONE)

-----------------------------------------------------------------------------------------------------------

if item_celestial_slayer == nil then item_celestial_slayer = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_celestial_slayer:Precache( context )
    PrecacheResource("particle", "particles/items/celestial_judgement_proj.vpcf", context )
    PrecacheResource("particle", "particles/items/celestial_slayer_debuff.vpcf", context)
	PrecacheResource("particle", "particles/items/celestial_judgement_damage.vpcf", context)
	PrecacheResource("particle", "particles/items/celestial_judgement_active.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_nullifier_slow.vpcf", context)
end

-----------------------------------------------------------------------------------------------------------

function item_celestial_slayer:GetIntrinsicModifierName()
	return "modifier_item_celestial_slayer" 
end

-----------------------------------------------------------------------------------------------------------

function item_celestial_slayer:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

-----------------------------------------------------------------------------------------------------------

function item_celestial_slayer:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nRadius = self:GetSpecialValueFor("radius")
	local nSpeed = self:GetSpecialValueFor("projectile_speed")

	local hProjectile = {
		EffectName = "particles/items/celestial_judgement_proj.vpcf",
		Ability = self,
		Source = hCaster,
		bProvidesVision = false,
		Target = hTarget,
		iMoveSpeed = nSpeed,
		bDodgeable = true,
		bReplaceExisting = false,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
	}

	ProjectileManager:CreateTrackingProjectile(hProjectile)
	EmitSoundOn("Item_CelestialSlayer.Cast", hCaster)
end

-----------------------------------------------------------------------------------------------------------

function item_celestial_slayer:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end

	local hCaster = self:GetCaster()
	local nRadius = self:GetSpecialValueFor("radius")
	local flDuration = self:GetSpecialValueFor("active_duration")
	local flSlowDuration = self:GetSpecialValueFor("slow_interval_duration")
	local flPassiveDuration = self:GetSpecialValueFor("passive_duration")

	if hTarget:TriggerSpellAbsorb(self) then return nil end

	hTarget:Purge(true, false, false, false, false)

	hTarget:AddNewModifier(hCaster, self, "modifier_item_celestial_slayer_slow", {duration = flSlowDuration * (1 - hTarget:GetStatusResistance())})
	hTarget:AddNewModifier(hCaster, self, "modifier_item_celestial_slayer_active", {duration = flDuration})
	EmitSoundOn("Item_CelestialSlayer.Target", hTarget)
	EmitSoundOn("Item_CelestialSlayer.Layer", hTarget)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hCaster, self, "modifier_item_celestial_slayer_debuff", {duration = flPassiveDuration * (1 - hEnemy:GetStatusResistance())})
	end
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_celestial_slayer == nil then modifier_item_celestial_slayer = class({}) end

function modifier_item_celestial_slayer:IsHidden()		return true end
function modifier_item_celestial_slayer:IsPurgable()	return false end
function modifier_item_celestial_slayer:RemoveOnDeath()	return false end
function modifier_item_celestial_slayer:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:OnCreated()
	local hAbility = self:GetAbility()
	self.nMagicResistance = hAbility:GetSpecialValueFor("bonus_magical_armor")
	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.nIntellect = hAbility:GetSpecialValueFor("bonus_intelligence")
	self.nArmor = hAbility:GetSpecialValueFor("bonus_armor")
	self.nHealthRegen = hAbility:GetSpecialValueFor("bonus_regen")
	self.nManaRegen = hAbility:GetSpecialValueFor("bonus_mana_regen")
	self.nDebuffDuration = hAbility:GetSpecialValueFor("passive_duration")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:GetModifierMagicalResistanceBonus()
	return self.nMagicResistance
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:GetModifierPreAttack_BonusDamage()
	return self.nDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:GetModifierBonusStats_Intellect()
	return self.nIntellect
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:GetModifierPhysicalArmorBonus()
	return self.nArmor
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:GetModifierConstantHealthRegen()
	return self.nHealthRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:GetModifierConstantManaRegen()
	return self.nManaRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if hAttacker:IsBuilding() or hAttacker:IsOther() then
			return 0
		end

		hTarget:AddNewModifier(hAttacker, hAbility, "modifier_item_celestial_slayer_debuff", {duration = self.nDebuffDuration * (1 - hTarget:GetStatusResistance())})
	end
end

----------------------------------------------------------------------------------------------------
if modifier_item_celestial_slayer_debuff == nil then modifier_item_celestial_slayer_debuff = class({}) end

function modifier_item_celestial_slayer_debuff:IsPurgable()		return true end
function modifier_item_celestial_slayer_debuff:RemoveOnDeath()	return true end
function modifier_item_celestial_slayer_debuff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:OnCreated()
	self:SetHasCustomTransmitterData(true)

	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.nSpellAmpReduction = hAbility:GetSpecialValueFor("spell_amp_debuff") * -1
	self.nDamagePct = hAbility:GetSpecialValueFor("attack_dmg_debuff_pct")
	self.nReduction = 0

	if IsServer() then
		self.nDamageReduction = math.floor((hParent:GetAverageTrueAttackDamage(nil) * self.nDamagePct / 100)) * -1
		self:SendBuffRefreshToClients()
	end
end

--------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:AddCustomTransmitterData( )
	return
	{
		nDamageReduction = self.nDamageReduction,
	}
end

--------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:HandleCustomTransmitterData(hData)
	if IsClient() then
		if hData.nDamageReduction ~= nil then
			self.nReduction = tonumber(hData.nDamageReduction)
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE_CREEP,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:OnTooltip()
	return self.nDamagePct
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:OnTooltip2()
	return self.nReduction
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:GetModifierPreAttack_BonusDamage()
	if IsClient() then
		return self.nReduction
	else
		return self.nDamageReduction
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:GetModifierSpellAmplify_Percentage()	
	return self.nSpellAmpReduction
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:GetModifierSpellAmplify_PercentageCreep()	
	return self.nSpellAmpReduction
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:GetEffectName()
	return "particles/items/celestial_slayer_debuff.vpcf"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_debuff:ShouldUseOverheadOffset()
	return true
end

----------------------------------------------------------------------------------------------------
if modifier_item_celestial_slayer_active == nil then modifier_item_celestial_slayer_active = class({}) end

function modifier_item_celestial_slayer_active:IsPurgable()			return false end
function modifier_item_celestial_slayer_active:IsPurgeException()	return false end
function modifier_item_celestial_slayer_active:RemoveOnDeath()		return true end
function modifier_item_celestial_slayer_active:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:OnCreated()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.flSlowDuration = hAbility:GetSpecialValueFor("slow_interval_duration")
	self.nReturnPct = hAbility:GetSpecialValueFor("active_return_pct")
	self.flDamageDealt = 0

	if IsServer() then
		self:StartIntervalThink(0.2)
		self:OnIntervalThink()
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()

		if not hParent:IsAlive() then return end

		local hDamageTable = {
			victim = hParent, 
			attacker = self:GetCaster(),
			damage = self.flDamageDealt * self.nReturnPct / 100,
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_BYPASSES_INVULNERABILITY,
			ability = self:GetAbility()
		}

		ApplyDamage(hDamageTable)

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/celestial_judgement_damage.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent))
		EmitSoundOn("Item_CelestialSlayer.Damage", hParent)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:OnIntervalThink()
	self:GetParent():Purge(true, false, false, false, false)
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:OnTakeDamage(params)	
	if IsServer() then
		local flDamage = params.damage
		local hAttacker = params.attacker
		local hTarget = params.target

		if not hAttacker or hAttacker ~= self:GetParent() or hTarget:IsIllusion() or hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		self.flDamageDealt = self.flDamageDealt + flDamage
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:OnAttackLanded(params)	
	if IsServer() then
		local hCaster = self:GetCaster()
		local hAbility = self:GetAbility()
		local hTarget = params.target

		if not hTarget or hTarget ~= self:GetParent() then
			return 0
		end

		hTarget:AddNewModifier(hCaster, hAbility, "modifier_item_celestial_slayer_slow", {duration = self.flSlowDuration * (1 - hTarget:GetStatusResistance())})

		EmitSoundOn("DOTA_Item.Nullifier.Slow", hTarget)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:OnTooltip()
	return self.nReturnPct
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:GetEffectName()
	return "particles/items/celestial_judgement_active.vpcf"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:GetPriority()
	return MODIFIER_PRIORITY_ULTRA
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_active:ShouldUseOverheadOffset()
	return true
end


----------------------------------------------------------------------------------------------------
if modifier_item_celestial_slayer_slow == nil then modifier_item_celestial_slayer_slow = class({}) end

function modifier_item_celestial_slayer_slow:IsPurgable()		return true end
function modifier_item_celestial_slayer_slow:RemoveOnDeath()	return true end
function modifier_item_celestial_slayer_slow:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_slow:OnCreated()
	local hAbility = self:GetAbility()
	self.nMoveSpeedPct = hAbility:GetSpecialValueFor("slow_pct") * -1
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_slow:GetModifierMoveSpeedBonus_Percentage()	
	return self.nMoveSpeedPct
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_celestial_slayer_slow:GetStatusEffectName()
	return "particles/status_fx/status_effect_nullifier_slow.vpcf"
end

