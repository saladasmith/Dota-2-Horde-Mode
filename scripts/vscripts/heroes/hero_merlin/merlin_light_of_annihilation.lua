LinkLuaModifier("modifier_merlin_light_of_annihilation", 		"heroes/hero_merlin/merlin_light_of_annihilation", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_merlin_light_of_annihilation_blind", 	"heroes/hero_merlin/merlin_light_of_annihilation", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

merlin_light_of_annihilation = class({})

--------------------------------------------------------------------------------

function merlin_light_of_annihilation:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_merlin/merlin_light_of_annihilation.vpcf", context)
end

--------------------------------------------------------------------------------

function merlin_light_of_annihilation:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local vCasterOrigin = hCaster:GetAbsOrigin()
	local vDirection = vPosition - vCasterOrigin
	
	vDirection.z = 0
	vDirection = vDirection:Normalized()

	CreateModifierThinker(
		hCaster,
		self,
		"modifier_merlin_light_of_annihilation",
		{duration = self:GetSpecialValueFor("duration"), x = vDirection.x, y = vDirection.y},
		vCasterOrigin - vDirection * 100,
		hCaster:GetTeamNumber(),
		false
	)
end

--------------------------------------------------------------------------------

modifier_merlin_light_of_annihilation = class({})

--------------------------------------------------------------------------------

function modifier_merlin_light_of_annihilation:OnCreated(kv)
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	local vOrigin = hParent:GetAbsOrigin()
	
	self.vDir = Vector(kv.x, kv.y, 0)
	self.nRange = hAbility:GetEffectiveCastRange(vOrigin, hParent)
	self.nBlindDuration = hAbility:GetSpecialValueFor("blind_duration")
	self.nWidth = hAbility:GetSpecialValueFor("width")
	self.flInterval = hAbility:GetSpecialValueFor("interval")
	self.nTicks = 0
	self.flRaiseTime = 1

	self.hDamageTable = {
		attacker = self:GetCaster(),
		victim = nil,
		damage = hAbility:GetSpecialValueFor("damage_per_sec") * self.flInterval,
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 75, true)

	self.nRayFX = ParticleManager:CreateParticle("particles/units/heroes/hero_merlin/merlin_light_of_annihilation.vpcf", PATTACH_CUSTOMORIGIN, nil)
	--ParticleManager:SetParticleControl(self.nRayFX, 1, vOrigin + self.vDir * self.nRange + Vector(0, 0, 100))
	ParticleManager:SetParticleControl(self.nRayFX, 1, vOrigin)
	ParticleManager:SetParticleControl(self.nRayFX, 0, vOrigin)
	ParticleManager:SetParticleControl(self.nRayFX, 9, vOrigin)

	self:AddParticle(self.nRayFX, false, false, -1, false, false)
	self:StartIntervalThink(FrameTime())

	EmitSoundOn("Merlin.LightOfAnnihilation.Charge", hParent)
end

--------------------------------------------------------------------------------

function modifier_merlin_light_of_annihilation:OnDestroy()
	if not IsServer() then return end
	StopSoundOn("Merlin.LightOfAnnihilation.Loop", self:GetParent())
	EmitSoundOn("Merlin.LightOfAnnihilation.Stop", self:GetParent())
end


--------------------------------------------------------------------------------

function modifier_merlin_light_of_annihilation:OnIntervalThink()
	local hParent = self:GetParent()
	local vOrigin = hParent:GetAbsOrigin()
	self.nTicks = self.nTicks + 1

	if self:GetElapsedTime() < self.flRaiseTime then
		ParticleManager:SetParticleControl(self.nRayFX, 1, vOrigin + Vector(0, 0, 5 * self.nTicks))
		ParticleManager:SetParticleControl(self.nRayFX, 0, vOrigin + Vector(0, 0, 5 * self.nTicks))
	else
		if not self.bChargedSound then
			self.bChargedSound = true
			EmitSoundOn("Merlin.LightOfAnnihilation.Charged", hParent)
			EmitSoundOn("Merlin.LightOfAnnihilation.Loop", hParent)
		end
		ParticleManager:SetParticleControl(self.nRayFX, 1, vOrigin + self.vDir * self.nRange + Vector(0, 0, 100))

		if math.fmod(self.nTicks, self.flInterval * 10) == 0 then
			local hEnemies = FindUnitsInLine(hParent:GetTeamNumber(), vOrigin, vOrigin + self.vDir * self.nRange, nil, self.nWidth, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0)
		
			for _, hEnemy in pairs(hEnemies) do
				self.hDamageTable.victim = hEnemy
				ApplyDamage(self.hDamageTable)

				hEnemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_merlin_light_of_annihilation_blind", {duration = self.nBlindDuration})
			end
		end
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------

modifier_merlin_light_of_annihilation_blind = class({})

--------------------------------------------------------------------------------

function modifier_merlin_light_of_annihilation_blind:OnCreated( kv )
	self.nBlindPct = self:GetAbility():GetSpecialValueFor("blind_pct")
end

--------------------------------------------------------------------------------

function modifier_merlin_light_of_annihilation_blind:DeclareFunctions()
	return {MODIFIER_PROPERTY_MISS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_merlin_light_of_annihilation_blind:GetModifierMiss_Percentage()
	return self.nBlindPct
end