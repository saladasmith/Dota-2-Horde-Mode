LinkLuaModifier("modifier_bane_horde_fiends_grip", 					"heroes/hero_bane/bane_horde_fiends_grip", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bane_horde_fiends_grip_effect", 			"heroes/hero_bane/bane_horde_fiends_grip", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bane_horde_fiends_grip_sound", 			"heroes/hero_bane/bane_horde_fiends_grip", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bane_horde_fiends_grip_illusion", 		"heroes/hero_bane/bane_horde_fiends_grip", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bane_horde_fiends_grip_effect_illusion", 	"heroes/hero_bane/bane_horde_fiends_grip", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

bane_horde_fiends_grip = class({})

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:Precache( context )
	PrecacheResource("particle", "particles/status_fx/status_effect_fiendsgrip.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_bane/bane_fiends_grip.vpcf", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_bane.vsndevts", context )
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:GetCastRange(vLocation, hTarget)
	local hCaster = self:GetCaster()

	if hCaster:HasScepter() then
		if hCaster:IsIllusion() then
			return self:GetSpecialValueFor("scepter_aoe") + 450
		else
			return self:GetSpecialValueFor("scepter_aoe")
		end
	else
		if hCaster:IsIllusion() then
			return self.BaseClass.GetCastRange(self, vLocation, hTarget) + 450
		else
			return self.BaseClass.GetCastRange(self, vLocation, hTarget)
		end
	end
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:GetCastPoint()
	if self:GetCaster():IsIllusion() then
		return 0
	else
		return self.BaseClass.GetCastPoint(self)
	end
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:CastFilterResult()
	if IsServer() then
		local hCaster = self:GetCaster()

		if hCaster:IsIllusion() then
			return UF_SUCCESS
		end

		if hCaster:HasScepter() then
			local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, self:GetSpecialValueFor("scepter_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
			if #hEnemies > 0 then
				return UF_SUCCESS
			else
				return UF_FAIL_CUSTOM
			end
		end
	end
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:CastFilterResultLocation(vLocation)
	if IsServer() then
		if self:GetCaster():IsIllusion() then
			return UF_SUCCESS
		end
		
		local hEnemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), vLocation, nil, self:GetSpecialValueFor("radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		if #hEnemies > 0 then
			return UF_SUCCESS
		else
			return UF_FAIL_CUSTOM
		end
	end
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:GetCustomCastErrorLocation(vLocation)
	return "#dota_hud_error_no_target"
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:GetCustomCastError()
	return "#dota_hud_error_no_target"
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:GetBehavior()
	if self:GetCaster():HasScepter() then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_CHANNELLED
	else
		return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_CHANNELLED
	end		
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:OnSpellStart()
	local hCaster = self:GetCaster()
	local vLocation = self:GetCursorPosition()
	local nRadius = self:GetSpecialValueFor("radius")
	local flChannelTime = self:GetChannelTime()
	local hEnemies = nil

	if hCaster:HasScepter() then
		nRadius = self:GetSpecialValueFor("scepter_aoe")
	end

	self.enemies = {}
	self.enemyIndexes = {}

	self.start = GameRules:GetGameTime() + flChannelTime

	
	if hCaster:HasScepter() then
		hEnemies = FindUnitsInRadius(hCaster:GetTeam(), hCaster:GetOrigin(), hCaster, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	else
		hEnemies = FindUnitsInRadius(hCaster:GetTeam(), vLocation, nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	end

	if #hEnemies > 0 then
		hCaster:AddNewModifier(hCaster, self, "modifier_bane_horde_fiends_grip_sound", {duration = flChannelTime})
		for _, hEnemy in pairs(hEnemies) do
			if hCaster:IsIllusion() then
				hEnemy:AddNewModifier(hCaster, self, "modifier_bane_horde_fiends_grip_illusion", {duration = flChannelTime * (1 - hEnemy:GetStatusResistance())})
				hEnemy:AddNewModifier(hCaster, self, "modifier_bane_horde_fiends_grip_effect_illusion", {duration = flChannelTime * (1 - hEnemy:GetStatusResistance())})
			else
				hEnemy:AddNewModifier(hCaster, self, "modifier_bane_horde_fiends_grip", {duration = flChannelTime * (1 - hEnemy:GetStatusResistance())})
				hEnemy:AddNewModifier(hCaster, self, "modifier_bane_horde_fiends_grip_effect", {duration = flChannelTime * (1 - hEnemy:GetStatusResistance())})
			end
			table.insert(self.enemies, hEnemy)
			self.enemyIndexes[hEnemy:entindex()] = true
		end
	else
		if hCaster:IsRealHero() then
			hCaster:Interrupt()
		end
	end


	if hCaster:HasShard() and not hCaster:IsIllusion() and not self:IsStolen() then
		local flShardDuration = self:GetSpecialValueFor("shard_illusion_duration")
		local nOutgoing = self:GetSpecialValueFor("shard_illusion_damage_outgoing")
		local nIncoming = self:GetSpecialValueFor("shard_illusion_damage_incoming")
		local nOrderType = DOTA_UNIT_ORDER_CAST_POSITION
		local hParams = {
			outgoing_damage = nOutgoing - 100,
			incoming_damage = nIncoming - 100,
			bounty_base = 0,
	        bounty_growth = 0,
	        outgoing_damage_structure = nOutgoing - 100,
	        outgoing_damage_roshan = nOutgoing - 100,
	        duration = flShardDuration
		}

		if hCaster:HasScepter() then
			nOrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET
		end
		
		local hIllusions = CreateIllusions(hCaster, hCaster, hParams, 1, 0, false, true)
		local hIllusion = hIllusions[1]

		FindClearSpaceForUnit(hIllusion, hCaster:GetAbsOrigin() + hCaster:GetRightVector() * 400, true)
		hIllusion:FaceTowards(vLocation)
		hIllusion:Hold()
		hIllusion:Stop()
		hIllusion:AddNewModifier(hIllusion, self, "modifier_bane_fiends_grip_illusion", {duration = flShardDuration + 5})

		local hIllusionAbility = hIllusion:FindAbilityByName("bane_horde_fiends_grip")
		local hOrder = {
			UnitIndex = hIllusion:entindex(),
			OrderType = nOrderType,
			Position = vLocation,
			AbilityIndex = hIllusionAbility:entindex(),
			Queue = false
		}

		Timers:CreateTimer(FrameTime() * 2, function()
			ExecuteOrderFromTable(hOrder)
		end)

		Timers:CreateTimer(FrameTime() * 4, function()
			if hIllusion and not hIllusion:IsNull() and IsValidEntity(hIllusion) and hIllusion:IsAlive() then
				hIllusion:AddNewModifier(hIllusion, self, "modifier_bane_fiends_grip_illusion_can_only_channel", {duration = flShardDuration + 5})
			end
		end)
	end

	if hCaster:GetName() == "npc_dota_hero_bane" and RollPseudoRandomPercentage(75, 0, self) then
		EmitSoundOnEntityForPlayer("HordeBane.FriendsGripCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:OnChannelThink(flInterval)
	local hCaster = self:GetCaster()

	if hCaster:HasScepter() and GameRules:GetGameTime() - self.start < 0 then
		local nRadius = self:GetCastRange(hCaster:GetAbsOrigin(), nil)
		local flRemainingDuration = (GameRules:GetGameTime() - self.start) * -1
		local hEnemies = FindUnitsInRadius( hCaster:GetTeam(), hCaster:GetOrigin(), hCaster, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )

		for _, hEnemy in pairs(hEnemies) do
			if not self.enemyIndexes[hEnemy:entindex()] then
				local flFinalDuration =  flRemainingDuration * (1 - hEnemy:GetStatusResistance())
				if hCaster:IsIllusion() then
					if not hEnemy:HasModifier("modifier_bane_horde_fiends_grip_illusion") then
						hEnemy:AddNewModifier(hCaster, self, "modifier_bane_horde_fiends_grip_illusion", {duration = flFinalDuration})
						hEnemy:AddNewModifier(hCaster, self, "modifier_bane_horde_fiends_grip_effect_illusion", {duration = flFinalDuration})
						table.insert(self.enemies, hEnemy)
						self.enemyIndexes[hEnemy:entindex()] = true
					end
				else
					if not hEnemy:HasModifier("modifier_bane_horde_fiends_grip") then
						hEnemy:AddNewModifier(hCaster, self, "modifier_bane_horde_fiends_grip", {duration = flFinalDuration})
						hEnemy:AddNewModifier(hCaster, self, "modifier_bane_horde_fiends_grip_effect", {duration = flFinalDuration})
						table.insert(self.enemies, hEnemy)
						self.enemyIndexes[hEnemy:entindex()] = true
					end
				end
			end
		end
	end
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:OnChannelFinish(bInterrupted)
	local hCaster = self:GetCaster()

	if hCaster:HasModifier("modifier_bane_horde_fiends_grip_sound") then
		hCaster:FindModifierByName("modifier_bane_horde_fiends_grip_sound"):Destroy()
	end

	if #self.enemies > 0 then
		for _, hEnemy in pairs(self.enemies) do
			if hEnemy and not hEnemy:IsNull() and IsValidEntity(hEnemy) and hEnemy:IsAlive() then
				if hCaster:IsIllusion() then
					if hEnemy:HasModifier("modifier_bane_horde_fiends_grip_illusion") then
						hEnemy:FindModifierByName("modifier_bane_horde_fiends_grip_illusion"):Destroy()
					end
					if hEnemy:HasModifier("modifier_bane_horde_fiends_grip_effect_illusion") then
						hEnemy:FindModifierByName("modifier_bane_horde_fiends_grip_effect_illusion"):Destroy()
					end
				else
					if hEnemy:HasModifier("modifier_bane_horde_fiends_grip") then
						hEnemy:FindModifierByName("modifier_bane_horde_fiends_grip"):Destroy()
					end
					if hEnemy:HasModifier("modifier_bane_horde_fiends_grip_effect") then
						hEnemy:FindModifierByName("modifier_bane_horde_fiends_grip_effect"):Destroy()
					end
				end
			end
		end
	end
	self:ClearEnemyArrays()
end

--------------------------------------------------------------------------------

function bane_horde_fiends_grip:ClearEnemyArrays()
	for i=0, #self.enemies do
		self.enemies[i] = nil
	end

	for j=0, #self.enemyIndexes do
		self.enemyIndexes[j] = nil
	end

	self.enemies = nil
	self.enemyIndexes = nil
end

-------------------------------------------------------------------------------------------------------------------------

if modifier_bane_horde_fiends_grip == nil then modifier_bane_horde_fiends_grip = class({}) end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:IsHidden()				return false end
function modifier_bane_horde_fiends_grip:IsPurgable()			return true end
function modifier_bane_horde_fiends_grip:RemoveOnDeath()		return true end
function modifier_bane_horde_fiends_grip:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:OnCreated(params)
	local hAbility = self:GetAbility()

	self.fiend_grip_tick_interval = hAbility:GetSpecialValueFor("fiend_grip_tick_interval")
	self.fiend_grip_damage = hAbility:GetSpecialValueFor("fiend_grip_damage")
	self.fiend_grip_mana_drain = hAbility:GetSpecialValueFor("fiend_grip_mana_drain")
	self.channel_time = params.duration
	self.tick_damage = self.fiend_grip_damage * self.fiend_grip_tick_interval
	self.tick_mana = self:GetParent():GetMaxMana() * self.fiend_grip_mana_drain / 100
	self.parent = self:GetParent()

	if IsServer() then
		EmitSoundOn("Hero_Bane.FiendsGrip", self.parent)
		local nGripFX = ParticleManager:CreateParticle("particles/units/heroes/hero_bane/bane_fiends_grip.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		self:AddParticle(nGripFX, true, false, -1, true, false)

		self.damageTable = {
			attacker = self:GetCaster(),
			victim = self:GetParent(),
			damage = self.tick_damage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}
		self:StartIntervalThink(self.fiend_grip_tick_interval)
		self:OnIntervalThink()
	end
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:OnDestroy()
	if IsServer() then
		StopSoundOn("Hero_Bane.FiendsGrip", self.parent)
	end
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:OnIntervalThink()
	ApplyDamage(self.damageTable)
	self:GetParent():Script_ReduceMana(self.tick_mana, self:GetAbility())

	self:GetCaster():GiveMana(self.tick_mana)
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

function modifier_bane_horde_fiends_grip:CheckState()
	return {[MODIFIER_STATE_STUNNED] = true}
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:OnTooltip()
	return self.fiend_grip_mana_drain
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:OnTooltip2()
	return self.fiend_grip_tick_interval
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:GetOverrideAnimation( params )
	return ACT_DOTA_FLAIL
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

-------------------------------------------------------------------------------------------------------------------------

if modifier_bane_horde_fiends_grip_effect == nil then modifier_bane_horde_fiends_grip_effect = class({}) end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_effect:IsHidden()			return true end
function modifier_bane_horde_fiends_grip_effect:IsPurgable()		return true end
function modifier_bane_horde_fiends_grip_effect:RemoveOnDeath()		return true end
function modifier_bane_horde_fiends_grip_effect:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_effect:GetStatusEffectName()
	return "particles/status_fx/status_effect_fiendsgrip.vpcf"
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_effect:StatusEffectPriority()
	return MODIFIER_PRIORITY_ULTRA
end

-------------------------------------------------------------------------------------------------------------------------

if modifier_bane_horde_fiends_grip_sound == nil then modifier_bane_horde_fiends_grip_sound = class({}) end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_sound:IsHidden()			return true end
function modifier_bane_horde_fiends_grip_sound:IsPurgable()			return true end
function modifier_bane_horde_fiends_grip_sound:RemoveOnDeath()		return true end
function modifier_bane_horde_fiends_grip_sound:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_sound:OnCreated(params)
	EmitSoundOn("Hero_Bane.FiendsGrip.Cast", self:GetParent())
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_sound:OnDestroy()
	if IsServer() then
		StopSoundOn("Hero_Bane.FiendsGrip.Cast", self:GetParent())
	end
end

-------------------------------------------------------------------------------------------------------------------------

if modifier_bane_horde_fiends_grip_illusion == nil then modifier_bane_horde_fiends_grip_illusion = class({}) end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:IsHidden()			return false end
function modifier_bane_horde_fiends_grip_illusion:IsPurgable()			return true end
function modifier_bane_horde_fiends_grip_illusion:RemoveOnDeath()		return true end
function modifier_bane_horde_fiends_grip_illusion:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:OnCreated(params)
	local hAbility = self:GetAbility()

	self.fiend_grip_tick_interval = hAbility:GetSpecialValueFor("fiend_grip_tick_interval")
	self.fiend_grip_damage = hAbility:GetSpecialValueFor("fiend_grip_damage")
	self.fiend_grip_mana_drain = hAbility:GetSpecialValueFor("fiend_grip_mana_drain")
	self.channel_time = params.duration
	self.tick_damage = self.fiend_grip_damage * self.fiend_grip_tick_interval
	self.tick_mana = self:GetParent():GetMaxMana() * self.fiend_grip_mana_drain / 100
	self.parent = self:GetParent()

	EmitSoundOn("Hero_Bane.FiendsGrip", self.parent)
	local nGripFX = ParticleManager:CreateParticle("particles/units/heroes/hero_bane/bane_fiends_grip.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	self:AddParticle(nGripFX, true, false, -1, true, false)

	if IsServer() then
		self.damageTable = {
			attacker = self:GetCaster(),
			victim = self:GetParent(),
			damage = self.tick_damage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}
		self:StartIntervalThink(self.fiend_grip_tick_interval)
		self:OnIntervalThink()
	end
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:OnDestroy()
	if IsServer() then
		StopSoundOn("Hero_Bane.FiendsGrip", self:GetParent())
	end
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:OnIntervalThink()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	ApplyDamage(self.damageTable)
	self.parent:Script_ReduceMana(self.tick_mana, self:GetAbility())

	if hCaster:IsAlive() then
		hCaster:GiveMana(self.tick_mana)
	end
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:CheckState()
	return {[MODIFIER_STATE_STUNNED] = true}
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:OnTooltip()
	return self.fiend_grip_mana_drain
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:OnTooltip2()
	return self.fiend_grip_tick_interval
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:GetOverrideAnimation( params )
	return ACT_DOTA_FLAIL
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_illusion:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

-------------------------------------------------------------------------------------------------------------------------

if modifier_bane_horde_fiends_grip_effect_illusion == nil then modifier_bane_horde_fiends_grip_effect_illusion = class({}) end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_effect_illusion:IsHidden()				return true end
function modifier_bane_horde_fiends_grip_effect_illusion:IsPurgable()			return true end
function modifier_bane_horde_fiends_grip_effect_illusion:RemoveOnDeath()		return true end
function modifier_bane_horde_fiends_grip_effect_illusion:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

-------------------------------------------------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_effect_illusion:GetStatusEffectName()
	return "particles/status_fx/status_effect_fiendsgrip.vpcf"
end

--------------------------------------------------------------------------------

function modifier_bane_horde_fiends_grip_effect_illusion:StatusEffectPriority()
	return MODIFIER_PRIORITY_ULTRA
end