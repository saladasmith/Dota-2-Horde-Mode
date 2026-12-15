rattletrap_horde_battery_assault = class({})
LinkLuaModifier("modifier_rattletrap_horde_battery_assault", "heroes/hero_clockwerk/rattletrap_horde_battery_assault", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

function rattletrap_horde_battery_assault:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_rattletrap/rattletrap_battery_assault.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_rattletrap/rattletrap_battery_shrapnel.vpcf", context )
end

--------------------------------------------------------------------------------

function rattletrap_horde_battery_assault:GetCastRange(vLocation, hTarget)
	self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function rattletrap_horde_battery_assault:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")

	hCaster:AddNewModifier(hCaster, self, "modifier_rattletrap_horde_battery_assault", {duration = flDuration})
end

--------------------------------------------------------------------------------

modifier_rattletrap_horde_battery_assault = class({})

function modifier_rattletrap_horde_battery_assault:IsPurgable()			return false end
function modifier_rattletrap_horde_battery_assault:IsPurgeException()	return false end
function modifier_rattletrap_horde_battery_assault:RemoveOnDeath()		return true end
function modifier_rattletrap_horde_battery_assault:GetAttributes()		return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_rattletrap_horde_battery_assault:OnCreated(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.flInterval = hAbility:GetSpecialValueFor("interval")
	self.nDamage = hAbility:GetSpecialValueFor("damage")
	self.nRadius = hAbility:GetSpecialValueFor("radius")

	if IsServer() then
		EmitSoundOn("Hero_Rattletrap.Battery_Assault", hParent)

		self.hDamageTable = {
			attacker = hParent,
			victim = nil,
			damage = self.nDamage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}

		self:OnIntervalThink()	
		self:StartIntervalThink(self.flInterval)
	end
end

--------------------------------------------------------------------------------

function modifier_rattletrap_horde_battery_assault:OnDestroy()
	if IsServer() then
		StopSoundOn("Hero_Rattletrap.Battery_Assault", self:GetParent())
	end
end

--------------------------------------------------------------------------------

function modifier_rattletrap_horde_battery_assault:OnIntervalThink()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	EmitSoundOn("Hero_Rattletrap.Battery_Assault_Launch", hParent)

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_rattletrap/rattletrap_battery_assault.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent))

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	if #hEnemies > 0 then	
		for _, hEnemy in pairs(hEnemies) do
			self.hDamageTable.victim = hEnemy
			ApplyDamage(self.hDamageTable)
			hEnemy:AddNewModifier(hParent, hAbility, "modifier_stunned", {duration = 0.1})

			EmitSoundOn("Hero_Rattletrap.Battery_Assault_Impact", hEnemy)
			local nImpactFX = ParticleManager:CreateParticle("particles/units/heroes/hero_rattletrap/rattletrap_battery_shrapnel.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
			ParticleManager:SetParticleControlEnt(nImpactFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_batAss_" .. RandomInt(1, 4), hParent:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(nImpactFX, 1, hEnemy, PATTACH_POINT_FOLLOW, "attach_hitloc", hEnemy:GetAbsOrigin(), true)
			ParticleManager:ReleaseParticleIndex(nImpactFX)
		end
	else
		local nFailFX = ParticleManager:CreateParticle("particles/units/heroes/hero_rattletrap/rattletrap_battery_shrapnel.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nFailFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_batAss_" .. RandomInt(1, 4), hParent:GetAbsOrigin(), true)
		ParticleManager:SetParticleControl(nFailFX, 1, hParent:GetAbsOrigin() + RandomVector(RandomInt(0, self.nRadius)))
		ParticleManager:ReleaseParticleIndex(nFailFX)
	end
end