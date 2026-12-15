huskar_horde_burning_spear = class({})
LinkLuaModifier("modifier_huskar_horde_burning_spear", 			"heroes/hero_huskar/huskar_horde_burning_spear", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_huskar_horde_burning_spear_debuff", 	"heroes/hero_huskar/huskar_horde_burning_spear", LUA_MODIFIER_MOTION_NONE)


function huskar_horde_burning_spear:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_huskar/huskar_burning_spear.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_huskar/huskar_burning_spear_debuff.vpcf", context)
end
--------------------------------------------------------------------------------

function huskar_horde_burning_spear:GetIntrinsicModifierName()
	return "modifier_huskar_horde_burning_spear"
end
--------------------------------------------------------------------------------

function huskar_horde_burning_spear:GetCastRange(vLocation, hTarget)
	return self:GetCaster():Script_GetAttackRange()
end

--------------------------------------------------------------------------------

function huskar_horde_burning_spear:GetAOERadius()
	return self:GetSpecialValueFor("aoe_radius")
end

--------------------------------------------------------------------------------

function huskar_horde_burning_spear:GetManaCost(iLevel)
	return self:GetCaster():GetMaxHealth() * self:GetSpecialValueFor("max_health_cost") / 100
end

--------------------------------------------------------------------------------

modifier_huskar_horde_burning_spear = class({})

function modifier_huskar_horde_burning_spear:IsPurgable()	return false end
function modifier_huskar_horde_burning_spear:IsHidden()		return true end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:OnCreated( kv )
	if not IsServer() then return end
	if self:GetParent():IsIllusion() then
		self:Destroy()
		return
	end

	local ability = self:GetAbility()
	
	self.duration = ability:GetSpecialValueFor("duration")
	self.aoe_radius = ability:GetSpecialValueFor("aoe_radius")
	self.health_cost = ability:GetSpecialValueFor("health_cost")
	self.attack_records = {}
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_PROJECTILE_NAME
	}
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:OnAttack( params )
	if not IsServer() then return end
	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()

	if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
		return 0
	end

	if not self:CanUseOrb() then
		return 0
	end

	if not self:IsValidTarget(hTarget) then
		return 0
	end

	self.attack_records[params.record] = true

	if self:CanUseActiveProjectile() then
		EmitSoundOn("Hero_Huskar.Burning_Spear.Cast", hAttacker)
	end

	if params.no_attack_cooldown == false then
		hAbility:UseResources(false, true, false, true)
	end
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:GetModifierProcAttack_Feedback( params )
	if not IsServer() then return end
	local hAttacker = self:GetParent()
	local hTarget = params.target
	local hAbility = self:GetAbility()

	if hAttacker == nil or hTarget == nil or hAbility == nil then
		return 0
	end

	if not self.attack_records[params.record] then
		return 0
	end

	EmitSoundOn("Hero_Huskar.Burning_Spear", hTarget)

	local units = FindUnitsInRadius(hAttacker:GetTeam(), hTarget:GetOrigin(), hTarget, self.aoe_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, unit in pairs(units) do
		if unit and not unit:IsNull() and IsValidEntity(unit) and unit:IsAlive() and not unit:IsInvulnerable() then
			unit:AddNewModifier(hAttacker, hAbility, "modifier_huskar_horde_burning_spear_debuff", {duration = self.duration})
		end
	end
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:GetModifierProjectileName(params)
	if IsServer() then
		if (self:CanUseOrb() and self:CanUseProjectile()) or (self:CanUseActiveProjectile() and self:GetParent():GetCurrentActiveAbility() == self:GetAbility()) then
			return "particles/units/heroes/hero_huskar/huskar_burning_spear.vpcf"
		end
	end
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:GetPriority()
	if self:CanUseOrb() and self:CanUseProjectile() or self:GetParent():GetCurrentActiveAbility() == self:GetAbility() then
		return MODIFIER_PRIORITY_SUPER_ULTRA
	end
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:OnAttackRecordDestroy(params)
	self.attack_records[params.record] = nil
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:CanUseOrb()
	local hAbility = self:GetAbility()
	local hAttacker = self:GetParent()

	if hAbility:IsFullyCastable() == false then
		return false
	end

	if hAttacker:IsSilenced() then
		return false
	end

	if hAttacker:GetCurrentActiveAbility() ~= hAbility and hAbility:GetAutoCastState() == false then
		return false
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:IsValidTarget(hTarget)
	local hAttacker = self:GetParent()

	if not hTarget or hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return false
	end

	if hTarget:IsInvulnerable() or hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return false
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:CanUseProjectile()
	local hAttacker = self:GetParent()
	local hTarget = hAttacker:GetAggroTarget() or hAttacker:GetCursorCastTarget()

	if not self:IsValidTarget(hTarget) then
		return false
	end

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear:CanUseActiveProjectile()
	local hAttacker = self:GetParent()

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

--------------------------------------------------------------------------------


modifier_huskar_horde_burning_spear_debuff = class({})

function modifier_huskar_horde_burning_spear_debuff:IsPurgable()		return false end
function modifier_huskar_horde_burning_spear_debuff:IsHidden()			return false end
function modifier_huskar_horde_burning_spear_debuff:RemoveOnDeath()		return true end
function modifier_huskar_horde_burning_spear_debuff:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------


function modifier_huskar_horde_burning_spear_debuff:OnCreated( kv )
	if IsServer() then
		self.parent = self:GetParent()
		self.duration = self:GetAbility():GetSpecialValueFor("duration")
		self.burn_damage = self:GetAbility():GetSpecialValueFor("burn_damage")
		self.burn_damage_pct = self:GetAbility():GetSpecialValueFor("burn_damage_max_pct") / 100
		

		self.damageTable = {
			victim = self.parent,
			attacker = self:GetCaster(),
			damage = self.burn_damage + self.burn_damage_pct * self.parent:GetMaxHealth(),
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self:GetAbility(),
		}

		self:SetStackCount(1)
		self:StartIntervalThink(1)
	end
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear_debuff:OnRefresh( kv )
	if IsServer() then
		self:IncrementStackCount()
		Timers:CreateTimer(self.duration, function()
			if self and not self:IsNull() then
				self:DecrementStackCount()
			end
		end)
	end
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear_debuff:OnIntervalThink()
	self.damageTable.damage = self.burn_damage * self:GetStackCount()
	ApplyDamage(self.damageTable)
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear_debuff:GetEffectName()
	return "particles/units/heroes/hero_huskar/huskar_burning_spear_debuff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_huskar_horde_burning_spear_debuff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end