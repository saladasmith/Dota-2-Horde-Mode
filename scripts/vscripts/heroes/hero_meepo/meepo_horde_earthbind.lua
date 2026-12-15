LinkLuaModifier("modifier_meepo_horde_earthbind", 	"heroes/hero_meepo/meepo_horde_earthbind", LUA_MODIFIER_MOTION_NONE)
-----------------------------------------------------------------------------------------------------

meepo_horde_earthbind = class({})
-----------------------------------------------------------------------------------------------------

function meepo_horde_earthbind:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_meepo/meepo_earthbind.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_meepo/meepo_earthbind_projectile_fx.vpcf", context)
end

-----------------------------------------------------------------------------------------------------

function meepo_horde_earthbind:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

-----------------------------------------------------------------------------------------------------

function meepo_horde_earthbind:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local flSpeed = self:GetSpecialValueFor("speed")
	local vVector = vPosition - hCaster:GetAbsOrigin()
	vVector.z = 0

	local vVelocity = vVector:Normalized() * flSpeed

	local hEarthbindProjectile = {
		Ability				= self,
		EffectName			= "",
		vSpawnOrigin		= hCaster:GetAbsOrigin(),
		fDistance			= vVector:Length2D(),
		Source				= hCaster,
		bHasFrontalCone		= false,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_NONE,
		fExpireTime 		= GameRules:GetGameTime() + 10.0,
		bDeleteOnHit		= true,
		vVelocity			= vVelocity,
		bProvidesVision		= true,
		iVisionRadius 		= 300,
		iVisionTeamNumber 	= hCaster:GetTeamNumber(),
	}

	ProjectileManager:CreateLinearProjectile(hEarthbindProjectile)
	EmitSoundOn("Hero_Meepo.Earthbind.Cast", hCaster)

	self.nEarthbindFX = ParticleManager:CreateParticle("particles/units/heroes/hero_meepo/meepo_earthbind_projectile_fx.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(self.nEarthbindFX, 0, hCaster:GetAbsOrigin());
	ParticleManager:SetParticleControl(self.nEarthbindFX, 1, vPosition);
	ParticleManager:SetParticleControl(self.nEarthbindFX, 2, Vector(flSpeed, 0, 0));


	if hCaster:GetName() == "npc_dota_hero_meepo" and RollPseudoRandomPercentage(75, 0, self) then
		EmitSoundOnEntityForPlayer("HordeMeepo.EarthbindCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

-----------------------------------------------------------------------------------------------------

function meepo_horde_earthbind:OnProjectileHit(hTarget, vLocation)
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")
	local iRadius = self:GetSpecialValueFor("radius")

	if not hTarget then
		ParticleManager:DestroyParticle(self.nEarthbindFX, false)

		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vLocation, nil, iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			if hEnemy and not hEnemy:IsNull() and IsValidEntity(hEnemy) and hEnemy:IsAlive() then
				hEnemy:AddNewModifier(hCaster, self, "modifier_meepo_horde_earthbind", {duration = flDuration})
				EmitSoundOn("Hero_Meepo.Earthbind.Target", hEnemy)
			end
		end
	end
end

-----------------------------------------------------------------------------------------------------

modifier_meepo_horde_earthbind = class({})

function modifier_meepo_horde_earthbind:IsPurgable() 		return true end
function modifier_meepo_horde_earthbind:RemoveOnDeath()		return true end
function modifier_meepo_horde_earthbind:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------

function modifier_meepo_horde_earthbind:OnCreated(kv)
	self.nPoofDamageIncrease = self:GetAbility():GetSpecialValueFor("poof_dmg_increase_pct")
	
	if IsServer() then
		self.hDamageTable = {
			victim = self:GetParent(),
			attacker = nil,
			damage = 0,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self:GetAbility()
		}
	end
end

-----------------------------------------------------------------------------------------------------

function modifier_meepo_horde_earthbind:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
	return funcs
end

-----------------------------------------------------------------------------------------------------

function modifier_meepo_horde_earthbind:CheckState()
	return {
		[MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_INVISIBLE] = false
	}
end

-----------------------------------------------------------------------------------------------------

function modifier_meepo_horde_earthbind:OnTakeDamage(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.unit
		local hAbility = params.inflictor
		local flDamage = params.original_damage

		if not hTarget or hTarget ~= self:GetParent() or not hAbility or hAbility:GetName() ~= "meepo_poof" then 
			return 0
		end

		self.hDamageTable.damage = flDamage * self.nPoofDamageIncrease / 100
		self.hDamageTable.attacker = hAttacker

		ApplyDamage(self.hDamageTable)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hTarget, self.hDamageTable.damage, nil)
	end
end

-----------------------------------------------------------------------------------------------------

function modifier_meepo_horde_earthbind:OnTooltip()
	return self.nPoofDamageIncrease
end

-----------------------------------------------------------------------------------------------------

function modifier_meepo_horde_earthbind:GetEffectName()
	return "particles/units/heroes/hero_meepo/meepo_earthbind.vpcf"
end

-----------------------------------------------------------------------------------------------------

function modifier_meepo_horde_earthbind:GetEffectAttachType()
	return PATTACH_ABSORIGIN
end