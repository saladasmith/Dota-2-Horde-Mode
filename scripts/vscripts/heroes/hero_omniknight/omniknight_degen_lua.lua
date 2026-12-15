omniknight_degen_lua = class({})
LinkLuaModifier( "modifier_degen_aura", "heroes/hero_omniknight/omniknight_degen_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_degen_debuff", "heroes/hero_omniknight/omniknight_degen_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_degen_buff", "heroes/hero_omniknight/omniknight_degen_lua", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function omniknight_degen_lua:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_omniknight/omniknight_degen_aura_debuff.vpcf", context )
end

function omniknight_degen_lua:GetIntrinsicModifierName()
	return "modifier_degen_aura"
end



function omniknight_degen_lua:OnSpellStart()
	local caster = self:GetCaster()
	local aoe = self:GetSpecialValueFor("active_aoe")
	local duration = self:GetSpecialValueFor("duration")

	EmitSoundOn( "Omniknight.Degen.Active", self:GetCaster() )

	local allies = FindUnitsInRadius( self:GetCaster():GetTeam(), caster:GetOrigin(), nil, aoe, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_ANY_ORDER, false )
	if #allies > 0 then
		for _,ally in pairs(allies) do
			if ally ~= nil then
				ally:AddNewModifier( caster, self, "modifier_degen_buff", { duration = duration } )
			end
		end
	end
end




-- Degen Aura
modifier_degen_aura = class({})

function modifier_degen_aura:OnCreated()
	-- Ability properties
	self.caster = self:GetCaster()
	self.ability = self:GetAbility()
	self.parent = self:GetParent()

	-- Ability specials
	self.aura_radius = self.ability:GetSpecialValueFor("aura_radius")
	self.linger_duration = self.ability:GetSpecialValueFor("linger_duration")
end

function modifier_degen_aura:GetAuraDuration()
	return self.linger_duration
end

function modifier_degen_aura:GetAuraRadius()
	return self.aura_radius
end

function modifier_degen_aura:GetAuraSearchFlags()
	return DOTA_UNIT_TARGET_FLAG_NONE
end

function modifier_degen_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_degen_aura:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_degen_aura:GetModifierAura()
	return "modifier_degen_debuff"
end

function modifier_degen_aura:IsAura()
	if self.caster:PassivesDisabled() then
		return false
	end

	return true
end

function modifier_degen_aura:IsHidden() return true end
function modifier_degen_aura:IsPurgable() return false end
function modifier_degen_aura:IsDebuff() return false end

function modifier_degen_aura:OnRefresh()
	self:OnCreated()
end

-- Degen slow debuff 
modifier_degen_debuff = class({})

function modifier_degen_debuff:OnCreated()
	-- Ability properties
	self.caster = self:GetCaster()
	self.ability = self:GetAbility()
	self.parent = self:GetParent()

	-- Ability specials
	self.ms_slow_pct = self.ability:GetSpecialValueFor("ms_slow_pct")
	self.as_slow = self.ability:GetSpecialValueFor("as_slow")

end

function modifier_degen_debuff:GetEffectName()
	return "particles/units/heroes/hero_omniknight/omniknight_degen_aura_debuff.vpcf"    
end

function modifier_degen_debuff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW 
end

function modifier_degen_debuff:DeclareFunctions()
	local decFuncs = {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
					  MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT}

	return decFuncs
end

function modifier_degen_debuff:GetModifierMoveSpeedBonus_Percentage()
	return self.ms_slow_pct * (-1)
end

function modifier_degen_debuff:GetModifierAttackSpeedBonus_Constant()
	return self.as_slow * (-1)
end

function modifier_degen_debuff:GetTexture()
	return "omniknight_degen_aura"
end

-- Degen buff
modifier_degen_buff = class({})

function modifier_degen_buff:OnCreated()
	-- Ability properties
	self.caster = self:GetCaster()
	self.ability = self:GetAbility()
	self.parent = self:GetParent()

	-- Ability specials
	self.ms_slow_pct = self.ability:GetSpecialValueFor("ms_slow_pct")
	self.as_slow = self.ability:GetSpecialValueFor("as_slow")

end

function modifier_degen_buff:GetEffectName()
	return "particles/units/heroes/hero_omniknight/omniknight_degen_aura_debuff.vpcf"    
end

function modifier_degen_buff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW 
end

function modifier_degen_buff:DeclareFunctions()
	local decFuncs = {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
					  MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT}

	return decFuncs
end

function modifier_degen_buff:GetModifierMoveSpeedBonus_Percentage()
	return self.ms_slow_pct
end

function modifier_degen_buff:GetModifierAttackSpeedBonus_Constant()
	return self.as_slow * 2
end

function modifier_degen_buff:GetTexture()
	return "omniknight_degen_aura"
end