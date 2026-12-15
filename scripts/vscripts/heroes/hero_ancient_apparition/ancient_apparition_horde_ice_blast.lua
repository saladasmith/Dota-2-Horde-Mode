LinkLuaModifier("modifier_horde_ice_blast", 	"heroes/hero_ancient_apparition/ancient_apparition_horde_ice_blast", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

ancient_apparition_horde_ice_blast = class({})

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast:Precache( context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_ancient_apparition.vsndevts", context)
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_initial.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_final.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_ice.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_main.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_marker.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_sphere.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_debuff.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_iceblast.vpcf", context)
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast:GetAssociatedSecondaryAbilities()
	return "ancient_apparition_horde_ice_blast_release"
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast:OnSpellStart()
	if self.nCurrentActiveProjectile and ProjectileManager:IsValidProjectile(self.nCurrentActiveProjectile) then
		self:Release()
	end

	local hCaster = self:GetCaster()
	local vPos = self:GetCursorPosition()
	local vOrigin = hCaster:GetOrigin()
	local sAttachOrigin = "attach_hitloc"

	if hCaster:ScriptLookupAttachment("attach_core") ~= 0 then 
		sAttachOrigin = "attach_core"
	end

	local vLaunchOrigin = hCaster:GetAttachmentOrigin(hCaster:ScriptLookupAttachment(sAttachOrigin))

	if vPos == vOrigin then
		hCaster:SetCursorPosition(vPos + hCaster:GetForwardVector() * 100)
	end


	local vDir = (vPos - vOrigin)

	vDir.z = 0
	vDir = vDir:Normalized()
	
	local vVelocity = vDir * self:GetSpecialValueFor("speed")

	self.nCurrentActiveProjectile = ProjectileManager:CreateLinearProjectile({
		Ability				= self,
		EffectName			= "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_initial.vpcf",
		vSpawnOrigin		= vLaunchOrigin,
		fDistance			= 30000,
		fStartRadius		= 0,
		fEndRadius			= 0,
		Source				= hCaster,
		bHasFrontalCone		= false,
		bReplaceExisting	= true,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_NONE,
		fExpireTime 		= GameRules:GetGameTime() + 20.0,
		bDeleteOnHit		= false,
		vVelocity			= vVelocity,
		bProvidesVision		= true,
		bDrawsOnMinimap		= true,
		iVisionRadius 		= self:GetSpecialValueFor("target_sight_radius"),
		iVisionTeamNumber 	= hCaster:GetTeamNumber(),
	})

	EmitSoundOnLocationForAllies(vOrigin, "Hero_Ancient_Apparition.IceBlast.Tracker", hCaster)
	hCaster:SwapAbilities("ancient_apparition_horde_ice_blast", "ancient_apparition_horde_ice_blast_release", false, true)
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast:Release()
	local vLocation = ProjectileManager:GetLinearProjectileLocation(self.nCurrentActiveProjectile)
	ProjectileManager:DestroyLinearProjectile(self.nCurrentActiveProjectile)

	local hCaster = self:GetCaster()
	local vPos = vLocation
	local vOrigin = hCaster:GetOrigin()
	local sAttachOrigin = "attach_hitloc"

	if hCaster:ScriptLookupAttachment("attach_core") ~= 0 then 
		sAttachOrigin = "attach_core"
	end

	local vLaunchOrigin = hCaster:GetAttachmentOrigin(hCaster:ScriptLookupAttachment(sAttachOrigin))

	if vPos == vOrigin then
		hCaster:SetCursorPosition(vPos + hCaster:GetForwardVector() * 10)
	end


	local vDir = (vPos - vLaunchOrigin)
	local nDistance = vDir:Length2D()

	vDir.z = 0
	vDir = vDir:Normalized()
	
	local vVelocity	= vDir * math.max(nDistance / 1.75, 750)

	local nSphereSize = math.min(self:GetSpecialValueFor("radius_min") + ((nDistance / self:GetSpecialValueFor("speed")) * self:GetSpecialValueFor("radius_grow")), self:GetSpecialValueFor("radius_max"))

	local nMarkerFX = ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_marker.vpcf", PATTACH_CUSTOMORIGIN, hCaster)
	ParticleManager:SetParticleControl(nMarkerFX, 0, vLocation)
	ParticleManager:SetParticleControl(nMarkerFX, 1, Vector(nSphereSize, 1, 1))
	

	ProjectileManager:CreateLinearProjectile({
		Ability				= self,
		EffectName			= "",
		vSpawnOrigin		= vLaunchOrigin,
		fDistance			= nDistance,
		fStartRadius		= self:GetSpecialValueFor("path_radius"),
		fEndRadius			= self:GetSpecialValueFor("path_radius"),
		Source				= hCaster,
		bHasFrontalCone		= true,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime 		= GameRules:GetGameTime() + 20.0,
		bDeleteOnHit		= false,
		vVelocity			= vVelocity,
		bProvidesVision		= false,
		bDrawsOnMinimap		= false,
		ExtraData 			= {
			IsFinal = 1,
			nMarkerFX = nMarkerFX,
			nRadius = nSphereSize
		}
	})

	local nFinalBlastFX = ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_final.vpcf", PATTACH_CUSTOMORIGIN, hCaster)
	ParticleManager:SetParticleControl(nFinalBlastFX, 0, vLaunchOrigin)
	ParticleManager:SetParticleControl(nFinalBlastFX, 1, vVelocity)
	ParticleManager:SetParticleControl(nFinalBlastFX, 5, Vector(nDistance / math.max(nDistance / 1.75, 750), 0, 0))
	ParticleManager:ReleaseParticleIndex(nFinalBlastFX)

	AddFOWViewer(hCaster:GetTeam(), vLocation, 650, 4, false)

	hCaster:EmitSound("Hero_Ancient_Apparition.IceBlastRelease.Cast")
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast:OnProjectileThink_ExtraData(vLocation, tExtra)
	if not tExtra or not tExtra.IsFinal then return end
	local hCaster = self:GetCaster()

	AddFOWViewer(hCaster:GetTeam(), vLocation, self:GetSpecialValueFor("target_sight_radius"), 3, false)
end

--------------------------------------------------------------------------------

function ancient_apparition_horde_ice_blast:OnProjectileHit_ExtraData(hTarget, vLocation, tExtra)
	if (not tExtra or not tExtra.IsFinal) and not hTarget then
		if self:IsHidden() then
			ProjectileManager:DestroyLinearProjectile(self.nCurrentActiveProjectile)
			self:GetCaster():SwapAbilities("ancient_apparition_horde_ice_blast_release", "ancient_apparition_horde_ice_blast", false, true)
		end

		return
	end
	if hTarget then
		hTarget:AddNewModifier(self:GetCaster(), self, "modifier_horde_ice_blast", {duration = self:GetSpecialValueFor("frostbite_duration") * (1 - hTarget:GetStatusResistance())})
	else
		if tExtra.nMarkerFX then
			local hCaster = self:GetCaster()
			local hColdFeet = hCaster:FindAbilityByName("ancient_apparition_horde_cold_feet")
			local bApplyColdFeet = hCaster:HasShard() and hColdFeet and hColdFeet:IsTrained()
			local hInnate = hCaster:FindAbilityByName("ancient_apparition_horde_bone_chill")
			local nColdDuration = hColdFeet:GetDuration() * self:GetSpecialValueFor("cold_feet_stun_duration_pct") / 100
			
			local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), vLocation, nil, tExtra.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false)
	
			local tDamageTable = {
				attacker = hCaster,
				victim = nil,
				damage = self:GetAbilityDamage(),
				damage_type	= self:GetAbilityDamageType(),				
				ability = self
			}

			for _, hEnemy in pairs(hEnemies) do
				tDamageTable.victim = hEnemy
				ApplyDamage(tDamageTable)

				hEnemy:AddNewModifier(hCaster, self, "modifier_horde_ice_blast", {duration = self:GetSpecialValueFor("frostbite_duration") * (1 - hEnemy:GetStatusResistance())})

				if bApplyColdFeet then
					hEnemy:AddNewModifier(hCaster, hColdFeet, "modifier_ancient_apparition_horde_cold_feet_freeze", {duration = nColdDuration * (1 - hEnemy:GetStatusResistance())})
					if hInnate then
						hInnate:BoneChill(hEnemy)
					end
				end
			end

			ParticleManager:DestroyParticle(tExtra.nMarkerFX, false)
			ParticleManager:ReleaseParticleIndex(tExtra.nMarkerFX)

			EmitSoundOnLocationWithCaster(vLocation, "Hero_Ancient_Apparition.IceBlast.Target", hCaster)
		end
	end
end

--------------------------------------------------------------------------------

modifier_horde_ice_blast = class({})

--------------------------------------------------------------------------------

function modifier_horde_ice_blast:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_horde_ice_blast:OnCreated(params)
	if IsClient() then return end
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()
	local hAbility = self:GetAbility()
	
	
	self.hInnate = hCaster:FindAbilityByName("ancient_apparition_horde_bone_chill")
	self.nKillPct = hAbility:GetSpecialValueFor("kill_pct")
	
	self.tDamageTable = {
		attacker = hCaster,
		victim = hParent,
		damage = hAbility:GetSpecialValueFor("damage_per_second"),
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = hAbility
	}

	self:StartIntervalThink(1)
end

--------------------------------------------------------------------------------

function modifier_horde_ice_blast:OnRefresh(params)
	if IsClient() then return end
	self:OnCreated(params)
end

--------------------------------------------------------------------------------

function modifier_horde_ice_blast:OnIntervalThink()
	if self.hInnate then self.hInnate:BoneChill(self:GetParent()) end
	ApplyDamage(self.tDamageTable)
end
--------------------------------------------------------------------------------

function modifier_horde_ice_blast:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DISABLE_HEALING,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2,
		MODIFIER_EVENT_ON_TAKEDAMAGE_KILLCREDIT,
	}
end

--------------------------------------------------------------------------------

function modifier_horde_ice_blast:GetDisableHealing()
	return 1
end

--------------------------------------------------------------------------------

function modifier_horde_ice_blast:OnTakeDamageKillCredit(event)
	if IsClient() or event.target ~= self:GetParent() or event.damage_type == DAMAGE_TYPE_HP_REMOVAL then return end
	local hParent = self:GetParent()
	
	if (hParent:GetHealth() / hParent:GetMaxHealth()) * 100 > self.nKillPct then return end

	local hKiller = event.attacker:GetTeam() == hParent:GetTeam() and self:GetCaster() or event.attacker

	hParent:Kill(self:GetAbility(), hKiller)

	ParticleManager:ReleaseParticleIndex(
		ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_death.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	)
end

--------------------------------------------------------------------------------

function modifier_horde_ice_blast:GetEffectName()
	return "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_debuff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_horde_ice_blast:GetStatusEffectName()
	return "particles/status_fx/status_effect_iceblast.vpcf"
end

--------------------------------------------------------------------------------

function modifier_horde_ice_blast:StatusEffectPriority()
	return MODIFIER_PRIORITY_HIGH
end