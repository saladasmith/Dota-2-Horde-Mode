LinkLuaModifier( "modifier_ancient_apparition_horde_death_rime", "heroes/hero_ancient_apparition/ancient_apparition_horde_death_rime", LUA_MODIFIER_MOTION_NONE )

------------------------------------------------------------------------------

if ancient_apparition_horde_death_rime == nil then
	ancient_apparition_horde_death_rime = class({})
end

------------------------------------------------------------------------------

if modifier_ancient_apparition_horde_death_rime == nil then
	modifier_ancient_apparition_horde_death_rime = class({})
end

------------------------------------------------------------------------------

DEATH_RIME_STACK_FEET = 1
DEATH_RIME_STACK_VORTEX = 2
DEATH_RIME_STACK_TOUCH = 3
DEATH_RIME_STACK_BLAST = 4

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_death_rime:OnCreated(kv)
	local hAbility = self:GetAbility()
	local nInterval = 0.5

	self.nDamage = hAbility:GetSpecialValueFor("damage") * nInterval
	self.nMoveSlow = -hAbility:GetSpecialValueFor("slow")
	self.nCastSlow = -hAbility:GetSpecialValueFor("cast_slow")
	
	if IsClient() then return end

	self.tStacks = {
		[DEATH_RIME_STACK_FEET] = 0,
		[DEATH_RIME_STACK_VORTEX] = 0,
		[DEATH_RIME_STACK_TOUCH] = 0,
		[DEATH_RIME_STACK_BLAST] = 0,
	}

	self.tDamageTable = {
		attacker = self:GetCaster(),
		victim = self:GetParent(),
		damage = 1,
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}
	
	self:StartIntervalThink(nInterval)
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_death_rime:OnIntervalThink()
	self.tDamageTable.damage = self.nDamage * self:GetStackCount()
	ApplyDamage(self.tDamageTable)
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_death_rime:AddRimeStacks(nStackType, nStackCount, bSet)
	if not self.tStacks[nStackType] then return end

	if bSet then
		self.tStacks[nStackType] = math.max(self.tStacks[nStackType], nStackCount)
	else
		self.tStacks[nStackType] = self.tStacks[nStackType] + nStackCount
		Timers:CreateTimer(self:GetDuration(), function()
			if self and not self:IsNull() then
				self.tStacks[nStackType] = self.tStacks[nStackType] - nStackCount
			end
		end)
	end

	self:UpdateStackCount()
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_death_rime:UpdateStackCount()
	local nCurrentStacks = 0
	for _, nStacks in pairs(self.tStacks) do
		nCurrentStacks = nCurrentStacks + nStacks
	end

	self:SetStackCount(nCurrentStacks)
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_death_rime:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_CASTTIME_PERCENTAGE
	}
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_death_rime:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSlow * self:GetStackCount()
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_death_rime:GetModifierPercentageCasttime()
	return self.nCastSlow * self:GetStackCount()
end