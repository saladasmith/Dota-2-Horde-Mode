LinkLuaModifier( "modifier_horde_reactive_armor", 	"units/horde_reactive_armor", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

horde_reactive_armor = class({})

--------------------------------------------------------------------------------

function horde_reactive_armor:GetIntrinsicModifierName()
	return "modifier_horde_reactive_armor"
end

-----------------------------------------------------------------------------------------------------------------------------------------

modifier_horde_reactive_armor = class({})

function modifier_horde_reactive_armor:IsHidden()			return self:GetStackCount() == 0 end
function modifier_horde_reactive_armor:IsPurgable()			return false end
function modifier_horde_reactive_armor:IsPermanent()		return true end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:OnCreated()
	if not IsServer() then return end
	local hAbility = self:GetAbility()

	self.bonus_armor = hAbility:GetSpecialValueFor("bonus_armor")
	self.bonus_hp_regen = hAbility:GetSpecialValueFor("bonus_hp_regen")
	self.stack_limit = hAbility:GetSpecialValueFor("stack_limit")
	self.stack_duration = hAbility:GetSpecialValueFor("stack_duration")
	self.current_stacks = 0

	self:SetHasCustomTransmitterData(true)
end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:OnRefresh()
	if not IsServer() then return end
	local hAbility = self:GetAbility()

	self.bonus_armor = hAbility:GetSpecialValueFor("bonus_armor")
	self.bonus_hp_regen = hAbility:GetSpecialValueFor("bonus_hp_regen")
	self.stack_limit = hAbility:GetSpecialValueFor("stack_limit")
	self.stack_duration = hAbility:GetSpecialValueFor("stack_duration")
	
	self:SendBuffRefreshToClients()
end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:AddCustomTransmitterData( )
    return
    {
        bonus_armor = self.bonus_armor,
        bonus_hp_regen = self.bonus_hp_regen,
    }
end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:HandleCustomTransmitterData( data )
    self.bonus_armor = data.bonus_armor
    self.bonus_hp_regen = data.bonus_hp_regen
end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
	}
end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:OnAttackLanded(params)
	if not IsServer() then return end

	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()

	if hTarget ~= self:GetParent() or not hAttacker or not hAbility then
		return 0
	end

	self.current_stacks = self.current_stacks + 1
	self:SetStackCount(math.min(self.stack_limit, self.current_stacks))
	
	Timers:CreateTimer(self.stack_duration, function()
		if not self or self:IsNull() then return end
		self.current_stacks = self.current_stacks - 1
		self:SetStackCount(math.min(self.stack_limit, self.current_stacks))
	end)
end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:DecrementStacks()
	self.current_stacks = self.current_stacks - 1
	self:SetStackCount(math.min(self.stack_limit, self.current_stacks))
end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:GetModifierPhysicalArmorBonus()
	return self:GetStackCount() * self.bonus_armor
end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:GetModifierConstantHealthRegen()
	return self:GetStackCount() * self.bonus_hp_regen
end

--------------------------------------------------------------------------------

function modifier_horde_reactive_armor:GetTexture()
	return "shredder_reactive_armor"
end