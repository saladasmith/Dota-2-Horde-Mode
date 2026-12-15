LinkLuaModifier( "modifier_obsidian_destroyer_horde_astral_imprisonment", 			"heroes/hero_obsidian_destroyer/obsidian_destroyer_horde_astral_imprisonment", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_obsidian_destroyer_horde_astral_imprisonment_buff", 		"heroes/hero_obsidian_destroyer/obsidian_destroyer_horde_astral_imprisonment", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------


obsidian_destroyer_horde_astral_imprisonment = class({})
--------------------------------------------------------------------------------

function obsidian_destroyer_horde_astral_imprisonment:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_start.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_ring.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_end_dmg.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_end.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_dark_willow_shadow_realm.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/outworld_devourer/od_shards_exile/od_shards_exile_prison_start.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/outworld_devourer/od_shards_exile/od_shards_exile_prison.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/outworld_devourer/od_shards_exile/od_shards_exile_prison_ring.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/outworld_devourer/od_shards_exile_gold/od_shards_exile_prison_start_gold.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/outworld_devourer/od_shards_exile_gold/od_shards_exile_prison_gold.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/outworld_devourer/od_shards_exile_gold/od_shards_exile_prison_ring.vpcf", context)
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_astral_imprisonment:Spawn()
	if IsServer() then
		self:InitCustomTexture()
		self:OnInventoryContentsChanged()

		self.pStart = "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_start.vpcf"
		self.pPrison = "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison.vpcf"
		self.pRing = "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_ring.vpcf"
	end
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_astral_imprisonment:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_astral_imprisonment:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pStart = sIconToEffectPath[CustomEffects.texture][1]
		self.pPrison = sIconToEffectPath[CustomEffects.texture][2]
		self.pRing = sIconToEffectPath[CustomEffects.texture][3]
	end
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_astral_imprisonment:CastFilterResultTarget(hTarget)
	if IsServer() then
		if hTarget:IsBuilding() then
			return UF_FAIL_BUILDING
		end
		
		if hTarget:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
			if PlayerResource:IsDisableHelpSetForPlayerID(hTarget:GetPlayerOwnerID(), self:GetCaster():GetPlayerOwnerID()) then
				return UF_FAIL_DISABLE_HELP
			else
				return UF_SUCCESS
			end
		else
			return UF_SUCCESS
		end
	end
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_astral_imprisonment:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_astral_imprisonment:OnSpellStart()
	local hCaster = self:GetCaster()
	local hEquilibriumAbility = hCaster:FindAbilityByName("obsidian_destroyer_equilibrium")
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("duration_ally")
	local nFatigueDuration = self:GetSpecialValueFor("debuff_duration")

	if hTarget:GetTeamNumber() ~= hCaster:GetTeamNumber() then
		flDuration = self:GetSpecialValueFor("duration_enemy") * (1 - hTarget:GetStatusResistance())

		if nFatigueDuration > 0 then
			hTarget:AddNewModifier(hCaster, self, "modifier_obsidian_destroyer_mind_fatigue", {duration = nFatigueDuration * (1 - hTarget:GetStatusResistance())})
		end
	end

	hTarget:AddNewModifier(hCaster, self, "modifier_obsidian_destroyer_horde_astral_imprisonment", {duration = flDuration})

	EmitSoundOn("Hero_ObsidianDestroyer.AstralImprisonment.Cast", hTarget)

	if hCaster:GetName() == "npc_dota_hero_obsidian_destroyer" then
		EmitSoundOnEntityForPlayer("HordeOD.AstralImprisonmentCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

modifier_obsidian_destroyer_horde_astral_imprisonment = class({})

function modifier_obsidian_destroyer_horde_astral_imprisonment:RemoveOnDeath()	return false end

--------------------------------------------------------------------------------
function modifier_obsidian_destroyer_horde_astral_imprisonment:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	self.nManaStealPct = hAbility:GetSpecialValueFor("mana_capacity_steal")
	self.nManaStealDuration = hAbility:GetSpecialValueFor("mana_capacity_duration")
	self.nMaxManaSteal = hAbility:GetSpecialValueFor("max_mana_steal")
	self.nMinManaSteal = hAbility:GetSpecialValueFor("min_mana_steal")
	self.nRadius = hAbility:GetSpecialValueFor("radius")

	self.nShardMoveSpeed = (100 - hAbility:GetSpecialValueFor("shard_movement_speed")) * -1

	if IsServer() then
		self.hDamageTable = {
			ability = hAbility,
			victim = hParent,
			attacker = hCaster,
			damage = hAbility:GetSpecialValueFor("damage"),
			damage_type = DAMAGE_TYPE_MAGICAL
		}

		local nPrisonStartFX = ParticleManager:CreateParticle(self:GetAbility().pStart, PATTACH_WORLDORIGIN, nil)
		ParticleManager:SetParticleControl(nPrisonStartFX, 0, hParent:GetOrigin())
		ParticleManager:SetParticleControl(nPrisonStartFX, 1, hParent:GetOrigin())
		ParticleManager:ReleaseParticleIndex(nPrisonStartFX)

		if not hCaster:HasShard() or hCaster:GetTeamNumber() ~= hParent:GetTeamNumber() then
			hParent:AddNoDraw()

			local nPrisonFX = ParticleManager:CreateParticle(self:GetAbility().pPrison, PATTACH_WORLDORIGIN, nil)
			ParticleManager:SetParticleControl(nPrisonFX, 0, hParent:GetOrigin())
			ParticleManager:SetParticleControl(nPrisonFX, 1, Vector(self:GetRemainingTime(), 0, 0))
			self:AddParticle(nPrisonFX, false, false, -1, false, false)

			local nPrisonRingFX = ParticleManager:CreateParticleForTeam(self:GetAbility().pRing, PATTACH_WORLDORIGIN, nil, hCaster:GetTeamNumber())
			ParticleManager:SetParticleControl(nPrisonRingFX, 0, hParent:GetOrigin())
			self:AddParticle(nPrisonRingFX, false, false, -1, false, false)
		end

		EmitSoundOn("Hero_ObsidianDestroyer.AstralImprisonment", hParent)
	end
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment:OnDestroy()
	if not IsServer() then return end
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()
	local nMana = hParent:GetMaxMana()
	local flManaToSteal = 0

	flManaToSteal = math.max(math.min(nMana * self.nManaStealPct / 100, self.nMaxManaSteal), self.nMinManaSteal)

	if hParent:GetTeamNumber() ~= hCaster:GetTeamNumber() then
		hCaster:AddNewModifier(hCaster, self:GetAbility(), "modifier_obsidian_destroyer_horde_astral_imprisonment_buff", {duration = self.nManaStealDuration, mana = flManaToSteal})
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_end_dmg.vpcf", PATTACH_ABSORIGIN, hParent))
	elseif hCaster:HasShard() then
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_prison_end.vpcf", PATTACH_ABSORIGIN, hParent))
	end

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

	for _, hEnemy in pairs(hEnemies) do
		self.hDamageTable.victim = hEnemy
		ApplyDamage(self.hDamageTable)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hEnemy, self.hDamageTable.damage, nil)
	end
	
	if not hCaster:HasShard() or hCaster:GetTeamNumber() ~= hParent:GetTeamNumber() then
		hParent:RemoveNoDraw()
	end

	StopSoundOn("Hero_ObsidianDestroyer.AstralImprisonment", hParent)
	EmitSoundOnLocationWithCaster(hParent:GetOrigin(), "Hero_ObsidianDestroyer.AstralImprisonment.End", hCaster)
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment:CheckState()
	local hState = {}

	if self:GetCaster():HasShard() and self:GetParent():GetTeamNumber() == self:GetCaster():GetTeamNumber() then
		hState = {
			[MODIFIER_STATE_NO_HEALTH_BAR] = true,
			[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
			[MODIFIER_STATE_INVULNERABLE] = true,
			[MODIFIER_STATE_SILENCED] = true,
			[MODIFIER_STATE_UNTARGETABLE] = true,
			[MODIFIER_STATE_MUTED] = true,
			[MODIFIER_STATE_DISARMED] = true
		}
	else
		hState = {
			[MODIFIER_STATE_OUT_OF_GAME] = true,
			[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
			[MODIFIER_STATE_INVULNERABLE] = true,
			[MODIFIER_STATE_STUNNED] = true,
			[MODIFIER_STATE_SILENCED] = true
		}
	end

	return hState
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment:GetModifierMoveSpeedBonus_Percentage()
	if self:GetCaster():HasShard() and self:GetCaster():GetTeamNumber() == self:GetParent():GetTeamNumber() then
		return self.nShardMoveSpeed
	else
		return 0
	end
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment:GetStatusEffectName()
	return "particles/status_fx/status_effect_dark_willow_shadow_realm.vpcf"
end

--------------------------------------------------------------------------------

modifier_obsidian_destroyer_horde_astral_imprisonment_buff = class({})

function modifier_obsidian_destroyer_horde_astral_imprisonment_buff:IsPurgable()	return false end
function modifier_obsidian_destroyer_horde_astral_imprisonment_buff:RemoveOnDeath()	return true end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment_buff:OnCreated(kv)
	if IsServer() then
		local hAbility = self:GetAbility()
		local flDuration = hAbility:GetSpecialValueFor("mana_capacity_duration")
		local flValue = math.floor(kv.mana)
		
		self:SetStackCount(flValue)
		if self:GetParent().CalculateStatBonus then
			self:GetParent():CalculateStatBonus(true)
		end

		Timers:CreateTimer(flDuration, function()
			if self and not self:IsNull() then
				self:SetStackCount(self:GetStackCount() - flValue)
				if self:GetStackCount() <= 0 then
					self:Destroy()
				end
			end
		end)
	end
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment_buff:OnRefresh(kv)
	if IsServer() then
		local hAbility = self:GetAbility()
		local flDuration = hAbility:GetSpecialValueFor("mana_capacity_duration")
		local flValue = math.floor(kv.mana)

		self:SetStackCount(self:GetStackCount() + flValue)
		if self:GetParent().CalculateStatBonus then
			self:GetParent():CalculateStatBonus(true)
		end

		Timers:CreateTimer(flDuration, function()
			if self and not self:IsNull() then
				self:SetStackCount(self:GetStackCount() - flValue)
				if self:GetStackCount() <= 0 then
					self:Destroy()
				end
			end
		end)
	end
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment_buff:OnDestroy()
	if IsServer() then
		if self:GetParent().CalculateStatBonus then
			self:GetParent():CalculateStatBonus(true)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment_buff:DeclareFunctions()
	return {MODIFIER_PROPERTY_EXTRA_MANA_BONUS}
end


--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_astral_imprisonment_buff:GetModifierExtraManaBonus()
	return self:GetStackCount()
end