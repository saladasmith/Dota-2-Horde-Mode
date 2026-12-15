LinkLuaModifier( "modifier_shadow_shaman_horde_shackles", 			"heroes/hero_shadow_shaman/shadow_shaman_horde_shackles", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_shadow_shaman_horde_shackles_effect", 	"heroes/hero_shadow_shaman/shadow_shaman_horde_shackles", LUA_MODIFIER_MOTION_NONE )

------------------------------------------------------------------------------------------------

shadow_shaman_horde_shackles = class({})

------------------------------------------------------------------------------------------------

function shadow_shaman_horde_shackles:Precache( context )
	PrecacheResource("particle", "particles/status_fx/status_effect_shaman_shackle.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_shadowshaman/shadowshaman_shackle.vpcf", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_shadowshaman.vsndevts", context )
end

------------------------------------------------------------------------------------------------

function shadow_shaman_horde_shackles:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

------------------------------------------------------------------------------------------------

function shadow_shaman_horde_shackles:OnSpellStart()
	local caster = self:GetCaster()
	local point = self:GetCursorPosition()
	local radius = self:GetSpecialValueFor("radius")
	local channel_time = self:GetChannelTime()
	--local bScepterActivated = false
	local bHasScepter = caster:HasScepter()
	local duration
	self.enemies = {}

	EmitSoundOn("Hero_ShadowShaman.Shackles.Cast", caster)

	local enemies = FindUnitsInRadius( self:GetCaster():GetTeam(), point, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	if #enemies > 0 then
		for _,enemy in pairs(enemies) do
			if bHasScepter then
				--bScepterActivated = true
				self:SummonWards(enemy)
			end

			duration = channel_time * (1 - enemy:GetStatusResistance())
			enemy:AddNewModifier(caster, self, "modifier_shadow_shaman_horde_shackles", {duration = duration})
			enemy:AddNewModifier(caster, self, "modifier_shadow_shaman_horde_shackles_effect", {duration = duration})
			table.insert(self.enemies, enemy)
		end
	else
		caster:Interrupt()
	end

	if caster:GetName() == "npc_dota_hero_shadow_shaman" and RollPseudoRandomPercentage(30, 0, self) then
		EmitSoundOnEntityForPlayer("HordeShadowShaman.ShacklesCast", caster, caster:GetPlayerOwnerID())
	end
end

------------------------------------------------------------------------------------------------

function shadow_shaman_horde_shackles:SummonWards(hTarget)
	local hCaster = self:GetCaster()
	local hSerpentAbility = hCaster:FindAbilityByName("shadow_shaman_mass_serpent_ward")

	if not hSerpentAbility or hSerpentAbility:GetLevel() < 1 then
		return
	end

	local sUnitName = "npc_dota_shadow_shaman_ward_" .. hSerpentAbility:GetLevel()

	local vOrigin = hTarget:GetAbsOrigin()
	local nDuration = self:GetSpecialValueFor("shard_ward_duration")
	local nDistance = self:GetSpecialValueFor("shard_ward_spawn_distance")

	local vFront = vOrigin + hTarget:GetForwardVector() * nDistance
	--local vBack = vOrigin + hTarget:GetForwardVector() * -nDistance
	--local vRight = vOrigin + hTarget:GetRightVector() * nDistance
	--local vLeft = vOrigin + hTarget:GetRightVector() * -nDistance

	local hOrder = {
		UnitIndex = nil,
		OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
		TargetIndex = hTarget:entindex(),
	}

	local hFrontWard = CreateUnitByName(sUnitName, vFront, true, hCaster, hCaster, hCaster:GetTeamNumber())
	hFrontWard:SetControllableByPlayer(hCaster:GetPlayerOwnerID(), true)
	hFrontWard:AddNewModifier(hCaster, hSerpentAbility, "modifier_shadow_shaman_serpent_ward", {duration = nDuration})
	hOrder.UnitIndex = hFrontWard:entindex()
	ExecuteOrderFromTable(hOrder)

	--[[local hBackWard = CreateUnitByName(sUnitName, vBack, true, hCaster, hCaster, hCaster:GetTeamNumber())
	hBackWard:SetControllableByPlayer(hCaster:GetPlayerOwnerID(), true)
	hBackWard:AddNewModifier(hCaster, hSerpentAbility, "modifier_shadow_shaman_serpent_ward", {duration = nDuration})
	hOrder.UnitIndex = hBackWard:entindex()
	ExecuteOrderFromTable(hOrder)

	local hRightWard = CreateUnitByName(sUnitName, vRight, true, hCaster, hCaster, hCaster:GetTeamNumber())
	hRightWard:SetControllableByPlayer(hCaster:GetPlayerOwnerID(), true)
	hRightWard:AddNewModifier(hCaster, hSerpentAbility, "modifier_shadow_shaman_serpent_ward", {duration = nDuration})
	hOrder.UnitIndex = hRightWard:entindex()
	ExecuteOrderFromTable(hOrder)

	local hLeftWard = CreateUnitByName(sUnitName, vLeft, true, hCaster, hCaster, hCaster:GetTeamNumber())
	hLeftWard:SetControllableByPlayer(hCaster:GetPlayerOwnerID(), true)
	hLeftWard:AddNewModifier(hCaster, hSerpentAbility, "modifier_shadow_shaman_serpent_ward", {duration = nDuration})
	hOrder.UnitIndex = hLeftWard:entindex()
	ExecuteOrderFromTable(hOrder)]]

end

------------------------------------------------------------------------------------------------

function shadow_shaman_horde_shackles:OnChannelFinish(bInterrupted)
	if #self.enemies > 0 then
		for _,enemy in pairs(self.enemies) do
			if enemy:HasModifier("modifier_shadow_shaman_horde_shackles") then
				enemy:FindModifierByName("modifier_shadow_shaman_horde_shackles"):Destroy()
			end
			if enemy:HasModifier("modifier_shadow_shaman_horde_shackles_effect") then
				enemy:FindModifierByName("modifier_shadow_shaman_horde_shackles_effect"):Destroy()
			end
		end
	end
end

------------------------------------------------------------------------------------------------------------------------------------------------
if modifier_shadow_shaman_horde_shackles == nil then modifier_shadow_shaman_horde_shackles = class({}) end


function modifier_shadow_shaman_horde_shackles:IsHidden()			return false end
function modifier_shadow_shaman_horde_shackles:IsPurgable()			return true end
function modifier_shadow_shaman_horde_shackles:RemoveOnDeath()		return true end
function modifier_shadow_shaman_horde_shackles:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_shadow_shaman_horde_shackles:OnCreated(params)
	self.tick_interval = self:GetAbility():GetSpecialValueFor("tick_interval")
	self.total_damage = self:GetAbility():GetSpecialValueFor("total_damage")
	self.channel_time = params.duration
	self.tick_damage = self.total_damage / (self.channel_time / self.tick_interval)
	self.parent = self:GetParent()

	EmitSoundOn("Hero_ShadowShaman.Shackles", self.parent)

	local shackleFx = ParticleManager:CreateParticle("particles/units/heroes/hero_shadowshaman/shadowshaman_shackle.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(shackleFx, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(shackleFx, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(shackleFx, 4, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(shackleFx, 5, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack2", self:GetCaster():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(shackleFx, 6, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
	self:AddParticle(shackleFx, true, false, -1, true, false)

	if not IsServer() then return end
	self.damageTable = {
		attacker = self:GetCaster(),
		victim = self:GetParent(),
		damage = self.tick_damage,
		damage_type = self:GetAbility():GetAbilityDamageType(),
		ability = self:GetAbility()
	}
	self:StartIntervalThink(self.tick_interval)
	self:OnIntervalThink()
end

function modifier_shadow_shaman_horde_shackles:OnDestroy()
	if IsServer() then
		if self.parent and not self.parent:IsNull() then
			StopSoundOn("Hero_ShadowShaman.Shackles", self.parent)
		end
	end
end

function modifier_shadow_shaman_horde_shackles:OnIntervalThink()
	ApplyDamage(self.damageTable)
end

function modifier_shadow_shaman_horde_shackles:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION
	}
end

function modifier_shadow_shaman_horde_shackles:CheckState()
	local state = {
		[MODIFIER_STATE_STUNNED] = true,
	}
	return state
end

function modifier_shadow_shaman_horde_shackles:GetOverrideAnimation( params )
	return ACT_DOTA_DISABLED
end

function modifier_shadow_shaman_horde_shackles:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_shadow_shaman_horde_shackles:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

------------------------------------------------------------------------------------------------------------------------------------------------
if modifier_shadow_shaman_horde_shackles_effect == nil then modifier_shadow_shaman_horde_shackles_effect = class({}) end


function modifier_shadow_shaman_horde_shackles_effect:IsHidden()			return true end
function modifier_shadow_shaman_horde_shackles_effect:IsPurgable()			return true end
function modifier_shadow_shaman_horde_shackles_effect:RemoveOnDeath()		return true end
function modifier_shadow_shaman_horde_shackles_effect:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_shadow_shaman_horde_shackles_effect:GetStatusEffectName()
	return "particles/status_fx/status_effect_shaman_shackle.vpcf"
end

function modifier_shadow_shaman_horde_shackles_effect:StatusEffectPriority()
	return MODIFIER_PRIORITY_ULTRA
end