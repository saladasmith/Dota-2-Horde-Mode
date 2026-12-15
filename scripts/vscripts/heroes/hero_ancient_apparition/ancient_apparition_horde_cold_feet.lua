LinkLuaModifier("modifier_ancient_apparition_horde_cold_feet", 			"heroes/hero_ancient_apparition/ancient_apparition_horde_cold_feet", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ancient_apparition_horde_cold_feet_freeze", 	"heroes/hero_ancient_apparition/ancient_apparition_horde_cold_feet", LUA_MODIFIER_MOTION_NONE)
------------------------------------------------------------------------------------------

ancient_apparition_horde_cold_feet = class({})

function ancient_apparition_horde_cold_feet:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_cold_feet.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_cold_feet_marker.vpcf", context)
end

------------------------------------------------------------------------------------------

function ancient_apparition_horde_cold_feet:GetAOERadius()
	local hIceBlast = self:GetCaster():FindAbilityByName("ancient_apparition_horde_ice_blast")
	local nBonusRadius = 0
	
	if hIceBlast then 
		nBonusRadius = hIceBlast:GetSpecialValueFor("cold_feet_aoe")
	end

	return self:GetSpecialValueFor("radius") + nBonusRadius
end

------------------------------------------------------------------------------------------

function ancient_apparition_horde_cold_feet:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetDuration()
	local nRadius = self:GetSpecialValueFor("radius")
	

	if hTarget:TriggerSpellAbsorb(self) then return 0 end

	EmitSoundOn("Hero_Ancient_Apparition.ColdFeetCast", hCaster)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), hTarget, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hCaster, self, "modifier_ancient_apparition_horde_cold_feet", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
	end 

	if hCaster:GetName() == "npc_dota_hero_ancient_apparition" and RollPseudoRandomPercentage(50, 0, self) then
		EmitSoundOnEntityForPlayer("HordeAncientApparition.ColdFeetCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

------------------------------------------------------------------------------------------

modifier_ancient_apparition_horde_cold_feet = class({})

function modifier_ancient_apparition_horde_cold_feet:IsPurgable() 		return true end
function modifier_ancient_apparition_horde_cold_feet:GetAttributes()	return 0 end
------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_cold_feet:OnCreated()
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	self.nBreakDistance = hAbility:GetSpecialValueFor("break_distance")
	self.flStunDuration = hAbility:GetSpecialValueFor("stun_duration")
	self.nMaxDuration = self:GetRemainingTime() - 0.15
	
	self.nTicks = 0
	self.vStartPosition = hParent:GetAbsOrigin()
	self.hInnate = hCaster:FindAbilityByName("ancient_apparition_horde_bone_chill")

	self.hDamageTable 	= {
		victim 			= hParent,
		damage 			= hAbility:GetSpecialValueFor("damage_per_second"),
		damage_type		= hAbility:GetAbilityDamageType(),
		attacker 		= hCaster,
		ability 		= hAbility
	}
	
	local nOriginMarker = ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_apparition_cold_feet_marker.vpcf", PATTACH_ABSORIGIN, hParent)
	self:AddParticle(nOriginMarker, false, false, -1, false, false)

	self:OnIntervalThink()
	self:StartIntervalThink(0.1)
end

------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_cold_feet:OnIntervalThink()
	local hInnate = self:GetCaster():FindAbilityByName("ancient_apparition_horde_bone_chill")

	local hParent = self:GetParent()

	if not hParent:IsAlive() then
		self:Destroy()
		return
	end

	if (hParent:GetAbsOrigin() - self.vStartPosition):Length2D() < self.nBreakDistance then
		if self.nTicks / 10 >= self.nMaxDuration then
			hParent:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_ancient_apparition_horde_cold_feet_freeze", {duration = self.flStunDuration * (1 - hParent:GetStatusResistance())})	
			self:Destroy()
		elseif self.nTicks % 10 == 0 then
			ApplyDamage(self.hDamageTable)
			if self.hInnate then self.hInnate:BoneChill(self:GetParent()) end
		end

		self.nTicks = self.nTicks + 1
	else
		self:Destroy()
	end
end

------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_cold_feet:GetEffectName()
	return "particles/units/heroes/hero_ancient_apparition/ancient_apparition_cold_feet.vpcf"
end

------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_cold_feet:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

------------------------------------------------------------------------------------------

modifier_ancient_apparition_horde_cold_feet_freeze = class({})

function modifier_ancient_apparition_horde_cold_feet_freeze:IsPurgable() 		return false end
function modifier_ancient_apparition_horde_cold_feet_freeze:IsPurgeException() 	return true end
------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_cold_feet_freeze:OnCreated(kv)
	EmitSoundOn("Hero_Ancient_Apparition.ColdFeetFreeze", self:GetParent())
end

------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_cold_feet_freeze:CheckState()
	local state = {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_FROZEN]	= true
	}
	
	return state
end

------------------------------------------------------------------------------------------


function modifier_ancient_apparition_horde_cold_feet_freeze:GetEffectName()
	return "particles/units/heroes/hero_ancient_apparition/ancient_apparition_cold_feet_frozen.vpcf"
end

------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_cold_feet_freeze:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end