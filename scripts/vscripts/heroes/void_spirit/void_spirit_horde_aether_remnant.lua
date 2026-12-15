void_spirit_horde_aether_remnant = class({})

--------------------------------------------------------------------------------

LinkLuaModifier("modifier_void_spirit_horde_aether_remnant_thinker", 		"heroes/void_spirit/void_spirit_horde_aether_remnant", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_void_spirit_horde_aether_remnant_pull", 			"heroes/void_spirit/void_spirit_horde_aether_remnant", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_void_spirit_horde_aether_remnant_unit_truesight", "heroes/void_spirit/void_spirit_horde_aether_remnant", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

function void_spirit_horde_aether_remnant:Precache( context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_void_spirit.vsndevts", context)
	PrecacheResource("particle", "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_run.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_watch.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_pull.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_void_spirit_aether_remnant.vpcf", context)
end

------------------------------------------------------------------------------------------

function void_spirit_horde_aether_remnant:OnUpgrade()
	if IsServer() then
		local hAetherRemnant = self:GetCaster():FindAbilityByName("void_spirit_aether_remnant")

		if hAetherRemnant then
			hAetherRemnant:SetLevel(self:GetLevel())
		end
	end
end

--------------------------------------------------------------------------------

function void_spirit_horde_aether_remnant:GetVectorTargetStartRadius()
	return self:GetSpecialValueFor("start_radius")
end

--------------------------------------------------------------------------------

function void_spirit_horde_aether_remnant:GetVectorTargetEndRadius()
	return self:GetSpecialValueFor("end_radius")
end


--------------------------------------------------------------------------------

function void_spirit_horde_aether_remnant:GetVectorTargetRange()
	return self:GetSpecialValueFor("remnant_watch_distance")
end

--------------------------------------------------------------------------------

function void_spirit_horde_aether_remnant:OnVectorCastStart(vStartPos, vDirection)
	local hCaster = self:GetCaster()
	local vOrigin = hCaster:GetAbsOrigin()
	local vEndPos = self:GetVector2Position()
	local vDir = vStartPos - vOrigin
	vDir.z = 0.0
	vDir = vDir:Normalized()

	--if vStartPos == vEndPos then
		vEndPos = vStartPos + self:GetVectorDirection() * self:GetVectorTargetRange()
	--end

	ProjectileManager:CreateLinearProjectile({
		EffectName = "particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_run.vpcf",
		Ability = self,
		Source = hCaster,
		vSpawnOrigin = vOrigin, 
		fStartRadius = self:GetSpecialValueFor("start_radius"),
		fEndRadius = self:GetSpecialValueFor("end_radius"),
		vVelocity = vDir * self:GetSpecialValueFor("projectile_speed"),
		fDistance = (vOrigin - vStartPos):Length2D(),
		ExtraData = {
			x = vEndPos.x,
			y = vEndPos.y
		}
	})

	hCaster:EmitSound("Hero_VoidSpirit.AetherRemnant.Cast")
	hCaster:EmitSound("Hero_VoidSpirit.AetherRemnant")
end

--------------------------------------------------------------------------------

function void_spirit_horde_aether_remnant:OnProjectileHit_ExtraData(hTarget, vLocation, ExtraData)
	if not vLocation or not self or self:IsNull() or ExtraData.isBowling then return end
	self:CreateRemnant(vLocation, ExtraData.x, ExtraData.y, self:GetSpecialValueFor("duration"), 100)
end

--------------------------------------------------------------------------------

function void_spirit_horde_aether_remnant:CreateRemnant(vStartPos, X, Y, nDuration, nStrength)
	local hCaster = self:GetCaster()

	CreateModifierThinker(
		hCaster,
		self,
		"modifier_void_spirit_horde_aether_remnant_thinker",
		{duration = nDuration, x = X, y = Y, strength = nStrength},
		GetGroundPosition(vStartPos, nil),
		hCaster:GetTeamNumber(),
		false
	)
end

--------------------------------------------------------------------------------

modifier_void_spirit_horde_aether_remnant_thinker = class({})

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_thinker:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_thinker:OnCreated(kv)
	if IsClient() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.nDelay = hAbility:GetSpecialValueFor("activation_delay")
	self.nPullDuration = hAbility:GetSpecialValueFor("pull_duration")
	self.nInterval = hAbility:GetSpecialValueFor("think_interval")
	self.nWatchRadius = hAbility:GetSpecialValueFor("remnant_watch_radius")
	self.nViewerRadius = hAbility:GetSpecialValueFor("watch_path_vision_radius")
	
	self.vStartPos = hParent:GetOrigin()
	self.vEndPos = GetGroundPosition(Vector(kv.x, kv.y, 0), hCaster)
	self.vDirection = (self.vEndPos - self.vStartPos):Normalized()
	self.tAffectedEnemies = {}

	self.tDamageTable = {
		attacker = hCaster,
		victim = nil,
		damage = hAbility:GetSpecialValueFor("impact_damage"),
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility,
	}

	if hCaster:HasTalent("special_bonus_unique_void_spirit_7") then
		self.hTruesight = CreateModifierThinker(hCaster, hAbility, "modifier_void_spirit_horde_aether_remnant_unit_truesight", {duration = self:GetDuration()}, self.vStartPos, hCaster:GetTeam(), false)
	end
	
	local nWatchFX = ParticleManager:CreateParticle("particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_watch.vpcf", PATTACH_CUSTOMORIGIN, hCaster)
	ParticleManager:SetParticleControl(nWatchFX, 0, self.vStartPos)
	ParticleManager:SetParticleControl(nWatchFX, 1, self.vEndPos)
	ParticleManager:SetParticleControlEnt(nWatchFX, 3, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlForward(nWatchFX, 0, self.vDirection)
	ParticleManager:SetParticleControlForward(nWatchFX, 2, self.vDirection)
	self:AddParticle(nWatchFX, false, false, -1, false, false)
	hParent:EmitSound("Hero_VoidSpirit.AetherRemnant.Spawn_lp")
	
	self:StartIntervalThink(self.nDelay)
end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_thinker:OnIntervalThink()
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	if not self.bActivated then
		self.bActivated = true
		local hCaster = self:GetCaster()

		self.nStartViewerID = AddFOWViewer(hCaster:GetTeam(), self.vStartPos + self.vDirection * 225, self.nViewerRadius, self:GetDuration(), false)
		self.nEndViewerID = AddFOWViewer(hCaster:GetTeam(), self.vStartPos + self.vDirection * 450, self.nViewerRadius, self:GetDuration(), false)
		self:StartIntervalThink(self.nInterval)
	end

	if not hAbility or hAbility:IsNull() then self:Destroy() return end

	local hEnemies = FindUnitsInLine(hParent:GetTeamNumber(), self.vStartPos, self.vEndPos, nil, self.nWatchRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE)

	if #hEnemies < 1 then return end
	local bLatched = false

	for _, hEnemy in pairs(hEnemies) do
		if not self.tAffectedEnemies[hEnemy:entindex()] and not hEnemy:HasModifier("modifier_void_spirit_horde_aether_remnant_pull") then
			self.tDamageTable.victim = hEnemy
			ApplyDamage(self.tDamageTable)

			bLatched = true
			hEnemy:EmitSound("Hero_VoidSpirit.AetherRemnant.Triggered")
			
			if hEnemy:IsAlive() then
				hEnemy:AddNewModifier(hCaster, hAbility, "modifier_void_spirit_horde_aether_remnant_pull", {duration = self.nPullDuration * (1 - hEnemy:GetStatusResistance()), x = self.vStartPos.x, y = self.vStartPos.y})
				hEnemy:EmitSound("Hero_VoidSpirit.AetherRemnant.Target")
			end
		end
	end

	if bLatched then
		self:StartIntervalThink(-1)
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_thinker:OnDestroy()
	if IsClient() then return end
	local hParent = self:GetParent()

	hParent:EmitSound("Hero_VoidSpirit.AetherRemnant.Destroy")
	hParent:StopSound("Hero_VoidSpirit.AetherRemnant.Spawn_lp")

	if self.hTruesight then self.hTruesight:Destroy() end
end

--------------------------------------------------------------------------------

modifier_void_spirit_horde_aether_remnant_pull = class({})

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_pull:OnCreated(kv)
	if IsClient() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()
	local nDistancePct = hAbility:GetSpecialValueFor("pull_destination") / 100
	self.bCommendRestricted = false;
	
	
	self.vDestination = GetGroundPosition(Vector(kv.x, kv.y, 0), hParent) 
	self.nDistance = (hParent:GetOrigin() - self.vDestination):Length2D() * nDistancePct
	self.nMoveSpeed = self.nDistance / self:GetDuration()
	self.vOrigin = hParent:GetOrigin()

	local vDirection = (self.vDestination - hParent:GetOrigin()):Normalized()
	local hThinker = CreateModifierThinker(hCaster, hAbility, "", {duration = self:GetDuration()}, self.vDestination, hParent:GetTeam(), false)
	hParent:InterruptMotionControllers(true)
	hParent:FaceTowards(hThinker:GetOrigin())
	hParent:MoveToNPC(hThinker)

	local nPullFX = ParticleManager:CreateParticle("particles/units/heroes/hero_void_spirit/aether_remnant/void_spirit_aether_remnant_pull.vpcf", PATTACH_CUSTOMORIGIN, hCaster)
	ParticleManager:SetParticleControl(nPullFX, 0, self.vDestination)
	ParticleManager:SetParticleControlEnt(nPullFX, 1, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlForward(nPullFX, 2, vDirection)
	ParticleManager:SetParticleControl(nPullFX, 3, self.vDestination)
	self:AddParticle(nPullFX, false, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_pull:OnDestroy()
	if IsClient() then return end
	local hParent = self:GetParent()

	hParent:StopSound("Hero_VoidSpirit.AetherRemnant.Target")

	hParent:Interrupt()
	GridNav:DestroyTreesAroundPoint(hParent:GetOrigin(), 200, true)
end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_pull:CheckState()
	return {
		[MODIFIER_STATE_FEARED] = true,
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
		[MODIFIER_STATE_INVISIBLE] = false,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_SILENCED] = true,
		[MODIFIER_STATE_COMMAND_RESTRICTED] = true
	}
end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_pull:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE}
end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_pull:GetModifierMoveSpeed_Absolute()
	return self.nMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_pull:GetStatusEffectName()
	return "particles/status_fx/status_effect_void_spirit_aether_remnant.vpcf"
end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_pull:StatusEffectPriority()
	return MODIFIER_PRIORITY_HIGH
end

--------------------------------------------------------------------------------

if modifier_void_spirit_horde_aether_remnant_unit_truesight == nil then modifier_void_spirit_horde_aether_remnant_unit_truesight = class({}) end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_unit_truesight:IsHidden()			return true end
function modifier_void_spirit_horde_aether_remnant_unit_truesight:IsPurgable()			return false end
function modifier_void_spirit_horde_aether_remnant_unit_truesight:IsAura()				return true end
function modifier_void_spirit_horde_aether_remnant_unit_truesight:GetAuraRadius()		return self.nRadius end
function modifier_void_spirit_horde_aether_remnant_unit_truesight:GetAuraSearchTeam()	return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_void_spirit_horde_aether_remnant_unit_truesight:GetAuraSearchType()	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_void_spirit_horde_aether_remnant_unit_truesight:GetModifierAura()		return "modifier_truesight" end

--------------------------------------------------------------------------------

function modifier_void_spirit_horde_aether_remnant_unit_truesight:OnCreated()
	local hAbility = self:GetAbility()

	self.nRadius = hAbility:GetSpecialValueFor("truesight_radius")
end