if item_kris_of_eternity == nil then item_kris_of_eternity = class({}) end
LinkLuaModifier( "modifier_item_kris_of_eternity", 			"items/item_kris_of_eternity.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_kris_of_eternity_buff", 	"items/item_kris_of_eternity.lua", LUA_MODIFIER_MOTION_NONE )
-----------------------------------------------------------------------------------------------------------

function item_kris_of_eternity:GetIntrinsicModifierName()
	return "modifier_item_kris_of_eternity" 
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_kris_of_eternity == nil then modifier_item_kris_of_eternity = class({}) end

function modifier_item_kris_of_eternity:IsHidden()		return true end
function modifier_item_kris_of_eternity:IsPurgable()	return false end
function modifier_item_kris_of_eternity:RemoveOnDeath()	return false end
function modifier_item_kris_of_eternity:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity:OnCreated()
	local hAbility = self:GetAbility()
	self.nHealth = hAbility:GetSpecialValueFor("bonus_health")
	self.flManaRegen = hAbility:GetSpecialValueFor("bonus_mana_regen")
	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nCooldownReduction = hAbility:GetSpecialValueFor("cooldown_reduction")
	self.nLifesteal = hAbility:GetSpecialValueFor("lifesteal")
	self.flEternalDuration = hAbility:GetSpecialValueFor("eternal_duration")

	self.DisabledItems = 
	{
		["item_power_treads"] = true,
		["item_vambrace"] = true,
		["item_horde_magic_stick"] = true,
		["item_horde_magic_wand"] = true,
		["horde_high_five"] = true
	}

	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
    end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity:GetModifierHealthBonus()
	return self.nHealth
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity:GetModifierConstantManaRegen()
	return self.flManaRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity:GetModifierPreAttack_BonusDamage()
	return self.nDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity:GetModifierPercentageCooldown()
	if self:GetAbility() and self:GetAbility():GetSecondaryCharges() == 1 then
		return self.nCooldownReduction
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity:OnAttackLanded( params )
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local flDamage = params.damage
		local nCategory = params.damage_category
		local hAbility = self:GetAbility()

		if hAttacker ~= self:GetParent() or not hTarget or hAttacker == hTarget or not hAbility then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or nCategory ~= DOTA_DAMAGE_CATEGORY_ATTACK then
			return 0
		end

		hAttacker:HealWithParams(flDamage * self.nLifesteal / 100, hAbility, true, true, self:GetCaster(), false)
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity:OnAbilityFullyCast(params)
	if IsServer() then
		local hUnit = params.unit
		local hAbility = self:GetAbility()
		local sAbilityName = params.ability:GetName()

		if not hUnit or hUnit ~= self:GetParent() or not hAbility:IsCooldownReady() then
			return 0
		end

		if self.DisabledItems[sAbilityName] then
			return 0
		end

		hUnit:AddNewModifier(hUnit, hAbility, "modifier_item_kris_of_eternity_buff", {duration = self.flEternalDuration})
		hAbility:UseResources(false, false, false, true)
	end
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_kris_of_eternity_buff == nil then modifier_item_kris_of_eternity_buff = class({}) end

function modifier_item_kris_of_eternity_buff:IsPurgable()		return true end
function modifier_item_kris_of_eternity_buff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity_buff:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nDamagePercent = hAbility:GetSpecialValueFor("eternal_damage")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity_buff:GetModifierProcAttack_BonusDamage_Physical()
	if IsServer() then
		local nAttackDamage = self:GetParent():GetAverageTrueAttackDamage(nil)
		
		return self.nDamagePercent * nAttackDamage / 100
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity_buff:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target

		if hAttacker ~= self:GetParent() then
			return 0
		end

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/kris_of_eternity_strike.vpcf", PATTACH_ABSORIGIN, hTarget))
		EmitSoundOn("Item_KrisOfEternity.Target", hTarget)

		self:Destroy()
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity_buff:OnTooltip()
	return self.nDamagePercent
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity_buff:GetEffectName()
	return "particles/items/kris_of_eternity.vpcf"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_kris_of_eternity_buff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end