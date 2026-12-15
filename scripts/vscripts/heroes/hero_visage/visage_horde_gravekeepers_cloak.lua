visage_horde_gravekeepers_cloak = class({})
LinkLuaModifier("modifier_visage_horde_gravekeepers_cloak", 				"heroes/hero_visage/visage_horde_gravekeepers_cloak", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_visage_horde_gravekeepers_cloak_familiar", 		"heroes/hero_visage/visage_horde_gravekeepers_cloak", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_visage_horde_gravekeepers_cloak_stone_form", 		"heroes/hero_visage/visage_horde_gravekeepers_cloak", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_visage_horde_gravekeepers_cloak_stone_form_buff", "heroes/hero_visage/visage_horde_gravekeepers_cloak", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

function visage_horde_gravekeepers_cloak:GetIntrinsicModifierName()
	return "modifier_visage_horde_gravekeepers_cloak"
end

--------------------------------------------------------------------------------

function visage_horde_gravekeepers_cloak:GetBehavior()
	if self:GetCaster():HasShard() then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET
	else
		return self.BaseClass.GetBehavior(self)
	end
end

--------------------------------------------------------------------------------

function visage_horde_gravekeepers_cloak:GetCooldown(iLevel)
	if self:GetCaster():HasShard() then
		return self:GetSpecialValueFor("shard_cooldown")
	else
		return self.BaseClass.GetCooldown(self, iLevel)
	end
end

--------------------------------------------------------------------------------

function visage_horde_gravekeepers_cloak:GetManaCost(iLevel)
	if self:GetCaster():HasShard() then
		return self:GetSpecialValueFor("shard_mana_cost")
	else
		return self.BaseClass.GetManaCost(self, iLevel)
	end
end

--------------------------------------------------------------------------------

function visage_horde_gravekeepers_cloak:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function visage_horde_gravekeepers_cloak:OnSpellStart()
	local hCaster = self:GetCaster()
	local hStoneFormAbility = hCaster:FindAbilityByName("visage_summon_familiars_stone_form")

	if not hStoneFormAbility or not hStoneFormAbility:IsTrained() then return end

	local flDelay = hStoneFormAbility:GetSpecialValueFor("stun_delay")

	hCaster:AddNewModifier(hCaster, self, "modifier_visage_horde_gravekeepers_cloak_stone_form", {duration = flDelay})
end

--------------------------------------------------------------------------------

modifier_visage_horde_gravekeepers_cloak = class({})

function modifier_visage_horde_gravekeepers_cloak:IsPurgable()					return false end
--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak:IsAura()						return true end
function modifier_visage_horde_gravekeepers_cloak:IsAuraActiveOnDeath() 		return false end
function modifier_visage_horde_gravekeepers_cloak:GetAuraRadius()				return self.nRadius or self:GetAbility():GetSpecialValueFor("radius") end
function modifier_visage_horde_gravekeepers_cloak:GetAuraSearchFlags()			return DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED end
function modifier_visage_horde_gravekeepers_cloak:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_visage_horde_gravekeepers_cloak:GetAuraSearchType()			return DOTA_UNIT_TARGET_HERO end
function modifier_visage_horde_gravekeepers_cloak:GetModifierAura()				return "modifier_visage_horde_gravekeepers_cloak_familiar" end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak:GetAuraEntityReject(hTarget)
	if IsServer() then
		local hCaster = self:GetCaster()
		local hOwner = hTarget:GetOwner()

		if hCaster:PassivesDisabled() or not hOwner or not hOwner == hCaster or not string.find(hTarget:GetUnitName(), "visage_familiar") then
			return true
		end

		return false
	end
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak:OnCreated( kv )
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.nMaxLayers = hAbility:GetSpecialValueFor("max_layers")
	self.nDamageReduction = hAbility:GetSpecialValueFor("damage_reduction") * -1
	self.nRecoveryTime = hAbility:GetSpecialValueFor("recovery_time")
	self.nMinDamage = hAbility:GetSpecialValueFor("minimum_damage")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.nMaxDamageReduction = hAbility:GetSpecialValueFor("max_damage_reduction") * -1

	if hParent ~= self:GetCaster() then
		self.nMinDamage = 0
	end

	if IsServer() then
		self:SetStackCount(self.nMaxLayers)

		self.nCloakFX = ParticleManager:CreateParticle("particles/units/heroes/hero_visage/visage_cloak_ambient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		ParticleManager:SetParticleControl(self.nCloakFX, 2, Vector(1, 0, 0))
		ParticleManager:SetParticleControl(self.nCloakFX, 3, Vector(1, 0, 0))
		ParticleManager:SetParticleControl(self.nCloakFX, 4, Vector(1, 0, 0))
		ParticleManager:SetParticleControl(self.nCloakFX, 5, Vector(1, 0, 0))
		self:AddParticle(self.nCloakFX, false, false, -1, false, false)
	end
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak:OnRefresh( kv )
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.nMaxLayers = hAbility:GetSpecialValueFor("max_layers")
	self.nDamageReduction = hAbility:GetSpecialValueFor("damage_reduction") * -1
	self.nRecoveryTime = hAbility:GetSpecialValueFor("recovery_time")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.nMaxDamageReduction = hAbility:GetSpecialValueFor("max_damage_reduction") * -1
end


--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
	return funcs
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak:GetModifierIncomingDamage_Percentage(params)
	local flDamage = params.damage
	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()
	local nCurrentStacks = self:GetStackCount()

	if not hTarget or hTarget ~= self:GetParent() or hTarget == hAttacker or not hAbility then
		return 0
	end

	if hTarget:PassivesDisabled() or flDamage <= self.nMinDamage or nCurrentStacks < 1 then
		return 0
	end 

	self:DecrementStackCount()
	nCurrentStacks = nCurrentStacks - 1

	Timers:CreateTimer(self.nRecoveryTime, function()
		if self and not self:IsNull() then
			self:IncrementStackCount()
			self:UpdateVisuals()
		end
	end)
	
	self:UpdateVisuals()
	
	return math.max(self.nDamageReduction * (nCurrentStacks + 1), self.nMaxDamageReduction)
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak:UpdateVisuals()
	if IsServer() then
		for nCP = 2, 5 do
			if self:GetStackCount() >= nCP - 1 then
				ParticleManager:SetParticleControl(self.nCloakFX, nCP, Vector(1, 0, 0))
			else
				ParticleManager:SetParticleControl(self.nCloakFX, nCP, Vector(0, 0, 0))
			end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak:OnTooltip()
	return math.max(self.nDamageReduction * self:GetStackCount(), self.nMaxDamageReduction)
end

--------------------------------------------------------------------------------

modifier_visage_horde_gravekeepers_cloak_familiar = class({})

function modifier_visage_horde_gravekeepers_cloak_familiar:IsPurgable()					return false end


--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_familiar:OnCreated( kv )
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.nMaxLayers = hAbility:GetSpecialValueFor("max_layers")
	self.nDamageReduction = hAbility:GetSpecialValueFor("damage_reduction") * -1
	self.nRecoveryTime = hAbility:GetSpecialValueFor("recovery_time")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.nMaxDamageReduction = hAbility:GetSpecialValueFor("max_damage_reduction") * -1


	if IsServer() then
		self:StartIntervalThink(10)
		self:SetStackCount(self.nMaxLayers)
	end
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_familiar:OnRefresh( kv )
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.nMaxLayers = hAbility:GetSpecialValueFor("max_layers")
	self.nDamageReduction = hAbility:GetSpecialValueFor("damage_reduction") * -1
	self.nRecoveryTime = hAbility:GetSpecialValueFor("recovery_time")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.nMaxDamageReduction = hAbility:GetSpecialValueFor("max_damage_reduction") * -1
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_familiar:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_familiar:GetModifierIncomingDamage_Percentage(params)
	local flDamage = params.damage
	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()
	local nCurrentStacks = self:GetStackCount()

	if not hTarget or hTarget ~= self:GetParent() or hTarget == hAttacker or not hAbility then
		return 0
	end

	if nCurrentStacks < 1 then
		return 0
	end 

	self:DecrementStackCount()
	nCurrentStacks = nCurrentStacks - 1

	Timers:CreateTimer(self.nRecoveryTime, function() 
		if self and not self:IsNull() then
			self:IncrementStackCount()
		end
	end)

	return math.max(self.nDamageReduction * (nCurrentStacks + 1), self.nMaxDamageReduction)
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_familiar:OnTooltip()
	return math.max(self.nDamageReduction * self:GetStackCount(), self.nMaxDamageReduction)
end

--------------------------------------------------------------------------------

modifier_visage_horde_gravekeepers_cloak_stone_form = class({})

function modifier_visage_horde_gravekeepers_cloak_stone_form:IsPurgable()		return false end
function modifier_visage_horde_gravekeepers_cloak_stone_form:IsPurgeException()	return false end
function modifier_visage_horde_gravekeepers_cloak_stone_form:RemoveOnDeath()	return true end
--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form:OnCreated(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	local hStoneFormAbility = hParent:FindAbilityByName("visage_summon_familiars_stone_form")

	self.flDuration = hStoneFormAbility:GetSpecialValueFor("stone_duration")
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()

		if not hAbility or self:GetRemainingTime() > FrameTime() then
			return
		end

		hParent:AddNewModifier(hParent, hAbility, "modifier_visage_horde_gravekeepers_cloak_stone_form_buff", {duration = self.flDuration})
	end
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form:CheckState()
	return {[MODIFIER_STATE_ROOTED] = true}
end

--------------------------------------------------------------------------------

modifier_visage_horde_gravekeepers_cloak_stone_form_buff = class({})

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:IsPurgable()			return false end
function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:IsPurgeException()	return false end
function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:RemoveOnDeath()		return true end
--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:OnCreated(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	local hStoneFormAbility = hParent:FindAbilityByName("visage_summon_familiars_stone_form")
	local nRadius = hStoneFormAbility:GetSpecialValueFor("stun_radius")
	local nDamage = hStoneFormAbility:GetSpecialValueFor("stun_damage")
	local flStunDuration = hStoneFormAbility:GetSpecialValueFor("stun_duration")
	self.nFullDuration = math.ceil(self:GetRemainingTime())
	self.flRegen = hAbility:GetSpecialValueFor("shard_health_regen_pct") / self.nFullDuration

	

	EmitSoundOn("Visage_Familar.StoneForm.Cast", hParent)
	local nStoneFormFX = ParticleManager:CreateParticle("particles/units/heroes/hero_visage/visage_stone_form.vpcf", PATTACH_ABSORIGIN, hParent)
	self:AddParticle(nStoneFormFX, false, false, -1, false, false)

	if IsServer() then
		local hDamageTable = {
			attacker 		= hParent,
			victim 			= nil,
			damage 			= nDamage,
			damage_type		= DAMAGE_TYPE_MAGICAL,
			ability 		= hAbility
		}

		GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 350, true)

		local hEnemies = FindUnitsInRadius(hParent:GetTeam(), hParent:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			hEnemy:AddNewModifier(hParent, hAbility, "modifier_stunned", {duration = flStunDuration * (1 - hEnemy:GetStatusResistance())})
			EmitSoundOn("Visage_Familar.StoneForm.Stun", hEnemy)

			hDamageTable.victim = hEnemy
			ApplyDamage(hDamageTable)
		end

		self:StartIntervalThink(1)
	end
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:OnIntervalThink()
	self.nFullDuration = self.nFullDuration - 1

	local nTimerFX = ParticleManager:CreateParticle("particles/units/heroes/hero_visage/visage_stoneform_overhead_timer.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(nTimerFX, 1, Vector(0, self.nFullDuration, 0))
	ParticleManager:SetParticleControl(nTimerFX, 2, Vector(1, 0, 0))
	ParticleManager:ReleaseParticleIndex(nTimerFX)

	if IsServer() and self.nFullDuration <= 1 then
		self:GetVisualZDelta({})
		self:GetParent():FadeGesture( ACT_DOTA_CAST_ABILITY_3 )
	end
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
		MODIFIER_PROPERTY_VISUAL_Z_DELTA
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:CheckState()
	if self.nFullDuration > 1 then
		return {
			[MODIFIER_STATE_INVULNERABLE] = true,
			[MODIFIER_STATE_FROZEN] = true,
			[MODIFIER_STATE_STUNNED] = true
		}
	else
		return {
			[MODIFIER_STATE_INVULNERABLE] = true,
			[MODIFIER_STATE_STUNNED] = true,
		}
	end
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:GetModifierHealthRegenPercentage()
	return self.flRegen
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:GetVisualZDelta( params )
	if self.nFullDuration > 1 then
		return -125
	else
		return 0
	end
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:GetEffectName()
	return "particles/units/heroes/hero_visage/visage_stone_form_area_energy.vpcf"
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:GetEffectAttachType()
	return PATTACH_ABSORIGIN
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:GetStatusEffectName()
	return "particles/econ/items/effigies/status_fx_effigies/status_effect_statue_compendium_2014_dire.vpcf" -- doesnt work ayaya
end

--------------------------------------------------------------------------------

function modifier_visage_horde_gravekeepers_cloak_stone_form_buff:GetPriority()
	return MODIFIER_PRIORITY_SUPER_ULTRA
end

