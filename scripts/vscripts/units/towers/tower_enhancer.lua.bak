tower_enhancer = class({})
modifier_tower_enhancer = class({})

function tower_enhancer:GetIntrinsicModifierName()
	return "modifier_tower_enhancer" end



function modifier_tower_enhancer:IsHidden()
	if self:GetAbility() then
        return self:GetAbility():GetLevel() < 1 
    end
end

function modifier_tower_enhancer:IsPurgable()		return false end
function modifier_tower_enhancer:RemoveOnDeath()	return false end
function modifier_tower_enhancer:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_tower_enhancer:OnCreated()
	if not IsServer() then return end
	self.armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
	self.hp = self:GetAbility():GetSpecialValueFor("bonus_health")
	self.hp_regen = self:GetAbility():GetSpecialValueFor("bonus_health_regen_pct")
	self.damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self:SetHasCustomTransmitterData(true)
end

function modifier_tower_enhancer:OnRefresh()
	if not IsServer() then return end
	self.armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
	self.hp = self:GetAbility():GetSpecialValueFor("bonus_health")
	self.hp_regen = self:GetAbility():GetSpecialValueFor("bonus_health_regen_pct")
	self.damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self:SetHasCustomTransmitterData(true)
end

function modifier_tower_enhancer:AddCustomTransmitterData( )
    return
    {
        armor = self.armor,
        hp = self.hp,
        hp_regen = self.hp_regen,
        damage = self.damage,
        attack_speed = self.attack_speed,
    }
end

function modifier_tower_enhancer:HandleCustomTransmitterData( data )
    self.armor = data.armor
    self.hp = data.hp
    self.hp_regen = data.hp_regen
    self.damage = data.damage
    self.attack_speed = data.attack_speed
end

function modifier_tower_enhancer:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT

	}
end 

function modifier_tower_enhancer:GetModifierPhysicalArmorBonus()
	return self.armor
end 

function modifier_tower_enhancer:GetModifierExtraHealthBonus()
	return self.hp
end

function modifier_tower_enhancer:GetModifierHealthRegenPercentage()
	return self.hp_regen
end 

function modifier_tower_enhancer:GetModifierPreAttack_BonusDamage()
	return self.damage
end

function modifier_tower_enhancer:GetModifierAttackSpeedBonus_Constant()
	return self.attack_speed
end 


function modifier_tower_enhancer:GetTexture()
    return "tower_enhance"
end