function AttachCorruption(params)
	local hCaster = params.caster
	local iRadius = hCaster:GetModelRadius()

	local nCorruptionFx = ParticleManager:CreateParticle("particles/modifiers/creature_corruption.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
    ParticleManager:SetParticleControlEnt( nCorruptionFx, 1, hCaster, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", hCaster:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl( nCorruptionFx, 2, Vector( iRadius*0.5, 1, 1 ) )

	hCaster.CorruptionFX = nCorruptionFx
end

function RemoveCorruption(params)
	local hCaster = params.caster
	ParticleManager:DestroyParticle(hCaster.CorruptionFX, false)
	ParticleManager:ReleaseParticleIndex(hCaster.CorruptionFX)
end

-----------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------

function AttachStupor(params)
	local hCaster = params.caster
	local iRadius = hCaster:GetModelRadius()

	local nStuporFx = ParticleManager:CreateParticle( "particles/modifiers/creature_stupor.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster )
    ParticleManager:SetParticleControl( nStuporFx, 1, Vector( iRadius, 1, 1 ) )

	hCaster.StuporFX = nStuporFx
end

function RemoveStupor(params)
	local hCaster = params.caster
	ParticleManager:DestroyParticle(hCaster.StuporFX, false)
	ParticleManager:ReleaseParticleIndex(hCaster.StuporFX)
end

-----------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------

function AttachApathy(params)
	local hCaster = params.caster

	local nApathyFx = ParticleManager:CreateParticle( "particles/modifiers/creature_apathy.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster )
	hCaster.ApathyFX = nApathyFx
end

function RemoveApathy(params)
	local hCaster = params.caster
	ParticleManager:DestroyParticle(hCaster.ApathyFX, false)
	ParticleManager:ReleaseParticleIndex(hCaster.ApathyFX)
end

-----------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------

function AttachFrenzy(params)
	local hCaster = params.caster
	local iRadius = hCaster:GetModelRadius()

	local nFrenzyFx = ParticleManager:CreateParticle( "particles/modifiers/creature_frenzy.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster )
	ParticleManager:SetParticleControl( nFrenzyFx, 4, Vector( iRadius*0.75, 1, 1 ) )
	hCaster.FrenzyFX = nFrenzyFx
end

function RemoveFrenzy(params)
	local hCaster = params.caster
	ParticleManager:DestroyParticle(hCaster.FrenzyFX, false)
	ParticleManager:ReleaseParticleIndex(hCaster.FrenzyFX)
end

-----------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------

function AttachBlight(params)
	local hCaster = params.caster
	local iRadius = hCaster:GetModelRadius()

	local nBlightFx = ParticleManager:CreateParticle( "particles/modifiers/creature_blight.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster )
	hCaster.BlightFX = nBlightFx
end

function RemoveBlight(params)
	local hCaster = params.caster
	ParticleManager:DestroyParticle(hCaster.BlightFX, false)
	ParticleManager:ReleaseParticleIndex(hCaster.BlightFX)
end

-----------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------

function AttachDarkness(params)
	local hCaster = params.caster
	local iRadius = hCaster:GetModelRadius()

	local nDarknessFx = ParticleManager:CreateParticle( "particles/modifiers/creature_darkness.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster )
	hCaster.DarknessFX = nDarknessFx
end

function RemoveDarkness(params)
	local hCaster = params.caster
	ParticleManager:DestroyParticle(hCaster.DarknessFX, false)
	ParticleManager:ReleaseParticleIndex(hCaster.DarknessFX)
end

-----------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------

function AttachBeteNoire(params)
	local hCaster = params.caster
	local iRadius = hCaster:GetModelRadius()

	local nBeteNoireFx = ParticleManager:CreateParticle( "particles/modifiers/creature_bete_noire.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster )
    ParticleManager:SetParticleControl( nBeteNoireFx, 1, Vector( iRadius, 1, 1 ) )

	hCaster.BeteNoireFx = nBeteNoireFx
end

function RemoveBeteNoire(params)
	local hCaster = params.caster
	ParticleManager:DestroyParticle(hCaster.BeteNoireFx, false)
	ParticleManager:ReleaseParticleIndex(hCaster.BeteNoireFx)
end

-----------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------