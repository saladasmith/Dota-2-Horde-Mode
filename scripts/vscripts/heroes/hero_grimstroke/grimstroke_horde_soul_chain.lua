LinkLuaModifier( "modifier_grimstroke_horde_soul_chain", "heroes/hero_grimstroke/grimstroke_horde_soul_chain", LUA_MODIFIER_MOTION_NONE )
-----------------------------------------------------------------------------------------------------------

grimstroke_horde_soul_chain = class({})

-----------------------------------------------------------------------------------------------------------

function grimstroke_horde_soul_chain:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_grimstroke/grimstroke_soulchain.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_grimstroke/grimstroke_cast_soulchain.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_grimstroke/grimstroke_soulchain_proc.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_grimstroke/grimstroke_soulchain_debuff.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_grimstroke/grimstroke_soulchain_marker.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_grimstroke/grimstroke_soulchain_proc_tgt.vpcf", context)
end

-----------------------------------------------------------------------------------------------------------

function grimstroke_horde_soul_chain:GetAOERadius()
	return self:GetSpecialValueFor("chain_latch_radius")
end

-----------------------------------------------------------------------------------------------------------

function grimstroke_horde_soul_chain:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("chain_duration")

	if hTarget:TriggerSpellAbsorb(self) then
		return
	end

	EmitSoundOn("Hero_Grimstroke.SoulChain.Cast", hTarget)

	local nSoulbindCastFX = ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_cast_soulchain.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
	ParticleManager:SetParticleControl(nSoulbindCastFX, 1, hTarget:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(nSoulbindCastFX)

	hTarget:AddNewModifier(hCaster,	self, "modifier_grimstroke_horde_soul_chain", {duration	= flDuration, primary = true})
end

-----------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------

modifier_grimstroke_horde_soul_chain = class({})

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:IsPurgable()	return false end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.chain_latch_radius	= hAbility:GetSpecialValueFor("chain_latch_radius")
	self.chain_break_distance = hAbility:GetSpecialValueFor("chain_break_distance")
	self.leash_radius_buffer = hAbility:GetSpecialValueFor("leash_radius_buffer")

	self.leash_radius_buffer_radius	= self.chain_latch_radius - self.leash_radius_buffer
	self.normal_ms_limit = 550
	self.limit = self.normal_ms_limit	
	

	if IsServer() then	
		self.primary = (kv.primary == 1)
		self.latched_targets = {}

		if kv.source then
			self.source	= EntIndexToHScript(kv.source)
		end
		
		EmitSoundOn("Hero_Grimstroke.SoulChain.Target", hParent)

		local nSoulbindFX = ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_soulchain_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nSoulbindFX, 2, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, hParent:GetAbsOrigin(), true)
		self:AddParticle(nSoulbindFX, false, false, -1, false, false)

		if self.primary then
			local nMarkerFX = ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_soulchain_marker.vpcf", PATTACH_OVERHEAD_FOLLOW, hParent)
			self:AddParticle(nMarkerFX, false, false, -1, false, true)
		end

		self:StartIntervalThink(0.1)
		self:OnIntervalThink()
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:OnRefresh(kv)
	if IsServer() then
		if (kv.primary == 1) and (not self.primary) then
			self.primary = true
			

			if self.pair and not self.pair:IsNull() then
				self.pair.primary = false
				self.pair:SetDuration(kv.duration, true)
			end
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:OnIntervalThink()
	if self.pair and (self.pair:IsNull() or not self.pair:GetParent():IsAlive()) then
		ParticleManager:DestroyParticle(self.soulbind_particle, false)
		ParticleManager:ReleaseParticleIndex(self.soulbind_particle)
		self.pair = nil
	end
	if self.primary and not self.pair then
		self:FindPair()

	elseif self.pair then
		self:Bind()
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:FindPair()
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hParent:GetAbsOrigin(),	nil, self.chain_latch_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, FIND_CLOSEST, false)

	for _, hEnemy in pairs(hEnemies) do
		if hEnemy and not hEnemy:IsNull() and IsValidEntity(hEnemy) and hEnemy:IsAlive() and hEnemy ~= hParent and not hEnemy:FindModifierByNameAndCaster("modifier_grimstroke_horde_soul_chain", hCaster) then
			self.latched_targets[hEnemy] = true

			self.pair = hEnemy:AddNewModifier(hCaster, self:GetAbility(), "modifier_grimstroke_horde_soul_chain", {primary = false, source = hParent:entindex()})

			if self.pair then
				self.pair.pair = self
			end

			EmitSoundOn("Hero_Grimstroke.SoulChain.Partner", hEnemy)

			self.soulbind_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_soulchain.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
			ParticleManager:SetParticleControlEnt(self.soulbind_particle, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
			ParticleManager:SetParticleControlEnt(self.soulbind_particle, 1, self.pair:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)

			break
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:Bind()
	local hParent = self:GetParent()

	if not hParent or hParent:IsNull() or not IsValidEntity(hParent) or not hParent:IsAlive() then
		return 0
	end

	if not self.pair or self.pair:IsNull() then
		return 0
	end

	if not self.pair:GetParent() or self.pair:GetParent():IsNull() or not IsValidEntity(self.pair:GetParent()) or not self.pair:GetParent():IsAlive() then
		return 0
	end

	local vectorToPair = self.pair:GetParent():GetOrigin() - hParent:GetOrigin()
	local facingAngle = hParent:GetAnglesAsVector().y
	local angleToPair = VectorToAngles(vectorToPair).y
	local angleDifference = math.abs(AngleDiff( angleToPair, facingAngle ))
	local distanceToPair = vectorToPair:Length2D()

	if distanceToPair < self.leash_radius_buffer_radius then
		self.limit = nil

	elseif distanceToPair < self.chain_break_distance then

		if angleDifference > 90 then
			local interpolate = math.min((distanceToPair - self.leash_radius_buffer_radius) / self.leash_radius_buffer, 1)
			self.limit = (1 - interpolate) * self.normal_ms_limit

			if self.limit < 1 then
				self.limit = 0.01
			end

		else
			self.limit = nil
		end

		hParent:InterruptMotionControllers( true )
	else
		if self.primary then
			if self.soulbind_particle then
				ParticleManager:DestroyParticle(self.soulbind_particle, false)
				ParticleManager:ReleaseParticleIndex(self.soulbind_particle)
			end

			if self.pair and not self.pair:IsNull() then
				self.pair:Destroy()
				self.pair = nil
			end
		end
	end

	
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:OnRemoved()
	if IsServer() then	
		if self.primary and self.pair and (not self.pair:IsNull()) and self.soulbind_particle then
			ParticleManager:DestroyParticle( self.soulbind_particle, false )
			ParticleManager:ReleaseParticleIndex( self.soulbind_particle )
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:OnDestroy()
	if IsServer() then
		if self.primary and self.pair and (not self.pair:IsNull()) then
			self.pair:Destroy()
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:CheckState()
	if self.pair then
		return {[MODIFIER_STATE_TETHERED] = true}
	else
		return {}
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:DeclareFunctions()
	return {
		--MODIFIER_PROPERTY_ABSORB_SPELL,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
		MODIFIER_PROPERTY_MOVESPEED_LIMIT,
		MODIFIER_EVENT_ON_ATTACK
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:OnAbilityFullyCast(keys)
	local hParent = self:GetParent()
	local hAbility = keys.ability
	local hAbilityCaster = hAbility:GetCaster()
	local hTarget = keys.target

	if self.casted or not self.pair or hAbility == self:GetAbility() then
		return 0
	end

	if not hTarget or hTarget:IsNull() or not IsValidEntity(hTarget) or not hTarget:IsAlive() then
		return 0
	end

	if not hAbilityCaster or hAbilityCaster:IsNull() or not IsValidEntity(hAbilityCaster) or not hAbilityCaster:IsAlive() then
		return 0
	end

	if self.pair:IsNull() or not self.pair:GetParent() or self.pair:GetParent():IsNull() or not IsValidEntity(self.pair:GetParent()) then
		return 0
	end

	if hTarget ~= hParent or hAbilityCaster:GetTeamNumber() == hParent:GetTeamNumber() then
		return 0
	end

	hAbilityCaster:SetCursorCastTarget(self.pair:GetParent())

	self.casted = true
	keys.ability:OnSpellStart()
	self.casted = nil


	local nSoulbindProcFX = ParticleManager:CreateParticle( "particles/units/heroes/hero_grimstroke/grimstroke_soulchain_proc.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nSoulbindProcFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nSoulbindProcFX, 1, self.pair:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self.pair:GetParent():GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nSoulbindProcFX)

	local nParentProcFX = ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_soulchain_proc_tgt.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nParentProcFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nParentProcFX)

	local nPairProcFX = ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_soulchain_proc_tgt.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.pair:GetParent())
	ParticleManager:SetParticleControlEnt(nPairProcFX, 0, self.pair:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self.pair:GetParent():GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nPairProcFX)
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:OnAttack(params)
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()
	local hTarget = params.target
	local hAttacker = params.attacker
	local bInstant = params.no_attack_cooldown

	if not hCaster:HasTalent("special_bonus_unique_grimstroke_soulbind_attacks") then
		return 0
	end

	if hTarget ~= self:GetParent() or hAttacker:GetTeamNumber() == hTarget:GetTeamNumber() or bInstant then
		return 0
	end

	hAttacker:PerformAttack(self.pair:GetParent(), false, true, true, false, true, false, true)
	
	local nSoulbindProcFX = ParticleManager:CreateParticle( "particles/units/heroes/hero_grimstroke/grimstroke_soulchain_proc.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nSoulbindProcFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nSoulbindProcFX, 1, self.pair:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self.pair:GetParent():GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nSoulbindProcFX)
end

-----------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_soul_chain:GetModifierMoveSpeed_Limit()
	if IsServer() then
		return self.limit or nil
	end
end