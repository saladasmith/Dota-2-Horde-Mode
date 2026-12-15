if item_mask_of_insanity == nil then item_mask_of_insanity = class({}) end

-----------------------------------------------------------------------------------------------------------

LinkLuaModifier("modifier_item_mask_of_insanity", 			"items/item_mask_of_insanity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_mask_of_insanity_buff", 		"items/item_mask_of_insanity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_mask_of_insanity_edge", 		"items/item_mask_of_insanity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_mask_of_insanity_edge_cd", 	"items/item_mask_of_insanity", LUA_MODIFIER_MOTION_NONE)

-----------------------------------------------------------------------------------------------------------

function item_mask_of_insanity:GetIntrinsicModifierName()
	return "modifier_item_mask_of_insanity" 
end

-----------------------------------------------------------------------------------------------------------

function item_mask_of_insanity:OnSpellStart()
	local hCaster = self:GetCaster()

	hCaster:AddNewModifier(hCaster, self, "modifier_item_mask_of_insanity_buff", {duration = self:GetSpecialValueFor("hysteria_duration")})
	EmitSoundOn("Item_MaskOfInsanity.Activate", hCaster)
	EmitSoundOn("Item_MaskOfInsanity.Activate2", hCaster)

	if hCaster:HasModifier("modifier_item_mask_of_insanity_edge_cd") then
		hCaster:RemoveModifierByName("modifier_item_mask_of_insanity_edge_cd")
	end
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_mask_of_insanity == nil then modifier_item_mask_of_insanity = class({}) end

function modifier_item_mask_of_insanity:IsHidden()		return true end
function modifier_item_mask_of_insanity:IsPurgable()	return false end
function modifier_item_mask_of_insanity:RemoveOnDeath()	return false end
function modifier_item_mask_of_insanity:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity:OnCreated()
	local hAbility = self:GetAbility()

	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nLifesteal = hAbility:GetSpecialValueFor("lifesteal_percent")
	self.nCooldownReduction = hAbility:GetSpecialValueFor("cooldown_reduction")
	self.nHealth = hAbility:GetSpecialValueFor("bonus_health")
	self.flManaRegen = hAbility:GetSpecialValueFor("bonus_mana_regen")
	self.nEternalCD = hAbility:GetSpecialValueFor("eternal_cd")
	self.nHysteriaEternalCD = hAbility:GetSpecialValueFor("hysteria_eternal_cd")
	self.flEternalDuration = hAbility:GetSpecialValueFor("eternal_duration")

	self.DisabledItems = 
	{
		["item_power_treads"] = true,
		["item_vambrace"] = true,
		["item_horde_magic_stick"] = true,
		["item_horde_magic_wand"] = true,
		["horde_high_five"] = true
	}

	if not IsServer() then return end
	
	for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
		hModifier:GetAbility():SetSecondaryCharges(_)
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity:GetModifierHealthBonus()
	return self.nHealth
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity:GetModifierConstantManaRegen()
	return self.flManaRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity:GetModifierPreAttack_BonusDamage()
	return self.nDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity:GetModifierPercentageCooldown()
	if self:GetAbility() and self:GetAbility():GetSecondaryCharges() == 1 then
		return self.nCooldownReduction
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity:OnAttackLanded( params )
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

		if hAttacker:HasModifier("modifier_item_mask_of_insanity_buff") and not hAttacker:HasModifier("modifier_item_mask_of_insanity_edge_cd") then
			self:ProcEternalEdge()
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity:OnAbilityFullyCast(params)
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

		self:ProcEternalEdge()
	end
end


function modifier_item_mask_of_insanity:ProcEternalEdge()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	local nCooldown = hParent:HasModifier("modifier_item_mask_of_insanity_buff") and self.nHysteriaEternalCD or self.nEternalCD

	hParent:AddNewModifier(hParent, hAbility, "modifier_item_mask_of_insanity_edge", {duration = self.flEternalDuration})
	hParent:AddNewModifier(hParent, hAbility, "modifier_item_mask_of_insanity_edge_cd", {duration = nCooldown * hParent:GetCooldownReduction()})
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_mask_of_insanity_buff == nil then modifier_item_mask_of_insanity_buff = class({}) end

function modifier_item_mask_of_insanity_buff:IsPurgable()		return true end
function modifier_item_mask_of_insanity_buff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_buff:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nAttackSpeed = hAbility:GetSpecialValueFor("hysteria_bonus_attack_speed")
	self.nMoveSpeed = hAbility:GetSpecialValueFor("hysteria_bonus_movement_speed")
	self.nArmor = hAbility:GetSpecialValueFor("hysteria_armor_reduction") * -1
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_buff:CheckState()
	return {
		[MODIFIER_STATE_SILENCED] = true
	}
end


-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_buff:GetModifierAttackSpeedBonus_Constant() 
	return self.nAttackSpeed
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_buff:GetModifierMoveSpeedBonus_Constant()
	return self.nMoveSpeed
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_buff:GetModifierPhysicalArmorBonus()
	return self.nArmor
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_buff:GetEffectName()
	return "particles/items2_fx/mask_of_madness.vpcf"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_buff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_mask_of_insanity_edge == nil then modifier_item_mask_of_insanity_edge = class({}) end

function modifier_item_mask_of_insanity_edge:IsPurgable()		return true end
function modifier_item_mask_of_insanity_edge:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_edge:OnCreated(kv)
	local hAbility = self:GetAbility()

	if self:GetParent():HasModifier("modifier_item_mask_of_insanity_buff") then
		self.nDamagePercent = hAbility:GetSpecialValueFor("hysteria_eternal_damage")
	else
		self.nDamagePercent = hAbility:GetSpecialValueFor("eternal_damage")
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_edge:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_edge:GetModifierProcAttack_BonusDamage_Physical()
	if IsServer() then
		local nAttackDamage = self:GetParent():GetAverageTrueAttackDamage(nil)
		
		return self.nDamagePercent * nAttackDamage / 100
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_edge:OnAttackLanded(params)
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

function modifier_item_mask_of_insanity_edge:OnTooltip()
	return self.nDamagePercent
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_edge:GetEffectName()
	return "particles/items/kris_of_eternity.vpcf"
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_edge:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------------------------------

modifier_item_mask_of_insanity_edge_cd = modifier_item_mask_of_insanity_edge_cd or class({})

--------------------------------------------------------------------------------

function modifier_item_mask_of_insanity_edge_cd:IsPurgable() 		return false end
function modifier_item_mask_of_insanity_edge_cd:RemoveOnDeath()	return false end