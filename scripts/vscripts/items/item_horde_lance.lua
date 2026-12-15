LinkLuaModifier("modifier_item_horde_lance", 		"items/item_horde_lance.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_lance_stack", 	"items/item_horde_lance.lua", LUA_MODIFIER_MOTION_NONE)

----------------------------------------------------------------------------------------

if item_horde_lance == nil then item_horde_lance = class({}) end
item_horde_lance_2 = item_horde_lance
item_horde_lance_3 = item_horde_lance
item_horde_lance_4 = item_horde_lance
item_horde_lance_5 = item_horde_lance
item_horde_lance_6 = item_horde_lance

----------------------------------------------------------------------------------------


function item_horde_lance:GetIntrinsicModifierName()
	return "modifier_item_horde_lance" 
end

----------------------------------------------------------------------------------------

if modifier_item_horde_lance == nil then modifier_item_horde_lance = class({}) end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:IsHidden()		return true end
function modifier_item_horde_lance:IsPurgable()		return false end
function modifier_item_horde_lance:RemoveOnDeath()	return false end
function modifier_item_horde_lance:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:GetTexture()
	return "item_dragon_javelin_6"
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:OnCreated(kv)
	if IsServer() then
		self.attacks_needed = self:GetAbility():GetSpecialValueFor("attacks_needed")
		self.global_apply_modifiers = false
		self.split_shot_target = false

		for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			mod:GetAbility():SetSecondaryCharges(_)
		end
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:OnRefresh(kv)
	if IsServer() then
		self.attacks_needed = self:GetAbility():GetSpecialValueFor("attacks_needed")
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:OnDestroy()
	if IsServer() then
		if self:GetParent():FindModifierByName("modifier_item_horde_lance_stack") then
			self:GetParent():RemoveModifierByName("modifier_item_horde_lance_stack")
		end

		for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			mod:GetAbility():SetSecondaryCharges(_)
		end
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_EVENT_ON_ATTACK,

	}
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:GetModifierBonusStats_Agility()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("agi")
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:GetModifierBonusStats_Strength()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("str")
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:GetModifierConstantManaRegen()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("mana_regen")
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:GetModifierConstantHealthRegen()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("health_regen")
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:GetModifierAttackRangeBonus()
	if self:GetAbility() and self:GetParent():IsRangedAttacker() and self:GetAbility():GetSecondaryCharges() == 1 then
		return self:GetAbility():GetSpecialValueFor("bonus_range")
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:OnAttack(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if hAttacker:GetName() == "npc_dota_hero_medusa" or hAbility:GetSecondaryCharges() ~= 1 then 
			return 0
		end

		if not hAttacker:IsRangedAttacker() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() or params.no_attack_cooldown then
			return 0
		end

		if not hAttacker:HasModifier("modifier_item_horde_lance_stack") then
			hAttacker:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_lance_stack", {})
		end

		local enemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hAttacker:GetAbsOrigin(), nil, hAttacker:Script_GetAttackRange() + hAbility:GetSpecialValueFor("arrow_range"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE, FIND_CLOSEST, false)
		
		local target_number = 0
		local apply_modifiers = false

		local sModifier = hAttacker:FindModifierByName("modifier_item_horde_lance_stack")

		if self.attacks_needed > 0 then
			sModifier:IncrementStackCount()

			if sModifier:GetStackCount() == self.attacks_needed then
				apply_modifiers = true
			end
		end

		self.global_apply_modifiers = apply_modifiers
		for _, enemy in pairs(enemies) do
			if enemy ~= hTarget then
				self.split_shot_target = true
				hAttacker:PerformAttack(enemy, false, apply_modifiers, true, true, true, false, false)
				self.split_shot_target = false
				
				target_number = target_number + 1
				
				if target_number >= hAbility:GetSpecialValueFor("arrow_count") then
					break
				end
			end
		end

		if apply_modifiers then
			sModifier:SetStackCount(0)
		end
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance:GetModifierDamageOutgoing_Percentage()
	if IsServer() then
		if self.split_shot_target then
			return (100-self:GetAbility():GetSpecialValueFor("damage_modifier")) * -1
		else
			return 0
		end
	end
end

----------------------------------------------------------------------------------------

modifier_item_horde_lance_stack = class({})

function modifier_item_horde_lance_stack:IsHidden() 		return self:GetAbility():GetSpecialValueFor("attacks_needed") == 0 end
function modifier_item_horde_lance_stack:IsPurgable() 		return false end
function modifier_item_horde_lance_stack:RemoveOnDeath() 	return false end
function modifier_item_horde_lance_stack:GetTexture() 		return "item_dragon_javelin_6" end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance_stack:DeclareFunctions()
	return {MODIFIER_PROPERTY_TOOLTIP}
end

----------------------------------------------------------------------------------------

function modifier_item_horde_lance_stack:OnTooltip()
	return self:GetAbility():GetSpecialValueFor("attacks_needed")
end