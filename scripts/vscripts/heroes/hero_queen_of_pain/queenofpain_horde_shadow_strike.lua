LinkLuaModifier("modifier_queenofpain_horde_shadow_strike", 		"heroes/hero_queen_of_pain/queenofpain_horde_shadow_strike", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_queenofpain_horde_shadow_strike_buff", 	"heroes/hero_queen_of_pain/queenofpain_horde_shadow_strike", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

queenofpain_horde_shadow_strike = class({})

--------------------------------------------------------------------------------

function queenofpain_horde_shadow_strike:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_queenofpain/queen_shadow_strike.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_queenofpain/queen_shadow_strike_debuff.vpcf", context )
end

--------------------------------------------------------------------------------

function queenofpain_horde_shadow_strike:GetAOERadius()
	return self:GetSpecialValueFor( "radius" )
end

--------------------------------------------------------------------------------

function queenofpain_horde_shadow_strike:GetIntrinsicModifierName()
	return "modifier_queenofpain_horde_shadow_strike_buff"
end

--------------------------------------------------------------------------------

function queenofpain_horde_shadow_strike:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()

	local hDaggerProjectile = {
		Target = hTarget,
		Source = hCaster,
		Ability = self,	
		EffectName = "particles/units/heroes/hero_queenofpain/queen_shadow_strike.vpcf",
		iMoveSpeed = self:GetSpecialValueFor( "projectile_speed" ),
		bReplaceExisting = false,
		bProvidesVision = false,
	}

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), hTarget, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )

	for _, hEnemy in pairs(hEnemies) do
		hDaggerProjectile.Target = hEnemy
		ProjectileManager:CreateTrackingProjectile(hDaggerProjectile)
	end
	
	EmitSoundOn( "Hero_QueenOfPain.ShadowStrike", hCaster )
end
--------------------------------------------------------------------------------

function queenofpain_horde_shadow_strike:OnProjectileHit_ExtraData(hTarget, vLocation, hExtra)
	if not hTarget then return end

	if ParseBool(hExtra.bIsScream) then
		local hCaster = self:GetCaster()
		local hScreamAbility = hCaster:FindAbilityByName("queenofpain_scream_of_pain")

		if not hScreamAbility then
			local hHeroes = HeroList:GetAllHeroes()
			for _, hAlly in pairs(hHeroes) do
				if hAlly:GetName() == "npc_dota_hero_queenofpain" then
					hScreamAbility = hAlly:FindAbilityByName("queenofpain_scream_of_pain")
					break
				end
			end
		end

		if not hScreamAbility then return end

		ApplyDamage({
			attacker = hCaster,
			victim = hTarget,
			damage = hScreamAbility:GetSpecialValueFor("damage") * self:GetSpecialValueFor("scream_multiplier") / 100, 
			damage_type = hScreamAbility:GetAbilityDamageType(),
			ability = hScreamAbility
		})
		
	elseif not hTarget:TriggerSpellAbsorb(self) then
		hTarget:AddNewModifier(self:GetCaster(), self, "modifier_queenofpain_horde_shadow_strike", {duration = self:GetSpecialValueFor("duration")})
	end
end

--------------------------------------------------------------------------------

modifier_queenofpain_horde_shadow_strike = class({})

--------------------------------------------------------------------------------

function modifier_queenofpain_horde_shadow_strike:OnCreated( kv )
	local hParent = self:GetParent()
	local hAbility = self:GetAbility() 

	self.nMoveSlow = hAbility:GetSpecialValueFor( "movement_slow" )
	self.nDuration = hAbility:GetSpecialValueFor("duration")

	if not IsServer() then return end
	self.hDamageTable = {
		victim = hParent,
		attacker = self:GetCaster(),
		damage = hAbility:GetSpecialValueFor("strike_damage"),
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	ApplyDamage( self.hDamageTable )

	self.hDamageTable.damage = hAbility:GetSpecialValueFor( "duration_damage" )

	self:StartIntervalThink(hAbility:GetSpecialValueFor("damage_interval"))

	local nStrikeFX = ParticleManager:CreateParticle( "particles/units/heroes/hero_queenofpain/queen_shadow_strike_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent )
	ParticleManager:SetParticleControlEnt(nStrikeFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	self:AddParticle(nStrikeFX, false, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_queenofpain_horde_shadow_strike:OnRefresh(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility() 

	self.nMoveSlow = hAbility:GetSpecialValueFor( "movement_slow" )
	self.nDuration = hAbility:GetSpecialValueFor("duration")

	if not IsServer() then return end
	self.hDamageTable = {
		victim = hParent,
		attacker = self:GetCaster(),
		damage = hAbility:GetSpecialValueFor("strike_damage"),
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	ApplyDamage( self.hDamageTable )

	self.hDamageTable.damage = hAbility:GetSpecialValueFor( "duration_damage" )

	self:StartIntervalThink(hAbility:GetSpecialValueFor("damage_interval"))

	self:ScreamOfPain()
end

function modifier_queenofpain_horde_shadow_strike:OnDestroy()
	if not IsServer() then return end
	self:ScreamOfPain()
end

--------------------------------------------------------------------------------

function modifier_queenofpain_horde_shadow_strike:OnIntervalThink()
	ApplyDamage(self.hDamageTable)
end

--------------------------------------------------------------------------------

function modifier_queenofpain_horde_shadow_strike:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_queenofpain_horde_shadow_strike:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSlow * (self:GetRemainingTime() / self.nDuration)
end

--------------------------------------------------------------------------------

function modifier_queenofpain_horde_shadow_strike:ScreamOfPain()
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()
	local hScreamAbility = hCaster:FindAbilityByName("queenofpain_scream_of_pain")

	if not hCaster:HasScepter() or not hParent:IsAlive() or not hScreamAbility or not hScreamAbility:IsTrained() then return end

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hParent:GetAbsOrigin(), nil, hScreamAbility:GetSpecialValueFor("area_of_effect"), DOTA_UNIT_TARGET_TEAM_ENEMY , DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

	local hScreamProjectile = {
		Target = nil,
		iMoveSpeed = hScreamAbility:GetSpecialValueFor("projectile_speed"),
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
		EffectName = "particles/units/heroes/hero_queenofpain/queen_scream_of_pain.vpcf",
		Ability = self:GetAbility(),
		Source = hParent,
		bProvidesVision = false,
		ExtraData = {bIsScream = true}
	}

	for _, hEnemy in pairs(hEnemies) do
		hScreamProjectile.Target = hEnemy
		ProjectileManager:CreateTrackingProjectile(hScreamProjectile)
	end

	EmitSoundOn("Hero_QueenOfPain.ScreamOfPain", hParent)
end

--------------------------------------------------------------------------------

modifier_queenofpain_horde_shadow_strike_buff = class({})

--------------------------------------------------------------------------------

function modifier_queenofpain_horde_shadow_strike_buff:IsPurgable() 	return false end
function modifier_queenofpain_horde_shadow_strike_buff:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_queenofpain_horde_shadow_strike_buff:DeclareFunctions()
	return {MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT}
end

--------------------------------------------------------------------------------

function modifier_queenofpain_horde_shadow_strike_buff:GetModifierAttackSpeedBonus_Constant(event)
	if IsClient() then return end
	if self:GetParent():GetAttackTarget() and self:GetParent():GetAttackTarget():HasModifier("modifier_queenofpain_horde_shadow_strike") then
		return self:GetAbility():GetSpecialValueFor("attack_speed")
	end
end