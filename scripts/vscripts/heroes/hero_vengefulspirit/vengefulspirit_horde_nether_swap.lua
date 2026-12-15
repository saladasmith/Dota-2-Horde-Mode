LinkLuaModifier("modifier_vengefulspirit_horde_nether_swap",	"heroes/hero_vengefulspirit/vengefulspirit_horde_nether_swap", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

vengefulspirit_horde_nether_swap = class({})

--------------------------------------------------------------------------------

function vengefulspirit_horde_nether_swap:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_vengeful/vengeful_nether_swap.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_vengeful/vengeful_nether_swap_pink.vpcf", context)
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_nether_swap:CastFilterResultTarget( hTarget )
	if hTarget ~= nil and hTarget == self:GetCaster() then
		return UF_FAIL_CUSTOM
	end
	
	return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_COURIER, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, self:GetCaster():GetTeamNumber())
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_nether_swap:GetCustomCastErrorTarget( hTarget )
	return "#dota_hud_error_cant_cast_on_self"
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_nether_swap:GetCooldown(iLevel)
	if self:GetCaster():HasTalent("special_bonus_unique_vengeful_spirit_9") then
		return self.BaseClass.GetCooldown(self, iLevel) - self:GetCaster():GetTalentValue("special_bonus_unique_vengeful_spirit_9")
	else
		return self.BaseClass.GetCooldown(self, iLevel)
	end
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_nether_swap:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local vCasterOrigin = hCaster:GetAbsOrigin()
	local vTargetOrigin = hTarget:GetAbsOrigin()

	EmitSoundOn("Hero_VengefulSpirit.NetherSwap", hCaster)

	local nSwapFX = ParticleManager:CreateParticle("particles/units/heroes/hero_vengeful/vengeful_nether_swap.vpcf", PATTACH_ABSORIGIN, hCaster)
	ParticleManager:SetParticleControlEnt(nSwapFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", hCaster:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nSwapFX, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)

	local nPinkSwapFX = ParticleManager:CreateParticle("particles/units/heroes/hero_vengeful/vengeful_nether_swap_pink.vpcf", PATTACH_ABSORIGIN, hTarget)
	ParticleManager:SetParticleControlEnt(nPinkSwapFX, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nPinkSwapFX, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", hCaster:GetAbsOrigin(), true)

	if hCaster:HasTalent("special_bonus_unique_vengefulspirit_swap") then
		Timers:CreateTimer(0.35, function() self:CastTalent() end)
	end

	FindClearSpaceForUnit(hCaster, vTargetOrigin, true)
	FindClearSpaceForUnit(hTarget, vCasterOrigin, true)

	GridNav:DestroyTreesAroundPoint(vTargetOrigin, 300, false)
	GridNav:DestroyTreesAroundPoint(vCasterOrigin, 300, false)

	--------------------------------

	local flDuration = self:GetSpecialValueFor("damage_reduction_duration")
	local nDamage = self:GetSpecialValueFor("damage")

	local hDamageTable = {
		victim = hTarget, 
		attacker = hCaster,
		damage = nDamage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self
	}

	hCaster:AddNewModifier(hCaster, self, "modifier_vengefulspirit_horde_nether_swap", {duration = flDuration})

	if hTarget:GetTeamNumber() ~= hCaster:GetTeamNumber() then
		ApplyDamage(hDamageTable)
	else
		hTarget:AddNewModifier(hCaster, self, "modifier_vengefulspirit_horde_nether_swap", {duration = flDuration})
	end
end

--------------------------------------------------------------------------------

function vengefulspirit_horde_nether_swap:CastTalent()
	local hCaster = self:GetCaster()
	local hMissileAbility = hCaster:FindAbilityByName("vengefulspirit_horde_magic_missile")

	if not hMissileAbility then return end
	hCaster:SetCursorCastTarget(hCaster)
	hMissileAbility:OnSpellStart(true)
end

-------------------------------------------------------------------------------------------------------------------------

modifier_vengefulspirit_horde_nether_swap = class({})

function modifier_vengefulspirit_horde_nether_swap:IsPurgable()	return true end
-------------------------------------------------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_nether_swap:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nDamageReduction = hAbility:GetSpecialValueFor("damage_reduction") * -1
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_nether_swap:DeclareFunctions()
	return {MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_vengefulspirit_horde_nether_swap:GetModifierIncomingDamage_Percentage( params )
	return self.nDamageReduction
end