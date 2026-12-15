LinkLuaModifier("modifier_centaur_horde_double_edge_slow",				"heroes/hero_centaur/centaur_horde_double_edge", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_centaur_horde_double_edge_buff",				"heroes/hero_centaur/centaur_horde_double_edge", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_centaur_horde_double_edge_damage_tracking",	"heroes/hero_centaur/centaur_horde_double_edge", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

centaur_horde_double_edge = class({})
--------------------------------------------------------------------------------

function centaur_horde_double_edge:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_centaur/centaur_double_edge.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_centaur/centaur_double_edge_phase.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_centaur/centaur_double_edge_body.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/centaur/centaur_ti9/centaur_double_edge_phase_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/centaur/centaur_ti9/centaur_double_edge_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/centaur/centaur_ti9/centaur_double_edge_body_ti9.vpcf", context)
end

--------------------------------------------------------------------------------

function centaur_horde_double_edge:Spawn()
	if IsServer() then
		self:InitCustomTexture()
		self.pPhase = "particles/units/heroes/hero_centaur/centaur_double_edge_phase.vpcf"
		self.pCast = "particles/units/heroes/hero_centaur/centaur_double_edge.vpcf"
		self.pBody = "particles/units/heroes/hero_centaur/centaur_double_edge_body.vpcf"
		self.pPreSound = "Hero_Centaur.DoubleEdge.Precast"
		self.pSound = "Hero_Centaur.DoubleEdge"
	end
end

--------------------------------------------------------------------------------

function centaur_horde_double_edge:GetIntrinsicModifierName()
	return "modifier_centaur_horde_double_edge_damage_tracking"
end

--------------------------------------------------------------------------------

function centaur_horde_double_edge:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function centaur_horde_double_edge:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pPhase = sIconToEffectPath[CustomEffects.texture][1]
		self.pCast = sIconToEffectPath[CustomEffects.texture][2]
		self.pBody = sIconToEffectPath[CustomEffects.texture][3]
		self.pPreSound = sIconToEffectPath[CustomEffects.texture][4]
		self.pSound = sIconToEffectPath[CustomEffects.texture][5]
	end
end

--------------------------------------------------------------------------------

function centaur_horde_double_edge:OnAbilityPhaseStart()
	if IsServer() then
		self:GetCaster():EmitSound(self.pPreSound)
		self.nPreCastFX = ParticleManager:CreateParticle(self.pPhase, PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
	end

	return true
end

--------------------------------------------------------------------------------

function centaur_horde_double_edge:OnAbilityPhaseInterrupted()
	if IsServer() then
		self:GetCaster():StopSound(self.pPreSound)
		ParticleManager:DestroyParticle(self.nPreCastFX, true)
	end
end

--------------------------------------------------------------------------------

function centaur_horde_double_edge:OnSpellStart(bNetherSwap)
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nRadius = self:GetSpecialValueFor("radius")
	local nDamage = self:GetSpecialValueFor("edge_damage")
	local flStrDamage = self:GetSpecialValueFor("strength_damage")
	local nShardSlowDuration = self:GetSpecialValueFor("shard_slow_duration")
	local nShardBuffDuration = self:GetSpecialValueFor("shard_str_duration")
	local nHits = 0

	local nFinalDamage = ((hCaster.GetStrength and hCaster:GetStrength() or 0) * flStrDamage / 100) + nDamage

	if self:GetSpecialValueFor("max_damage_increase_pct") > 0 then
		local hTracker = hCaster:FindModifierByName("modifier_centaur_horde_double_edge_damage_tracking")

		if hTracker and hTracker:GetStackCount() > 0 then
			nFinalDamage = nFinalDamage + math.min(hTracker:GetStackCount(), nFinalDamage * self:GetSpecialValueFor("max_damage_increase_pct") / 100)
		end

		hTracker:ClearDamage()
	end

	local vDirection = (hTarget:GetAbsOrigin() - hCaster:GetAbsOrigin()):Normalized()

	local hDamageTable = {
		victim = nil, 
		attacker = hCaster,
		damage = nFinalDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}
	
	if hTarget:TriggerSpellReflect(self) then return end
	hTarget:EmitSound(self.pSound)

	local nDoubleEdgeFX = ParticleManager:CreateParticle(self.pCast, PATTACH_CUSTOMORIGIN, hCaster)
	ParticleManager:SetParticleControlEnt(nDoubleEdgeFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", hCaster:GetOrigin(), true)
	ParticleManager:SetParticleControlEnt(nDoubleEdgeFX, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetOrigin(), true)
	ParticleManager:SetParticleControlEnt(nDoubleEdgeFX, 3, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetOrigin(), true)
	ParticleManager:SetParticleControlForward(nDoubleEdgeFX, 2, vDirection)
	ParticleManager:SetParticleControlForward(nDoubleEdgeFX, 3, vDirection)
	ParticleManager:SetParticleControlForward(nDoubleEdgeFX, 10, vDirection)
	ParticleManager:ReleaseParticleIndex(nDoubleEdgeFX)

	local nBodyFX = ParticleManager:CreateParticle(self.pBody, PATTACH_CUSTOMORIGIN, hCaster)
	ParticleManager:SetParticleControlEnt(nDoubleEdgeFX, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nBodyFX)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
		nHits = nHits + 1

		if hCaster:HasShard() then
			hEnemy:AddNewModifier(hCaster, self, "modifier_centaur_horde_double_edge_slow", {duration = nShardSlowDuration * (1 - hEnemy:GetStatusResistance())})
		end
	end

	hDamageTable.victim = hCaster
	hDamageTable.damage_flags = DOTA_DAMAGE_FLAG_NON_LETHAL
	ApplyDamage(hDamageTable)

	if hCaster:HasShard() then
		hCaster:AddNewModifier(hCaster, self, "modifier_centaur_horde_double_edge_buff", {duration = nShardBuffDuration, nHits = nHits})
	end

	if hCaster:GetName() == "npc_dota_hero_centaur" and RollPseudoRandomPercentage(75, 0, self) then
		EmitSoundOnEntityForPlayer("HordeCentaur.DoubleEdgeCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_centaur_horde_double_edge_slow = class({})

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_slow:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nSlow = hAbility:GetSpecialValueFor("shard_slow") * -1
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.nSlow
end


--------------------------------------------------------------------------------

modifier_centaur_horde_double_edge_buff = class({})

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_buff:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nStrengthBonusPct = hAbility:GetSpecialValueFor("shard_str_pct")
	self.nMaxStacks = hAbility:GetSpecialValueFor("shard_max_stacks")
	self.nBonusStrength = 0
	if IsServer() then
		local nStacks = math.min(self.nMaxStacks, math.max(kv.nHits, self:GetStackCount()))
		self:SetStackCount(nStacks)
		self:OnIntervalThink()

		self:StartIntervalThink(1)
	end
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_buff:OnRefresh(kv)
	if IsServer() then
		local nStacks = math.min(self.nMaxStacks, math.max(kv.nHits, self:GetStackCount()))
		self:SetStackCount(nStacks)
		self:OnIntervalThink()
	end
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_buff:OnIntervalThink()
	local hParent = self:GetParent()
	
	self.nBonusStrength = ((hParent.GetStrength and hParent:GetStrength() or 0) - self.nBonusStrength) * (self.nStrengthBonusPct * self:GetStackCount()) / 100
	hParent:CalculateStatBonus(true)
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_buff:GetModifierBonusStats_Strength()
	return self.nBonusStrength
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_buff:OnTooltip()
	return self.nStrengthBonusPct * self:GetStackCount()
end

--------------------------------------------------------------------------------

modifier_centaur_horde_double_edge_damage_tracking = class({})

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_damage_tracking:IsHidden()			return self:GetRemainingTime() <= 0 end
function modifier_centaur_horde_double_edge_damage_tracking:IsPurgable()		return false end
function modifier_centaur_horde_double_edge_damage_tracking:DestroyOnExpire()	return false end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_damage_tracking:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nStackDuration = hAbility:GetSpecialValueFor("stack_duration")
	self.nDamagePct = hAbility:GetSpecialValueFor("pct_of_incoming_damage_as_bonus") / 100

	if IsClient() then return end
	local nInterval = 0.2

	self.tDamageHistory = {}
	self.nDamageCounter = self.nDamageCounter or 0
	self.nMaxPosition = self.nStackDuration / nInterval

	if self.nStackDuration <= 0 then return end

	self:StartIntervalThink(nInterval)
	self:OnIntervalThink()
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_damage_tracking:OnIntervalThink()
	if #self.tDamageHistory >= self.nMaxPosition then
		table.remove(self.tDamageHistory, 1)
	end

	table.insert(self.tDamageHistory, self.nDamageCounter)
	self.nDamageCounter = 0

	self:UpdateDamage()
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_damage_tracking:UpdateDamage()
	local nDamage = 0

	for i = 1, #self.tDamageHistory do
		nDamage = nDamage + self.tDamageHistory[i]
	end

	self:SetStackCount(math.floor(nDamage))
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_damage_tracking:ClearDamage()
	self.nDamageCounter = 0

	for i = 1, #self.tDamageHistory do
		self.tDamageHistory[i] = 0
	end

	self:SetStackCount(0)
	self:SetDuration(-1, true)
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_damage_tracking:DeclareFunctions()
	if self:GetAbility():GetSpecialValueFor("stack_duration") > 0 then
		return {
			MODIFIER_EVENT_ON_TAKEDAMAGE,
			MODIFIER_PROPERTY_TOOLTIP
		}
	end

	return self.BaseClass.DeclareFunctions(self)
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_damage_tracking:OnTakeDamage(event)
	if IsClient() or event.unit ~= self:GetParent() or event.attacker == self:GetParent() then return end
	self.nDamageCounter = self.nDamageCounter + event.damage * self.nDamagePct

	self:SetDuration(self.nStackDuration, true)
	self:UpdateDamage()
end

--------------------------------------------------------------------------------

function modifier_centaur_horde_double_edge_damage_tracking:OnTooltip()
	local hCaster = self:GetCaster()
	local hAbility = self:GetAbility()

	local nFinalDamage = ((hCaster.GetStrength and hCaster:GetStrength() or 0) * hAbility:GetSpecialValueFor("strength_damage") / 100) + hAbility:GetSpecialValueFor("edge_damage")

	return math.min(self:GetStackCount(), nFinalDamage * hAbility:GetSpecialValueFor("max_damage_increase_pct") / 100)
end