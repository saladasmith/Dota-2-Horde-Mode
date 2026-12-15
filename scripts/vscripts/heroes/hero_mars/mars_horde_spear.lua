-------------------------------------------------------------------------------------------------------------------------
----------------------**   This version is inspired by Elfansoer's mars_spear_of_mars_lua   **---------------------------
-- https://github.com/Elfansoer/dota-2-lua-abilities/tree/master/scripts/vscripts/lua_abilities/mars_spear_of_mars_lua --
-------------------------------------------------------------------------------------------------------------------------

LinkLuaModifier("modifier_mars_horde_spear_impale",							"heroes/hero_mars/mars_horde_spear", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_special_mars_horde_spear_burning_trail_burn",		"heroes/hero_mars/mars_horde_spear", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_special_mars_horde_spear_burning_trail_thinker",	"heroes/hero_mars/mars_horde_spear", LUA_MODIFIER_MOTION_NONE)

-------------------------------------------------------------------------------------------------------------------------
mars_horde_spear = class({})

function mars_horde_spear:Precache( context )
	PrecacheResource("particle", "particles/status_fx/status_effect_mars_spear.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear_impact.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear_impact_debuff.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_jakiro/jakiro_liquid_fire_debuff.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_spear_burning_trail.vpcf", context)	
	PrecacheResource("particle", "particles/econ/items/mars/mars_ti9_immortal/mars_ti9_immortal_spear.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/mars/mars_ti9_immortal/mars_ti9_immortal_spear_impact.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/mars/mars_ti9_immortal/mars_ti9_immortal_crimson_spear.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/mars/mars_ti9_immortal/mars_ti9_immortal_crimson_spear_impact.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function mars_horde_spear:Spawn()
	if IsServer() then
		self:InitCustomTexture()
		self.Spear_Projectiles = {}
		self.pSpear = "particles/units/heroes/hero_mars/mars_spear.vpcf"
		self.pImpact = "particles/units/heroes/hero_mars/mars_spear_impact.vpcf"
	end
end

-------------------------------------------------------------------------------------------------------------------------

function mars_horde_spear:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function mars_horde_spear:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pSpear = sIconToEffectPath[CustomEffects.texture][1]
		self.pImpact = sIconToEffectPath[CustomEffects.texture][2]
	end
end

-------------------------------------------------------------------------------------------------------------------------

function mars_horde_spear:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local vDirection = vPosition - hCaster:GetAbsOrigin()

	vDirection.z = 0
	vDirection = vDirection:Normalized()

	local flSpeed = self:GetSpecialValueFor("spear_speed")
	local flWidth = self:GetSpecialValueFor("spear_width")
	local iVisionRadius = self:GetSpecialValueFor("spear_vision")
	local flDistance = self:GetSpecialValueFor("spear_range") + hCaster:GetCastRangeBonus()

	local pAttachment = "attach_hitloc"
	if hCaster:ScriptLookupAttachment("attach_weapon") ~= 0 then 
		pAttachment = "attach_weapon"
	end

	local vSpawnOrigin = hCaster:GetAttachmentOrigin(hCaster:ScriptLookupAttachment(pAttachment))

	

	local SpearProjectile = {
		Ability				= self,
		EffectName			= self.pSpear,
		vSpawnOrigin		= vSpawnOrigin,
		fDistance			= flDistance,
		fStartRadius		= flWidth,
		fEndRadius			= flWidth,
		Source				= hCaster,
		bHasFrontalCone		= true,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_NONE,
		iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime 		= GameRules:GetGameTime() + (flDistance / flSpeed) + 2,
		bDeleteOnHit		= false,
		vVelocity			= vDirection * flSpeed,
		bProvidesVision		= true,
		iVisionRadius 		= iVisionRadius,
		iVisionTeamNumber 	= hCaster:GetTeamNumber(),
	}
	
	self.Spear_Projectiles[ProjectileManager:CreateLinearProjectile(SpearProjectile)] = {}

	EmitSoundOn("Hero_Mars.Spear.Cast", hCaster)
	EmitSoundOn("Hero_Mars.Spear", hCaster)

	if hCaster:GetName() == "npc_dota_hero_mars" and RollPseudoRandomPercentage(50, 0, self) then
		EmitSoundOnEntityForPlayer("HordeMars.SpearCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

-------------------------------------------------------------------------------------------------------------------------

function mars_horde_spear:OnProjectileThinkHandle(iProjectileHandle)
	local hCaster = self:GetCaster()
	local vLocation = ProjectileManager:GetLinearProjectileLocation(iProjectileHandle)

	if hCaster:HasShard() then
		CreateModifierThinker(hCaster, self, "modifier_special_mars_horde_spear_burning_trail_thinker", {duration = self:GetSpecialValueFor("shard_trail_duration")}, vLocation, hCaster:GetTeamNumber(), false)
	end

	-- Credits to Elfansoer/Wiki for these
	local iTreeRadius = 128
	local iWallRadius = 50
	local iBuildingRadius = 30
	-- local iBlockerRadius = 70 -- Unused

	local hThinkers = Entities:FindAllByClassnameWithin( "npc_dota_thinker", vLocation, iWallRadius )
	for _, hThinker in pairs(hThinkers) do
		if hThinker:IsPhantomBlocker() then
			self:Impale(iProjectileHandle)
			return
		end
	end

	if GridNav:IsNearbyTree(vLocation, iTreeRadius, false) then
		self:Impale(iProjectileHandle)
		return
	end

	local vGroundPosition = GetGroundPosition(vLocation, nil)
	local vSearchLocation = GetGroundPosition(vGroundPosition + ProjectileManager:GetLinearProjectileVelocity(iProjectileHandle) / self:GetSpecialValueFor("spear_speed") * iWallRadius, nil)
	if vSearchLocation.z - vGroundPosition.z > 10 and (not GridNav:IsTraversable(vSearchLocation)) then
		self:Impale(iProjectileHandle)
		return
	end

	local hBuildings = FindUnitsInRadius(hCaster:GetTeamNumber(), vLocation, nil, iBuildingRadius, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false)
	if #hBuildings > 0 then
		self:Impale(iProjectileHandle)
		return
	end
end

-------------------------------------------------------------------------------------------------------------------------

function mars_horde_spear:OnProjectileHitHandle(hTarget, vLocation, iProjectileHandle)
	if hTarget then
		local hCaster = self:GetCaster()

		local damageTable = {
			victim = hTarget,
			attacker = self:GetCaster(),
			damage = self:GetSpecialValueFor("damage"),
			damage_type = self:GetAbilityDamageType(),
			ability = self
		}
		
		if hCaster:HasTalent("special_bonus_unique_mars_spear_bonus_damage") then
			damageTable.damage = damageTable.damage + hCaster:GetTalentValue("special_bonus_unique_mars_spear_bonus_damage")
		end

		if hCaster:HasShard() then
			damageTable.damage = damageTable.damage / 2
			hCaster:PerformAttack(hTarget, false, true, true, true, false, false, true)
		end

		ApplyDamage(damageTable)
		
		EmitSoundOn("Hero_Mars.Spear.Target", hTarget)
		hTarget:AddNewModifier(self:GetCaster(), self, "modifier_mars_horde_spear_impale", {duration = -1, ProjectileID = iProjectileHandle})
		table.insert(self.Spear_Projectiles[iProjectileHandle], hTarget:entindex())
	else
		self:ClearID(iProjectileHandle)
	end
end

-------------------------------------------------------------------------------------------------------------------------

function mars_horde_spear:Impale(iProjectileHandle, bArena)
	local hUnitIndexes = self.Spear_Projectiles[iProjectileHandle]
	if not hUnitIndexes or #hUnitIndexes == 0 then
		return 0
	end

	ProjectileManager:DestroyLinearProjectile(iProjectileHandle)

	local hCaster = self:GetCaster()
	local iOffset = 40
	local flDuration = self:GetSpecialValueFor("stun_duration")
	local iVisionRadius = self:GetSpecialValueFor("spear_vision")

	if bArena then
		iOffset = 200
	end

	local vLocation = ProjectileManager:GetLinearProjectileLocation(iProjectileHandle)
	local vDirection = ProjectileManager:GetLinearProjectileVelocity(iProjectileHandle) / self:GetSpecialValueFor("spear_speed")
	vLocation = GetGroundPosition(vLocation, nil) + vDirection * iOffset


	if hCaster:HasTalent("special_bonus_unique_mars_spear_stun_duration") then
		flDuration = flDuration + hCaster:GetTalentValue("special_bonus_unique_mars_spear_stun_duration")
	end

	AddFOWViewer(hCaster:GetTeamNumber(), vLocation, iVisionRadius, flDuration, false)

	local nImpaledFx = ParticleManager:CreateParticle(self.pImpact, PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(nImpaledFx, 0, vLocation)
	ParticleManager:SetParticleControl(nImpaledFx, 1, vDirection * 1000)
	ParticleManager:SetParticleControl(nImpaledFx, 2, Vector(flDuration, 0, 0))
	ParticleManager:SetParticleControlForward(nImpaledFx, 0, vDirection)
	ParticleManager:ReleaseParticleIndex(nImpaledFx)

	EmitSoundOnLocationWithCaster(vLocation, "Hero_Mars.Spear.Root", hCaster)
	
	for _, nUnitIndex in pairs(hUnitIndexes) do
		hUnit = EntIndexToHScript(nUnitIndex)

		if hUnit then
			local hModifier = hUnit:FindModifierByName("modifier_mars_horde_spear_impale")

			if hModifier then
				hModifier:Destroy()
			end

			hUnit:SetOrigin(vLocation + RandomVector(25))
			hUnit:AddNewModifier(hCaster, self, "modifier_mars_spear_stun", {duration = flDuration * (1 - hUnit:GetStatusResistance())})
		end
	end

	self:ClearID(iProjectileHandle)
end

function mars_horde_spear:ClearID(iProjectileHandle)
	if self.Spear_Projectiles[iProjectileHandle] then
		for i=0, #self.Spear_Projectiles[iProjectileHandle] do
			self.Spear_Projectiles[iProjectileHandle][i] = nil
		end
	end
	self.Spear_Projectiles[iProjectileHandle] = nil
end


---------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------
modifier_mars_horde_spear_impale = class({})

function modifier_mars_horde_spear_impale:IsHidden()			return true end
function modifier_mars_horde_spear_impale:IsPurgable()			return false end
function modifier_mars_horde_spear_impale:IsPurgeException()	return false end
function modifier_mars_horde_spear_impale:RemoveOnDeath()		return true end
function modifier_mars_horde_spear_impale:IsStunDebuff() 		return true end

---------------------------------------------------------------------------------------

function modifier_mars_horde_spear_impale:OnCreated(kv)
	if IsServer() then
		self.ProjectileID = kv.ProjectileID
		if self:ApplyHorizontalMotionController() == false then
			self:Destroy()
		end
	end
end

---------------------------------------------------------------------------------------

function modifier_mars_horde_spear_impale:UpdateHorizontalMotion( me, dt )
	if not ProjectileManager:IsValidProjectile(self.ProjectileID) then
		self:Destroy()
		return 0
	end
	local vLocation = ProjectileManager:GetLinearProjectileLocation(self.ProjectileID)
	local vDirection = ProjectileManager:GetLinearProjectileVelocity(self.ProjectileID) / self:GetAbility():GetSpecialValueFor("spear_speed")

	self:GetParent():SetOrigin(vLocation + vDirection * 180)
end

---------------------------------------------------------------------------------------

function modifier_mars_horde_spear_impale:OnRemoved()
	if IsServer() then
		self:GetParent():InterruptMotionControllers(false)
	end
end

---------------------------------------------------------------------------------------

function modifier_mars_horde_spear_impale:OnHorizontalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

---------------------------------------------------------------------------------------

function modifier_mars_horde_spear_impale:CheckState()
	local state = {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_CANNOT_BE_MOTION_CONTROLLED] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
	}

	return state
end

---------------------------------------------------------------------------------------

function modifier_mars_horde_spear_impale:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}

	return funcs
end

---------------------------------------------------------------------------------------

function modifier_mars_horde_spear_impale:OnTakeDamage(params)
	if IsServer() then
		local hUnit = params.unit
		local hAbility = params.inflictor
		
		if hUnit and hUnit == self:GetParent() and hAbility and hAbility:GetAbilityName() == "mars_arena_of_blood" then
			self:GetAbility():Impale(self.ProjectileID, true)
		end
	end
end

---------------------------------------------------------------------------------------

function modifier_mars_horde_spear_impale:GetOverrideAnimation(params)
	return ACT_DOTA_FLAIL
end



---------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------
modifier_special_mars_horde_spear_burning_trail_thinker = class({})

function modifier_special_mars_horde_spear_burning_trail_thinker:IsHidden()				return true end
function modifier_special_mars_horde_spear_burning_trail_thinker:IsPurgable()			return false end
function modifier_special_mars_horde_spear_burning_trail_thinker:IsPurgeException()		return false end
function modifier_special_mars_horde_spear_burning_trail_thinker:RemoveOnDeath()		return true end

function modifier_special_mars_horde_spear_burning_trail_thinker:OnCreated(kv)
	if IsServer() then
		self.hAbility = self:GetAbility()
		self.hCaster = self:GetCaster()
		self.vPosition = self:GetParent():GetAbsOrigin()
		self.flTrailDuration = self.hAbility:GetSpecialValueFor("shard_trail_duration")
		self.flInterval = self.hAbility:GetSpecialValueFor("shard_trail_interval")
		self.iRadius = self.hAbility:GetSpecialValueFor("spear_width")
		self.flBurnDuration = self.hAbility:GetSpecialValueFor("shard_burn_duration")

		self:StartIntervalThink(self.flInterval)

		local nBurningTrailFx = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_spear_burning_trail.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
		ParticleManager:SetParticleControl(nBurningTrailFx, 0, self:GetParent():GetAbsOrigin())
		ParticleManager:SetParticleControl(nBurningTrailFx, 1, self:GetParent():GetAbsOrigin())
		ParticleManager:SetParticleControl(nBurningTrailFx, 2, Vector(self.flTrailDuration, 0, 0))
		ParticleManager:SetParticleControl(nBurningTrailFx, 3, Vector(self.iRadius, 0, 0))

		self:AddParticle(nBurningTrailFx, false, false, -1, false, false)
	end
end

function modifier_special_mars_horde_spear_burning_trail_thinker:OnIntervalThink()
	local hEnemies = FindUnitsInRadius(self.hCaster:GetTeamNumber(), self.vPosition, nil, self.iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(self.hCaster, self.hAbility, "modifier_special_mars_horde_spear_burning_trail_burn", {duration = self.flBurnDuration * (1 - hEnemy:GetStatusResistance())})
	end
end


---------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------
modifier_special_mars_horde_spear_burning_trail_burn = class({})

function modifier_special_mars_horde_spear_burning_trail_burn:IsPurgable()			return true end
-------------------------------------------------------------------------------------------------------------------------

function modifier_special_mars_horde_spear_burning_trail_burn:OnCreated(kv)
	local hCaster = self:GetCaster()
	local flInterval = self:GetAbility():GetSpecialValueFor("shard_trail_interval")
	self.flDamage = self:GetAbility():GetSpecialValueFor("shard_trail_damage")
	self.flSlow = -self:GetAbility():GetSpecialValueFor("shard_trail_slow")

	if IsServer() then
		self.damageTable = {
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self.flDamage * flInterval,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self:GetAbility()
		}
		
		self:StartIntervalThink(flInterval)
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_special_mars_horde_spear_burning_trail_burn:OnIntervalThink()
	ApplyDamage(self.damageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, self:GetParent(), self.damageTable.damage, nil)
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_special_mars_horde_spear_burning_trail_burn:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
	return funcs
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_special_mars_horde_spear_burning_trail_burn:GetModifierMoveSpeedBonus_Percentage()
	return self.flSlow
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_special_mars_horde_spear_burning_trail_burn:OnTooltip()
	return self.flDamage
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_special_mars_horde_spear_burning_trail_burn:GetEffectName()
	return "particles/units/heroes/hero_jakiro/jakiro_liquid_fire_debuff.vpcf"
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_special_mars_horde_spear_burning_trail_burn:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end