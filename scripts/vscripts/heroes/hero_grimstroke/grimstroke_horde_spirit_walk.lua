LinkLuaModifier("modifier_grimstroke_horde_spirit_walk",	"heroes/hero_grimstroke/grimstroke_horde_spirit_walk", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

grimstroke_horde_spirit_walk = class({})

--------------------------------------------------------------------------------

function grimstroke_horde_spirit_walk:Precache( context )
	PrecacheResource("particle", "particles/status_fx/status_effect_grimstroke_ink_swell.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_grimstroke/grimstroke_cast_ink_swell.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_grimstroke/grimstroke_ink_swell_buff.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_grimstroke/grimstroke_ink_swell_aoe.vpcf", context)
end
--------------------------------------------------------------------------------

function grimstroke_horde_spirit_walk:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function grimstroke_horde_spirit_walk:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("buff_duration")
	local bResponded = false
	
	hTarget:AddNewModifier(hCaster, self, "modifier_grimstroke_horde_spirit_walk", {duration = flDuration})

	hTarget:EmitSound("Hero_Grimstroke.InkSwell.Cast")

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_cast_ink_swell.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))

	if hCaster:GetName() == "npc_dota_hero_grimstroke" then
		if hTarget == hCaster and RollPseudoRandomPercentage(50, 0, self) then
			EmitSoundOnEntityForPlayer("HordeGrimstroke.InkSwellSelf", hCaster, hCaster:GetPlayerOwnerID())
			bResponded = true
		elseif not bResponded and RollPseudoRandomPercentage(50, 0, self) then
			EmitSoundOnEntityForPlayer("HordeGrimstroke.InkSwellAny", hCaster, hCaster:GetPlayerOwnerID())
			bResponded = true
		elseif hTarget ~= hCaster and not bResponded and RollPseudoRandomPercentage(50, 0, self) then
			EmitSoundOnEntityForPlayer("HordeGrimstroke.InkSwellAlly", hCaster, hCaster:GetPlayerOwnerID())
		end
	end
end

-------------------------------------------------------------------------------------------------------------------------

modifier_grimstroke_horde_spirit_walk = class({})

function modifier_grimstroke_horde_spirit_walk:IsPurgable()		return true end

-------------------------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_spirit_walk:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()

	self.nMoveSpeed = hAbility:GetSpecialValueFor("movespeed_bonus_pct")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.nMaxDamage = hAbility:GetSpecialValueFor("max_damage")
	self.flMaxStun = hAbility:GetSpecialValueFor("max_stun")
	self.flDamagePerTick = hAbility:GetSpecialValueFor("damage_per_tick")
	self.flTickRate = hAbility:GetSpecialValueFor("tick_rate")
	self.flMaxStun = hAbility:GetSpecialValueFor("max_stun")
	self.nShardDamage = hAbility:GetSpecialValueFor("shard_damage")
	self.nShardHeal = hAbility:GetSpecialValueFor("shard_heal")
	self.nMaxInstances = math.ceil(hAbility:GetSpecialValueFor("max_threshold_duration") / self.flTickRate)

	if hCaster:HasShard() then
		self.flDamagePerTick = self.flDamagePerTick + (self.flDamagePerTick * self.nShardDamage / 100)
	end

	if IsServer() then
		local nInkSwellFX = ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_ink_swell_buff.vpcf", PATTACH_OVERHEAD_FOLLOW, hParent)
		ParticleManager:SetParticleControl(nInkSwellFX, 2, Vector(self.nRadius, 0, 0))
		ParticleManager:SetParticleControlEnt(nInkSwellFX, 3, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, hParent:GetAbsOrigin(), true)
		self:AddParticle(nInkSwellFX, false, false, -1, false, true)

		self.vHitEnemies = {}

		self.hDamageTable = {
			victim = nil,
			attacker = hCaster,
			damage = self.flDamagePerTick,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}

		self:StartIntervalThink(self.flTickRate)
		self:OnIntervalThink()
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_spirit_walk:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()
		local hCaster = self:GetCaster()
		local hAbility = self:GetAbility()
		local nHighestCount = 0
		local nTargets = 0

		if self:GetRemainingTime() > 0.2 then
			hParent:StopSound("Hero_Grimstroke.InkSwell.Cast")
		end

		if hParent and not hParent:IsNull() and hParent:IsAlive() then
			for _, nInstances in pairs(self.vHitEnemies) do
				if nInstances > nHighestCount then
					nHighestCount = nInstances
				end
			end

			self.hDamageTable.damage = nHighestCount * (self.nMaxDamage / self.nMaxInstances)
			local flStunDuration = nHighestCount * (self.flMaxStun / self.nMaxInstances)

			if hCaster:HasShard() then
				self.hDamageTable.damage = self.hDamageTable.damage + (self.hDamageTable.damage * self.nShardDamage / 100)
			end

			local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
			for _, hEnemy in pairs(hEnemies) do
				self.hDamageTable.victim = hEnemy
				ApplyDamage(self.hDamageTable)
				hEnemy:AddNewModifier(hCaster, hAbility, "modifier_stunned", {duration = flStunDuration * (1 - hEnemy:GetStatusResistance())})

				nTargets = nTargets + 1

				EmitSoundOn("Hero_Grimstroke.InkSwell.Target", hEnemy)
			end

			if hCaster:HasShard() then
				local flHeal = (self.hDamageTable.damage * nTargets) * self.nShardHeal / 100
				hParent:Heal(flHeal,  hCaster)

				hParent:Purge(false, true, false, true, true)
			end

			EmitSoundOn("Hero_Grimstroke.InkSwell.Stun", hParent)
			local nExplosionFX = ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_ink_swell_aoe.vpcf", PATTACH_ABSORIGIN, hParent)
			ParticleManager:SetParticleControl(nExplosionFX, 2, Vector(self.nRadius, self.nRadius, self.nRadius))
			ParticleManager:ReleaseParticleIndex(nExplosionFX)
		end

	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_spirit_walk:OnIntervalThink()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()
	local nTargets = 0

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		self.hDamageTable.victim = hEnemy
		ApplyDamage(self.hDamageTable)

		if not self.vHitEnemies[hEnemy:entindex()] then
			self.vHitEnemies[hEnemy:entindex()] = 1
		else
			self.vHitEnemies[hEnemy:entindex()] = math.min(self.vHitEnemies[hEnemy:entindex()] + 1, self.nMaxInstances)
		end

		EmitSoundOn("Hero_Grimstroke.InkSwell.Damage", hEnemy)
		local nTickFX = ParticleManager:CreateParticle("particles/units/heroes/hero_grimstroke/grimstroke_ink_swell_tick_damage.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nTickFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(nTickFX, 1, hEnemy, PATTACH_POINT_FOLLOW, "attach_hitloc", hEnemy:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(nTickFX)

		nTargets = nTargets + 1
	end

	if hCaster:HasShard() then
		local flHeal = (self.flDamagePerTick * nTargets) * self.nShardHeal / 100
		hParent:Heal(flHeal,  hCaster)
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_spirit_walk:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_spirit_walk:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_grimstroke_horde_spirit_walk:GetStatusEffectName()
	return "particles/status_fx/status_effect_grimstroke_ink_swell.vpcf"
end