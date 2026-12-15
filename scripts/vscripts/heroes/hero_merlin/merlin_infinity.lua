LinkLuaModifier("modifier_merlin_infinity", 		"heroes/hero_merlin/merlin_infinity", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_merlin_infinity_scepter", "heroes/hero_merlin/merlin_infinity", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

merlin_infinity = class({})

--------------------------------------------------------------------------------

function merlin_infinity:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/merlin/merlin_infinity.vpcf", context)
end

--------------------------------------------------------------------------------

function merlin_infinity:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

--------------------------------------------------------------------------------

function merlin_infinity:GetBehavior()
	if self:GetCaster():HasScepter() then
		return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
	else
		return self.BaseClass.GetBehavior(self)
	end
end

--------------------------------------------------------------------------------

function merlin_infinity:IsStealable()
	return false
end

--------------------------------------------------------------------------------

function merlin_infinity:GetIntrinsicModifierName()
	return "modifier_merlin_infinity"
end

--------------------------------------------------------------------------------

function merlin_infinity:OnSpellStart()
	local hTarget = self:GetCursorTarget()
	local hCaster = self:GetCaster()

	hTarget:AddNewModifier(hCaster, self, "modifier_merlin_infinity_scepter", {duration = self:GetSpecialValueFor("scepter_duration")})
end

--------------------------------------------------------------------------------

modifier_merlin_infinity = class({})

--------------------------------------------------------------------------------

function modifier_merlin_infinity:IsHidden() 	return true end
function modifier_merlin_infinity:IsPurgable() 	return false end

--------------------------------------------------------------------------------

function modifier_merlin_infinity:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nChance = hAbility:GetSpecialValueFor("chance")
	self.nScepterChance = hAbility:GetSpecialValueFor("scepter_chance")
	self.nCooldownReduction = hAbility:GetSpecialValueFor("cooldown") / 100
end

--------------------------------------------------------------------------------

function modifier_merlin_infinity:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end

--------------------------------------------------------------------------------

function modifier_merlin_infinity:OnAbilityFullyCast(event)
	if not IsServer() then return end
	local hCaster = event.unit
	local hAbility = event.ability
	local nChance = hCaster:HasModifier("modifier_merlin_infinity_scepter") and (self.nChance + self.nScepterChance) or self.nChance

	if hAbility:GetName() == self:GetAbility():GetName() then return end
	
	if hCaster ~= self:GetParent() or not hAbility or hAbility:IsCooldownReady() or not RollPseudoRandom(nChance, self) then return end

	local nCD = hAbility:GetCooldownTimeRemaining()

	hAbility:EndCooldown()
	hAbility:StartCooldown(nCD * self.nCooldownReduction)

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/merlin/merlin_infinity.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))
	EmitSoundOn("Merlin.Infinity.Proc", hCaster)
end

--------------------------------------------------------------------------------

modifier_merlin_infinity_scepter = class({})

--------------------------------------------------------------------------------

function modifier_merlin_infinity_scepter:IsPurgable() 	return false end

--------------------------------------------------------------------------------

function modifier_merlin_infinity_scepter:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nChance = self:GetCaster() == self:GetParent() and hAbility:GetSpecialValueFor("scepter_self_chance") or hAbility:GetSpecialValueFor("scepter_chance")
	self.nCooldownReduction = hAbility:GetSpecialValueFor("cooldown") / 100
end

--------------------------------------------------------------------------------

function modifier_merlin_infinity_scepter:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

--------------------------------------------------------------------------------

function modifier_merlin_infinity_scepter:OnTooltip()
	return self.nChance
end

--------------------------------------------------------------------------------

function modifier_merlin_infinity_scepter:OnTooltip2()
	return self.nCooldownReduction * 100
end

--------------------------------------------------------------------------------

function modifier_merlin_infinity_scepter:OnAbilityFullyCast(event)
	if not IsServer() then return end
	local hCaster = event.unit
	local hAbility = event.ability

	if hCaster ~= self:GetParent() or hCaster:HasModifier("modifier_merlin_infinity") then return end
	if not hAbility or hAbility:IsCooldownReady() or not RollPseudoRandom(self.nChance, self) then return end

	local nCD = hAbility:GetCooldownTimeRemaining()

	hAbility:EndCooldown()
	hAbility:StartCooldown(nCD * self.nCooldownReduction)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/merlin/merlin_infinity.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))
	EmitSoundOn("Merlin.Infinity.Proc", hCaster)
end