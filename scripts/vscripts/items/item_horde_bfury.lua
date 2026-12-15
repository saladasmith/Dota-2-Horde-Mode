LinkLuaModifier("modifier_item_horde_bfury", 			"items/item_horde_bfury", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------------

if item_horde_bfury == nil then item_horde_bfury = class({}) end
if item_war_fury == nil then item_war_fury = item_horde_bfury end

-----------------------------------------------------------------------------------------------------------

function item_horde_bfury:GetIntrinsicModifierName()
	return "modifier_item_horde_bfury" 
end

-----------------------------------------------------------------------------------------------------------

function item_horde_bfury:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()

	if hTarget and not hTarget:IsNull() and hTarget.CutDown then
		hTarget:CutDown(hCaster:GetTeamNumber())
	else
		hTarget:Kill()
	end
end

-----------------------------------------------------------------------------------------------------------

modifier_item_horde_bfury = class({})

function modifier_item_horde_bfury:IsHidden()		return true end
function modifier_item_horde_bfury:IsPurgable() 	return false end
function modifier_item_horde_bfury:RemoveOnDeath() 	return false end
function modifier_item_horde_bfury:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_bfury:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.flHealthRegen = hAbility:GetSpecialValueFor("bonus_health_regen")
	self.flManaRegen = hAbility:GetSpecialValueFor("bonus_mana_regen")
	self.nBonusRange = hAbility:GetSpecialValueFor("bonus_attack_range")
	self.nCleavePct = hAbility:GetSpecialValueFor("cleave_damage_percent") / 100
	self.nQuellDamage = hAbility:GetSpecialValueFor("quelling_bonus")
	self.nQuellDamageRanged = hAbility:GetSpecialValueFor("quelling_bonus_ranged")
	self.nStartWidth = hAbility:GetSpecialValueFor("cleave_starting_width")
	self.nEndWidth = hAbility:GetSpecialValueFor("cleave_ending_width")
	self.nDistance = hAbility:GetSpecialValueFor("cleave_distance")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_bfury:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_bfury:GetModifierPreAttack_BonusDamage()
	return self.nDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_bfury:GetModifierConstantHealthRegen()
	return self.flHealthRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_bfury:GetModifierConstantManaRegen()
	return self.flManaRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_bfury:GetModifierAttackRangeBonus()
	if not self:GetParent():IsRangedAttacker() then
		return self.nBonusRange
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_bfury:OnAttackLanded(params)
	if IsServer() then
		local hAbility = self:GetAbility()
		local hAttacker = params.attacker
		local hTarget = params.target
		local nDamage = params.damage
		local hInflictor = params.inflictor
		local nMultiplier = 1
		------------------------------------------
		local bInstant = params.no_attack_cooldown
		local bBuilding = hTarget:IsBuilding()
		local bOther = hTarget:IsOther()
		------------------------------------------
		if not hTarget or not hAttacker or not hAbility then
			return 0
		end
		------------------------------------------
		if hAttacker ~= self:GetParent() or hAttacker:IsIllusion() or not hAttacker:IsMeleeAttacker() then
			return 0
		end
		------------------------------------------
		if bBuilding or bOther or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end
		------------------------------------------
		if hInflictor then
			local sName = hInflictor:GetAbilityName()
			if bBannedAbilities[sName] then return 0 end
			if bHalvedAbilities[sName] then nMultiplier = 0.5 end
		end

		
		------------------------------------------
		DoCleaveAttack(hAttacker, hTarget, self:GetAbility(), nDamage * self.nCleavePct * nMultiplier,  self.nStartWidth, self.nEndWidth, self.nDistance, "particles/items_fx/battlefury_cleave.vpcf")
		EmitSoundOn("DOTA_Item.BattleFury", hTarget)
		------------------------------------------
		if not hAttacker:IsMeleeAttacker() then
			return self.nQuellDamageRanged
		else
			return self.nQuellDamage
		end
	end
end

--------------------------------------------------------------------------------------------------------

bBannedAbilities = {
	["mars_gods_rebuke"] = true,
	["monkey_king_boundless_strike"] = true
}

bHalvedAbilities = {
	["tidehunter_anchor_smash"] = true,
	["dawnbreaker_fire_wreath"] = true,
	["void_spirit_astral_step"] = true
}