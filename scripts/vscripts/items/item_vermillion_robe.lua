LinkLuaModifier("modifier_item_vermillion_robe_passive", 	"items/item_vermillion_robe", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_vermillion_robe_debuff", 	"items/item_vermillion_robe", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------------

if item_vermillion_robe == nil then item_vermillion_robe = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_vermillion_robe:GetIntrinsicModifierName()
	return "modifier_item_vermillion_robe_passive" 
end

-----------------------------------------------------------------------------------------------------------

function item_vermillion_robe:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("radius")
end

-----------------------------------------------------------------------------------------------------------

function item_vermillion_robe:OnSpellStart()
	local hCaster = self:GetCaster()
	local nRadius = self:GetSpecialValueFor("radius")
	local nSacrificePercent = self:GetSpecialValueFor("health_sacrifice")
	local nDamagePercent = self:GetSpecialValueFor("health_damage")
	local flDelay = self:GetSpecialValueFor("delay")
	local flDebuffDuration = self:GetSpecialValueFor("heal_suppression_duration")

	local nCurrentHealth = hCaster:GetHealth()
	local nMaxHealth = hCaster:GetMaxHealth()

	EmitSoundOn("Item_VermillionRobe.Cast", hCaster)
	EmitSoundOn("Item_VermillionRobe.Layer", hCaster)

	hCaster:AddNewModifier(hCaster, self, "modifier_item_vermillion_robe_debuff", {duration = flDebuffDuration})

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/vermillion_robe_sacrifice.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))

	local hDamageTable = {
		victim = hCaster,
		attacker = hCaster,
		damage = nCurrentHealth * nSacrificePercent / 100,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_BYPASSES_INVULNERABILITY + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NON_LETHAL,
		ability = self
	}

	Timers:CreateTimer(0.4, function() ApplyDamage(hDamageTable) end)

	Timers:CreateTimer(flDelay, function()
		EmitSoundOn("Item_VermillionRobe.Explosion", hCaster)
		local nExplosionFX = ParticleManager:CreateParticle("particles/items/vermillion_robe_explosion.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
		ParticleManager:SetParticleControl(nExplosionFX, 1, Vector(nRadius, nRadius, nRadius))
		ParticleManager:ReleaseParticleIndex(nExplosionFX)

		hDamageTable.damage = (nMaxHealth - hCaster:GetHealth()) * nDamagePercent / 100
		hDamageTable.damage_type = DAMAGE_TYPE_MAGICAL
		hDamageTable.damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION

		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			hDamageTable.victim = hEnemy
			ApplyDamage(hDamageTable)

			local nTargetFX = ParticleManager:CreateParticle("particles/items/vermillion_robe_target.vpcf", PATTACH_ABSORIGIN_FOLLOW, hEnemy)
			ParticleManager:SetParticleControl(nTargetFX, 5, hEnemy:GetAbsOrigin())
			ParticleManager:ReleaseParticleIndex(nTargetFX)
			EmitSoundOn("Item_VermillionRobe.ExplosionLayer", hEnemy)
		end
	end)

end

-----------------------------------------------------------------------------------------------------------

if modifier_item_vermillion_robe_passive == nil then modifier_item_vermillion_robe_passive = class({}) end

function modifier_item_vermillion_robe_passive:IsHidden()		return true end
function modifier_item_vermillion_robe_passive:IsPurgable()		return false end
function modifier_item_vermillion_robe_passive:RemoveOnDeath()	return false end
function modifier_item_vermillion_robe_passive:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:OnCreated()
	local hAbility = self:GetAbility()
	self.nBonusAttributes = hAbility:GetSpecialValueFor("bonus_all_stats")
	self.nMagicResistance = hAbility:GetSpecialValueFor("bonus_magic_res")
	self.ManaRegenPerPct = hAbility:GetSpecialValueFor("mana_regen")
	self.MoveSpeedPerPct = hAbility:GetSpecialValueFor("move_speed_pct")
	self.DamagePerPct = hAbility:GetSpecialValueFor("damage_pct")

	if IsServer() then
		if self:GetCaster():FindAllModifiersByName(self:GetName())[1] == self then
			self:StartIntervalThink(0.5)
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:OnIntervalThink()
	self:SetStackCount(100 - self:GetParent():GetHealthPercent())
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:GetModifierBonusStats_Agility()
	return self.nBonusAttributes
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:GetModifierBonusStats_Strength()
	return self.nBonusAttributes
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:GetModifierBonusStats_Intellect()
	return self.nBonusAttributes
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:GetModifierMagicalResistanceBonus()
	return self.nMagicResistance
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:GetModifierConstantManaRegen()
	return self.ManaRegenPerPct * self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:GetModifierMoveSpeedBonus_Percentage()
	return self.MoveSpeedPerPct * self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_passive:GetModifierTotalDamageOutgoing_Percentage()
	return self.DamagePerPct * self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_vermillion_robe_debuff == nil then modifier_item_vermillion_robe_debuff = class({}) end

function modifier_item_vermillion_robe_debuff:IsDebuff()		return true end
function modifier_item_vermillion_robe_debuff:IsPurgable()		return false end
function modifier_item_vermillion_robe_debuff:RemoveOnDeath()	return true end
function modifier_item_vermillion_robe_debuff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_debuff:OnCreated()
	local hAbility = self:GetAbility()

	self.nHealSuppressionPct = -hAbility:GetSpecialValueFor("heal_suppression_pct")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_vermillion_robe_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE,
	}
end

--------------------------------------------------------------------------------

function modifier_item_vermillion_robe_debuff:GetModifierHealAmplify_PercentageTarget( params )
	return self.nHealSuppressionPct
end

--------------------------------------------------------------------------------

function modifier_item_vermillion_robe_debuff:GetModifierHPRegenAmplify_Percentage( params )
	return self.nHealSuppressionPct
end

--------------------------------------------------------------------------------

function modifier_item_vermillion_robe_debuff:GetModifierLifestealRegenAmplify_Percentage( params )
	return self.nHealSuppressionPct
end

--------------------------------------------------------------------------------

function modifier_item_vermillion_robe_debuff:GetModifierSpellLifestealRegenAmplify_Percentage( params )
	return self.nHealSuppressionPct
end