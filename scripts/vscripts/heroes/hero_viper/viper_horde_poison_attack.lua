viper_horde_poison_attack = class({})
LinkLuaModifier("modifier_viper_horde_poison_attack", 		"heroes/hero_viper/viper_horde_poison_attack", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_viper_horde_poison_attack_slow", 	"heroes/hero_viper/viper_horde_poison_attack", LUA_MODIFIER_MOTION_NONE)


function viper_horde_poison_attack:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_viper/viper_poison_attack.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_viper/viper_poison_debuff.vpcf", context)
end
--------------------------------------------------------------------------------

function viper_horde_poison_attack:GetIntrinsicModifierName()
	return "modifier_viper_horde_poison_attack"
end
--------------------------------------------------------------------------------

function viper_horde_poison_attack:GetCastRange(vLocation, hTarget)
	return self:GetCaster():Script_GetAttackRange() + self:GetSpecialValueFor("bonus_range")
end

--------------------------------------------------------------------------------

function viper_horde_poison_attack:GetAOERadius()
	return self:GetSpecialValueFor("poison_aoe")
end

--------------------------------------------------------------------------------

modifier_viper_horde_poison_attack = class({})

function modifier_viper_horde_poison_attack:IsPurgable()	return false end
function modifier_viper_horde_poison_attack:IsHidden()		return true end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack:OnCreated( kv )
	self.duration = self:GetAbility():GetSpecialValueFor("duration")
	self.poison_aoe = self:GetAbility():GetSpecialValueFor("poison_aoe")
	self.attack_records = {}
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_PROJECTILE_NAME
	}
	return funcs
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack:OnAttack( params )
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
			EmitSoundOn("hero_viper.poisonAttack.Cast", hAttacker)
		end

		if params.no_attack_cooldown == false then
			hAbility:UseResources(true, false, false, true)
		end
	end

	return 0
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack:OnAttackLanded( params )
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hTarget == nil or hTarget ~= self:GetParent() or hAttacker == nil or hAbility == nil then
			return 0
		end

		if hTarget:HasTalent("special_bonus_unique_viper_poison") then
			hAttacker:AddNewModifier(hTarget, hAbility, "modifier_viper_horde_poison_attack_slow", {duration = self.duration})
		end
		
	end
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack:GetModifierProcAttack_Feedback( params )
	if IsServer() then
		local hAttacker = self:GetParent()
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hTarget == nil or hAbility == nil then
			return 0
		end

		if not self.attack_records[params.record] then
			return 0
		end

		EmitSoundOn("hero_viper.poisonAttack.Target", hTarget)

		local units = FindUnitsInRadius(hAttacker:GetTeam(), hTarget:GetOrigin(), hTarget, self.poison_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, unit in pairs(units) do
			unit:AddNewModifier(hAttacker, hAbility, "modifier_viper_horde_poison_attack_slow", {duration = self.duration})
		end
		
	end

	return 0
end

function modifier_viper_horde_poison_attack:GetModifierProjectileName(params)
	if IsServer() then
		if (self:CanUseOrb() and self:CanUseProjectile()) or (self:CanUseActiveProjectile() and self:GetParent():GetCurrentActiveAbility() == self:GetAbility()) then
			return "particles/units/heroes/hero_viper/viper_poison_attack.vpcf"
		end
	end
end

function modifier_viper_horde_poison_attack:GetPriority()
	if self:CanUseOrb() and self:CanUseProjectile() or self:GetParent():GetCurrentActiveAbility() == self:GetAbility() then
		return MODIFIER_PRIORITY_SUPER_ULTRA
	end
end

function modifier_viper_horde_poison_attack:OnAttackRecordDestroy(params)
	self.attack_records[params.record] = nil
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack:CanUseOrb()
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

function modifier_viper_horde_poison_attack:IsValidTarget(hTarget)
	local hAttacker = self:GetParent()

	if not hTarget or hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return false
	end

	if hTarget:IsInvulnerable() or hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return false
	end

	return true
end

function modifier_viper_horde_poison_attack:CanUseProjectile()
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

function modifier_viper_horde_poison_attack:CanUseActiveProjectile()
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

function modifier_viper_horde_poison_attack:GetModifierAttackRangeBonus( params )
	if IsServer() then
		if self:GetAbility():GetAutoCastState() == true and self:GetAbility():IsFullyCastable() then 
			return self:GetAbility():GetSpecialValueFor("bonus_range")
		end
	end
	return 0
end


modifier_viper_horde_poison_attack_slow = class({})

function modifier_viper_horde_poison_attack_slow:constructor()
	self.resistance = 0
end

function modifier_viper_horde_poison_attack_slow:IsPurgable()		return true end
function modifier_viper_horde_poison_attack_slow:IsHidden()			return false end
function modifier_viper_horde_poison_attack_slow:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------


function modifier_viper_horde_poison_attack_slow:OnCreated( kv )
	self:SetHasCustomTransmitterData(true)
	self:OnRefresh(kv)
	if IsServer() then
		self:SetStackCount(1)
		self:StartIntervalThink(1)
		self.nAccumulatedDamagePct = self:GetAbility():GetSpecialValueFor("accumulated_damage_explosion_pct")
		if self:GetCaster():HasShard() then
			local armorReductionFx = ParticleManager:CreateParticle("particles/items2_fx/medallion_of_courage.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
			self:AddParticle(armorReductionFx, false, false, -1, false, true)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack_slow:OnRefresh( kv )
	self.damage = self:GetAbility():GetSpecialValueFor("damage")
	self.movement_speed = self:GetAbility():GetSpecialValueFor("movement_speed") * -1
	self.magic_resistance = self:GetAbility():GetSpecialValueFor("magic_resistance") * -1
	self.shard_armor_reduction = self:GetAbility():GetSpecialValueFor("shard_armor_reduction") * -1
	self.max_stacks = self:GetAbility():GetSpecialValueFor("max_stacks")
	self.nDamageCounter = 0

	if IsServer() then
		self.resistance = self:GetParent():GetStatusResistance()
		self.damageTable = {
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self.damage,
			damage_type = self:GetAbility():GetAbilityDamageType(),
			ability = self:GetAbility(),
		}
		if self:GetCaster():HasShard() then
			self.max_stacks = self:GetAbility():GetSpecialValueFor("shard_max_stacks")
		end
		self:SetStackCount(math.min(self.max_stacks, self:GetStackCount()+1))
		self:SendBuffRefreshToClients()
	end
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack_slow:OnDestroy()
	if IsClient() or self.nAccumulatedDamagePct < 1 then return end
	self:StartIntervalThink(-1)
	self.damageTable.damage = self.nDamageCounter * self.nAccumulatedDamagePct / 100
	ApplyDamage(self.damageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, self:GetParent(), self.damageTable.damage, nil)
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack_slow:OnIntervalThink()
	self.damageTable.damage = self.damage * self:GetStackCount()
	ApplyDamage(self.damageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_POISON_DAMAGE, self:GetParent(), self.damageTable.damage, nil)
	self.nDamageCounter = self.nDamageCounter + self.damageTable.damage
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack_slow:AddCustomTransmitterData( )
	return
	{
		resistance = self.resistance,
	}
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack_slow:HandleCustomTransmitterData(data)
	if data.resistance ~= nil then
		self.resistance = tonumber(data.resistance)
	end
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack_slow:GetModifierMoveSpeedBonus_Percentage()
	return (self.movement_speed * self:GetStackCount()) * (1 - self.resistance)
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack_slow:GetModifierMagicalResistanceBonus()
	return self.magic_resistance * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_viper_horde_poison_attack_slow:GetModifierPhysicalArmorBonus()
	if self:GetCaster():HasShard() then
		return self.shard_armor_reduction * self:GetStackCount()
	end
end

function modifier_viper_horde_poison_attack_slow:GetEffectName()
	return "particles/units/heroes/hero_viper/viper_poison_debuff.vpcf"
end

function modifier_viper_horde_poison_attack_slow:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end