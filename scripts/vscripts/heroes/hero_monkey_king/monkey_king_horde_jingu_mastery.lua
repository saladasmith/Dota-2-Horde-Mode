LinkLuaModifier("modifier_monkey_king_horde_jingu_mastery", 		"heroes/hero_monkey_king/monkey_king_horde_jingu_mastery", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_monkey_king_horde_jingu_mastery_counter",	"heroes/hero_monkey_king/monkey_king_horde_jingu_mastery", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_monkey_king_horde_jingu_mastery_bonuses",	"heroes/hero_monkey_king/monkey_king_horde_jingu_mastery", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

monkey_king_horde_jingu_mastery = class({})
--------------------------------------------------------------------------------

function monkey_king_horde_jingu_mastery:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_stack.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_start.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_overhead.vpcf", context)
end

--------------------------------------------------------------------------------

function monkey_king_horde_jingu_mastery:GetIntrinsicModifierName()
    return "modifier_monkey_king_horde_jingu_mastery"
end

--------------------------------------------------------------------------------

modifier_monkey_king_horde_jingu_mastery = class({})

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery:IsHidden()	return true end
function modifier_monkey_king_horde_jingu_mastery:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	if not hAbility or hParent:IsIllusion() or hParent:IsMonkeyClone() then
		self:Destroy()
		return
	end	

	self.flDuration = hAbility:GetSpecialValueFor("counter_duration")
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery:OnRefresh(kv)
	local hAbility = self:GetAbility()
	
	self.flDuration = hAbility:GetSpecialValueFor("counter_duration")
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ATTACK_LANDED}
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local nCurrentCount = self:GetStackCount()

		if not hAttacker or not hTarget or not hAbility then
			return 0
		end

		if hAttacker ~= self:GetParent() or hAttacker:PassivesDisabled() or hAttacker:IsMonkeyClone() or self:HasActiveStacks() then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end

		hTarget:AddNewModifier(hAttacker, hAbility, "modifier_monkey_king_horde_jingu_mastery_counter", {duration = self.flDuration * (1 - hTarget:GetStatusResistance())})
	end
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery:HasActiveStacks()
	return self:GetParent():HasModifier("modifier_monkey_king_horde_jingu_mastery_bonuses")
end


--------------------------------------------------------------------------------

modifier_monkey_king_horde_jingu_mastery_counter = class({})

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_counter:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_counter:OnCreated(kv)
	local hAbility = self:GetAbility()
	
	self.nRequiredHits = hAbility:GetSpecialValueFor("required_hits")
	self.flDuration = hAbility:GetSpecialValueFor("max_duration")


	if IsServer() then
		self:SetStackCount(1)

		self.nJinguCounterFX = ParticleManager:CreateParticle("particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_stack.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
		ParticleManager:SetParticleControl(self.nJinguCounterFX, 1, Vector(0, self:GetStackCount(), 0))
		self:AddParticle(self.nJinguCounterFX, false, false, -1, false, true)
	end
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_counter:OnRefresh(kv)
	if IsServer() then
		self:IncrementStackCount()

		ParticleManager:SetParticleControl(self.nJinguCounterFX, 1, Vector(0, self:GetStackCount(), 0))

		if self:GetStackCount() >= self.nRequiredHits then
			local hCaster = self:GetCaster()

			hCaster:AddNewModifier(hCaster, self:GetAbility(), "modifier_monkey_king_horde_jingu_mastery_bonuses", {duration = self.flDuration})

			EmitSoundOn("Hero_MonkeyKing.IronCudgel", hCaster)
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_start.vpcf", PATTACH_ABSORIGIN, hCaster))

			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_counter:ShouldUseOverheadOffset()
	return true
end

--------------------------------------------------------------------------------

modifier_monkey_king_horde_jingu_mastery_bonuses = class({})

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_bonuses:IsPurgable()	return true end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_bonuses:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hCaster = self:GetCaster()

	self.nBonusDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nLifesteal = hAbility:GetSpecialValueFor("lifesteal")

	if IsServer() then
		self:SetStackCount(hAbility:GetSpecialValueFor("charges"))
	end
end

function modifier_monkey_king_horde_jingu_mastery_bonuses:OnRefresh(kv)
	if IsServer() then
		self:SetStackCount(self:GetAbility():GetSpecialValueFor("charges"))
	end
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_bonuses:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_bonuses:GetModifierPreAttack_BonusDamage()
	return self.nBonusDamage
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_bonuses:OnAbilityFullyCast(params)
	if IsServer() then
		local hUnit = params.unit
		local sAbilityName = params.ability:GetName()

		if not hUnit or hUnit ~= self:GetParent() or sAbilityName ~= "monkey_king_boundless_strike" then
			return 0
		end

		self:RemoveStack()
	end
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_bonuses:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local flDamage = params.damage
		local nCategory = params.damage_category
		local bInstant = params.no_attack_cooldown
		local hAbility = self:GetAbility()

		if not hAttacker or hAttacker ~= self:GetParent() or not hTarget or hAttacker == hTarget or not hAbility then
			return 0
		end

		if hAttacker:PassivesDisabled() or hTarget:IsBuilding() or hTarget:IsOther() or nCategory ~= DOTA_DAMAGE_CATEGORY_ATTACK then
			return 0
		end

		hAttacker:HealWithParams(flDamage * self.nLifesteal / 100, hAbility, true, true, self:GetCaster(), false)
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))

		if not bInstant then
			self:RemoveStack()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_bonuses:RemoveStack()
	self:DecrementStackCount()

	if self:GetStackCount() < 1 then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_bonuses:GetEffectName()
	return "particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_overhead.vpcf"
end

--------------------------------------------------------------------------------

function modifier_monkey_king_horde_jingu_mastery_bonuses:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end