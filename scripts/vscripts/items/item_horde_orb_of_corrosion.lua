LinkLuaModifier( "modifier_item_horde_orb_of_corrosion", 		"items/item_horde_orb_of_corrosion", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_orb_of_corrosion_poison", "items/item_horde_orb_of_corrosion", LUA_MODIFIER_MOTION_NONE )

----------------------------------------------------------------------------------------

item_horde_orb_of_corrosion = class({})

----------------------------------------------------------------------------------------

function item_horde_orb_of_corrosion:GetIntrinsicModifierName()
	return "modifier_item_horde_orb_of_corrosion" 
end

----------------------------------------------------------------------------------------

modifier_item_horde_orb_of_corrosion = class({})

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion:IsHidden()		return true end
function modifier_item_horde_orb_of_corrosion:IsPurgable()		return false end
function modifier_item_horde_orb_of_corrosion:RemoveOnDeath()	return false end
function modifier_item_horde_orb_of_corrosion:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion:OnCreated(kv)
    local ability = self:GetAbility()

    self.armor = ability:GetSpecialValueFor("armor")
	self.attack_speed = ability:GetSpecialValueFor("attack_speed")
	self.radius = ability:GetSpecialValueFor("radius")
	self.duration = ability:GetSpecialValueFor("duration")

	if not IsServer() then return end

	for _, modifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
		modifier:GetAbility():SetSecondaryCharges(_)
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion:OnDestroy()
	if not IsServer() then return end

	for _, modifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
		modifier:GetAbility():SetSecondaryCharges(_)
	end
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end 

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion:GetModifierPhysicalArmorBonus()
	return self.armor
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion:GetModifierAttackSpeedBonus_Constant()
	return self.attack_speed
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion:OnAttackLanded(event)
	if not IsServer() then return end

	local attacker = event.attacker
	local target = event.target
	local ability = self:GetAbility()

	if not ability or ability:GetSecondaryCharges() ~= 1 or attacker ~= self:GetParent() or not target or target:IsOther() then
		return 0
	end

	local enemies = FindUnitsInRadius(attacker:GetTeamNumber(), target:GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )

	for _, enemy in pairs(enemies) do
		enemy:AddNewModifier(attacker, ability, "modifier_item_horde_orb_of_corrosion_poison", {duration = self.duration * (1 - enemy:GetStatusResistance())})
	end

	if target:IsBuilding() then
		target:AddNewModifier(attacker, ability, "modifier_item_horde_orb_of_corrosion_poison", {duration = self.duration})
	end
end

----------------------------------------------------------------------------------------------------

if modifier_item_horde_orb_of_corrosion_poison == nil then modifier_item_horde_orb_of_corrosion_poison = class({}) end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:GetTexture()	
	return "item_orb_of_corrosion"
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:OnCreated(kv)
	local ability = self:GetAbility()

	self.slow = ability:GetSpecialValueFor("slow")
	self.damage = ability:GetSpecialValueFor("damage")
	self.heal_reduction = ability:GetSpecialValueFor("heal_reduction")
	self.duration = ability:GetSpecialValueFor("duration")
	self.max_stacks = ability:GetSpecialValueFor("max_stacks")

	if not IsServer() then return end

	self.damage_table = {
		attacker 		= self:GetCaster(),
		victim 			= self:GetParent(),
		damage 			= self.damage,
		damage_type		= DAMAGE_TYPE_MAGICAL,		
		ability 		= ability
	}

	self:SetStackCount(1)
	self:StartIntervalThink(1)
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:OnRefresh(kv)
	if not IsServer() then return end
	self:SetStackCount(math.min(self:GetStackCount() + 1, self.max_stacks))

	Timers:CreateTimer(self.duration, function()
		if self and not self:IsNull() then
			self:DecrementStackCount()
		end
	end)
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:OnIntervalThink()
	self.damage_table.damage = self.damage * self:GetStackCount()
	ApplyDamage(self.damage_table)

	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_POISON_DAMAGE, self:GetParent(), self.damage_table.damage, nil)
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:OnTooltip()
	return self.damage * self:GetStackCount()
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:GetModifierMoveSpeedBonus_Percentage()
	return self.slow * self:GetStackCount()
end


----------------------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:GetModifierHealAmplify_PercentageTarget( params )
	return self.heal_reduction * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:GetModifierHPRegenAmplify_Percentage( params )
	return self.heal_reduction * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:GetModifierLifestealRegenAmplify_Percentage( params )
	return self.heal_reduction * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:GetModifierSpellLifestealRegenAmplify_Percentage( params )
	return self.heal_reduction * self:GetStackCount()
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:GetEffectName()
	return "particles/units/heroes/hero_dragon_knight/dragon_knight_corrosion_debuff.vpcf"
end

----------------------------------------------------------------------------------------

function modifier_item_horde_orb_of_corrosion_poison:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end