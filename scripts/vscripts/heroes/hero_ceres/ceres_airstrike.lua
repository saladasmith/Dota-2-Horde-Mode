LinkLuaModifier("modifier_ceres_airstrike", 			"heroes/hero_ceres/ceres_airstrike", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_ceres_airstrike_thinker", 	"heroes/hero_ceres/ceres_airstrike", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ceres_airstrike_debuff", 		"heroes/hero_ceres/ceres_airstrike", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

ceres_airstrike = class({})

--------------------------------------------------------------------------------

function ceres_airstrike:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom.vpcf", context)
end

--------------------------------------------------------------------------------

function ceres_airstrike:Spawn()
	if IsServer() then
		self:SetLevel(1)
	end
end

--------------------------------------------------------------------------------

function ceres_airstrike:OnInventoryContentsChanged()
	if IsServer() then
		if self:GetCaster():HasScepter() then
			self:SetHidden(false)
		else
			self:SetHidden(true)
		end
	end
end

--------------------------------------------------------------------------------

function ceres_airstrike:OnSpellStart()
	local hCaster = self:GetCaster()
	local vOrigin = hCaster:GetAbsOrigin()
	local vPosition = self:GetCursorPosition()
	local vDirection = (vPosition - vOrigin):Normalized()
	local vBack = -vDirection

	local vSpawnPosition = vOrigin + vBack * 150

	local hDrone = CreateUnitByName("npc_dummy_unit", vOrigin, false, hCaster, hCaster, hCaster:GetTeamNumber())
	hDrone:SetOriginalModel("models/courier/courier_mech/courier_mech_flying.vmdl")
	hDrone:SetModel("models/courier/courier_mech/courier_mech_flying.vmdl")
	hDrone:SetDayTimeVisionRange(200)
	hDrone:SetNightTimeVisionRange(200)
	hDrone:FaceTowards(vPosition)
	hDrone:StartGesture(ACT_DOTA_RUN)
	EmitSoundOn("Ceres.AirstrikeSpawn", hDrone)

	hDrone:AddNewModifier(hParent, self, "modifier_kill", {duration = 4})
	Timers:CreateTimer(1.4, function() hDrone:AddNoDraw() end)
	hDrone:AddNewModifier(hCaster, self, "modifier_ceres_airstrike", {duration = -1, vDirection = vDirection, vOrigin = vOrigin})
end

--------------------------------------------------------------------------------

function ceres_airstrike:Explode(vPosition)
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("puddle_duration")
	local nDamage = self:GetSpecialValueFor("base_damage")
	local nAgilityToDamage = self:GetSpecialValueFor("agility_damage")
	local nRadius = self:GetSpecialValueFor("puddle_radius")

	EmitSoundOnLocationWithCaster(vPosition, "Ceres.AirstrikeBomb", hCaster)

	CreateModifierThinker(hCaster, self, "modifier_ceres_airstrike_thinker", {duration = flDuration}, vPosition, hCaster:GetTeamNumber(), false)

	local hDamageTable = {
		victim = nil,
		attacker = hCaster,
		damage = nDamage + (hCaster:GetAgility() * nAgilityToDamage / 100),
		damage_type = self:GetAbilityDamageType(),
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		ability = self
	}

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vPosition, nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
	end
end

--------------------------------------------------------------------------------

modifier_ceres_airstrike = class({})

function modifier_ceres_airstrike:IsHidden()			return true end
function modifier_ceres_airstrike:IsPurgable()			return false end
function modifier_ceres_airstrike:IsPermanent()			return false end
function modifier_ceres_airstrike:RemoveOnDeath()		return true end
function modifier_ceres_airstrike:IsPurgeException()	return false end

--------------------------------------------------------------------------------

function modifier_ceres_airstrike:OnCreated( kv )
	if IsServer() then
		self.nTicks = 0
		self.bSound = false
		self.vDirection = String2Vector(kv.vDirection)
		self.vOrigin = String2Vector(kv.vOrigin)

		local nDroneFX = ParticleManager:CreateParticle("particles/econ/courier/courier_mech_flying/courier_mech_flying_jets.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		self:AddParticle(nDroneFX, true, false, -1, false, false)

		if self:ApplyHorizontalMotionController() == false or self:ApplyVerticalMotionController() == false then
			self:Destroy()
			return
		end
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_airstrike:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()
		AddFOWViewer(self:GetCaster():GetTeamNumber(), hParent:GetAbsOrigin(), 200, 1, false)
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_airstrike:CheckState()
	local hState = {
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_OUT_OF_GAME] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true
	}

	return hState
end

--------------------------------------------------------------------------------

function modifier_ceres_airstrike:OnHorizontalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_airstrike:OnVerticalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_airstrike:UpdateHorizontalMotion(hParent, dt)
	if IsServer() then
		local hCaster = self:GetCaster()
		self.nTicks = self.nTicks + 1


		if self.nTicks >= 20 then
			if not self.bSound then
				self.bSound = true
				Timers:CreateTimer(0.1, function() StopSoundOn("Ceres.AirstrikeSpawn", hParent) end)
				EmitSoundOn("Ceres.AirstrikeAmbient", hParent)

				local nDroneFX2 = ParticleManager:CreateParticle("particles/econ/courier/courier_trail_ember/courier_trail_ember.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
				self:AddParticle(nDroneFX2, true, false, -1, false, false)

				local nDroneFX3 = ParticleManager:CreateParticle("particles/econ/items/batrider/batrider_ti8_immortal_mount/batrider_ti8_immortal_firefly_mount_trail_ember.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
				self:AddParticle(nDroneFX3, true, false, -1, false, false)
			end
			local nSpeed = math.min(500 + self.nTicks * 75, 2500)

			hParent:SetAbsOrigin(hParent:GetAbsOrigin() + nSpeed * self.vDirection * dt)

			if self.nTicks % 5 == 0 and self.nTicks ~= 20 then
				self:LaunchMissile(GetGroundPosition(hParent:GetAbsOrigin() + self.vDirection * 300, nil))
			end
		else
			hParent:SetAbsOrigin(hParent:GetAbsOrigin() + 400 * (-self.vDirection) * dt)
		end

		if (hParent:GetAbsOrigin() - self.vOrigin):Length2D() > 1500 then
			local nExplosionFX = ParticleManager:CreateParticle("particles/econ/items/alchemist/alchemist_smooth_criminal/alchemist_smooth_criminal_unstable_concoction_explosion.vpcf", PATTACH_WORLDORIGIN, nil)
			ParticleManager:SetParticleControl(nExplosionFX, 0, hParent:GetAbsOrigin())
			ParticleManager:ReleaseParticleIndex(nExplosionFX)
			hParent:InterruptMotionControllers(false)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_airstrike:UpdateVerticalMotion(hParent, dt)
	if IsServer() then
		if self.nTicks < 20 then
			hParent:SetAbsOrigin(hParent:GetAbsOrigin() + Vector(0,0, 14))
		end
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_airstrike:LaunchMissile(vPosition)
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()
	local hAbility = self:GetAbility()

	local nLaunchFX = ParticleManager:CreateParticle("particles/heroes/ceres/ceres_airstrike.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(nLaunchFX, 0, hParent:GetAbsOrigin())
	ParticleManager:SetParticleControl(nLaunchFX, 1, vPosition)
	ParticleManager:SetParticleControl(nLaunchFX, 5, Vector(250, 250 ,250))
	ParticleManager:ReleaseParticleIndex(nLaunchFX)

	EmitSoundOnLocationWithCaster(hParent:GetAbsOrigin(), "Ceres.AirstrikeLaunch", hCaster)

	Timers:CreateTimer(1.2, function() hAbility:Explode(vPosition) end)
end

---------------------------------------------------------------------------------------

modifier_ceres_airstrike_thinker = class({})

function modifier_ceres_airstrike_thinker:IsHidden()			return true end
function modifier_ceres_airstrike_thinker:IsPurgable()			return false end
function modifier_ceres_airstrike_thinker:IsPurgeException()	return false end
function modifier_ceres_airstrike_thinker:RemoveOnDeath()		return true end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_thinker:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()
		self.hCaster = self:GetCaster()
		self.hAbility = self:GetAbility()

		self.vPosition = hParent:GetAbsOrigin()
		self.flDebuffDuration = self.hAbility:GetSpecialValueFor("debuff_duration")
		self.nRadius = self.hAbility:GetSpecialValueFor("puddle_radius")
		self.flTotalDuration = self.hAbility:GetSpecialValueFor("puddle_duration")

		AddFOWViewer(self.hCaster:GetTeamNumber(), hParent:GetAbsOrigin(), self.nRadius, self.flTotalDuration, false)

		local nBurningTrailFx = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_spear_burning_trail.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
		ParticleManager:SetParticleControl(nBurningTrailFx, 0, self:GetParent():GetAbsOrigin())
		ParticleManager:SetParticleControl(nBurningTrailFx, 1, self:GetParent():GetAbsOrigin())
		ParticleManager:SetParticleControl(nBurningTrailFx, 2, Vector(5, 0, 0))
		ParticleManager:SetParticleControl(nBurningTrailFx, 3, Vector(self.nRadius, 0, 0))

		self:AddParticle(nBurningTrailFx, false, false, -1, false, false)

		self:OnIntervalThink()
		self:StartIntervalThink(0.5)

		EmitSoundOn("Ceres.AirstrikeFire", hParent)
	end
end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_thinker:OnDestroy()
	if IsServer() then
		StopSoundOn("Ceres.AirstrikeFire", self:GetParent())
	end
end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_thinker:OnIntervalThink()
	local hEnemies = FindUnitsInRadius(self.hCaster:GetTeamNumber(), self.vPosition, nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(self.hCaster, self.hAbility, "modifier_ceres_airstrike_debuff", {duration = self.flDebuffDuration})
	end
end

---------------------------------------------------------------------------------------

modifier_ceres_airstrike_debuff = class({})

function modifier_ceres_airstrike_debuff:IsPurgable()		return true end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_debuff:OnCreated(kv)
	local hCaster = self:GetCaster()
	local hAbility = self:GetAbility()

	self.nBaseDamage = hAbility:GetSpecialValueFor("puddle_base_damage")
	self.nPctDamage = hAbility:GetSpecialValueFor("puddle_dps")
	self.nSlow = -hAbility:GetSpecialValueFor("slow")

	if IsServer() then
		local nPctDamage = self:GetParent():GetMaxHealth() * self.nPctDamage / 100

		self.hDamageTable = {
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self.nBaseDamage + nPctDamage,
			damage_type = hAbility:GetAbilityDamageType(),
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
			ability = hAbility
		}

		self:StartIntervalThink(0.5)
	end
end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_debuff:OnIntervalThink()
	ApplyDamage(self.hDamageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, self:GetParent(), self.hDamageTable.damage, nil)
end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_debuff:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
	return funcs
end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_debuff:GetModifierMoveSpeedBonus_Percentage()
	return self.nSlow
end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_debuff:OnTooltip()
	return self.nPctDamage
end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_debuff:GetEffectName()
	return "particles/units/heroes/hero_jakiro/jakiro_liquid_fire_debuff.vpcf"
end

---------------------------------------------------------------------------------------

function modifier_ceres_airstrike_debuff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end