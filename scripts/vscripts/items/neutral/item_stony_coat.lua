item_stony_coat = class({})
LinkLuaModifier( "modifier_item_stony_coat", "items/neutral/item_stony_coat", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function item_stony_coat:Precache( context )
	PrecacheResource( "particle", "particles/neutral_fx/mud_golem_hurl_boulder.vpcf", context )
end

function item_stony_coat:GetAbilityTextureName()
	return "item_stony_coat"
end

--------------------------------------------------------------------------------

function item_stony_coat:GetIntrinsicModifierName()
	return "modifier_item_stony_coat"
end

--------------------------------------------------------------------------------

function item_stony_coat:Spawn()
	self.required_level = self:GetSpecialValueFor( "required_level" )
	self.boulder_damage = self:GetSpecialValueFor( "boulder_damage" )
	self.boulder_stun_duration = self:GetSpecialValueFor( "boulder_stun_duration" )
end

--------------------------------------------------------------------------------

function item_stony_coat:OnHeroLevelUp()
	if IsServer() then
		if self:GetCaster():GetLevel() == self.required_level and self:IsInBackpack() == false then
			self:OnUnequip()
			self:OnEquip()
		end
	end
end

--------------------------------------------------------------------------------

function item_stony_coat:OnProjectileHit( hTarget, vLocation )
	if IsServer() then
		if hTarget ~= nil and hTarget:IsMagicImmune() == false and hTarget:IsInvulnerable() == false then
			local damageinfo =
			{
				victim = hTarget,
				attacker = self:GetCaster(),
				damage = self.boulder_damage,
				damage_type = DAMAGE_TYPE_MAGICAL,
				ability = self,
			}
			ApplyDamage( damageinfo )
			EmitSoundOn( "n_mud_golem.Boulder.Target", hTarget )
			hTarget:AddNewModifier( self:GetCaster(), self, "modifier_stunned", { duration = self.boulder_stun_duration } )
		end
	end

	return true
end

--------------------------------------------------------------------------------

function item_stony_coat:IsMuted()	
	if self.required_level > self:GetCaster():GetLevel() then
		return true
	end
	if not self:GetCaster():IsHero() then
		return true
	end
	return self.BaseClass.IsMuted( self )
end

modifier_item_stony_coat = class({})

------------------------------------------------------------------------------

function modifier_item_stony_coat:IsHidden() 
	return true
end

--------------------------------------------------------------------------------

function modifier_item_stony_coat:IsPurgable()
	return false
end

----------------------------------------

function modifier_item_stony_coat:OnCreated( kv )
	self.bonus_strength = self:GetAbility():GetSpecialValueFor( "bonus_strength" )
	self.bonus_armor = self:GetAbility():GetSpecialValueFor( "bonus_armor" )
	self.boulder_chance = self:GetAbility():GetSpecialValueFor( "boulder_chance" )
	self.boulder_speed = self:GetAbility():GetSpecialValueFor( "boulder_speed" )
end

--------------------------------------------------------------------------------

function modifier_item_stony_coat:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
	return funcs
end

--------------------------------------------------------------------------------

function modifier_item_stony_coat:GetModifierBonusStats_Strength( params )
	return self.bonus_strength
end 

--------------------------------------------------------------------------------

function modifier_item_stony_coat:GetModifierPhysicalArmorBonus( params )
	return self.bonus_armor
end

--------------------------------------------------------------------------------

function modifier_item_stony_coat:OnTakeDamage( params )
	if IsServer() then
		if params.unit == self:GetParent() then
			local hAttacker = params.attacker
			if hAttacker ~= nil and hAttacker ~= self:GetParent() and not hAttacker:IsBuilding() and RollPercentage( self.boulder_chance ) then
				local info = 
				{
					Target = hAttacker,
					Source = self:GetParent(),
					Ability = self:GetAbility(),
					iMoveSpeed = self.boulder_speed,
					vSourceLoc = self:GetParent():GetOrigin(),
					EffectName = "particles/neutral_fx/mud_golem_hurl_boulder.vpcf",
				}
				ProjectileManager:CreateTrackingProjectile( info )

				EmitSoundOn( "n_mud_golem.Boulder.Cast", self:GetParent() )
			end
		end
	end
	return 0 
end


--------------------------------------------------------------------------------