LinkLuaModifier("modifier_ringmaster_horde_impalement_bleed", 			"heroes/hero_ringmaster/ringmaster_horde_impalement", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ringmaster_horde_impalement_aghs", 			"heroes/hero_ringmaster/ringmaster_horde_impalement", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ringmaster_horde_impalement_aghs_thinker",	"heroes/hero_ringmaster/ringmaster_horde_impalement", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

ringmaster_horde_impalement = class({})

--------------------------------------------------------------------------------

function ringmaster_horde_impalement:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_ringmaster/ringmaster_wheel_dagger.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_ringmaster/ringmaster_dagger_target_bleed_parent.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_rupture.vpcf", context)
end

--------------------------------------------------------------------------------

function ringmaster_horde_impalement:GetIntrinsicModifierName()
	return "modifier_ringmaster_horde_impalement_aghs"
end

--------------------------------------------------------------------------------

function ringmaster_horde_impalement:Spawn()
	if IsClient() then return end

	self.Dagger_Projectiles = {}

	Timers:CreateTimer(0.1, function()
		local hPlayerHero = PlayerResource:GetSelectedHeroEntity(self:GetCaster():GetPlayerOwnerID())

		if hPlayerHero.bActivatedCarnivalSwap or hPlayerHero:GetUnitName() ~= "npc_dota_hero_ringmaster" then return end

		hPlayerHero.bActivatedCarnivalSwap = true

		local tSouvenirs = {
			"ringmaster_funhouse_mirror",
			"ringmaster_whoopee_cushion",
			"ringmaster_strongman_tonic",
		}

		hPlayerHero:SwapAbilities(tSouvenirs[RandomInt(1, #tSouvenirs)], "ringmaster_empty_souvenir", true, false)

		Timers:CreateTimer(0.5, function()
			if not hPlayerHero then return end
			local hEmptySouvenir = hPlayerHero:FindAbilityByName("ringmaster_empty_souvenir")
			if not hEmptySouvenir or hEmptySouvenir:IsNull() then return end

			if hEmptySouvenir:IsHidden() then return 0.5 end

			local hSouvenirAbility = hPlayerHero:FindAbilityByName("ringmaster_funhouse_mirror")
			if hSouvenirAbility and hSouvenirAbility:GetCurrentAbilityCharges() > 0 then
				hPlayerHero:SwapAbilities(tSouvenirs[RandomInt(1, #tSouvenirs)], "ringmaster_empty_souvenir", true, false)
			end

			return 0.5
		end)
	end)
end

--------------------------------------------------------------------------------

function ringmaster_horde_impalement:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local vOrigin = hCaster:GetOrigin()
	local vDirection = vPosition - vOrigin

	vDirection.z = 0
	vDirection = vDirection:Normalized()

	local nSpeed = self:GetSpecialValueFor("dagger_speed")
	local nDistance = self:GetEffectiveCastRange(vPosition, hCaster)
	local nWidth = self:GetSpecialValueFor("dagger_width")
	local sAttachOrigin = "attach_attack1"

	if hCaster:ScriptLookupAttachment("attach_staff_center") ~= 0 then 
		sAttachOrigin = "attach_staff_center"
	end

	local hDaggerProjectile = {
		Ability				= self,
		EffectName			= "particles/units/heroes/hero_ringmaster/ringmaster_wheel_dagger.vpcf",
		vSpawnOrigin		= hCaster:GetAttachmentOrigin(hCaster:ScriptLookupAttachment(pAttachment)),
		fDistance			= nDistance,
		fStartRadius		= nWidth,
		fEndRadius			= nWidth,
		Source				= hCaster,
		bHasFrontalCone		= true,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_NONE,
		iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime 		= GameRules:GetGameTime() + (nDistance / nSpeed) + 2,
		bDeleteOnHit		= false,
		vVelocity			= vDirection * nSpeed,
		bProvidesVision		= true,
		iVisionRadius 		= self:GetSpecialValueFor("dagger_vision"),
		iVisionTeamNumber 	= hCaster:GetTeamNumber(),
	}

	local nDaggerID = ProjectileManager:CreateLinearProjectile(hDaggerProjectile)
	self.Dagger_Projectiles[nDaggerID] = self:GetSpecialValueFor("dagger_pass_through")

	hCaster:EmitSound("Hero_RingMaster.Impalement.Cast")
end

--------------------------------------------------------------------------------

function ringmaster_horde_impalement:OnProjectileHitHandle(hTarget, vLocation, iProjectileHandle)
	if hTarget then
		local hCaster = self:GetCaster()

		ApplyDamage({
			attacker = hCaster,
			victim = hTarget,			
			damage = self:GetSpecialValueFor("damage_impact"),
			damage_type = self:GetAbilityDamageType(),
			ability = self
		})

		hTarget:AddNewModifier(hCaster, self, "modifier_ringmaster_horde_impalement_bleed", {duration = self:GetSpecialValueFor("bleed_duration")})

		hTarget:EmitSound(hTarget:IsConsideredHero() and "Hero_RingMaster.Impalement.Target.Hero" or "Hero_RingMaster.Impalement.Target")

		if self.Dagger_Projectiles[iProjectileHandle] < 1 then
			self.Dagger_Projectiles[iProjectileHandle] = nil
			return true
		else
			self.Dagger_Projectiles[iProjectileHandle] = self.Dagger_Projectiles[iProjectileHandle] - 1
		end
	end
end

--------------------------------------------------------------------------------

function ringmaster_horde_impalement:ScepterProc(hUnit)
	local hCaster = self:GetCaster()
	local hBoxAbility = hCaster:FindAbilityByName("ringmaster_the_box")

	if not hBoxAbility or not hBoxAbility:IsTrained() then return end

	local vOrigin = hUnit:GetOrigin()
	local vStartingPoint = vOrigin + Vector(1, 0, 0) * 1000

	local nDaggers = hBoxAbility:GetSpecialValueFor("launch_daggers_count")
	local nDistance = hBoxAbility:GetSpecialValueFor("launch_daggers_range")
	local nSpeed = self:GetSpecialValueFor("dagger_speed")
	local nWidth = self:GetSpecialValueFor("dagger_width")
	local nAngle = 360 / nDaggers
	local sAttachOrigin = "attach_attack1"

	if hUnit:ScriptLookupAttachment("attach_staff_center") ~= 0 then 
		sAttachOrigin = "attach_staff_center"
	end

	local hDaggerProjectile = {
		Ability				= self,
		EffectName			= "particles/units/heroes/hero_ringmaster/ringmaster_wheel_dagger.vpcf",
		vSpawnOrigin		= hUnit:GetAttachmentOrigin(hUnit:ScriptLookupAttachment(pAttachment)),
		fDistance			= nDistance,
		fStartRadius		= nWidth,
		fEndRadius			= nWidth,
		Source				= hUnit,
		bHasFrontalCone		= true,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_NONE,
		iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime 		= GameRules:GetGameTime() + (nDistance / nSpeed) + 2,
		bDeleteOnHit		= false,
		--vVelocity			= vDirection * nSpeed,
		bProvidesVision		= true,
		iVisionRadius 		= self:GetSpecialValueFor("dagger_vision"),
		iVisionTeamNumber 	= hCaster:GetTeamNumber(),
	}

	for i = 0, nDaggers do
        local vPos = RotatePosition(vOrigin, QAngle(0, i * nAngle, 0), vStartingPoint)
        local vDirection = vPos - vOrigin

        vDirection.z = 0
        vDirection = vDirection:Normalized()

        hDaggerProjectile.vVelocity = vDirection * nSpeed

        local nDaggerID = ProjectileManager:CreateLinearProjectile(hDaggerProjectile)
		self.Dagger_Projectiles[nDaggerID] = self:GetSpecialValueFor("dagger_pass_through")
    end

	hUnit:EmitSound("Hero_RingMaster.Impalement.Cast")
end

--------------------------------------------------------------------------------

modifier_ringmaster_horde_impalement_bleed = class({})

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_bleed:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nSlowDuration = hAbility:GetSpecialValueFor("slow_duration")
	self.nMoveSlow = -hAbility:GetSpecialValueFor("slow_percent")

	if IsClient() then return end
	local nBleedFX = ParticleManager:CreateParticle("particles/units/heroes/hero_ringmaster/ringmaster_dagger_target_bleed_parent.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nBleedFX, 1, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
	self:AddParticle(nBleedFX, false, false, -1, false, false)

	local nDamage = hAbility:GetSpecialValueFor("bleed_creep_dps")

	if hParent:IsConsideredHero() then
		nDamage = hParent:GetMaxHealth() * hAbility:GetSpecialValueFor("bleed_health_pct") / 100
	end

	self.tDamageTable = {
		attacker = self:GetCaster(),
		victim = hParent,
		damage = nDamage,
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	self:StartIntervalThink(hAbility:GetSpecialValueFor("tick_interval"))
end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_bleed:OnIntervalThink()
	ApplyDamage(self.tDamageTable)
	self:GetParent():EmitSound("Hero_RingMaster.Impalement.Stab")
end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_bleed:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_bleed:GetModifierMoveSpeedBonus_Percentage(params)
	return self:GetElapsedTime() <= self.nSlowDuration and self.nMoveSlow or 0
end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_bleed:GetStatusEffectName()
	return "particles/status_fx/status_effect_rupture.vpcf"
end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_bleed:StatusEffectPriority()
	return MODIFIER_PRIORITY_HIGH
end


--------------------------------------------------------------------------------

modifier_ringmaster_horde_impalement_aghs = class({})

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_aghs:IsHidden()	return true end
function modifier_ringmaster_horde_impalement_aghs:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_aghs:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_aghs:OnAbilityFullyCast(params)
	if IsClient() then return end
	local hAbility = params.ability
	local hUnit = params.unit
	local hTarget = params.target

	if not hUnit or not hAbility or hUnit ~= self:GetParent() or hAbility:GetName() ~= "ringmaster_the_box" or not hUnit:HasScepter() then
		return 0
	end

	local hModifier = hUnit:FindModifierByName("modifier_ringmaster_the_box_buff")

	if not hModifier then return end

	hTarget:AddNewModifier(hUnit, hAbility, "modifier_ringmaster_horde_impalement_aghs_thinker", {duration = hModifier:GetRemainingTime()})
end

--------------------------------------------------------------------------------

modifier_ringmaster_horde_impalement_aghs_thinker = class({})

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_aghs_thinker:IsHidden()	return true end
function modifier_ringmaster_horde_impalement_aghs_thinker:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_aghs_thinker:OnCreated()
	if IsClient() then return end
	self:StartIntervalThink(0.1)
end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_aghs_thinker:OnDestroy()
	if IsClient() then return end
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()
	local hImpalement = hCaster:FindAbilityByName("ringmaster_horde_impalement")

	if not hImpalement or not hImpalement:IsTrained() then return end

	hImpalement:ScepterProc(hParent)
end

--------------------------------------------------------------------------------

function modifier_ringmaster_horde_impalement_aghs_thinker:OnIntervalThink()
	if not self:GetParent():HasModifier("modifier_ringmaster_the_box_buff") then
		self:StartIntervalThink(-1)
		self:Destroy()
	end
end