if item_exalted_solar_crest == nil then item_exalted_solar_crest = class({}) end

-----------------------------------------------------------------------------

LinkLuaModifier("modifier_item_exalted_solar_crest", 				"items/item_exalted_solar_crest", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_exalted_solar_crest_shield", 		"items/item_exalted_solar_crest", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_exalted_solar_crest_armor_addition", "items/item_exalted_solar_crest", LUA_MODIFIER_MOTION_NONE)

-----------------------------------------------------------------------------

function item_exalted_solar_crest:GetIntrinsicModifierName()
	return "modifier_item_exalted_solar_crest" 
end

-----------------------------------------------------------------------------

function item_exalted_solar_crest:OnSpellStart()
	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("duration")

	local allies = FindUnitsInRadius(caster:GetTeam(), caster:GetOrigin(), nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, ally in pairs(allies) do
		if ally:IsConsideredHero() then
			ally:AddNewModifier(caster, self, "modifier_item_exalted_solar_crest_shield", {duration = duration})
		end

		ally:AddNewModifier(caster, self, "modifier_item_exalted_solar_crest_armor_addition", {duration = duration})
		EmitSoundOn("Item.StarEmblem.Friendly", ally)
	end
end

-----------------------------------------------------------------------------

if modifier_item_exalted_solar_crest == nil then modifier_item_exalted_solar_crest = class({}) end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:IsHidden()		return true end
function modifier_item_exalted_solar_crest:IsPurgable()		return false end
function modifier_item_exalted_solar_crest:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:OnCreated()
	local ability = self:GetAbility()

	self.bonus_armor = ability:GetSpecialValueFor("bonus_armor")
	self.bonus_all_stats = ability:GetSpecialValueFor("bonus_all_stats")
	self.self_movement_speed = ability:GetSpecialValueFor("self_movement_speed")
	self.bonus_mana = ability:GetSpecialValueFor("bonus_mana")
	self.bonus_health = ability:GetSpecialValueFor("bonus_health")
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS
	}
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:GetModifierBonusStats_Strength()
	return self.bonus_all_stats
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:GetModifierBonusStats_Agility()
	return self.bonus_all_stats
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:GetModifierBonusStats_Intellect()
	return self.bonus_all_stats
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:GetModifierMoveSpeedBonus_Constant()
	return self.self_movement_speed
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:GetModifierManaBonus()
	return self.bonus_mana
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest:GetModifierHealthBonus()
	return self.bonus_health
end


-----------------------------------------------------------------------------

if modifier_item_exalted_solar_crest_shield == nil then modifier_item_exalted_solar_crest_shield = class({}) end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_shield:OnCreated()
	local ability = self:GetAbility()
	local parent = self:GetParent()

	self.absorb_amount = ability:GetSpecialValueFor("absorb_amount")
	self.max_absorb = self.absorb_amount
	
	if not IsServer() then return end
	self:SetHasCustomTransmitterData(true)

	local shield_fx = ParticleManager:CreateParticle("particles/items2_fx/pavise_friend.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(shield_fx, 1, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	self:AddParticle(shield_fx, false, false, -1, false, false)
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_shield:AddCustomTransmitterData()
	return {absorb_amount = self.absorb_amount}
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_shield:HandleCustomTransmitterData(data)
	self.absorb_amount = data.absorb_amount
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_shield:DeclareFunctions()
	return {MODIFIER_PROPERTY_INCOMING_PHYSICAL_DAMAGE_CONSTANT} 
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_shield:GetModifierIncomingPhysicalDamageConstant(event)
	if IsServer() then
		local damage = event.damage
		local reduction = -self.absorb_amount;

		self.absorb_amount = math.max(0, self.absorb_amount - damage)
		self:SendBuffRefreshToClients()

		if (self.absorb_amount < 1) then self:Destroy() end

		return reduction;
	else
		return event.report_max and self.max_absorb or self.absorb_amount;
	end
end

-----------------------------------------------------------------------------

if modifier_item_exalted_solar_crest_armor_addition == nil then modifier_item_exalted_solar_crest_armor_addition = class({}) end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_armor_addition:OnCreated()
	local ability = self:GetAbility()
	
	self.target_movement_speed = ability:GetSpecialValueFor("target_movement_speed")
	self.target_attack_speed = ability:GetSpecialValueFor("target_attack_speed")
	self.target_armor = ability:GetSpecialValueFor("target_armor")
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_armor_addition:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	} 
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_armor_addition:GetModifierMoveSpeedBonus_Percentage()
	return self.target_movement_speed
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_armor_addition:GetModifierAttackSpeedBonus_Constant()
	return self.target_attack_speed
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_armor_addition:GetModifierPhysicalArmorBonus()
	return self.target_armor
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_armor_addition:GetEffectName()
	return "particles/items3_fx/star_emblem_friend.vpcf"
end

-----------------------------------------------------------------------------

function modifier_item_exalted_solar_crest_armor_addition:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end