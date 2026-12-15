lifeform_summon_sentinel = class({})

--------------------------------------------------------------------------------

function lifeform_summon_sentinel:Precache( context )
	PrecacheResource("particle", "particles/darkmoon_creep_warning.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_visage/visage_summon_familiars.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_nevermore.vsndevts", context)
	PrecacheResource("model", "models/heroes/visage/visage.vmdl", context)
	PrecacheResource("model", "models/items/visage/soul_reaper_armor/soul_reaper_armor.vmdl", context)
	PrecacheResource("model", "models/items/visage/soul_reaper_head/soul_reaper_head.vmdl", context)
end

--------------------------------------------------------------------------------

function lifeform_summon_sentinel:OnAbilityPhaseStart()
	if IsServer() then
		EmitSoundOn( "Lifeform.MindControl.Alert", self:GetCaster() )
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {duration = self:GetCastPoint()})

		self.nPreviewFX = ParticleManager:CreateParticle( "particles/darkmoon_creep_warning.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
		ParticleManager:SetParticleControlEnt( self.nPreviewFX, 0, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, nil, self:GetCaster():GetOrigin(), true )
		ParticleManager:SetParticleControl( self.nPreviewFX, 1, Vector( 150, 150, 150 ) )
		ParticleManager:SetParticleControl( self.nPreviewFX, 15, Vector( 70, 36, 247 ) )
	end

	return true
end

--------------------------------------------------------------------------------

function lifeform_summon_sentinel:OnAbilityPhaseInterrupted()
	if IsServer() then
		ParticleManager:DestroyParticle( self.nPreviewFX, false )
		StopSoundOn( "Lifeform.MindControl.Alert", self:GetCaster() )
	end 
end

--------------------------------------------------------------------------------

function lifeform_summon_sentinel:OnSpellStart()
	ParticleManager:DestroyParticle(self.nPreviewFX, false)

	local caster = self:GetCaster()
	local sentinels = self:GetSpecialValueFor("sentinels")
	local delay = self:GetSpecialValueFor("spawn_interval")

	EmitSoundOn("PL_SummonSentinel", caster)

	for i = 1, sentinels do
		Timers:CreateTimer(i*delay, function()
			local summoned_unit = CreateUnitByName(
				"npc_dota_creature_sentinel", -- szUnitName
				caster:GetOrigin() + RandomVector( RandomFloat( -300, 300)), -- vLocation,
				true, -- bFindClearSpace,
				caster, -- hNPCOwner,
				caster, -- hUnitOwner,
				caster:GetTeamNumber() -- iTeamNumber
			)

			GridNav:DestroyTreesAroundPoint(summoned_unit:GetAbsOrigin(), 100, false)
			EmitSoundOn("Hero_Nevermore.Shadowraze.Arcana", summoned_unit)

			local nFXIndex = ParticleManager:CreateParticle("particles/units/heroes/hero_visage/visage_summon_familiars.vpcf", PATTACH_CUSTOMORIGIN, self:GetCaster())
			ParticleManager:SetParticleControl(nFXIndex, 0, summoned_unit:GetAbsOrigin())
			ParticleManager:ReleaseParticleIndex(nFXIndex)
		end)
	end
end