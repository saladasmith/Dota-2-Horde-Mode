if item_hallowed_durandal == nil then item_hallowed_durandal = class({}) end

LinkLuaModifier( "modifier_generic_out_of_world", "generic/modifier_generic_out_of_world", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_hallowed_durandal", "items/item_hallowed_durandal", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_hallowed_durandal_passive", "items/item_hallowed_durandal", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_hallowed_durandal_pierce", "items/item_hallowed_durandal", LUA_MODIFIER_MOTION_NONE )

function item_hallowed_durandal:GetIntrinsicModifierName()
	return "modifier_item_hallowed_durandal_passive" 
end

function item_hallowed_durandal:GetAbilityTextureName()
	return "item_hallowed_durandal" 
end

function item_hallowed_durandal:OnSpellStart()
	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("active_duration")
	caster:AddNewModifier(caster, self, "modifier_item_hallowed_durandal", {duration = duration})
	EmitSoundOn("durandal_start", caster)
end 


modifier_item_hallowed_durandal_passive = class({})

function modifier_item_hallowed_durandal_passive:IsHidden()			return true end
function modifier_item_hallowed_durandal_passive:IsPurgable() 		return false end
function modifier_item_hallowed_durandal_passive:RemoveOnDeath() 	return false end

function modifier_item_hallowed_durandal_passive:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_hallowed_durandal_passive:OnCreated()
	self.nBaseAttackSpeed = (self:GetParent():GetAttackSpeed(false) - self:GetParent():GetIncreasedAttackSpeed(false)) * 100

	if IsServer() then
        if not self:GetAbility() then self:Destroy() end

		for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			mod:GetAbility():SetSecondaryCharges(_)
		end

	end
end

function modifier_item_hallowed_durandal_passive:OnDestroy()
	if IsServer() then
		for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			mod:GetAbility():SetSecondaryCharges(_)
		end
	end
end


function modifier_item_hallowed_durandal_passive:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end



function modifier_item_hallowed_durandal_passive:GetModifierBonusStats_Agility()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_agility")
	end
end


function modifier_item_hallowed_durandal_passive:GetModifierPreAttack_BonusDamage()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_damage")
	end
end

function modifier_item_hallowed_durandal_passive:GetModifierEvasion_Constant()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_evasion")
	end
end


function modifier_item_hallowed_durandal_passive:GetModifierAttackSpeedBonus_Constant()
	if self:GetAbility() then
		return ((self.nBaseAttackSpeed or 0) + self:GetParent():GetAgility()) * (self:GetAbility():GetSpecialValueFor("bonus_attack_speed_pct") / 100)
	end
end

function modifier_item_hallowed_durandal_passive:GetModifierPreAttack_CriticalStrike(params)
	if IsServer() then
		if self:GetAbility() and params.attacker == self:GetParent() and not params.target:IsBuilding() and self:GetAbility():GetSecondaryCharges() == 1 then
			if RollPseudoRandom(self:GetAbility():GetSpecialValueFor("crit_chance"), self:GetAbility()) then
				self.record = params.record
				local agi = self:GetParent():GetAgility()
				local total_crit = self:GetAbility():GetSpecialValueFor("crit_damage") + agi * self:GetAbility():GetSpecialValueFor("crit_damage_scaling")
				return total_crit
			end
		end
	end
end

function modifier_item_hallowed_durandal_passive:OnAttackLanded( params )
	if IsServer() then
		if params.attacker == self:GetParent() and self.record and self.record == params.record then
			self.record = nil
			local sound_cast = "DOTA_Item.Daedelus.Crit"
			EmitSoundOn( sound_cast, params.target )
		end
	end
end




modifier_item_hallowed_durandal = class({})


function modifier_item_hallowed_durandal:IsHidden()			return false end
function modifier_item_hallowed_durandal:IsPurgable() 		return false end
function modifier_item_hallowed_durandal:RemoveOnDeath() 	return true end

function modifier_item_hallowed_durandal:OnCreated()
	if not IsServer() then return end
	self.records = {}
end

function modifier_item_hallowed_durandal:OnDestroy()
	EmitSoundOn("durandal_end", self:GetParent())
end


function modifier_item_hallowed_durandal:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY
	}
end

function modifier_item_hallowed_durandal:CheckState()
	return {
		[MODIFIER_STATE_EVADE_DISABLED] = true,
	}
end

function modifier_item_hallowed_durandal:OnTooltip()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("active_reduction")
	end
end



function modifier_item_hallowed_durandal:OnAttackLanded(params)
	if params.attacker ~= self:GetParent() or not params.target then
		return 0
	end

	if self:GetAbility() and not params.target:IsBuilding() then
		local ability =	self:GetAbility()
		self.records[params.record] = true
		params.target:AddNewModifier(self:GetParent(), ability, "modifier_item_hallowed_durandal_pierce", {duration = 0.1})
	end
end

function modifier_item_hallowed_durandal:OnAttackRecordDestroy( params )
	if not self.records[params.record] then 
		return 
	end

	local modifier = params.target:FindModifierByName("modifier_item_hallowed_durandal_pierce")
	if modifier and not modifier:IsNull() then 
		modifier:Destroy() 
	end
	self.records[params.record] = nil
end





modifier_item_hallowed_durandal_pierce = class({})


function modifier_item_hallowed_durandal_pierce:IsDebuff() 		return true end
function modifier_item_hallowed_durandal_pierce:IsHidden() 		return true end
function modifier_item_hallowed_durandal_pierce:IsPurgable() 	return false end
function modifier_item_hallowed_durandal_pierce:RemoveOnDeath()	return true end

function modifier_item_hallowed_durandal_pierce:OnCreated()
	self.reduction = self:GetAbility():GetSpecialValueFor("active_reduction") / -100
end

function modifier_item_hallowed_durandal_pierce:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
	}
end

function modifier_item_hallowed_durandal_pierce:GetModifierPhysicalArmorBonus()
	if self.check~=true then
		self.check = true
		local armor = self:GetParent():GetPhysicalArmorValue(false)
		self.check = false
		return armor * self.reduction
	end
end