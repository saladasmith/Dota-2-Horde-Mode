LinkLuaModifier("modifier_sniper_horde_headshot", 	"heroes/hero_sniper/sniper_horde_headshot.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

sniper_horde_headshot = class({})

--------------------------------------------------------------------------------

function sniper_horde_headshot:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_luckyshot_disarm_cast.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_luckyshot_disarm_debuff.vpcf", context)
end

--------------------------------------------------------------------------------

function sniper_horde_headshot:GetIntrinsicModifierName()
    return "modifier_sniper_horde_headshot"
end

--------------------------------------------------------------------------------

modifier_sniper_horde_headshot = class({})

--------------------------------------------------------------------------------

function modifier_sniper_horde_headshot:IsPurgable()	return false end
function modifier_sniper_horde_headshot:IsHidden()		return true end

--------------------------------------------------------------------------------

function modifier_sniper_horde_headshot:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nChance = hAbility:GetSpecialValueFor("proc_chance")
	self.nDamage = hAbility:GetSpecialValueFor("damage")
	self.bTakeAim = false

	if self:GetParent():IsIllusion() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_sniper_horde_headshot:OnRefresh(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nChance = hAbility:GetSpecialValueFor("proc_chance")
	self.nDamage = hAbility:GetSpecialValueFor("damage")
end

--------------------------------------------------------------------------------

function modifier_sniper_horde_headshot:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

--------------------------------------------------------------------------------

function modifier_sniper_horde_headshot:GetModifierProcAttack_BonusDamage_Physical(params)
	if not IsServer() then return 0 end
	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()

	if not hAttacker or hAttacker ~= self:GetParent() or hAttacker:PassivesDisabled() or not hTarget or hTarget:IsBuilding() or hTarget:IsMagicImmune() or not hAbility then
		return 0
	end

	if not self.bTakeAim and not RollPseudoRandom(self.nChance, self) then
		return 0
	end

	local hMod = hTarget:AddNewModifier(hAttacker, hAbility, "modifier_stunned", {duration = hAbility:GetSpecialValueFor("stun_duration") * (1 - hTarget:GetStatusResistance())})

	local nHeadshotCasterFX = ParticleManager:CreateParticle("particles/units/heroes/hero_sniper/sniper_headshot_slow_caster.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker)
	ParticleManager:SetParticleControlEnt(nHeadshotCasterFX, 0, hAttacker, PATTACH_POINT_FOLLOW, "attach_hitloc", hAttacker:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nHeadshotCasterFX, 1, hAttacker, PATTACH_POINT_FOLLOW, "attach_hitloc", hAttacker:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nHeadshotCasterFX)

	local nHeadshotFX = ParticleManager:CreateParticle("particles/units/heroes/hero_sniper/sniper_headshot_slow.vpcf", PATTACH_OVERHEAD_FOLLOW, hTarget)
	
	if hMod and not hMod:IsNull() then
		hMod:AddParticle(nHeadshotFX, false, false, -1, false, false)
	else
		ParticleManager:DestroyParticle(nHeadshotFX, false)
		ParticleManager:ReleaseParticleIndex(nHeadshotFX)
	end

	EmitSoundOn("Hero_Sniper.Headshot", hTarget)

	return self.nDamage
end

--------------------------------------------------------------------------------

function modifier_sniper_horde_headshot:OnAbilityFullyCast(params)
	if IsServer() then
		local hAbility = params.ability
		local hUnit = params.unit

		if not hUnit or hUnit ~= self:GetParent() or not hAbility or hAbility:GetName() ~= "sniper_take_aim" then
			return 0
		end

		local hTakeAim = hUnit:FindAbilityByName("sniper_take_aim")

		if not hTakeAim then
			return 0
		end
		
		local flDuration = hTakeAim:GetSpecialValueFor("duration")

		self.bTakeAim = true

		Timers:CreateTimer(flDuration, function()
			self.bTakeAim = false
		end)
	end
end