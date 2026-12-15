LinkLuaModifier("modifier_silencer_horde_global_silence", "heroes/hero_silencer/silencer_horde_global_silence", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

silencer_horde_global_silence = class({})

--------------------------------------------------------------------------------

function silencer_horde_global_silence:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_silencer/silencer_global_silence.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_silencer/silencer_global_silence_hero.vpcf", context)
	PrecacheResource("particle", "particles/generic_gameplay/generic_silenced.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_silencer.vsndevts", context)
end

--------------------------------------------------------------------------------

function silencer_horde_global_silence:OnSpellStart()
	local caster = self:GetCaster()
	local duration = self:GetDuration()
	local nCurseDuration = 0
	local hCurse = caster:FindAbilityByName("silencer_curse_of_the_silent")
	local nCurseRadius = self:GetSpecialValueFor("curse_radius")
	local bScepter = caster:HasScepter() and hCurse and hCurse:IsTrained()

	if bScepter then
		nCurseDuration = hCurse:GetSpecialValueFor("duration")
	end

	if self:GetSpecialValueFor("apply_twice") == 1 then
		duration = self:GetSpecialValueFor("first_duration")
	end

	local silenceFx = ParticleManager:CreateParticle("particles/units/heroes/hero_silencer/silencer_global_silence.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControlForward(silenceFx, 0, caster:GetForwardVector())
	ParticleManager:SetParticleControlEnt(silenceFx, 1, caster, PATTACH_POINT_FOLLOW, "attach_attack2", caster:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(silenceFx)

	caster:EmitSound("Hero_Silencer.GlobalSilence.Cast")

	
	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false)

	for _,enemy in pairs(enemies) do
		enemy:AddNewModifier(caster, self, "modifier_silencer_horde_global_silence", {duration = duration * (1 - enemy:GetStatusResistance()), first = 1})
	end

	if bScepter then
		enemies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetOrigin(), nil, nCurseRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

		for _, enemy in pairs(enemies) do
			enemy:AddNewModifier(caster, hCurse, "modifier_silencer_curse_of_the_silent", {duration = nCurseDuration * (1 - enemy:GetStatusResistance())})
		end
	end

	if caster:GetName() == "npc_dota_hero_silencer" then
		EmitSoundOnEntityForPlayer("HordeSilencer.GlobalSilenceCast", caster, caster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_silencer_horde_global_silence = class({})

--------------------------------------------------------------------------------

function modifier_silencer_horde_global_silence:OnCreated(kv)
	if IsClient() then return end
	local hAbility = self:GetAbility()
	local parent = self:GetParent()

	local silencedFx = ParticleManager:CreateParticle("particles/units/heroes/hero_silencer/silencer_global_silence_hero.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(silencedFx, 1, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(silencedFx)

	self.nSecondDuration = hAbility:GetSpecialValueFor("second_duration")

	self.bFirst = kv.first and kv.first == 1
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_global_silence:OnDestroy()
	if IsClient() then return end

	if self.nSecondDuration > 0 and self.bFirst and not self.bSecond then 
		local hAbility = self:GetAbility()
		local hParent = self:GetParent()

		hParent:AddNewModifier(self:GetCaster(), hAbility, self:GetName(), {duration = self.nSecondDuration * (1 - hParent:GetStatusResistance())})
		self.bSecond = true
	end
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_global_silence:CheckState()
	return { 
		[MODIFIER_STATE_SILENCED] = true
	}
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_global_silence:GetEffectName()
	return "particles/generic_gameplay/generic_silenced.vpcf"
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_global_silence:ShouldUseOverheadOffset()
	return true
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_global_silence:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end
