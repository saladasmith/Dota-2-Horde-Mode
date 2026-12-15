LinkLuaModifier("modifier_item_horde_rhyziks_eye", 					"items/item_horde_rhyziks_eye", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_rhyziks_eye_debuff", 			"items/item_horde_rhyziks_eye", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_rhyziks_eye_active_debuff", 	"items/item_horde_rhyziks_eye", LUA_MODIFIER_MOTION_NONE)

----------------------------------------------------------------------------------------------------

item_horde_rhyziks_eye = class({})

----------------------------------------------------------------------------------------------------

function item_horde_rhyziks_eye:Precache( context )
	PrecacheResource("particle", "particles/horde_items_fx/rhyziks_caustic_final.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/oracle/oracle_ti10_immortal/oracle_ti10_immortal_purifyingflames_dust_hit_shock_b.vpcf", context)
	PrecacheResource("particle", "particles/horde_items_fx/rhyziks_eye_projectile.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_frost_lich.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_sandking/sandking_caustic_finale_debuff.vpcf", context)
end

----------------------------------------------------------------------------------------------------

function item_horde_rhyziks_eye:OnSpellStart()
	local hCaster = self:GetCaster()
	local hPosition = hCaster:GetAbsOrigin()
	local iRadius = self:GetSpecialValueFor("caustic_finale_radius")
	local flDuration = self:GetSpecialValueFor("caustic_finale_duration")

	local iCurrentRadius = 0
	local hHitEnemies = {}

	EmitSoundOn("RhyziksEye.Cast", hCaster)
	local nWaveFx = ParticleManager:CreateParticle("particles/horde_items_fx/rhyziks_caustic_final.vpcf", PATTACH_ABSORIGIN, hCaster)

	Timers:CreateTimer(0.08, function()
		iCurrentRadius = iCurrentRadius + 140

		local hCurrentEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hPosition, nil, iCurrentRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, hEnemy in pairs(hCurrentEnemies) do
			if hHitEnemies[hEnemy:entindex()] == nil then
				hHitEnemies[hEnemy:entindex()] = true

				ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/items/oracle/oracle_ti10_immortal/oracle_ti10_immortal_purifyingflames_dust_hit_shock_b.vpcf", PATTACH_ABSORIGIN, hEnemy))
				
				hEnemy:AddNewModifier(hCaster, self, "modifier_item_horde_rhyziks_eye_active_debuff", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
			end
		end
		if iCurrentRadius < iRadius then
			return 0.08
		else
			ParticleManager:DestroyParticle(nWaveFx, false)
			ParticleManager:ReleaseParticleIndex(nWaveFx)
		end
	end)
end

--------------------------------------------------------------------------------

function item_horde_rhyziks_eye:GetIntrinsicModifierName()
	return "modifier_item_horde_rhyziks_eye"
end

--------------------------------------------------------------------------------

modifier_item_horde_rhyziks_eye = class({})

function modifier_item_horde_rhyziks_eye:IsHidden()			return true end
function modifier_item_horde_rhyziks_eye:IsPurgable()		return false end
function modifier_item_horde_rhyziks_eye:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:OnCreated( kv )
	local hAbility = self:GetAbility()
	self.all_attributes = hAbility:GetSpecialValueFor("all_attributes")
	self.attack_speed = hAbility:GetSpecialValueFor("attack_speed")
	self.bonus_health = hAbility:GetSpecialValueFor("bonus_health")
	self.bonus_mana = hAbility:GetSpecialValueFor("bonus_mana")

	self.illusion_caustic_pct = hAbility:GetSpecialValueFor("illusion_caustic_pct")

	self.caustic_splash_damage = hAbility:GetSpecialValueFor("caustic_splash_damage")
	self.caustic_splash_damage_pct = hAbility:GetSpecialValueFor("caustic_splash_damage_pct") / 100
	self.caustic_radius = hAbility:GetSpecialValueFor("caustic_radius")
	self.caustic_duration = hAbility:GetSpecialValueFor("caustic_duration")

	if IsServer() then
		if self:GetParent():IsIllusion() then
			self.illusion_caustic_pct = self.illusion_caustic_pct / 100
		else
			self.illusion_caustic_pct = 1
		end

		self.hDamageTable = {
			attacker = self:GetParent(),
			victim = nil, 
			damage = 0,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = hAbility
		}

		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,

		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,

		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,

		MODIFIER_PROPERTY_PROJECTILE_NAME,
	}
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:GetModifierBonusStats_Agility()
	return self.all_attributes
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:GetModifierBonusStats_Strength()
	return self.all_attributes
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:GetModifierBonusStats_Intellect()
	return self.all_attributes
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:GetModifierHealthBonus()
	return self.bonus_health
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:GetModifierManaBonus()
	return self.bonus_mana
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:GetModifierAttackSpeedBonus_Constant( params )
	return self.attack_speed
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:OnAttackLanded( params )
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hAttacker = params.attacker
	local hTarget = params.target

	if hAttacker ~= self:GetParent() or not hTarget or not hAbility or hAbility:GetSecondaryCharges() ~= 1 then
		return 0
	end

	if not UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, hAttacker:GetTeamNumber()) then
		return 0
	end

	self.hDamageTable.damage = (self.caustic_splash_damage + (hAttacker:GetPrimaryStatValue() * self.caustic_splash_damage_pct)) * self.illusion_caustic_pct

	local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self.caustic_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	for _, hEnemy in pairs(hEnemies) do
		self.hDamageTable.victim = hEnemy
		ApplyDamage(self.hDamageTable)
		hEnemy:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_rhyziks_eye_debuff", {duration = self.caustic_duration * (1 - hEnemy:GetStatusResistance())})
	end
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye:GetModifierProjectileName()
	if self:CanUseProjectile() then
		return "particles/horde_items_fx/rhyziks_eye_projectile.vpcf"
	end
end

-----------------------------------------------------------------------------------------
function modifier_item_horde_rhyziks_eye:CanUseProjectile()
	local hAttacker = self:GetParent()

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

-----------------------------------------------------------------------------------------

if modifier_item_horde_rhyziks_eye_debuff == nil then modifier_item_horde_rhyziks_eye_debuff = class({}) end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:GetTexture()	
	return "item_rhyziks_eye"
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:OnCreated()
	local hAbility = self:GetAbility()

	self.caustic_slow = hAbility:GetSpecialValueFor("caustic_slow")
	self.caustic_attack_slow = hAbility:GetSpecialValueFor("caustic_attack_slow")
	self.caustic_degen = hAbility:GetSpecialValueFor("caustic_degen")
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,

		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE,
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:GetModifierMoveSpeedBonus_Percentage()
	return self.caustic_slow
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:GetModifierAttackSpeedPercentage()
	return self.caustic_attack_slow
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:GetModifierHealAmplify_PercentageTarget( params )
	return self.caustic_degen
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:GetModifierHPRegenAmplify_Percentage( params )
	return self.caustic_degen
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:GetModifierLifestealRegenAmplify_Percentage( params )
	return self.caustic_degen
end

--------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:GetModifierSpellLifestealRegenAmplify_Percentage( params )
	return self.caustic_degen
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:GetStatusEffectName()
	return "particles/status_fx/status_effect_frost_lich.vpcf"
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_debuff:StatusEffectPriority()
	return 10
end

-----------------------------------------------------------------------------------------

modifier_item_horde_rhyziks_eye_active_debuff = class({})

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_active_debuff:GetTexture()
	return "item_rhyziks_eye"
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_active_debuff:OnCreated( kv )
	self.flReduction = self:GetAbility():GetSpecialValueFor("caustic_finale_reduction")
	self.nArmorReduction = math.floor(self.flReduction  * self:GetParent():GetPhysicalArmorValue(false) / 100) * -1

	if IsServer() then
		ParticleManager:ReleaseParticleIndex( ParticleManager:CreateParticle( "particles/units/heroes/hero_sandking/sandking_caustic_finale_debuff.vpcf", PATTACH_ABSORIGIN, self:GetParent() ) )
	end
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_active_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_active_debuff:GetModifierPhysicalArmorBonus()
	if not self.nArmorReduction then
		return 0
	end

	return self.nArmorReduction
end

-----------------------------------------------------------------------------------------

function modifier_item_horde_rhyziks_eye_active_debuff:OnTooltip()
	return self.flReduction
end