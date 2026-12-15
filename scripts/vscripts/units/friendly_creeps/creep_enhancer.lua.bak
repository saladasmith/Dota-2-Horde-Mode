if creep_enhancer == nil then creep_enhancer = class({}) end
--------------------------------------------------------------------------------
if modifier_creep_enhancer == nil then modifier_creep_enhancer = class({}) end
--------------------------------------------------------------------------------

function creep_enhancer:GetIntrinsicModifierName()
	return "modifier_creep_enhancer" end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:IsHidden()			return self:GetAbility():GetLevel() < 1 end
function modifier_creep_enhancer:IsPurgable()		return false end
function modifier_creep_enhancer:RemoveOnDeath()	return false end
function modifier_creep_enhancer:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:OnCreated()
	if IsServer() then
		local hAbility = self:GetAbility()

		self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
		self.nAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
		self.nArmor = hAbility:GetSpecialValueFor("bonus_armor")
		self.nMagicResistance = hAbility:GetSpecialValueFor("bonus_magic_res")
		self.nHealth = hAbility:GetSpecialValueFor("bonus_health")
		self.nBlock = hAbility:GetSpecialValueFor("damage_block")

		self:SetHasCustomTransmitterData(true)
	end
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:OnRefresh()
	if IsServer() then
		local hAbility = self:GetAbility()

		self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
		self.nAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
		self.nArmor = hAbility:GetSpecialValueFor("bonus_armor")
		self.nMagicResistance = hAbility:GetSpecialValueFor("bonus_magic_res")
		self.nHealth = hAbility:GetSpecialValueFor("bonus_health")
		self.nBlock = hAbility:GetSpecialValueFor("damage_block")

		self:SendBuffRefreshToClients()
	end
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:AddCustomTransmitterData( )
    return
    {
    	damage = self.nDamage,
    	attack_speed = self.nAttackSpeed,
        armor = self.nArmor,
        magic_res = self.nMagicResistance,
        hp = self.nHealth,
        damage_block = self.nBlock,
    }
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:HandleCustomTransmitterData( data )
	self.nDamage = data.damage
	self.nAttackSpeed = data.attack_speed
    self.nArmor = data.armor
    self.nMagicResistance = data.magic_res
    self.nHealth = data.hp
    self.nBlock = data.damage_block
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,
		MODIFIER_PROPERTY_PHYSICAL_CONSTANT_BLOCK,
	}
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:GetModifierPreAttack_BonusDamage()
	return self.nDamage
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:GetModifierPhysicalArmorBonus()
	return self.nArmor
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:GetModifierMagicalResistanceBonus()
	return self.nMagicResistance
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:GetModifierExtraHealthBonus()
	return self.nHealth
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:GetModifierPhysical_ConstantBlock()
	return self.nBlock
end

--------------------------------------------------------------------------------

function modifier_creep_enhancer:GetTexture()
    return "creep_enhancer"
end