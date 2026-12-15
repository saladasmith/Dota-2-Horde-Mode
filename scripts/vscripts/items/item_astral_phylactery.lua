LinkLuaModifier("modifier_item_astral_phylactery", 			"items/item_astral_phylactery", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_astral_phylactery_debuff", 	"items/item_astral_phylactery", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------------

item_astral_phylactery = item_astral_phylactery or class({})

--------------------------------------------------------------------------------------

function item_astral_phylactery:GetIntrinsicModifierName()
    return "modifier_item_astral_phylactery"
end

--------------------------------------------------------------------------------------

item_astral_phylactery = item_astral_phylactery or class({})

--------------------------------------------------------------------------------------

modifier_item_astral_phylactery = modifier_item_astral_phylactery or class({})

--------------------------------------------------------------------------------------

function modifier_item_astral_phylactery:IsHidden() 		return true end
function modifier_item_astral_phylactery:IsPurgable() 		return false end
function modifier_item_astral_phylactery:IsPurgeException() return false end
function modifier_item_astral_phylactery:RemoveOnDeath() 	return false end
function modifier_item_astral_phylactery:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------------

function modifier_item_astral_phylactery:OnCreated(kv)
	local ability = self:GetAbility()
	local parent = self:GetParent()

	if not ability then return end

	self.attributes = ability:GetSpecialValueFor("bonus_all_stats")
	self.health = ability:GetSpecialValueFor("bonus_health")
	self.mana = ability:GetSpecialValueFor("bonus_mana")
	self.mana_regen = ability:GetSpecialValueFor("bonus_mana_regen")

	self.spell_damage = ability:GetSpecialValueFor("bonus_spell_damage")
	self.intellect_damage = ability:GetSpecialValueFor("int_damage")
	self.root_duration = ability:GetSpecialValueFor("root_duration")
	self.radius = ability:GetSpecialValueFor("radius")

	self.cast_range = ability:GetSpecialValueFor("cast_range_bonus")
	self.debuff_amp = ability:GetSpecialValueFor("debuff_amp")
end

--------------------------------------------------------------------------------------

function modifier_item_astral_phylactery:OnRefresh(kv)
	self:OnCreated(kv)
end

--------------------------------------------------------------------------------------

function modifier_item_astral_phylactery:DeclareFunctions()
    return{
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,

		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
		
		MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
		MODIFIER_PROPERTY_STATUS_RESISTANCE_CASTER

    }
end

--------------------------------------------------------------------------------

function modifier_item_astral_phylactery:OnAbilityFullyCast(event)
	if not IsServer() then return end
	local caster = event.unit
	local target = event.target
	local ability = event.ability
	local item_ability = self:GetAbility()

	if caster ~= self:GetParent() or not target or ability:IsItem() or not item_ability:IsCooldownReady() then return end

	item_ability:UseResources(false, false, false, true)

	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), target:GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, 
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

	local damage_table = {
		attacker = caster,
		victim = nil,
		damage = self.spell_damage + caster:GetIntellect(true) * self.intellect_damage / 100,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self:GetAbility()
	}

	for _, enemy in pairs(enemies) do
		damage_table.victim = enemy
		ApplyDamage(damage_table)

		enemy:AddNewModifier(caster, item_ability, "modifier_item_astral_phylactery_debuff", {duration = self.root_duration * (1 - enemy:GetStatusResistance())})

		local phylact_fx = ParticleManager:CreateParticle("particles/items_fx/phylactery.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
		ParticleManager:SetParticleControlEnt(phylact_fx, 0, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
		ParticleManager:SetParticleControlEnt(phylact_fx, 1, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
		ParticleManager:ReleaseParticleIndex(phylact_fx)
	end
end

--------------------------------------------------------------------------------

function modifier_item_astral_phylactery:GetModifierBonusStats_Intellect()
	return self.attributes
end

--------------------------------------------------------------------------------

function modifier_item_astral_phylactery:GetModifierBonusStats_Intellect()
	return self.attributes
end

--------------------------------------------------------------------------------

function modifier_item_astral_phylactery:GetModifierBonusStats_Intellect()
	return self.attributes
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_astral_phylactery:GetModifierHealthBonus()
	return self.health
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_astral_phylactery:GetModifierManaBonus()
	return self.mana
end

--------------------------------------------------------------------------------

function modifier_item_astral_phylactery:GetModifierConstantManaRegen()
	return self.mana_regen
end

--------------------------------------------------------------------------------

function modifier_item_astral_phylactery:GetModifierCastRangeBonusStacking()
	return self.cast_range
end

--------------------------------------------------------------------------------

function modifier_item_astral_phylactery:GetModifierStatusResistanceCaster()
	return self.debuff_amp
end


--------------------------------------------------------------------------------------

modifier_item_astral_phylactery_debuff = modifier_item_astral_phylactery_debuff or class({})

--------------------------------------------------------------------------------------

function modifier_item_astral_phylactery_debuff:CheckState()
	return {
		[MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_INVISIBLE] = false,
	}
end

--------------------------------------------------------------------------------------

function modifier_item_astral_phylactery_debuff:GetPriority()
	return MODIFIER_PRIORITY_HIGH
end
