LinkLuaModifier("modifier_faceless_void_horde_time_walk", 			"heroes/hero_faceless_void/faceless_void_horde_time_walk", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_faceless_void_horde_time_walk_tracker", 	"heroes/hero_faceless_void/faceless_void_horde_time_walk", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_faceless_void_horde_backtrack_temp", 	"heroes/hero_faceless_void/faceless_void_horde_time_walk", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

faceless_void_horde_time_walk = class({})

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_faceless_void/faceless_void_time_walk_preimage.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_faceless_void/faceless_void_time_walk.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_faceless_void/faceless_void_backtrack.vpcf", context)
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk:GetAssociatedSecondaryAbilities()
	return "faceless_void_horde_time_walk_reverse"
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk:OnUpgrade()
	local hReverseTimeWalkAbility = self:GetCaster():FindAbilityByName("faceless_void_horde_time_walk_reverse")
	if hReverseTimeWalkAbility and not hReverseTimeWalkAbility:IsTrained() then
		hReverseTimeWalkAbility:SetLevel(1)
	end
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk:Spawn()
	if IsServer() then
		local hCaster = self:GetCaster()
		if hCaster:IsRealHero() then
			Timers:CreateTimer(0.3, function()
				hCaster:AddNewModifier(hCaster, self, "modifier_faceless_void_horde_time_walk_tracker", {duration = -1})
			end)
		end
	end
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk:GetBehavior()
	if self:GetCaster():HasScepter() then
		return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_ROOT_DISABLES
	else
		return self.BaseClass.GetBehavior(self)
	end
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_walk:OnSpellStart()
	local hCaster = self:GetCaster()
	local vOrigin = hCaster:GetAbsOrigin()
	local vPosition = hCaster:GetCursorPosition()
	local hModifier = hCaster:FindModifierByName("modifier_faceless_void_horde_time_walk_tracker")
	local iRange = self:GetSpecialValueFor("range") + hCaster:GetCastRangeBonus()

	if not hModifier then
		return 0
	end

	if (vPosition - vOrigin):Length2D() > iRange then	
		vPosition = vOrigin + (vPosition - vOrigin):Normalized() * iRange
	end

	hCaster:EmitSound("Hero_FacelessVoid.TimeWalk")
	
	hCaster:Heal(math.max(hModifier.flDamageTaken, 0), self)
	hModifier.flDamageTaken = 0
	hModifier.nLastUpdate = GameRules:GetDOTATime(true, true)

	hCaster:AddNewModifier(hCaster, self, "modifier_faceless_void_horde_time_walk", {duration = 2, vPositionX = vPosition.x, vPositionY = vPosition.y, vPositionZ = vPosition.z, bReverse = false})
end

--------------------------------------------------------------------------------


modifier_faceless_void_horde_time_walk_tracker = class({})

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk_tracker:IsPurgable()		return false end
function modifier_faceless_void_horde_time_walk_tracker:IsPurgeException()	return false end
function modifier_faceless_void_horde_time_walk_tracker:RemoveOnDeath()		return false end
function modifier_faceless_void_horde_time_walk_tracker:IsPermanent()		return true end
function modifier_faceless_void_horde_time_walk_tracker:IsHidden()			return true end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk_tracker:OnCreated(kv)
	if not IsServer() then return end
	self.flDamageTaken = 0
	self.nLastUpdate = GameRules:GetDOTATime(true, true)
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk_tracker:DeclareFunctions()
	return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk_tracker:OnTakeDamage(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.unit
		local flDamage = params.damage

		if hTarget ~= self:GetParent() or hAttacker == nil then
			return 0
		end

		local nDuration = self:GetAbility():GetLevelSpecialValueFor("backtrack_duration", 1)
		local nTimeID = GameRules:GetDOTATime(true, true)

		self.flDamageTaken = self.flDamageTaken + flDamage
		

		Timers:CreateTimer(nDuration, function()
			if nTimeID < self.nLastUpdate then return end
			self.flDamageTaken = math.max(self.flDamageTaken - flDamage, 0)
		end)

	end
end

--------------------------------------------------------------------------------

modifier_faceless_void_horde_time_walk = class({})

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:IsPurgable()		return false end
function modifier_faceless_void_horde_time_walk:IsPurgeException()	return false end
function modifier_faceless_void_horde_time_walk:RemoveOnDeath()		return true end
function modifier_faceless_void_horde_time_walk:IsHidden()			return true end
function modifier_faceless_void_horde_time_walk:GetAttributes()		return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()
		self.bReverse = kv.bReverse
		self.vOriginalPosition = hParent:GetAbsOrigin()
		self.vPosition = Vector(kv.vPositionX, kv.vPositionY, kv.vPositionZ)
		self.flDistanceToWalk = self.vPosition - self.vOriginalPosition
		self.vDirection = self.flDistanceToWalk:Normalized()
		self.flDistanceToWalk = self.flDistanceToWalk:Length2D()

		self.flSpeed = self:GetAbility():GetSpecialValueFor("speed")
		self.flTotalDistance = 0

		self.nImmunityDuration = self:GetAbility():GetSpecialValueFor("backtrack_time_walk_duration")
		self.iScepterRadius = self:GetAbility():GetSpecialValueFor("radius")

		local nTimeWalkFx = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_time_walk_preimage.vpcf", PATTACH_ABSORIGIN, hParent)
		ParticleManager:SetParticleControl(nTimeWalkFx, 0, self.vOriginalPosition)
		ParticleManager:SetParticleControl(nTimeWalkFx, 1, self.vOriginalPosition + self.vDirection * self.flDistanceToWalk)
		ParticleManager:SetParticleControlEnt(nTimeWalkFx, 2, hParent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", hParent:GetForwardVector(), true)
		ParticleManager:ReleaseParticleIndex(nTimeWalkFx)

		if self:ApplyHorizontalMotionController() == false then 
			self:Destroy()
			return
		end
	end
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()
		local bApplyModifiers = hParent:HasTalent("special_bonus_unique_faceless_void_time_lock_modifiers")
		hParent:RemoveHorizontalMotionController( self )


		if self.bReverse == 1 then return end

		if self.nImmunityDuration > 0 then
			hParent:AddNewModifier(hParent, self:GetAbility(), "modifier_faceless_void_horde_backtrack_temp", {duration = self.nImmunityDuration})
		end

		if hParent:HasScepter() then
			hParent:FindAbilityByName(self:GetAbility():GetAssociatedSecondaryAbilities()):SetActivated(true)
			hParent:AddNewModifier(hParent, hParent:FindAbilityByName("faceless_void_horde_time_walk_reverse"), "modifier_faceless_void_horde_time_walk_shardbuff", {duration = 1.5}).vOriginalPosition = self.vOriginalPosition
		end

		if hParent:HasScepter() then
			local hAttacker = hParent
			local hTimeLockModifier = hAttacker:FindModifierByName("modifier_faceless_void_horde_time_lock")
			if not hTimeLockModifier then return end
			local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hAttacker:GetAbsOrigin(), nil, self.iScepterRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
			for _, hEnemy in pairs(hEnemies) do
				if not hEnemy:IsInvulnerable() then
					hTimeLockModifier:TimeLock(hEnemy, bApplyModifiers)
				end
			end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:OnHorizontalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:DeclareFunctions()
	return {MODIFIER_PROPERTY_OVERRIDE_ANIMATION}
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true
	}
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:UpdateHorizontalMotion(hParent, dt)
	if IsServer() then
		hParent:SetAbsOrigin( hParent:GetAbsOrigin() + self.flSpeed * self.vDirection * dt )
		if (hParent:GetAbsOrigin() - self.vOriginalPosition):Length2D() >= self.flDistanceToWalk then
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:GetOverrideAnimation( params )
	return ACT_DOTA_CAST_ABILITY_1
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:GetEffectName()
	return "particles/units/heroes/hero_faceless_void/faceless_void_time_walk.vpcf"
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_walk:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end


modifier_faceless_void_horde_backtrack_temp = class({})

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_backtrack_temp:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_backtrack_temp:OnCreated(kv)
	if IsClient() then return end

	self.nDodgeChance = self:GetAbility():GetSpecialValueFor("dodge_chance_pct")
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_backtrack_temp:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
	}
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_backtrack_temp:GetModifierIncomingDamage_Percentage(event)
	if IsClient() then return end
	local hParent = self:GetParent()

	if RollPseudoRandomPercentage(self.nDodgeChance, DOTA_PSEUDO_RANDOM_FACELESS_VOID_BACKTRACK, hParent) then
		local nBacktrackFX = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_backtrack.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nBacktrackFX, 0, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
		ParticleManager:ReleaseParticleIndex(nBacktrackFX)

		return -100
	end

	return 0
end