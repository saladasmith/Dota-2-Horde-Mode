
item_ambient_sorcery = class({})
LinkLuaModifier( "modifier_item_ambient_sorcery", "items/neutral/item_ambient_sorcery", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_ambient_sorcery_effect", "items/neutral/item_ambient_sorcery", LUA_MODIFIER_MOTION_NONE )


--------------------------------------------------------------------------------

function item_ambient_sorcery:GetIntrinsicModifierName()
	return "modifier_item_ambient_sorcery"
end

--------------------------------------------------------------------------------

function item_ambient_sorcery:Spawn()
	self.required_level = self:GetSpecialValueFor( "required_level" )
end

--------------------------------------------------------------------------------

function item_ambient_sorcery:OnHeroLevelUp()
	if IsServer() then
		if self:GetCaster():GetLevel() == self.required_level and self:IsInBackpack() == false then
			self:OnUnequip()
			self:OnEquip()
		end
	end
end

--------------------------------------------------------------------------------

function item_ambient_sorcery:IsMuted()	
	if self.required_level > self:GetCaster():GetLevel() then
		return true
	end

	if not self:GetCaster():IsHero() then
		return true
	end

	return self.BaseClass.IsMuted( self )
end

--------------------------------------------------------------------------------

modifier_item_ambient_sorcery = class({})

--------------------------------------------------------------------------------

function modifier_item_ambient_sorcery:IsHidden() 
	return true
end

--------------------------------------------------------------------------------

function modifier_item_ambient_sorcery:IsPurgable()
	return false
end

----------------------------------------

function modifier_item_ambient_sorcery:IsAura()
	return true
end

----------------------------------------

function modifier_item_ambient_sorcery:GetModifierAura()
	return  "modifier_item_ambient_sorcery_effect"
end

----------------------------------------

function modifier_item_ambient_sorcery:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

----------------------------------------

function modifier_item_ambient_sorcery:GetAuraSearchType()
	return DOTA_UNIT_TARGET_ALL
end

----------------------------------------

function modifier_item_ambient_sorcery:GetAuraRadius()
	return self.radius
end

----------------------------------------

function modifier_item_ambient_sorcery:OnCreated( kv )
	self.radius = self:GetAbility():GetSpecialValueFor( "radius" )
	self.bonus_intelligence = self:GetAbility():GetSpecialValueFor( "bonus_intelligence" )
end

----------------------------------------

function modifier_item_ambient_sorcery:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
	}

	return funcs
end

----------------------------------------

function modifier_item_ambient_sorcery:GetModifierBonusStats_Intellect( params )
	return self.bonus_intelligence
end



modifier_item_ambient_sorcery_effect = class({})

----------------------------------------

function modifier_item_ambient_sorcery_effect:GetTexture()
	return "item_ambient_sorcery"
end

----------------------------------------

function modifier_item_ambient_sorcery_effect:OnCreated( kv )
	self.aura_magic_reduction = self:GetAbility():GetSpecialValueFor( "aura_magic_reduction" )
end

----------------------------------------

function modifier_item_ambient_sorcery_effect:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
	}

	return funcs
end

----------------------------------------

function modifier_item_ambient_sorcery_effect:GetModifierMagicalResistanceBonus( params )
	return self.aura_magic_reduction
end

----------------------------------------

