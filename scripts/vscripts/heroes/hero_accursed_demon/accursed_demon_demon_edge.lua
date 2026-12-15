accursed_demon_demon_edge = class({})

--------------------------------------------------------------------------------

function accursed_demon_demon_edge:Precache( context )
    PrecacheResource("particle", "particles/accursed_demon/accursed_demon_demon_edge.vpcf", context)
    PrecacheResource("particle", "particles/accursed_demon/accursed_demon_demon_edge_slash.vpcf", context)
    PrecacheResource("particle", "particles/accursed_demon/accursed_demon_demon_edge_final.vpcf", context)
end

--------------------------------------------------------------------------------

function accursed_demon_demon_edge:GetAssociatedPrimaryAbilities()
	return "accursed_demon_assault_mode"
end

--------------------------------------------------------------------------------

function accursed_demon_demon_edge:IsStealable()
	return false
end

--------------------------------------------------------------------------------

function accursed_demon_demon_edge:IsHiddenWhenStolen()
	return true
end

--------------------------------------------------------------------------------

function accursed_demon_demon_edge:OnUpgrade()
	local hAssaultAbility = self:GetCaster():FindAbilityByName("accursed_demon_assault_mode")
	if hAssaultAbility then
		hAssaultAbility:SetLevel(self:GetLevel())
	end
end
--------------------------------------------------------------------------------

function accursed_demon_demon_edge:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nWidth = self:GetSpecialValueFor("path_width")
	local nAttacks = self:GetSpecialValueFor("slashes")

	local vOrigin = hCaster:GetAbsOrigin()
	local vTargetOrigin = hTarget:GetAbsOrigin()
	local vPosition = hTarget:GetAbsOrigin() - (vOrigin - vTargetOrigin):Normalized() * 300
	local hEnemies = FindUnitsInLine(hCaster:GetTeamNumber(), vOrigin, vPosition, nil, nWidth, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0)

	EmitSoundOn("AccursedDemon.DemonEdge", hCaster)
	EmitSoundOn("AccursedDemon.DemonEdgeLayer", hCaster)

	local nEdgeFX = ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_demon_edge.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(nEdgeFX, 0, vOrigin)
	ParticleManager:SetParticleControl(nEdgeFX, 1, vTargetOrigin)
	ParticleManager:ReleaseParticleIndex(nEdgeFX)

	FindClearSpaceForUnit(hCaster, vPosition, false)

	for _, hEnemy in pairs(hEnemies) do
		if hEnemy and not hEnemy:IsNull() and IsValidEntity(hEnemy) and hEnemy:IsAlive() then
			hCaster:PerformAttack(hEnemy, false, true, true, true, false, false, true)
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_dies_irae_teleport_slash.vpcf", PATTACH_OVERHEAD_FOLLOW, hEnemy))
		end
	end

	Timers:CreateTimer(1, function() self:MultiSlash(hTarget, 0, nAttacks) end)
end


function accursed_demon_demon_edge:MultiSlash(hTarget, nCount, nMax)
	if not hTarget:IsAlive() then
		return 0
	end

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_demon_edge_slash.vpcf", PATTACH_OVERHEAD_FOLLOW, hTarget))
	EmitSoundOn("AccursedDemon.DemonEdgeTarget", hTarget)

	if nCount < nMax then
		Timers:CreateTimer(FrameTime(), function() self:MultiSlash(hTarget, nCount + 1, nMax) end)
	else
		EmitSoundOn("AccursedDemon.DemonEdgePre", hTarget)
		Timers:CreateTimer(1, function() self:FinalSlash(hTarget, nMax) end)
	end
end

function accursed_demon_demon_edge:FinalSlash(hTarget, nAttacks)
	if not hTarget:IsAlive() then
		return 0
	end

	local hCaster = self:GetCaster()
	local nDamage = math.floor(hCaster:GetAverageTrueAttackDamage(nil) * nAttacks)

	local hDamageTable = {
		victim = hTarget,
		attacker = hCaster,
		damage = nDamage,
		damage_type = DAMAGE_TYPE_PHYSICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
		ability = self
	}

	ApplyDamage(hDamageTable)
	PopupDamage(hTarget, nDamage)

	local nBloodFX = ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_demon_edge_final.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
	ParticleManager:SetParticleControlEnt(nBloodFX, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nBloodFX, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlForward(nBloodFX, 1, (hCaster:GetAbsOrigin() - hTarget:GetAbsOrigin()):Normalized())
	ParticleManager:ReleaseParticleIndex(nBloodFX)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_dies_irae_teleport_slash.vpcf", PATTACH_OVERHEAD_FOLLOW, hTarget))

	EmitSoundOn("AccursedDemon.DemonEdgeFinal", hTarget)
end