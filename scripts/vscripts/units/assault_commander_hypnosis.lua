LinkLuaModifier("modifier_assault_commander_hypnosis", 			"units/assault_commander_hypnosis", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

assault_commander_hypnosis = class({})

--------------------------------------------------------------------------------

function assault_commander_hypnosis:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_lich/lich_gaze.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_lich_gaze.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_lich/lich_gaze_eyes.vpcf", context)
end

--------------------------------------------------------------------------------

function assault_commander_hypnosis:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("cast_range")
end

--------------------------------------------------------------------------------

function assault_commander_hypnosis:OnSpellStart()
	local hCaster = self:GetCaster()
	local nDuration = self:GetChannelTime()
	self.hTarget = self:GetCursorTarget()

	if self.hTarget:TriggerSpellReflect(self) or self.hTarget:TriggerSpellAbsorb(self) then 
		hCaster:InterruptChannel()
		return
	end
	
	
	self.nElapsedTime = 0
	self.nManaGivenSteps = -1
	self.nManaPercentPerStep = self:GetSpecialValueFor("mana_drain") / nDuration / 10
	self.nTotalGiven = 0

	self.hTarget:AddNewModifier(hCaster, self, "modifier_assault_commander_hypnosis", {duration = self:GetChannelTime() * (1 - self.hTarget:GetStatusResistance())})
	self.hTarget:EmitSound("Hero_Lich.SinisterGaze.Target")

	hCaster:EmitSound("Hero_Lich.SinisterGaze.Cast")

	self.nEyesFX = ParticleManager:CreateParticle("particles/units/heroes/hero_lich/lich_gaze_eyes.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
	ParticleManager:SetParticleControlEnt(self.nEyesFX, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlEnt(self.nEyesFX, 2, hCaster, PATTACH_POINT_FOLLOW, "attach_attack2", Vector(0, 0, 0), true)
end

--------------------------------------------------------------------------------

function assault_commander_hypnosis:OnChannelThink(flInterval)
	self.nElapsedTime = self.nElapsedTime + flInterval

	if not self.hTarget or self.hTarget:IsNull() or not self.hTarget:HasModifier("modifier_assault_commander_hypnosis") then
		self:GetCaster():InterruptChannel()
		return
	end
	local hCaster = self:GetCaster()

	if math.floor(self.nElapsedTime / 0.1) > self.nManaGivenSteps then
		local nManaRestored = self.nManaPercentPerStep * self.hTarget:GetMaxMana() / 100

		self:GetCaster():GiveMana(nManaRestored)
		self.hTarget:Script_ReduceMana(nManaRestored, self)
		self.nManaGivenSteps = self.nManaGivenSteps + 1
	end
end

--------------------------------------------------------------------------------

function assault_commander_hypnosis:OnChannelFinish(bInterrupted)
	local hCaster = self:GetCaster()

	if self.hTarget and not self.hTarget:IsNull() then
		self.hTarget:RemoveModifierByName("modifier_assault_commander_hypnosis")
	end

	hCaster:StopSound("Hero_Lich.SinisterGaze.Cast")
	ParticleManager:DestroyParticle(self.nEyesFX, false)
	ParticleManager:ReleaseParticleIndex(self.nEyesFX)
end

--------------------------------------------------------------------------------

modifier_assault_commander_hypnosis = class({})

--------------------------------------------------------------------------------

function modifier_assault_commander_hypnosis:OnCreated(kv)
	if IsClient() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	local nDistancePct = hAbility:GetSpecialValueFor("destination")

	self.nDistance = (hParent:GetOrigin() - hCaster:GetOrigin()):Length2D() * nDistancePct / 100

	self.nMoveSpeed = self.nDistance / self:GetDuration()

	hParent:MoveToNPC(hCaster)

	local nGazeFX = ParticleManager:CreateParticle("particles/units/heroes/hero_lich/lich_gaze.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
	ParticleManager:SetParticleControlEnt(nGazeFX, 0, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlEnt(nGazeFX, 3, hCaster, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlEnt(nGazeFX, 10, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
	self:AddParticle(nGazeFX, false, false, -1, false, false)

	self:StartIntervalThink(0.1)
end

--------------------------------------------------------------------------------

function modifier_assault_commander_hypnosis:OnIntervalThink()
	if not self:GetAbility() or self:GetAbility():IsNull() or not self:GetAbility():IsChanneling() then self:Destroy() end
end

--------------------------------------------------------------------------------

function modifier_assault_commander_hypnosis:OnDestroy()
	if IsClient() then return end
	local hParent = self:GetParent()

	hParent:StopSound("Hero_Lich.SinisterGaze.Target")

	hParent:Interrupt()
	hParent:SetIdleAcquire(true)
	GridNav:DestroyTreesAroundPoint(hParent:GetOrigin(), 200, true)
end

--------------------------------------------------------------------------------

function modifier_assault_commander_hypnosis:CheckState()
	return {
		[MODIFIER_STATE_FEARED] = true,
		[MODIFIER_STATE_COMMAND_RESTRICTED] = true,
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
	}
end

--------------------------------------------------------------------------------

function modifier_assault_commander_hypnosis:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE}
end

--------------------------------------------------------------------------------

function modifier_assault_commander_hypnosis:GetModifierMoveSpeed_Absolute()
	return self.nMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_assault_commander_hypnosis:GetStatusEffectName()
	return "particles/status_fx/status_effect_lich_gaze.vpcf"
end

--------------------------------------------------------------------------------

function modifier_assault_commander_hypnosis:StatusEffectPriority()
	return MODIFIER_PRIORITY_HIGH
end