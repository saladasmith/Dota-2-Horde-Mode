if item_sacred_trident == nil then item_sacred_trident = class({}) end
LinkLuaModifier( "modifier_item_sacred_trident", "items/item_sacred_trident", LUA_MODIFIER_MOTION_NONE )
-----------------------------------------------------------------------------------------------------------

function item_sacred_trident:GetIntrinsicModifierName()
	return "modifier_item_sacred_trident" 
end

-----------------------------------------------------------------------------------------------------------

modifier_item_sacred_trident = class({})

function modifier_item_sacred_trident:IsHidden()		return true end
function modifier_item_sacred_trident:IsPurgable() 		return false end
function modifier_item_sacred_trident:RemoveOnDeath() 	return false end
function modifier_item_sacred_trident:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_sacred_trident:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nBonusDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nBonusAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.nChance = hAbility:GetSpecialValueFor("crit_chance")
	self.nCritMultiplier = hAbility:GetSpecialValueFor("crit_multiplier")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_sacred_trident:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK
	}
end


function modifier_item_sacred_trident:CheckState()
	return {
		[MODIFIER_STATE_CANNOT_MISS] = true
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_sacred_trident:GetModifierPreAttack_BonusDamage()
	return self.nBonusDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_sacred_trident:GetModifierAttackSpeedBonus_Constant()
	return self.nBonusAttackSpeed
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_sacred_trident:GetModifierPreAttack_CriticalStrike(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local nRecord = params.record

		if not hAttacker or hAttacker ~= self:GetParent() or not hTarget or not hAbility then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end

		if not RollPseudoRandom(self.nChance, self) then
			return 0
		end
		
		self.nCritRecord = nRecord

		return self.nCritMultiplier
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_sacred_trident:GetModifierProcAttack_Feedback(params)
	if IsServer() then
		local hTarget = params.target
		local nRecord = params.record
		if self.nCritRecord and self.nCritRecord == nRecord then
			self.nCritRecord = nil

			EmitSoundOn("DOTA_Item.Daedelus.Crit", hTarget )
		end
	end
end
