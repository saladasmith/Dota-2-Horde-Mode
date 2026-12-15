LinkLuaModifier("modifier_item_war_fury", 	"items/item_war_fury", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------------

if item_war_fury == nil then item_war_fury = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_war_fury:GetIntrinsicModifierName()
	return "modifier_item_war_fury" 
end

-----------------------------------------------------------------------------------------------------------

function item_war_fury:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()

	if hTarget and not hTarget:IsNull() and hTarget.CutDown then
		hTarget:CutDown(hCaster:GetTeamNumber())
	else
		hTarget:Kill()
	end
end

-----------------------------------------------------------------------------------------------------------

modifier_item_war_fury = class({})

function modifier_item_war_fury:IsHidden()		return true end
function modifier_item_war_fury:IsPurgable() 	return false end
function modifier_item_war_fury:RemoveOnDeath() return false end
function modifier_item_war_fury:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.flHealthRegen = hAbility:GetSpecialValueFor("bonus_health_regen")
	self.flManaRegen = hAbility:GetSpecialValueFor("bonus_mana_regen")
	self.nBonusRange = hAbility:GetSpecialValueFor("bonus_attack_range")
	self.nCleavePct = hAbility:GetSpecialValueFor("cleave_damage_percent") / 100
	self.nQuellDamage = hAbility:GetSpecialValueFor("quelling_bonus")
	self.nQuellDamageRanged = hAbility:GetSpecialValueFor("quelling_bonus_ranged")
	self.nStartWidth = hAbility:GetSpecialValueFor("cleave_starting_width")
	self.nEndWidth = hAbility:GetSpecialValueFor("cleave_ending_width")
	self.nDistance = hAbility:GetSpecialValueFor("cleave_distance")
	
	self.nPierceChance = hAbility:GetSpecialValueFor("pierce_chance")
	self.nPierceDamage = hAbility:GetSpecialValueFor("pierce_damage")
	self.nPierceCleave = hAbility:GetSpecialValueFor("pierce_cleave") / 100

	if not IsServer() then return end
	self.bPiercingCleave = false
	self.bNextIsPiercing = false
	self.AttackRecords = {}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_EVENT_ON_ATTACK_START,
		MODIFIER_EVENT_ON_ATTACK_RECORD,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_MAGICAL
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:OnAttackStart(event)
	if self:GetParent() ~= event.attacker then return end

	if self.bNextIsPiercing then
		self.bPiercingCleave = true
		self.bNextIsPiercing = false
		return
	end

	if not event.target:IsBuilding() and not event.target:IsOther() then
		self.bNextIsPiercing = RollPseudoRandom(self.nPierceChance, self:GetAbility())
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:OnAttackRecord(event)
	if self:GetParent() ~= event.attacker then return end

	if self.bPiercingCleave then
		if self.IsTruePierce and not event.target:IsBuilding() and not event.target:IsOther() then
			self.IsTruePierce = false
			self.AttackRecords[event.record] = true
		else
			self.IsTruePierce = true
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:CheckState()
	return {[MODIFIER_STATE_CANNOT_MISS] = self.bPiercingCleave}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:GetModifierPreAttack_BonusDamage()
	return self.nDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:GetModifierConstantHealthRegen()
	return self.flHealthRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:GetModifierConstantManaRegen()
	return self.flManaRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:GetModifierAttackRangeBonus()
	if not self:GetParent():IsRangedAttacker() then
		return self.nBonusRange
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:GetModifierProcAttack_BonusDamage_Magical(event)
	if self.AttackRecords[event.record] then
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, event.target, self.nPierceDamage, nil)
		return self.nPierceDamage
	end

	return 0
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_war_fury:OnAttackLanded(params)
	if IsServer() then
		local hAbility = self:GetAbility()
		local hAttacker = params.attacker
		local hTarget = params.target
		local nDamage = params.damage
		local hInflictor = params.inflictor
		local nRecord = params.record
		local nMultiplier = 1
		local nCleavePct = self.nCleavePct
		local sParticle = "particles/items_fx/battlefury_cleave.vpcf"
		local sSound = "DOTA_Item.BattleFury"
		------------------------------------------
		local bInstant = params.no_attack_cooldown
		local bBuilding = hTarget:IsBuilding()
		local bOther = hTarget:IsOther()
		------------------------------------------
		if not hTarget or not hAttacker or not hAbility then
			return 0
		end
		------------------------------------------
		if hAttacker ~= self:GetParent() or hAttacker:IsIllusion() or not hAttacker:IsMeleeAttacker() then
			return 0
		end
		------------------------------------------
		if bBuilding or bOther or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end
		------------------------------------------
		if hInflictor then
			local sName = hInflictor:GetAbilityName()
			if bBannedAbilities[sName] then return 0 end
			if bHalvedAbilities[sName] then nMultiplier = 0.5 end
		end
		------------------------------------------

		if self.AttackRecords[params.record] then
			self.AttackRecords[params.record] = nil
			self.bPiercingCleave = false
			if not bInstant then
				nCleavePct = self.nPierceCleave
				sParticle = "particles/items_fx/warfury_piercing_cleave.vpcf"
				sSound = "DOTA_Item.BattleFury.Pierce"
			end
		end

		DoCleaveAttack(hAttacker, hTarget, self:GetAbility(), nDamage * nCleavePct * nMultiplier,  self.nStartWidth, self.nEndWidth, self.nDistance, sParticle)
		EmitSoundOn(sSound, hTarget)
		------------------------------------------
		if not hAttacker:IsMeleeAttacker() then
			return self.nQuellDamageRanged
		else
			return self.nQuellDamage
		end
	end
end

--------------------------------------------------------------------------------------------------------

bBannedAbilities = {
	["mars_gods_rebuke"] = true,
	["monkey_king_boundless_strike"] = true
}

bHalvedAbilities = {
	["tidehunter_anchor_smash"] = true,
	["dawnbreaker_fire_wreath"] = true,
	["void_spirit_astral_step"] = true
}