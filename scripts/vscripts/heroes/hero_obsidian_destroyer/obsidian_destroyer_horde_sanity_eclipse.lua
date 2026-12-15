LinkLuaModifier("modifier_obsidian_destroyer_mind_fatigue", "heroes/hero_obsidian_destroyer/obsidian_destroyer_horde_sanity_eclipse", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

obsidian_destroyer_horde_sanity_eclipse = class({})

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_sanity_eclipse:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_sanity_eclipse_area.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_sanity_eclipse_damage.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_matter_debuff.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_obsidian_matter_debuff.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/outworld_devourer/od_ti8/od_ti8_santies_eclipse_area.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/outworld_devourer/od_ti8/od_ti8_sanity_eclipse_damage.vpcf", context)
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_sanity_eclipse:Spawn()
	if IsServer() then
		self:InitCustomTexture()

		self.pArea = "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_sanity_eclipse_area.vpcf"
		self.pDamage = "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_sanity_eclipse_damage.vpcf"
		self.pSound = "Hero_ObsidianDestroyer.SanityEclipse.Cast"
	end
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_sanity_eclipse:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_sanity_eclipse:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pArea = sIconToEffectPath[CustomEffects.texture][1]
		self.pDamage = sIconToEffectPath[CustomEffects.texture][2]
		self.pSound = sIconToEffectPath[CustomEffects.texture][3]
	end
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_sanity_eclipse:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_sanity_eclipse:OnSpellStart()
	local hCaster = self:GetCaster()
	local hEquilibriumAbility = hCaster:FindAbilityByName("obsidian_destroyer_equilibrium")
	local vPosition = self:GetCursorPosition()
	local nBaseDamage = self:GetSpecialValueFor("base_damage")
	local flDamageMultiplier = self:GetSpecialValueFor("damage_multiplier")
	local nRadius = self:GetSpecialValueFor("radius")
	local nMaxMana = hCaster:GetMaxMana()
	local nFatigueDuration = self:GetSpecialValueFor("debuff_duration")

	local hDamageTable = {
		victim = nil,
		attacker = hCaster,
		damage = nBaseDamage + nMaxMana * flDamageMultiplier,
		damage_type = self:GetAbilityDamageType(),
		damage_flags = DOTA_DAMAGE_FLAG_NONE,
		ability = self
	}

	EmitSoundOn(self.pSound, hCaster)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vPosition, nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		local bImprisoned = hEnemy:HasModifier("modifier_obsidian_destroyer_horde_astral_imprisonment")
		if hEnemy:IsOutOfGame() == bImprisoned then
			hDamageTable.victim = hEnemy

			if bImprisoned then
				hDamageTable.damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_INVULNERABILITY
			else
				hDamageTable.damage_flags = DOTA_DAMAGE_FLAG_NONE
			end

			ApplyDamage(hDamageTable)

			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(self.pDamage, PATTACH_ABSORIGIN, hEnemy))

			if nFatigueDuration > 0 then
				hEnemy:AddNewModifier(hCaster, self, "modifier_obsidian_destroyer_mind_fatigue", {duration = nFatigueDuration * (1 - hEnemy:GetStatusResistance())})
			end
		end
	end

	local nEclipseFX = ParticleManager:CreateParticle(self.pArea, PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(nEclipseFX, 0, vPosition)
	ParticleManager:SetParticleControl(nEclipseFX, 1, Vector(nRadius, nRadius, 1))
	ParticleManager:SetParticleControl(nEclipseFX, 2, Vector(nRadius, nRadius, nRadius))
	ParticleManager:ReleaseParticleIndex(nEclipseFX)

	EmitSoundOnLocationWithCaster(vPosition, "Hero_ObsidianDestroyer.SanityEclipse", hCaster)

	if hCaster:GetName() == "npc_dota_hero_obsidian_destroyer" then
		EmitSoundOnEntityForPlayer("HordeOD.SanityEclipseCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_obsidian_destroyer_mind_fatigue = class({})

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_mind_fatigue:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nSlow = -hAbility:GetSpecialValueFor("fatigue_slow")

	if IsClient() then return end
	local hParent = self:GetParent()
	local nSlowFX = ParticleManager:CreateParticle("particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_matter_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nSlowFX, 1, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlEnt(nSlowFX, 2, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
	ParticleManager:ReleaseParticleIndex(nSlowFX)
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_mind_fatigue:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE
	}
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_mind_fatigue:GetModifierMoveSpeedBonus_Percentage()
	return self.nSlow
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_mind_fatigue:GetModifierAttackSpeedPercentage()
	return self.nSlow
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_mind_fatigue:GetStatusEffectName()
	return "particles/status_fx/status_effect_obsidian_matter_debuff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_mind_fatigue:StatusEffectPriority()
	return MODIFIER_PRIORITY_HIGH
end