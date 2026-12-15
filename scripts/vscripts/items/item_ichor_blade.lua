LinkLuaModifier( "modifier_item_ichor_blade", "items/item_ichor_blade", LUA_MODIFIER_MOTION_NONE )
-----------------------------------------------------------------------------------------------------------

if item_ichor_blade == nil then item_ichor_blade = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_ichor_blade:GetIntrinsicModifierName()
	return "modifier_item_ichor_blade" 
end

-----------------------------------------------------------------------------------------------------------

modifier_item_ichor_blade = class({})

function modifier_item_ichor_blade:IsHidden()		return true end
function modifier_item_ichor_blade:IsPurgable() 	return false end
function modifier_item_ichor_blade:RemoveOnDeath() 	return false end
function modifier_item_ichor_blade:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_ichor_blade:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nBonusDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nBonusAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.nChance = hAbility:GetSpecialValueFor("proc_chance")
	self.nDamagePct = hAbility:GetSpecialValueFor("damage_pct")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_ichor_blade:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PURE
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_ichor_blade:GetModifierPreAttack_BonusDamage()
	return self.nBonusDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_ichor_blade:GetModifierAttackSpeedBonus_Constant()
	return self.nBonusAttackSpeed
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_ichor_blade:GetModifierProcAttack_BonusDamage_Pure(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target

		if not hAttacker or not hTarget then
			return 0
		end

		if hAttacker:IsIllusion() or hTarget:IsBuilding() or hTarget:IsMagicImmune() then
			return 0
		end

		if not RollPseudoRandom(self.nChance, self) then
			return 0
		end

		local nDamage = hAttacker:GetAverageTrueAttackDamage(nil) * self.nDamagePct / 100

		PopupDamage(hTarget, math.floor(nDamage))
		EmitSoundOn("DOTA_Item.IchorBlade.Proc", hTarget)

		return nDamage
	end
end