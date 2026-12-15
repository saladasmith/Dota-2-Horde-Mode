slark_horde_essence_shift = class({})

-----------------------------------------------------------------------------------------------------------------------------------------

LinkLuaModifier( "modifier_slark_horde_essence_shift", 				"heroes/hero_slark/slark_horde_essence_shift", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_slark_horde_essence_shift_debuff", 		"heroes/hero_slark/slark_horde_essence_shift", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_slark_horde_essence_shift_permanent", 	"heroes/hero_slark/slark_horde_essence_shift", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_slark_horde_essence_shift_active", 		"heroes/hero_slark/slark_horde_essence_shift", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_slark_horde_essence_shift_aura", 		"heroes/hero_slark/slark_horde_essence_shift", LUA_MODIFIER_MOTION_NONE )

-----------------------------------------------------------------------------------------------------------------------------------------

function slark_horde_essence_shift:GetIntrinsicModifierName()
	return "modifier_slark_horde_essence_shift"
end

-----------------------------------------------------------------------------------------------------------------------------------------

function slark_horde_essence_shift:OnUnStolen()
	self:GetCaster():RemoveModifierByName("modifier_slark_horde_essence_shift_permanent")
end

-----------------------------------------------------------------------------------------------------------------------------------------

function slark_horde_essence_shift:OnSpellStart()
	self:EndCooldown()
	self:SetActivated(false)
	local caster = self:GetCaster()
	caster:AddNewModifier(caster, self, "modifier_slark_horde_essence_shift_active", {duration = self:GetSpecialValueFor("active_duration")})
	if caster:GetName() == "npc_dota_hero_slark" then
		EmitSoundOnEntityForPlayer("HordeSlark.EssenceShiftCast", caster, caster:GetPlayerOwnerID())
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------

modifier_slark_horde_essence_shift = class({})

function modifier_slark_horde_essence_shift:IsHidden()			return self:GetStackCount()==0 end
function modifier_slark_horde_essence_shift:IsPurgable()		return false end
function modifier_slark_horde_essence_shift:RemoveOnDeath()		return false end
function modifier_slark_horde_essence_shift:IsPermanent()		return true end
function modifier_slark_horde_essence_shift:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_slark_horde_essence_shift:OnCreated()
	self.duration = self:GetAbility():GetSpecialValueFor("duration")
	self.agi_gain = self:GetAbility():GetSpecialValueFor("agi_gain")
	self.agi_talent = 0
	self.radius = 0

	self:StartIntervalThink(1)
	
	if not IsServer() then return end
	if self:GetCaster():IsIllusion() then
		self:Destroy()
		return
	end

	self.bNoEssenceShift = false
end

function modifier_slark_horde_essence_shift:OnRefresh()
	self.duration = self:GetAbility():GetSpecialValueFor("duration")
	self.agi_gain = self:GetAbility():GetSpecialValueFor("agi_gain")
end

function modifier_slark_horde_essence_shift:OnIntervalThink()
	local hParent = self:GetParent()

	if hParent:HasTalent("special_bonus_unique_slark_essence_shift") then
		self.radius = hParent:GetTalentValue("special_bonus_unique_slark_essence_shift")
	end

	if hParent:HasTalent("special_bonus_unique_slark_5") then
		self.agi_talent = hParent:GetTalentValue("special_bonus_unique_slark_5")
	end

	if hParent:HasTalent("special_bonus_unique_slark_essence_shift") and hParent:HasTalent("special_bonus_unique_slark_5") then
		self:StartIntervalThink(-1)
	end
end

function modifier_slark_horde_essence_shift:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS
	}

	return funcs
end

function modifier_slark_horde_essence_shift:GetModifierBonusStats_Agility()
	return self:GetStackCount() * (self.agi_gain + self.agi_talent)
end

function modifier_slark_horde_essence_shift:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if hAttacker:IsIllusion() or  hTarget:IsBuilding() or hTarget:IsOther() or self.bNoEssenceShift then
			return 0
		end
		
		self:IncrementStackCount()
		Timers:CreateTimer(self.duration, function()
			if self and not self:IsNull() then
				self:DecrementStackCount()
			end
		end)

		hTarget:AddNewModifier(hAttacker, hAbility, "modifier_slark_horde_essence_shift_debuff", {duration = self.duration * (1 - hTarget:GetStatusResistance())})
	end
end


function modifier_slark_horde_essence_shift:IsAura()                      return self:GetParent():IsRealHero() end
function modifier_slark_horde_essence_shift:IsAuraActiveOnDeath()         return false end
function modifier_slark_horde_essence_shift:GetAuraRadius()               return self.radius end
function modifier_slark_horde_essence_shift:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_slark_horde_essence_shift:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_slark_horde_essence_shift:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO end
function modifier_slark_horde_essence_shift:GetModifierAura()             return "modifier_slark_horde_essence_shift_aura" end

function modifier_slark_horde_essence_shift:GetAuraEntityReject( hEntity )
	if hEntity == self:GetParent() then
		return true
	end
	return false
end


-----------------------------------------------------------------------------------------------

modifier_slark_horde_essence_shift_debuff = class({})

function modifier_slark_horde_essence_shift_debuff:IsHidden()			return false end
function modifier_slark_horde_essence_shift_debuff:IsPurgable()			return false end
function modifier_slark_horde_essence_shift_debuff:RemoveOnDeath()		return true end
function modifier_slark_horde_essence_shift_debuff:IsPermanent()		return false end
function modifier_slark_horde_essence_shift_debuff:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_slark_horde_essence_shift_debuff:OnCreated()
	self.duration = self:GetAbility():GetSpecialValueFor("duration")
	self.damage_loss = self:GetAbility():GetSpecialValueFor("damage_loss")
	self.attack_speed_loss = self:GetAbility():GetSpecialValueFor("attack_speed_loss")
	if IsServer() then
		self:SetStackCount(1)
	end
end

function modifier_slark_horde_essence_shift_debuff:OnRefresh()
	self.damage_loss = self:GetAbility():GetSpecialValueFor("damage_loss")
	self.attack_speed_loss = self:GetAbility():GetSpecialValueFor("attack_speed_loss")

	if IsServer() then
		self:IncrementStackCount()
		Timers:CreateTimer(self.duration, function()
			if self and not self:IsNull() then
				self:DecrementStackCount()
			end
		end)
	end
end

function modifier_slark_horde_essence_shift_debuff:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}

	return funcs
end

function modifier_slark_horde_essence_shift_debuff:GetModifierPreAttack_BonusDamage()
	return self:GetStackCount() * self.damage_loss * -1
end

function modifier_slark_horde_essence_shift_debuff:GetModifierAttackSpeedBonus_Constant()
	return self:GetStackCount() * self.attack_speed_loss * -1
end

-----------------------------------------------------------------------------------------------------------------------------------------

modifier_slark_horde_essence_shift_active = class({})

function modifier_slark_horde_essence_shift_active:IsHidden()			return false end
function modifier_slark_horde_essence_shift_active:IsPurgable()			return false end
function modifier_slark_horde_essence_shift_active:RemoveOnDeath()		return true end
function modifier_slark_horde_essence_shift_active:IsPermanent()		return false end
function modifier_slark_horde_essence_shift_active:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_slark_horde_essence_shift_active:OnCreated()
	self.parent = self:GetParent()
end

function modifier_slark_horde_essence_shift_active:OnDestroy()
	if IsServer() then
		local hAbility = self:GetAbility()

		if hAbility then
			hAbility:SetActivated(true)
			hAbility:UseResources(false, false, false, true)
		end

		local stacks = self:GetStackCount()
		local minimum_stacks = hAbility:GetSpecialValueFor("minimum_stacks")
		local mod = "modifier_slark_horde_essence_shift_permanent"

		if stacks >= minimum_stacks then
			local permaAgi = math.floor(stacks/minimum_stacks)
			if not self.parent:HasModifier(mod) then
				self.parent:AddNewModifier(self.parent, hAbility, mod, {duration = -1}):SetStackCount(permaAgi)
			else
				self.parent:FindModifierByName(mod):SetStackCount(self.parent:FindModifierByName(mod):GetStackCount() + permaAgi)
			end
		end
	end
end

function modifier_slark_horde_essence_shift_active:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

function modifier_slark_horde_essence_shift_active:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self.parent or hTarget == nil or hAbility == nil then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		self:IncrementStackCount()
		local hitFx = ParticleManager:CreateParticle("particles/units/heroes/hero_slark/slark_essence_shift.vpcf", PATTACH_POINT_FOLLOW, hTarget)
		ParticleManager:SetParticleControlEnt(hitFx, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetOrigin(), false)
		ParticleManager:SetParticleControlEnt(hitFx, 1, hAttacker, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", hAttacker:GetOrigin(), false)
		ParticleManager:ReleaseParticleIndex(hitFx)
	end
end


-----------------------------------------------------------------------------------------------------------------------------------------

modifier_slark_horde_essence_shift_permanent = class({})

function modifier_slark_horde_essence_shift_permanent:IsHidden()			return false end
function modifier_slark_horde_essence_shift_permanent:IsPurgable()			return false end
function modifier_slark_horde_essence_shift_permanent:RemoveOnDeath()		return false end
function modifier_slark_horde_essence_shift_permanent:IsPermanent()			return true end
function modifier_slark_horde_essence_shift_permanent:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_slark_horde_essence_shift_permanent:OnCreated()
	self.agi_per_stack = self:GetAbility():GetSpecialValueFor("agi_per_stack")
end

function modifier_slark_horde_essence_shift_permanent:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS
	}

	return funcs
end

function modifier_slark_horde_essence_shift_permanent:GetModifierBonusStats_Agility()
	return self:GetStackCount() * self.agi_per_stack
end


-----------------------------------------------------------------------------------------------------------------------------------------

modifier_slark_horde_essence_shift_aura = class({})

function modifier_slark_horde_essence_shift_aura:IsHidden()				return self:GetStackCount()==0 end
function modifier_slark_horde_essence_shift_aura:IsPurgable()			return false end
function modifier_slark_horde_essence_shift_aura:RemoveOnDeath()		return true end
function modifier_slark_horde_essence_shift_aura:IsPermanent()			return false end
function modifier_slark_horde_essence_shift_aura:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_slark_horde_essence_shift_aura:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS
	}

	return funcs
end

function modifier_slark_horde_essence_shift_aura:OnCreated()
	self.slark = self:GetCaster()
	self.stacks = 0
	self.agi_per_stack = self:GetAbility():GetSpecialValueFor("agi_per_stack")

	if IsServer() then
		self:StartIntervalThink(1)
		self:OnIntervalThink()
	end
end

function modifier_slark_horde_essence_shift_aura:OnIntervalThink()
	local mod = self.slark:FindModifierByName("modifier_slark_horde_essence_shift_permanent")
	if mod then
		self.stacks = self.slark:FindModifierByName("modifier_slark_horde_essence_shift_permanent"):GetStackCount()
		self:SetStackCount(self.stacks)
	end
end

function modifier_slark_horde_essence_shift_aura:GetModifierBonusStats_Agility()
	return self:GetStackCount() * self.agi_per_stack
end
