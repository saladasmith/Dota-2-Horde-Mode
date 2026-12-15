LinkLuaModifier("modifier_bloodseeker_horde_blood_mist", 			"heroes/hero_bloodseeker/bloodseeker_horde_blood_mist.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bloodseeker_horde_blood_mist_slow", 		"heroes/hero_bloodseeker/bloodseeker_horde_blood_mist.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bloodseeker_horde_blood_mist_barrier", 	"heroes/hero_bloodseeker/bloodseeker_horde_blood_mist.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bloodseeker_horde_blood_mist_passive", 	"heroes/hero_bloodseeker/bloodseeker_horde_blood_mist.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

bloodseeker_horde_blood_mist = class({})

--------------------------------------------------------------------------------

function bloodseeker_horde_blood_mist:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_bloodseeker/bloodseeker_scepter_blood_mist_aoe.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_bloodseeker/bloodseeker_scepter_blood_mist_spray_drips.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_bloodseeker/bloodseeker_scepter_blood_mist_spray_initial.vpcf", context)
end

--------------------------------------------------------------------------------

function bloodseeker_horde_blood_mist:Spawn()
	if IsServer() then
		self:SetLevel(1)
	end
end

--------------------------------------------------------------------------------

function bloodseeker_horde_blood_mist:OnInventoryContentsChanged()
	if IsServer() then
		if self:GetCaster():HasScepter() then
			self:SetHidden(false)
		end
	end
end

--------------------------------------------------------------------------------

function bloodseeker_horde_blood_mist:GetIntrinsicModifierName()
	return "modifier_bloodseeker_horde_blood_mist_passive"
end
 
--------------------------------------------------------------------------------

function bloodseeker_horde_blood_mist:OnToggle()
	local hCaster = self:GetCaster()

	if hCaster:HasModifier("modifier_bloodseeker_horde_blood_mist") then
		hCaster:RemoveModifierByName("modifier_bloodseeker_horde_blood_mist")
		StopSoundOn("Hero_Boodseeker.Bloodmist", hCaster)
	else
		hCaster:AddNewModifier(hCaster, self, "modifier_bloodseeker_horde_blood_mist", {duration = -1})
		EmitSoundOn("Hero_Boodseeker.Bloodmist", hCaster)
		self:UseResources(false, false, false, true)
		hCaster:StartGesture(self:GetCastAnimation())
	end
end

--------------------------------------------------------------------------------

modifier_bloodseeker_horde_blood_mist = modifier_bloodseeker_horde_blood_mist or class({})

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist:IsPurgable() 		return false end
function modifier_bloodseeker_horde_blood_mist:IsPurgeException()	return false end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist:OnCreated(params)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.flDamage = hAbility:GetSpecialValueFor("hp_cost_per_second")
	self.nMaxDamage = hAbility:GetSpecialValueFor("max_damage")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.flInterval = hAbility:GetSpecialValueFor("interval")

	self.nUpdateTick = 5
	self.nTicks = 0
	
	if IsServer() then
		local nAreaFX = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_scepter_blood_mist_aoe.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControl(nAreaFX, 1, Vector(self.nRadius, 0, 0))
		self:AddParticle(nAreaFX, false, false, -1, false, false)

		local nInitialFX = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_scepter_blood_mist_spray_initial.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nInitialFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
		self:AddParticle(nInitialFX, false, false, -1, false, false)

		self.hSelfDamage = {
			victim = hParent,
			attacker = hParent,
			damage = hParent:GetMaxHealth() * self.flDamage / 100,
			damage_type = hAbility:GetAbilityDamageType(),
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_NON_LETHAL,
			ability = hAbility
		}

		self:StartIntervalThink(self.flInterval)
		self:OnIntervalThink()

		self:SetHasCustomTransmitterData(true)
	end
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist:OnIntervalThink()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	self.nTicks = self.nTicks

	if self.nTicks >= self.nUpdateTick then
		self.nTicks = 0
		self.hSelfDamage.damage = hParent:GetMaxHealth() * self.flDamage / 100
	end

	if not hParent:IsMagicImmune() then
		ApplyDamage(self.hSelfDamage)
	end

	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hParent, hAbility, "modifier_bloodseeker_horde_blood_mist_slow", {duration = self.flInterval + 0.1})
	end
end

--------------------------------------------------------------------------------

modifier_bloodseeker_horde_blood_mist_passive = modifier_bloodseeker_horde_blood_mist_passive or class({})

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_passive:IsPurgable() return false end
function modifier_bloodseeker_horde_blood_mist_passive:IsHidden() return true end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_passive:DeclareFunctions()
	return {MODIFIER_EVENT_ON_HEAL_RECEIVED}
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_passive:OnHealReceived(event)
	if not IsServer() then return end
	local nGain = event.gain
	local hUnit = event.unit
	local hAbility = event.inflictor

	if hUnit ~= self:GetParent() or not hAbility or hAbility:GetCaster() ~= self:GetParent() then return end

	local nMaxHealth = hUnit:GetMaxHealth()
	local nOverheal = nGain - (nMaxHealth - hUnit:GetHealth())

	if nOverheal > 0 then
		hUnit:AddNewModifier(hUnit, self:GetAbility(), "modifier_bloodseeker_horde_blood_mist_barrier", {nOverheal = nOverheal})
		self:SendBuffRefreshToClients()
	end
end

--------------------------------------------------------------------------------

modifier_bloodseeker_horde_blood_mist_barrier = modifier_bloodseeker_horde_blood_mist_barrier or class({})

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_barrier:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_barrier:OnCreated(kv)
	local hAbility = self:GetAbility()

	local nInterval = hAbility:GetSpecialValueFor("decay_interval")
	self.nMaxShieldPct = hAbility:GetSpecialValueFor("shield_maxhp_pct") / 100
	self.nDecay = hAbility:GetSpecialValueFor("decay") / 100 * nInterval

	if not IsServer() then return end

	self.nShield = math.min(self:GetParent():GetMaxHealth() * self.nMaxShieldPct, kv.nOverheal)
	self:StartIntervalThink(nInterval)
	self:SetHasCustomTransmitterData(true)
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_barrier:OnRefresh(kv)
	if not IsServer() then return end

	self.nShield = math.min(self:GetParent():GetMaxHealth() * self.nMaxShieldPct, self.nShield + kv.nOverheal)
	self:SendBuffRefreshToClients()
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_barrier:OnIntervalThink()
	self.nShield = math.max(0, self.nShield - self:GetParent():GetMaxHealth() * self.nDecay)

	if self.nShield < 1 then
		self:Destroy()
		return
	end

	self:SendBuffRefreshToClients()
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_barrier:AddCustomTransmitterData()
	return {nShield = self.nShield}
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_barrier:HandleCustomTransmitterData(hData)
	self.nShield = hData.nShield
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_barrier:DeclareFunctions()
	return {MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT}
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_barrier:GetModifierIncomingDamageConstant(event)
	if IsServer() then
		local nDamage = event.damage
		local nReduction = -self.nShield

		self.nShield = math.max(0, self.nShield - nDamage)
		self:SendBuffRefreshToClients()

		return nReduction
	else
		return self.nShield
	end
end

--------------------------------------------------------------------------------


modifier_bloodseeker_horde_blood_mist_slow = modifier_bloodseeker_horde_blood_mist_slow or class({})

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_slow:IsPurgable() 		return false end
function modifier_bloodseeker_horde_blood_mist_slow:IsPurgeException()	return false end
function modifier_bloodseeker_horde_blood_mist_slow:RemoveOnDeath()		return true end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_slow:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	local flDamage = hAbility:GetSpecialValueFor("hp_cost_per_second")
	local nMaxDamage = hAbility:GetSpecialValueFor("max_damage")
	local flInterval = hAbility:GetSpecialValueFor("interval")
	self.nSlow = -hAbility:GetSpecialValueFor("movement_slow")

	if IsServer() then
		self.hDamageTable = {
			victim = hParent,
			attacker = self:GetCaster(),
			damage = math.min(hParent:GetMaxHealth() * flDamage / 100, nMaxDamage) * flInterval,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}

		self:StartIntervalThink(flInterval)
		self:OnIntervalThink()

		local nDripFX = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_scepter_blood_mist_spray_drips.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nDripFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
		self:AddParticle(nDripFX, true, false, -1, false, false)
	end
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_slow:OnIntervalThink()
	ApplyDamage(self.hDamageTable)
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_slow:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.nSlow
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist_slow:GetEffectName()
	return "particles/units/heroes/hero_bloodseeker/bloodseeker_scepter_blood_mist_spray_drips.vpcf"
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_blood_mist:GetModifierMoveSpeedBonus_Percentage()
	return PATTACH_ABSORIGIN_FOLLOW
end