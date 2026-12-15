skywrath_mage_horde_arcane_bolt = class({})

--------------------------------------------------------------------------------

function skywrath_mage_horde_arcane_bolt:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_arcane_bolt.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_skywrath_mage.vsndevts", context)
	PrecacheResource("particle", "particles/econ/items/skywrath_mage/skywrath_ti9_immortal_back/skywrath_mage_ti9_arcane_bolt.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/skywrath_mage/skywrath_ti9_immortal_back/skywrath_mage_ti9_arcane_bolt_golden.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/skywrath_mage/skywrath_ti9_immortal_back/skywrath_mage_ti9_arcane_bolt_crimson.vpcf", context)
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_arcane_bolt:Spawn()
	if IsServer() then
		self:InitCustomTexture()

		self.pCast = "particles/units/heroes/hero_skywrath_mage/skywrath_mage_arcane_bolt.vpcf"
	end
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_arcane_bolt:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_arcane_bolt:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pCast = sIconToEffectPath[CustomEffects.texture][1]
	end
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_arcane_bolt:GetAOERadius()
	if self:GetCaster():HasScepter() then
		return self:GetSpecialValueFor("aoe_radius")
	end
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_arcane_bolt:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local bolt_speed = self:GetSpecialValueFor("bolt_speed")
	local bolt_vision = self:GetSpecialValueFor("bolt_vision")
	local search_radius = self:GetSpecialValueFor("extra_bolt_search_radius")

	local boltProjectile = {
		EffectName = self.pCast,
		Ability = self,
		Source = caster,
		bProvidesVision = true,
		iVisionRadius = bolt_vision,
		iVisionTeamNumber = caster:GetTeamNumber(),
		Target = target,
		iMoveSpeed = bolt_speed,
		bDodgeable = false,
		bReplaceExisting = false,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
		bVisibleToEnemies = true
	}

	ProjectileManager:CreateTrackingProjectile(boltProjectile)
	EmitSoundOn("Hero_SkywrathMage.ArcaneBolt.Cast", caster)

	local nExtras = 0

	if caster:HasShard() then
		nExtras = nExtras + 1
	end

	if caster:HasTalent("special_bonus_unique_skywrath_2") then
		nExtras = nExtras + 1
	end


	if nExtras > 0 then
		local enemies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), caster, search_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_ANY_ORDER, false)
		for _, enemy in pairs(enemies) do
			if enemy ~= target then
				boltProjectile.Target = enemy
				ProjectileManager:CreateTrackingProjectile(boltProjectile)
				nExtras = nExtras - 1

				if nExtras == 0 then
					break
				end
			end
		end
	end

	if caster:GetName() == "npc_dota_hero_skywrath_mage" and RollPseudoRandomPercentage(25, 0, self) then
		EmitSoundOnEntityForPlayer("HordeSkywrathMage.ArcaneBoltCast", caster, caster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_arcane_bolt:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end
	
	local caster = self:GetCaster()
	local damage = self:GetSpecialValueFor("bolt_damage")
	local int_multiplier = self:GetSpecialValueFor("int_multiplier")
	local bolt_vision = self:GetSpecialValueFor("bolt_vision")
	local vision_duration = self:GetSpecialValueFor("vision_duration")
	local aoe_radius = self:GetSpecialValueFor("aoe_radius")
	local aoe_damage = self:GetSpecialValueFor("aoe_damage")
	local intellect = caster.GetIntellect and caster:GetIntellect(true) or 0
	local damageTable

	if hTarget:TriggerSpellAbsorb(self) then return nil	end

	damage = damage + (int_multiplier * intellect)
	damageTable = {
		victim = hTarget,
		attacker = caster,
		damage = damage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}
	ApplyDamage(damageTable)

	AddFOWViewer(caster:GetTeamNumber(), vLocation, bolt_vision, vision_duration, false)
	
	EmitSoundOn("Hero_SkywrathMage.ArcaneBolt.Impact", hTarget)
	StopSoundOn("Hero_SkywrathMage.ArcaneBolt.Cast", caster)

	damageTable.damage = damage * aoe_damage / 100

	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, aoe_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, enemy in pairs(enemies) do
		if enemy ~= hTarget then
			damageTable.victim = enemy
			ApplyDamage(damageTable)
		end
	end
end