LinkLuaModifier("modifier_nyx_assassin_horde_mind_flare", 			"heroes/hero_nyx_assassin/nyx_assassin_horde_mind_flare", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_nyx_assassin_horde_mind_flare_counter", 	"heroes/hero_nyx_assassin/nyx_assassin_horde_mind_flare", LUA_MODIFIER_MOTION_NONE)
require("libraries/popups")

--------------------------------------------------------------------------------

nyx_assassin_horde_mind_flare = class({})

--------------------------------------------------------------------------------

function nyx_assassin_horde_mind_flare:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_nyx_assassin/nyx_assassin_mana_burn.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_nyx_assassin/nyx_assassin_jolt.vpcf", context )
end

--------------------------------------------------------------------------------

function nyx_assassin_horde_mind_flare:GetIntrinsicModifierName()
	return "modifier_nyx_assassin_horde_mind_flare"
end

--------------------------------------------------------------------------------

function nyx_assassin_horde_mind_flare:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function nyx_assassin_horde_mind_flare:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nDamage = hCaster:GetMaxMana() * self:GetSpecialValueFor("max_mana_as_damage_pct") / 100
	local nRadius = self:GetSpecialValueFor("radius")

	local hDamageTable = {
		attacker = hCaster,
		damage = hCaster:GetMaxMana() * self:GetSpecialValueFor("max_mana_as_damage_pct") / 100,
		damage_type = self:GetAbilityDamageType(),
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		ability = self
	}

	EmitSoundOn("Hero_NyxAssassin.Jolt.Cast", hCaster)
	EmitSoundOn("Hero_NyxAssassin.Jolt.Target", hTarget)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.damage = nDamage + self:GetTargetEchoDamage(hEnemy)
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)

		local nManaBurnFX = ParticleManager:CreateParticle("particles/units/heroes/hero_nyx_assassin/nyx_assassin_mana_burn.vpcf", PATTACH_CUSTOMORIGIN, hEnemy)
		ParticleManager:SetParticleControlEnt(nManaBurnFX, 0, hEnemy, PATTACH_POINT_FOLLOW, "attach_hitloc", hEnemy:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(nManaBurnFX)

		local nJoltFX = ParticleManager:CreateParticle("particles/units/heroes/hero_nyx_assassin/nyx_assassin_jolt.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
		ParticleManager:SetParticleControlEnt(nJoltFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_mouth", Vector(0, 0, 0), true)
		ParticleManager:SetParticleControlEnt(nJoltFX, 1, hEnemy, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
		ParticleManager:ReleaseParticleIndex(nJoltFX)

		PopupManaBurn(hEnemy, math.floor(hDamageTable.damage))
	end

	if hCaster:GetName() == "npc_dota_hero_nyx_assassin" and RollPseudoRandomPercentage(30, 0, self) then
		EmitSoundOnEntityForPlayer("HordeNyx.ManaburnCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

function nyx_assassin_horde_mind_flare:GetTargetEchoDamage(hTarget)
	local nEchoDamage = 0
	local hModifier = hTarget:FindModifierByName("modifier_nyx_assassin_horde_mind_flare_counter")

	if hModifier then
		nEchoDamage = hTarget:FindModifierByName("modifier_nyx_assassin_horde_mind_flare_counter"):GetEchoDamage()
		Timers:CreateTimer(FrameTime(), function() hModifier:ClearDamage() end)
	end
	
	return nEchoDamage
end

--------------------------------------------------------------------------------

modifier_nyx_assassin_horde_mind_flare = class({})

function modifier_nyx_assassin_horde_mind_flare:IsPurgable()		return false end
function modifier_nyx_assassin_horde_mind_flare:IsPurgeException()	return false end

--------------------------------------------------------------------------------

function modifier_nyx_assassin_horde_mind_flare:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nEchoDuration = hAbility:GetSpecialValueFor("damage_echo_duration")

	if IsServer() then
		self:OnIntervalThink()
		self:StartIntervalThink(1)
	end
end

--------------------------------------------------------------------------------

function modifier_nyx_assassin_horde_mind_flare:DeclareFunctions()
	return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

--------------------------------------------------------------------------------

function modifier_nyx_assassin_horde_mind_flare:OnTakeDamage(event)
	if not IsServer() then return end

	local hAbility = self:GetAbility()
	local hAttacker = event.attacker
	local hTarget = event.unit
	local nDamage = event.damage
	
	if hAttacker ~= self:GetParent() or hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return
	end
	
	local hModifier = hTarget:AddNewModifier(hAttacker, hAbility, "modifier_nyx_assassin_horde_mind_flare_counter", {duration = self.nEchoDuration})

	if event.inflictor == hAbility then
		nDamage = math.max(0, nDamage - hModifier:GetEchoDamage())
	end

	hModifier.nDamageCounter = hModifier.nDamageCounter + nDamage
end

--------------------------------------------------------------------------------

modifier_nyx_assassin_horde_mind_flare_counter = class({})

--------------------------------------------------------------------------------

function modifier_nyx_assassin_horde_mind_flare_counter:IsHidden()		return true end
function modifier_nyx_assassin_horde_mind_flare_counter:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_nyx_assassin_horde_mind_flare_counter:OnCreated()
	if not IsServer() then return end

	local nInterval = 0.5

	self.tDamageHistory = {}
	self.nDamageCounter = self.nDamageCounter or 0
	self.nMaxPosition = self:GetAbility():GetSpecialValueFor("damage_echo_duration") / nInterval

	self:StartIntervalThink(nInterval)
	self:OnIntervalThink()
end

--------------------------------------------------------------------------------

function modifier_nyx_assassin_horde_mind_flare_counter:OnIntervalThink()
	if #self.tDamageHistory >= self.nMaxPosition then
		table.remove(self.tDamageHistory, 1)
	end

	table.insert(self.tDamageHistory, self.nDamageCounter)
	self.nDamageCounter = 0
end

--------------------------------------------------------------------------------

function modifier_nyx_assassin_horde_mind_flare_counter:GetEchoDamage()
	--PrintTable(self.tDamageHistory)
	local nDamage = 0

	for i = 1, #self.tDamageHistory do
		nDamage = nDamage + self.tDamageHistory[i]
	end

	return nDamage * self:GetAbility():GetSpecialValueFor("damage_echo_pct") / 100
end

--------------------------------------------------------------------------------

function modifier_nyx_assassin_horde_mind_flare_counter:ClearDamage()
	self.nDamageCounter = 0

	for i = 1, #self.tDamageHistory do
		self.tDamageHistory[i] = 0
	end
end