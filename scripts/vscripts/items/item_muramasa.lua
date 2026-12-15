if item_muramasa == nil then item_muramasa = class({}) end
LinkLuaModifier( "modifier_item_muramasa", 				"items/item_muramasa", LUA_MODIFIER_MOTION_NONE )
--LinkLuaModifier( "modifier_item_muramasa_no_cleave", 	"items/item_muramasa", LUA_MODIFIER_MOTION_NONE )
-----------------------------------------------------------------------------------------------------------

function item_muramasa:GetIntrinsicModifierName()
	return "modifier_item_muramasa" 
end

-----------------------------------------------------------------------------------------------------------

modifier_item_muramasa = class({})

function modifier_item_muramasa:IsHidden()			return true end
function modifier_item_muramasa:IsPurgable() 		return false end
function modifier_item_muramasa:RemoveOnDeath() 	return false end
function modifier_item_muramasa:GetAttributes()		return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_muramasa:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nBonusDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nBonusAgility = hAbility:GetSpecialValueFor("bonus_agility")
	self.nChance = hAbility:GetSpecialValueFor("crit_chance")
	self.nCritMultiplier = hAbility:GetSpecialValueFor("crit_multiplier")
	self.nRetributionChance = hAbility:GetSpecialValueFor("retribution_chance")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_muramasa:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE 
	}

	return hFunctions
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_muramasa:GetModifierPreAttack_BonusDamage()
	return self.nBonusDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_muramasa:GetModifierBonusStats_Agility()
	return self.nBonusAgility
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_muramasa:GetModifierPreAttack_CriticalStrike(params)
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

function modifier_item_muramasa:GetModifierProcAttack_Feedback(params)
	if IsServer() then
		local hTarget = params.target
		local nRecord = params.record
		if self.nCritRecord and self.nCritRecord == nRecord then
			self.nCritRecord = nil

			EmitSoundOn("DOTA_Item.Daedelus.Crit", hTarget )
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_muramasa:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if not hTarget or hTarget ~= self:GetParent() or not hAttacker or not hAbility then
			return 0
		end

		if hAttacker:IsBuilding() or hAttacker:IsOther() then
			return 0
		end

		if not RollPseudoRandom(self.nRetributionChance, hAbility) then
			return 0
		end

		hTarget:PerformAttack(hAttacker, false, false, true, false, false, false, true)

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/muramasa_target.vpcf", PATTACH_ABSORIGIN, hAttacker))
		EmitSoundOn("Item_Muramasa.Retribution", hAttacker)
	end
end