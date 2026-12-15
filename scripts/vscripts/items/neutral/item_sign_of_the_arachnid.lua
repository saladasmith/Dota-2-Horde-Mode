item_sign_of_the_arachnid = class({})
LinkLuaModifier( "modifier_item_sign_of_the_arachnid", "items/neutral/item_sign_of_the_arachnid", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_sign_of_the_arachnid_effect", "items/neutral/item_sign_of_the_arachnid", LUA_MODIFIER_MOTION_NONE )


--------------------------------------------------------------------------------

function item_sign_of_the_arachnid:GetIntrinsicModifierName()
	return "modifier_item_sign_of_the_arachnid"
end

--------------------------------------------------------------------------------

function item_sign_of_the_arachnid:Spawn()
	self.required_level = self:GetSpecialValueFor( "required_level" )
end

--------------------------------------------------------------------------------

function item_sign_of_the_arachnid:OnHeroLevelUp()
	if IsServer() then
		if self:GetCaster():GetLevel() == self.required_level and self:IsInBackpack() == false then
			self:OnUnequip()
			self:OnEquip()
		end
	end
end

--------------------------------------------------------------------------------

function item_sign_of_the_arachnid:IsMuted()	
	if self.required_level > self:GetCaster():GetLevel() then
		return true
	end
	if not self:GetCaster():IsHero() then
		return true
	end
	return self.BaseClass.IsMuted( self )
end

modifier_item_sign_of_the_arachnid = class({})

--------------------------------------------------------------------------------

function modifier_item_sign_of_the_arachnid:IsHidden() 
	return true
end

--------------------------------------------------------------------------------

function modifier_item_sign_of_the_arachnid:IsPurgable()
	return false
end

----------------------------------------

function modifier_item_sign_of_the_arachnid:IsAura()
	return true
end

----------------------------------------

function modifier_item_sign_of_the_arachnid:GetModifierAura()
	return  "modifier_item_sign_of_the_arachnid_effect"
end

----------------------------------------

function modifier_item_sign_of_the_arachnid:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

----------------------------------------

function modifier_item_sign_of_the_arachnid:GetAuraSearchType()
	return DOTA_UNIT_TARGET_ALL
end

----------------------------------------

function modifier_item_sign_of_the_arachnid:GetAuraRadius()
	return self.radius
end

----------------------------------------

function modifier_item_sign_of_the_arachnid:OnCreated( kv )
	self.radius = self:GetAbility():GetSpecialValueFor( "radius" )
	self.bonus_agility = self:GetAbility():GetSpecialValueFor( "bonus_agility" )
end

----------------------------------------

function modifier_item_sign_of_the_arachnid:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
	}
	return funcs
end

----------------------------------------

function modifier_item_sign_of_the_arachnid:GetModifierBonusStats_Agility( params )
	return self.bonus_agility
end


modifier_item_sign_of_the_arachnid_effect = class({})

----------------------------------------

function modifier_item_sign_of_the_arachnid_effect:GetTexture()
	return "item_sign_of_the_arachnid"
end

----------------------------------------

function modifier_item_sign_of_the_arachnid_effect:OnCreated( kv )
	self.bonus_move_speed_pct = self:GetAbility():GetSpecialValueFor( "bonus_move_speed_pct" )
	self.attack_speed = self:GetAbility():GetSpecialValueFor( "attack_speed" )
end

----------------------------------------

function modifier_item_sign_of_the_arachnid_effect:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
	}
	return funcs
end

----------------------------------------

function modifier_item_sign_of_the_arachnid_effect:GetModifierMoveSpeedBonus_Percentage( params )
	return self.bonus_move_speed_pct
end

----------------------------------------

function modifier_item_sign_of_the_arachnid_effect:GetModifierAttackSpeedBonus_Constant( params )
	return self.attack_speed
end
