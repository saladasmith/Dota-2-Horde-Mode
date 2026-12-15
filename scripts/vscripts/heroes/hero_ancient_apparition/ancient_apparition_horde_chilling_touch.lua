ancient_apparition_horde_chilling_touch = class({})
LinkLuaModifier("modifier_ancient_apparition_horde_chilling_touch", 		"heroes/hero_ancient_apparition/ancient_apparition_horde_chilling_touch", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ancient_apparition_horde_chilling_touch_slow", 	"heroes/hero_ancient_apparition/ancient_apparition_horde_chilling_touch", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

function ancient_apparition_horde_chilling_touch:GetIntrinsicModifierName()
	return "modifier_ancient_apparition_horde_chilling_touch"
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_chilling_touch:GetCastRange( vLocation, hTarget )
	return self:GetCaster():Script_GetAttackRange() + self:GetSpecialValueFor("attack_range_bonus")
end

--------------------------------------------------------------------------------

modifier_ancient_apparition_horde_chilling_touch = class({})

function modifier_ancient_apparition_horde_chilling_touch:IsPurgable()	return false end
function modifier_ancient_apparition_horde_chilling_touch:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_chilling_touch:OnCreated( kv )
	local hAbility = self:GetAbility()
	

	self.nFrostStacks = hAbility:GetSpecialValueFor("frost_stacks")
	self.nFrostDuration = hAbility:GetSpecialValueFor("frost_duration")
	self.nDuration = hAbility:GetSpecialValueFor("duration")

	self.attack_records = {}
	if IsServer() then
		if self:GetParent():IsIllusion() then
			self:Destroy()
			return
		end
	end
end

--------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_chilling_touch:OnRefresh(table)
	local hAbility = self:GetAbility()

	self.nFrostStacks = hAbility:GetSpecialValueFor("frost_stacks")
	self.nFrostDuration = hAbility:GetSpecialValueFor("frost_duration")
	self.nDuration = hAbility:GetSpecialValueFor("duration")
end

--------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_chilling_touch:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_PROJECTILE_NAME
	}
	return funcs
end

--------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_chilling_touch:OnAttack( params )
	if IsServer() then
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
			EmitSoundOn("Hero_Ancient_Apparition.ChillingTouch.Cast", hAttacker)
		end

		if params.no_attack_cooldown == false then
			hAbility:UseResources(true, false, false, true)
		end
	end

	return 0
end

--------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_chilling_touch:GetModifierProcAttack_Feedback( params )
	if IsServer() then
		local hAttacker = self:GetParent()
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local hInnate = self:GetCaster():FindAbilityByName("ancient_apparition_horde_bone_chill")

		if hAttacker == nil or hTarget == nil or hAbility == nil then
			return 0
		end

		if not self.attack_records[params.record] then
			return 0
		end

		if hTarget:IsInvulnerable() then
			return 0
		end

		local damageTable = {
			victim = hTarget,
			attacker = hAttacker,
			damage = hAbility:GetSpecialValueFor("damage"),
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}

		ApplyDamage(damageTable)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hTarget, damageTable.damage, nil)
		EmitSoundOn("Hero_Ancient_Apparition.ChillingTouch.Target", hTarget)
		hTarget:AddNewModifier(hAttacker, hAbility, "modifier_ancient_apparition_horde_chilling_touch_slow", {duration = self.nDuration * (1 - hTarget:GetStatusResistance())})

		if hInnate then
			hInnate:BoneChill(hTarget)
		end
		
	end

	return 0
end

function modifier_ancient_apparition_horde_chilling_touch:GetModifierProjectileName(params)
	if IsServer() then
		if (self:CanUseOrb() and self:CanUseProjectile()) or (self:CanUseActiveProjectile() and self:GetParent():GetCurrentActiveAbility() == self:GetAbility()) then
			return "particles/units/heroes/hero_ancient_apparition/ancient_apparition_chilling_touch_projectile.vpcf"
		end
	end
end

function modifier_ancient_apparition_horde_chilling_touch:GetPriority()
	if self:CanUseOrb() and self:CanUseProjectile() or self:GetParent():GetCurrentActiveAbility() == self:GetAbility() then
		return MODIFIER_PRIORITY_SUPER_ULTRA
	end
end

function modifier_ancient_apparition_horde_chilling_touch:OnAttackRecordDestroy(params)
	self.attack_records[params.record] = nil
end

--------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_chilling_touch:CanUseOrb()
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

	if hAbility:GetManaCost(hAbility:GetLevel()) > hAttacker:GetMana() then
		return false
	end

	return true
end

function modifier_ancient_apparition_horde_chilling_touch:IsValidTarget(hTarget)
	local hAttacker = self:GetParent()

	if not hTarget or hTarget:IsNull() or not IsValidEntity(hTarget) or not hTarget:IsAlive() then
		return false
	end

	if hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return false
	end

	if hTarget:IsInvulnerable() or hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return false
	end

	return true
end

function modifier_ancient_apparition_horde_chilling_touch:CanUseProjectile()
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

function modifier_ancient_apparition_horde_chilling_touch:CanUseActiveProjectile()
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

function modifier_ancient_apparition_horde_chilling_touch:GetModifierAttackRangeBonus( params )
	if IsServer() then
		if self:GetAbility():GetAutoCastState() == true and self:GetAbility():IsFullyCastable() then 
			return self:GetAbility():GetSpecialValueFor("attack_range_bonus")
		end
	end
	return 0
end


modifier_ancient_apparition_horde_chilling_touch_slow = class({})

function modifier_ancient_apparition_horde_chilling_touch_slow:IsPurgable()		return true end
function modifier_ancient_apparition_horde_chilling_touch_slow:IsHidden()		return false end
function modifier_ancient_apparition_horde_chilling_touch_slow:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_chilling_touch_slow:OnCreated( kv )
	self.slow = self:GetAbility():GetSpecialValueFor("slow")
end

--------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_chilling_touch_slow:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_chilling_touch_slow:GetModifierMoveSpeedBonus_Percentage( params )
	return -self.slow
end