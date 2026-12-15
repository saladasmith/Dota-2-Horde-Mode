item_preserved_skull = class({})
LinkLuaModifier( "modifier_item_preserved_skull", "items/neutral/item_preserved_skull", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_preserved_skull_effect", "items/neutral/item_preserved_skull", LUA_MODIFIER_MOTION_NONE )


--------------------------------------------------------------------------------

function item_preserved_skull:GetIntrinsicModifierName()
	return "modifier_item_preserved_skull"
end

--------------------------------------------------------------------------------

function item_preserved_skull:Spawn()
	self.required_level = self:GetSpecialValueFor( "required_level" )
end

--------------------------------------------------------------------------------

function item_preserved_skull:OnHeroLevelUp()
	if IsServer() then
		if self:GetCaster():GetLevel() == self.required_level and self:IsInBackpack() == false then
			self:OnUnequip()
			self:OnEquip()
		end
	end
end

--------------------------------------------------------------------------------

function item_preserved_skull:IsMuted()	
	if self.required_level > self:GetCaster():GetLevel() then
		return true
	end
	if not self:GetCaster():IsHero() then
		return true
	end
	return self.BaseClass.IsMuted( self )
end


modifier_item_preserved_skull = class({})

--------------------------------------------------------------------------------

function modifier_item_preserved_skull:IsHidden() 
	return true
end

--------------------------------------------------------------------------------

function modifier_item_preserved_skull:IsPurgable()
	return false
end

----------------------------------------

function modifier_item_preserved_skull:IsAura()
	return true
end

----------------------------------------

function modifier_item_preserved_skull:GetModifierAura()
	return  "modifier_item_preserved_skull_effect"
end

----------------------------------------

function modifier_item_preserved_skull:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

----------------------------------------

function modifier_item_preserved_skull:GetAuraSearchType()
	return DOTA_UNIT_TARGET_ALL
end

----------------------------------------

function modifier_item_preserved_skull:GetAuraRadius()
	return self.radius
end

----------------------------------------

function modifier_item_preserved_skull:OnCreated( kv )
	self.radius = self:GetAbility():GetSpecialValueFor( "radius" )
	self.bonus_intelligence = self:GetAbility():GetSpecialValueFor( "bonus_intelligence" )
end

----------------------------------------

function modifier_item_preserved_skull:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
	}
	return funcs
end

----------------------------------------

function modifier_item_preserved_skull:GetModifierBonusStats_Intellect( params )
	return self.bonus_intelligence
end



modifier_item_preserved_skull_effect = class({})

----------------------------------------

function modifier_item_preserved_skull_effect:GetTexture()
	return "item_preserved_skull"
end

----------------------------------------

function modifier_item_preserved_skull_effect:OnCreated( kv )
	self.cooldown_reduction_pct = self:GetAbility():GetSpecialValueFor( "cooldown_reduction_pct" )
	self.aura_mana_regen = self:GetAbility():GetSpecialValueFor( "aura_mana_regen" )
end

----------------------------------------

function modifier_item_preserved_skull_effect:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
	}
	return funcs
end

----------------------------------------

function modifier_item_preserved_skull_effect:GetModifierConstantManaRegen( params )
	return self.aura_mana_regen
end

----------------------------------------

function modifier_item_preserved_skull_effect:GetModifierPercentageCooldown( params )
	return self.cooldown_reduction_pct
end



