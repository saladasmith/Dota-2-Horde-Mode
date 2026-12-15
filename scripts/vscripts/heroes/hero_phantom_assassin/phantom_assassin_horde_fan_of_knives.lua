LinkLuaModifier("modifier_phantom_assassin_horde_fan_of_knives", 	"heroes/hero_phantom_assassin/phantom_assassin_horde_fan_of_knives", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

phantom_assassin_horde_fan_of_knives = class({})

function phantom_assassin_horde_fan_of_knives:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_phantom_assassin/phantom_assassin_shard_fan_of_knives.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_phantom_assassin/phantom_assassin_shard_fan_of_knives_dot.vpcf", context)
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_fan_of_knives:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_fan_of_knives:Spawn()
	if IsServer() then
		self:SetLevel(1)
	end
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_fan_of_knives:OnInventoryContentsChanged()
	local hCaster = self:GetCaster()

	if hCaster:HasShard() then
		self:SetHidden(false)
	end
end

--------------------------------------------------------------------------------

function phantom_assassin_horde_fan_of_knives:OnSpellStart()
	local hCaster = self:GetCaster()
	local iRadius = self:GetSpecialValueFor("radius")
	local nSpeed = self:GetSpecialValueFor("projectile_speed")
	local flDuration = self:GetSpecialValueFor("duration")
	local flMaxDuration = iRadius/nSpeed
	local nSteps = 5
	local iCurrentRadius = 0
	local hHitEnemies = {}

	EmitSoundOn("Hero_PhantomAssassin.FanOfKnives.Cast", hCaster)
	local nSpreadFX = ParticleManager:CreateParticle("particles/units/heroes/hero_phantom_assassin/phantom_assassin_shard_fan_of_knives.vpcf", PATTACH_ABSORIGIN, hCaster)

	Timers:CreateTimer(flMaxDuration/nSteps, function()
		iCurrentRadius = iCurrentRadius + iRadius / nSteps

		local hCurrentEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, iCurrentRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, hEnemy in pairs(hCurrentEnemies) do
			if hHitEnemies[hEnemy:entindex()] == nil then
				hHitEnemies[hEnemy:entindex()] = true

				EmitSoundOn("Hero_PhantomAssassin.Attack", hEnemy)
				
				hEnemy:AddNewModifier(hCaster, self, "modifier_phantom_assassin_horde_fan_of_knives", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
			end
		end
		if iCurrentRadius < iRadius then
			return flMaxDuration/nSteps
		else
			ParticleManager:DestroyParticle(nSpreadFX, false)
			ParticleManager:ReleaseParticleIndex(nSpreadFX)
		end
	end)

	
end

--------------------------------------------------------------------------------------------------

modifier_phantom_assassin_horde_fan_of_knives = class({})
function modifier_phantom_assassin_horde_fan_of_knives:IsPurgable()		return true end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_fan_of_knives:OnCreated(kv)
	if IsServer() then
		local hCaster = self:GetCaster()
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()
		local flDamagePercent = hAbility:GetSpecialValueFor("pct_health_damage_initial")
		local flDamage = hParent:GetMaxHealth() * flDamagePercent / 100

		local hDamageTable = {
			victim = hParent,
			attacker = hCaster,
			damage = flDamage,
			damage_type = hAbility:GetAbilityDamageType(),
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
			ability = hAbility
		}
		ApplyDamage(hDamageTable)

		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hParent, hDamageTable.damage, hCaster:GetPlayerOwner())

		local nKnivesFX = ParticleManager:CreateParticle("particles/units/heroes/hero_phantom_assassin/phantom_assassin_shard_fan_of_knives_dot.vpcf", PATTACH_CUSTOMORIGIN, nil)
		ParticleManager:SetParticleControlEnt(nKnivesFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
		self:AddParticle(nKnivesFX, false, false, -1, false, false)
	end
end

function modifier_phantom_assassin_horde_fan_of_knives:OnRefresh(kv)
	if IsServer() then
		local hCaster = self:GetCaster()
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()
		local flDamagePercent = hAbility:GetSpecialValueFor("pct_health_damage_initial")
		local flDamage = hParent:GetMaxHealth() * flDamagePercent / 100

		local hDamageTable = {
			victim = hParent,
			attacker = hCaster,
			damage = flDamage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}
		ApplyDamage(hDamageTable)

		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hParent, hDamageTable.damage, hCaster:GetPlayerOwner())
	end
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_fan_of_knives:CheckState()
	local state = {
		[MODIFIER_STATE_PASSIVES_DISABLED] = true
	}

	return state
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_fan_of_knives:ShouldUseOverheadOffset()
	return true
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_fan_of_knives:GetEffectName()
	return "particles/generic_gameplay/generic_break.vpcf"
end

--------------------------------------------------------------------------------

function modifier_phantom_assassin_horde_fan_of_knives:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end