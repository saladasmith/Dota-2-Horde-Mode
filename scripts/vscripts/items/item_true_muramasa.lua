if item_true_muramasa == nil then item_true_muramasa = class({}) end
LinkLuaModifier( "modifier_item_true_muramasa", 				"items/item_true_muramasa", LUA_MODIFIER_MOTION_NONE )
--LinkLuaModifier( "modifier_item_true_muramasa_no_cleave", 	"items/item_true_muramasa", LUA_MODIFIER_MOTION_NONE )
-----------------------------------------------------------------------------------------------------------

function item_true_muramasa:GetIntrinsicModifierName()
	return "modifier_item_true_muramasa" 
end

-----------------------------------------------------------------------------------------------------------

modifier_item_true_muramasa = class({})

function modifier_item_true_muramasa:IsHidden()			return self:GetStackCount() == 0 end
function modifier_item_true_muramasa:IsPurgable() 		return false end
function modifier_item_true_muramasa:RemoveOnDeath() 	return false end
function modifier_item_true_muramasa:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_true_muramasa:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nBonusDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nBonusAgility = hAbility:GetSpecialValueFor("bonus_agility")
	self.nChance = hAbility:GetSpecialValueFor("crit_chance")
	self.nCritMultiplier = hAbility:GetSpecialValueFor("crit_multiplier")
	self.nRetributionChance = hAbility:GetSpecialValueFor("retribution_chance")
	self.nAttacksNeeded = hAbility:GetSpecialValueFor("attacks_needed")
	self.nStunDuration = hAbility:GetSpecialValueFor("stun_duration")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_true_muramasa:DeclareFunctions()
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

function modifier_item_true_muramasa:GetModifierPreAttack_BonusDamage()
	return self.nBonusDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_true_muramasa:GetModifierBonusStats_Agility()
	return self.nBonusAgility
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_true_muramasa:GetModifierPreAttack_CriticalStrike(params)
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

function modifier_item_true_muramasa:GetModifierProcAttack_Feedback(params)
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

function modifier_item_true_muramasa:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local bUseModifiers = false

		if not hTarget or hTarget ~= self:GetParent() or not hAttacker then
			return 0
		end

		if hAttacker:IsBuilding() or hAttacker:IsOther() then
			return 0
		end

		if not RollPseudoRandom(self.nRetributionChance, hAbility) then
			return 0
		end

		self:IncrementStackCount()

		if self:GetStackCount() == self.nAttacksNeeded then
			bUseModifiers = true
			self:SetStackCount(0)

			if not hAttacker:IsInvulnerable() and not hAttacker:IsMagicImmune() then
				hAttacker:AddNewModifier(hTarget, hAbility, "modifier_stunned", {duration = self.nStunDuration * (1 - hAttacker:GetStatusResistance())})
			end

			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/items/faceless_void/faceless_void_bracers_of_aeons/fv_bracers_of_aeons_red_timedialate_hex.vpcf", PATTACH_ABSORIGIN, hAttacker))
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/items/ember_spirit/ember_spirit_ashes/ember_spirit_ashes_weapon_blur_overhead_red.vpcf", PATTACH_ABSORIGIN, hAttacker))			
		end

		hTarget:PerformAttack(hAttacker, false, bUseModifiers, true, false, false, false, true)

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/muramasa_target.vpcf", PATTACH_ABSORIGIN, hAttacker))
		EmitSoundOn("item_true_muramasa.Retribution", hAttacker)
	end
end