LinkLuaModifier("modifier_ceres_explosive_bullets", 				"heroes/hero_ceres/ceres_explosive_bullets", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ceres_explosive_bullets_active", 			"heroes/hero_ceres/ceres_explosive_bullets", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ceres_explosive_bullets_active_reload", 	"heroes/hero_ceres/ceres_explosive_bullets", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

ceres_explosive_bullets = class({})

--------------------------------------------------------------------------------

function ceres_explosive_bullets:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom.vpcf", context)
end

--------------------------------------------------------------------------------

function ceres_explosive_bullets:GetBehavior()
	if self:GetCaster():HasShard() then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING
	else
		return self.BaseClass.GetBehavior(self)
	end
end

--------------------------------------------------------------------------------

function ceres_explosive_bullets:GetCooldown(iLevel)
	if self:GetCaster():HasShard() then
		return self:GetSpecialValueFor("cooldown")
	else
		return 0
	end
end

--------------------------------------------------------------------------------

function ceres_explosive_bullets:CastFilterResult()
	if self:GetCaster():HasModifier("modifier_ceres_machine_gun") then
		return UF_FAIL_CUSTOM
	else
		return UF_SUCCESS
	end
end

--------------------------------------------------------------------------------

function ceres_explosive_bullets:GetCustomCastError()
	return "#dota_hud_error_machine_gun_active"
end

--------------------------------------------------------------------------------

function ceres_explosive_bullets:GetIntrinsicModifierName()
	return "modifier_ceres_explosive_bullets"
end

------------------------------------------------------------------------------------------

function ceres_explosive_bullets:OnAbilityPhaseStart()
	if IsServer() then
		local hCaster = self:GetCaster()
		hCaster:StartGestureWithPlaybackRate(ACT_DOTA_CAST_ABILITY_1, 1.6)
	end

	return true
end

------------------------------------------------------------------------------------------

function ceres_explosive_bullets:OnAbilityPhaseInterrupted()
	if IsServer() then
		local hCaster = self:GetCaster()
		hCaster:RemoveGesture(ACT_DOTA_CAST_ABILITY_1)
	end
end

--------------------------------------------------------------------------------

function ceres_explosive_bullets:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("shard_duration")
	local flReloadTime = self:GetSpecialValueFor("shard_reload_time")

	hCaster:AddNewModifier(hCaster, self, "modifier_ceres_explosive_bullets_active", {duration = flDuration})
	hCaster:AddNewModifier(hCaster, self, "modifier_ceres_explosive_bullets_active_reload", {duration = flReloadTime})
	EmitSoundOn("Ceres.ExplosiveBulletsCast", hCaster)
	EmitSoundOnEntityForPlayer("Ceres.VO.ExplosiveBulletsCast", hCaster, hCaster:GetPlayerOwnerID())
end

--------------------------------------------------------------------------------

function ceres_explosive_bullets:OnProjectileHit(hTarget, vLocation)
	if hTarget:IsInvulnerable() then
		return 0
	end

	local hCaster = self:GetCaster()
	local flDamage = hCaster:GetAverageTrueAttackDamage(nil) * self:GetSpecialValueFor("shard_crit") / 100

	local hDamageTable = 
	{
		victim = hTarget,
		attacker = hCaster,
		ability = self,
		damage = math.floor(flDamage),
		damage_type = DAMAGE_TYPE_PURE,
	}

	ApplyDamage(hDamageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL , hTarget, hDamageTable.damage, nil)
	hTarget:AddNewModifier(hCaster, self, "modifier_stunned", {duration = 0.1})
	EmitSoundOn("Ceres.ExplosiveBulletsTarget", hTarget)
end

--------------------------------------------------------------------------------

modifier_ceres_explosive_bullets = class({})

function modifier_ceres_explosive_bullets:IsHidden()			return true end
function modifier_ceres_explosive_bullets:IsPurgable()			return false end
function modifier_ceres_explosive_bullets:IsPermanent()			return true end
function modifier_ceres_explosive_bullets:RemoveOnDeath()		return false end
function modifier_ceres_explosive_bullets:IsPurgeException()	return false end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets:OnCreated( kv )
	local hAbility = self:GetAbility()

	self.nDamagePercent = hAbility:GetSpecialValueFor("base_damage_pct")
	self.nRadius = hAbility:GetSpecialValueFor("radius")

	if IsServer() then
		self.hDamageTable = {
			ability = hAbility,
			attacker = self:GetParent(),
			damage = 0,
			damage_type = hAbility:GetAbilityDamageType(),
			victim = nil
		}
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets:OnRefresh( kv )
	local hAbility = self:GetAbility()

	self.nDamagePercent = hAbility:GetSpecialValueFor("base_damage_pct")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ATTACK_LANDED}
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets:OnAttackLanded(params)
	if IsServer() then
		local hAbility = self:GetAbility()
		local hAttacker = params.attacker
		local hTarget = params.target
		local bNoCooldown = params.no_attack_cooldown

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		if hAttacker:PassivesDisabled() or hAttacker:HasModifier("modifier_ceres_explosive_bullets_active") then
			return 0
		end

		self.hDamageTable.damage = hAttacker:GetAttackDamage() * self.nDamagePercent / 100

		local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			if hEnemy:IsInvulnerable() == false and hEnemy ~= hTarget then
				self.hDamageTable.victim = hEnemy
				ApplyDamage(self.hDamageTable)
			end
		end

		local nShatterFX = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_ss_explosion_fingers.vpcf", PATTACH_ABSORIGIN, hTarget)
		ParticleManager:SetParticleControlEnt(nShatterFX, 0, hTarget, PATTACH_POINT, "attach_hitloc", hTarget:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(nShatterFX)
	end
end

--------------------------------------------------------------------------------

modifier_ceres_explosive_bullets_active = class({})

function modifier_ceres_explosive_bullets_active:IsPurgable()			return false end
function modifier_ceres_explosive_bullets_active:RemoveOnDeath()		return true end
--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.flReloadTime = hAbility:GetSpecialValueFor("shard_reload_time")
	self.nAttackRange = hAbility:GetSpecialValueFor("shard_range")

	if IsServer() then
		self:SetStackCount(hAbility:GetSpecialValueFor("shard_bullets"))
		self.sRangedProjectileName = hParent:GetRangedProjectileName()
		hParent:SetRangedProjectileName("")
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active:OnRefresh(kv)
	if IsServer() then
		self:SetStackCount(self:GetAbility():GetSpecialValueFor("shard_bullets"))
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()

		hParent:SetRangedProjectileName(self.sRangedProjectileName)
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_START,
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_OVERRIDE_ATTACK_DAMAGE
	}
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active:GetModifierOverrideAttackDamage()
	if IsServer() then
		return 1
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active:GetModifierAttackRangeBonus()
	return self.nAttackRange
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active:OnAttackStart(params)
	if not IsServer() then return end
	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()
	local bNoCooldown = params.no_attack_cooldown

	if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil or bNoCooldown then
		return 0
	end

	if hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return false
	end

	if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return false
	end

	hAttacker:StartGestureWithPlaybackRate(ACT_DOTA_CAST_ABILITY_1, 1.2)
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active:OnAttack(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local bNoCooldown = params.no_attack_cooldown

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil or bNoCooldown then
			return 0
		end

		if hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
			return false
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return false
		end

		self:FireBullet(hTarget)
		self:DecrementStackCount()

		if self:GetStackCount() > 0 then
			hAttacker:AddNewModifier(hAttacker, hAbility, "modifier_ceres_explosive_bullets_active_reload", {duration = self.flReloadTime})
			Timers:CreateTimer(0.1, function()
				EmitSoundOn("Ceres.ExplosiveBulletsReload", hAttacker)
				EmitSoundOn("Ceres.ExplosiveBulletsReloadLayer", hAttacker)
			end)
		else
			self:Destroy()
			return
		end
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active:FireBullet(hTarget)
	local hCaster = self:GetParent()
	local hAbility = self:GetAbility()

	local hProjectile = 
	{
		EffectName = "particles/heroes/ceres/ceres_explosive_bullets_active.vpcf",
		Target = hTarget,
		Source = hCaster,
		vSourceLoc = hCaster:GetAttachmentOrigin(hCaster:ScriptLookupAttachment("attach_attack1")),
		Ability = hAbility,
		iMoveSpeed = hAbility:GetSpecialValueFor("shard_projectile_speed")
	}

	ProjectileManager:CreateTrackingProjectile(hProjectile)
	EmitSoundOn("Ceres.ExplosiveBulletsFire", hCaster)
end

--------------------------------------------------------------------------------

modifier_ceres_explosive_bullets_active_reload = class({})

function modifier_ceres_explosive_bullets_active_reload:IsPurgable()		return false end
function modifier_ceres_explosive_bullets_active_reload:RemoveOnDeath()		return true end
function modifier_ceres_explosive_bullets_active_reload:IsPurgeException()	return false end
function modifier_ceres_explosive_bullets_active_reload:IsDebuff()			return true end

--------------------------------------------------------------------------------

function modifier_ceres_explosive_bullets_active_reload:CheckState()
	return {[MODIFIER_STATE_DISARMED] = true}
end