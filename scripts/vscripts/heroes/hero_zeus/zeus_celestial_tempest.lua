LinkLuaModifier( "modifier_zeus_celestial_tempest", "heroes/hero_zeus/zeus_celestial_tempest.lua", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

if zeus_celestial_tempest == nil then
	zeus_celestial_tempest = class({})
end

--------------------------------------------------------------------------------

function zeus_celestial_tempest:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_zuus/zuus_thundergods_wrath_start.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/zuus/zeus_celestial_tempest.vpcf", context )
end

--------------------------------------------------------------------------------

function zeus_celestial_tempest:OnAbilityPhaseStart()
	if IsServer() then
		local hCaster = self:GetCaster()

		self.nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_zuus/zuus_thundergods_wrath_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster )
		ParticleManager:SetParticleControlEnt( self.nFXIndex, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", hCaster:GetOrigin(), true );
		ParticleManager:SetParticleControlEnt( self.nFXIndex, 2, hCaster, PATTACH_POINT_FOLLOW, "attach_attack2", hCaster:GetOrigin(), true );
		EmitSoundOn("Hero_Zuus.GodsWrath.PreCast", hCaster)
	end

	return true
end

--------------------------------------------------------------------------------

function zeus_celestial_tempest:OnAbilityPhaseInterrupted()
	if IsServer() then
		if self.nFXIndex then
			ParticleManager:DestroyParticle( self.nFXIndex, true )
			self.nFXIndex = nil
		end
	end
end

--------------------------------------------------------------------------------

function zeus_celestial_tempest:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function zeus_celestial_tempest:OnSpellStart()
	if self.nFXIndex then
		ParticleManager:ReleaseParticleIndex( self.nFXIndex )
		self.nFXIndex = nil
	end

	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")
	local vPosition = hCaster:GetCursorPosition() + Vector(0, 0, 500)

	CreateModifierThinker(hCaster, self, "modifier_zeus_celestial_tempest", {duration = flDuration}, vPosition, hCaster:GetTeamNumber(), false)
	AddFOWViewer(hCaster:GetTeamNumber(), vPosition, self:GetSpecialValueFor("radius"), flDuration, false)

	EmitSoundOn("Hero_Zuus.GodsWrath", hCaster)
end

---------------------------------------------------------------------

if modifier_zeus_celestial_tempest == nil then
	modifier_zeus_celestial_tempest = class({})
end

---------------------------------------------------------------------

function modifier_zeus_celestial_tempest:OnCreated(kv)
	self.nRadius = self:GetAbility():GetSpecialValueFor("radius")

	if not IsServer() then return end
	local hBannedTempestAbilities = {
		["axe_battle_hunger"] = true,
		["broodmother_spin_web"] = true,
		["rattletrap_rocket_flare"] = true,
		["earth_spirit_rolling_boulder"] = true,
		["earth_spirit_petrify"] = true,
		["phoenix_icarus_dive"] = true,
		["phoenix_icarus_dive_stop"] = true,
		["snapfire_gobble_up"] = true,
		["spirit_breaker_horde_charge_of_darkness"] = true,
		["treant_great_protector"] = true,
		["lone_druid_spirit_bear"] = true,
		["monkey_king_boundless_strike"] = true,
		["pangolier_gyroshell"] = true,
		["phantom_lancer_spirit_lance"] = true,
		["spectre_horde_haunt_single"] = true,
		["templar_assassin_meld"] = true,
		["templar_assassin_refraction"] = true,
		["pugna_horde_nether_ward"] = true,
		["antimage_blink"] = true,
		["queenofpain_blink"] = true,
		["shadow_demon_disruption"] = true,
		["silencer_last_word"] = true,
		["visage_horde_gravekeepers_cloak"] = true,
		["witch_doctor_horde_voodoo_switcheroo"] = true
	}

	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	hParent:SetBaseDamageMin(hCaster:GetAverageTrueAttackDamage(nil))
	hParent:SetBaseDamageMax(hCaster:GetAverageTrueAttackDamage(nil))

	EmitSoundOn("Hero_Zuus.GodsWrath.Target" , hParent)
	EmitSoundOn("Hero_Zuus.CelestialTempest.Loop", hParent)

	self.nSpellAmp = self:GetAbility():GetSpecialValueFor("spell_amp")

	for nIndex = 0, 13, 1 do
		local hAbility = hCaster:GetAbilityByIndex(nIndex)

		if hAbility and not hBannedTempestAbilities[hAbility:GetName()] then
			local hNewAbility = hParent:AddAbility(hAbility:GetName())
			hNewAbility:SetLevel(hAbility:GetLevel())
		end
	end

	if hCaster:HasShard() and hCaster:GetName() == "npc_dota_hero_zuus" then
		hParent:AddNewModifier(hParent, nil, "modifier_item_aghanims_shard", {})
	end

	local nStormFX = ParticleManager:CreateParticle("particles/units/heroes/zuus/zeus_celestial_tempest.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(nStormFX, 0, GetGroundPosition(hParent:GetAbsOrigin(), nil))
	self:AddParticle(nStormFX, false, false, -1, false, false)
end

function modifier_zeus_celestial_tempest:OnDestroy()
	if not IsServer() then return end
	local hParent = self:GetParent()
	StopSoundOn("Hero_Zuus.CelestialTempest.Loop", self:GetParent())

	for nIndex = 0, 13, 1 do
		local hAbility = hParent:GetAbilityByIndex(nIndex)

		if hAbility and hAbility:GetChannelTime() then
			hAbility:OnChannelFinish(true)
		end
	end
end

---------------------------------------------------------------------

function modifier_zeus_celestial_tempest:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
		MODIFIER_EVENT_ON_ABILITY_END_CHANNEL,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE
	}
end

---------------------------------------------------------------------

function modifier_zeus_celestial_tempest:GetModifierSpellAmplify_Percentage()
	return self.nSpellAmp
end

---------------------------------------------------------------------

function modifier_zeus_celestial_tempest:CheckState()
	return {
		[MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_CANNOT_BE_MOTION_CONTROLLED] = true
	}
end

---------------------------------------------------------------------

function modifier_zeus_celestial_tempest:OnAbilityEndChannel(event)
	if not IsServer() then return end
	local hCaster = event.unit
	local hAbility = event.ability

	if hCaster ~= self:GetCaster() or not self:GetParent():FindAbilityByName(hAbility:GetName()) then
		return 0
	end

	self:GetParent():FindAbilityByName(hAbility:GetName()):OnChannelFinish(true)
end

---------------------------------------------------------------------

function modifier_zeus_celestial_tempest:OnAbilityFullyCast(event)
	if not IsServer() then return end
	local hCaster = event.unit
	local hAbility = event.ability
	local hTarget = hAbility:GetCursorTarget()

	if hCaster ~= self:GetCaster() or hAbility:IsItem() then
		return 0
	end

	if hAbility:GetAbilityType() == ABILITY_TYPE_HIDDEN or hAbility:GetAbilityType() == ABILITY_TYPE_ULTIMATE or hAbility:GetAbilityTargetTeam() == DOTA_UNIT_TARGET_TEAM_FRIENDLY then
		return 0
	end

	local hParent = self:GetParent()
	local hOwnAbility = hParent:FindAbilityByName(hAbility:GetName())

	if hOwnAbility then
		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, 0, 0, false)

		if #hEnemies < 1 then
			if bit.band(hAbility:GetBehaviorInt(), DOTA_ABILITY_BEHAVIOR_POINT) == DOTA_ABILITY_BEHAVIOR_POINT then
				hParent:SetCursorPosition(GetGroundPosition(hParent:GetAbsOrigin(), nil))
				hOwnAbility:OnSpellStart()
			elseif bit.band(hAbility:GetBehaviorInt(), DOTA_ABILITY_BEHAVIOR_NO_TARGET) == DOTA_ABILITY_BEHAVIOR_NO_TARGET then
				hOwnAbility:OnSpellStart()
			end

			return
		end
		local vTargetPos = hEnemies[1]:GetAbsOrigin()

		hParent:SetForwardVector((vTargetPos - hParent:GetAbsOrigin()):Normalized())
		hParent:SetCursorCastTarget(hEnemies[1])
		hParent:SetCursorPosition(vTargetPos)

		hOwnAbility:OnSpellStart()
	end
end