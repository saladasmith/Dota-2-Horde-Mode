LinkLuaModifier("modifier_sven_horde_stormbolt_hide", 	"heroes/hero_sven/sven_horde_storm_bolt", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

sven_horde_storm_bolt = class({})

--------------------------------------------------------------------------------

function sven_horde_storm_bolt:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_sven/sven_spell_storm_bolt.vpcf", context )
end

--------------------------------------------------------------------------------

function sven_horde_storm_bolt:GetCastRange(vLocation, hTarget)
	if self:GetCaster():HasScepter() then 
		return self.BaseClass.GetCastRange(self, vLocation, hTarget) + self:GetSpecialValueFor("cast_range_bonus_scepter")
	else
		return self.BaseClass.GetCastRange(self, vLocation, hTarget)
	end
end

--------------------------------------------------------------------------------

function sven_horde_storm_bolt:GetManaCost(iLevel)
	if self:GetCaster():HasScepter() then 
		return self:GetSpecialValueFor("mana_cost_scepter")
	else
		return self.BaseClass.GetManaCost(self, iLevel)
	end
end

--------------------------------------------------------------------------------

function sven_horde_storm_bolt:GetBehavior()
	if self:GetCaster():HasScepter() then
		return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_AOE + DOTA_ABILITY_BEHAVIOR_IGNORE_BACKSWING + DOTA_ABILITY_BEHAVIOR_AUTOCAST
	else
		return self.BaseClass.GetBehavior(self)
	end
end

--------------------------------------------------------------------------------

function sven_horde_storm_bolt:GetAOERadius()
	return self:GetSpecialValueFor( "bolt_aoe" )
end

--------------------------------------------------------------------------------

function sven_horde_storm_bolt:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nSpeed = self:GetSpecialValueFor("bolt_speed")
	local nVision = self:GetSpecialValueFor("vision_radius")
	local bScepter = hCaster:HasScepter()

	local hStormBoltProjectile = {
		Source = hCaster,
		Target = hTarget,
		Ability = self,
		iMoveSpeed = nSpeed,
		EffectName = "particles/units/heroes/hero_sven/sven_spell_storm_bolt.vpcf",
		bDodgeable = true,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
		bProvidesVision = true,
		iVisionRadius = nVision,
		iVisionTeamNumber = hCaster:GetTeamNumber(),
		ExtraData = {
			bScepter = (bScepter and not self:GetAutoCastState())
		}
	}
	

	EmitSoundOn("Hero_Sven.StormBolt", hCaster)
	local nProjectileID = ProjectileManager:CreateTrackingProjectile(hStormBoltProjectile)

	if bScepter and not self:GetAutoCastState() then
		hCaster:AddNewModifier(hCaster, self, "modifier_sven_horde_stormbolt_hide", {duration = 10, nTargetID = hTarget:entindex()})
	end
end

--------------------------------------------------------------------------------

function sven_horde_storm_bolt:OnProjectileThink_ExtraData(vLocation, hExtra)
	local hCaster = self:GetCaster()
	local bScepter = ParseBool(hExtra.bScepter)

	if hCaster:HasModifier("modifier_sven_horde_stormbolt_hide") then
		hCaster:SetAbsOrigin(GetGroundPosition(vLocation, nil) + hCaster:GetRightVector() * 35 - hCaster:GetForwardVector() * 55)
	end
end

--------------------------------------------------------------------------------

function sven_horde_storm_bolt:OnProjectileHit_ExtraData(hTarget, vLocation, hExtra)
	if not hTarget or hTarget:TriggerSpellAbsorb(self) then
		self:CleanModifier()
		return 0
	end

	local hCaster = self:GetCaster()
	local nDamage = self:GetAbilityDamage()
	local nRadius = self:GetSpecialValueFor("bolt_aoe")
	local flStunDuration = self:GetSpecialValueFor("bolt_stun_duration")
	local bScepter = ParseBool(hExtra.bScepter)
	local bApplyScepterPurge = hCaster:HasScepter()
	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vLocation, nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

	if bScepter then
		nDamage = nDamage + self:GetSpecialValueFor("scepter_bonus_damage")
	end

	if hCaster:HasModifier("modifier_sven_horde_stormbolt_hide") then
		hCaster:RemoveModifierByName("modifier_sven_horde_stormbolt_hide")
		FindClearSpaceForUnit(hCaster, vLocation, true)
	end

	if hCaster:HasTalent("special_bonus_unique_sven_4") then
		flStunDuration = flStunDuration + hCaster:GetTalentValue("special_bonus_unique_sven_4")
	end

	local hDamageTable = {
		victim = nil, 
		attacker = hCaster,
		damage = nDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	EmitSoundOn("Hero_Sven.StormBoltImpact", hTarget)

	for _, hEnemy in pairs(hEnemies) do
		if not hEnemy:IsInvulnerable() and not hEnemy:IsOutOfGame() then
			if bApplyScepterPurge then
				hEnemy:Purge(true, false, false, false, false)
			end

			hDamageTable.victim = hEnemy
			ApplyDamage(hDamageTable)

			hEnemy:AddNewModifier(hCaster, self, "modifier_stunned", {duration = flStunDuration * (1 - hEnemy:GetStatusResistance())})
		end
	end
end

--------------------------------------------------------------------------------

function sven_horde_storm_bolt:CleanModifier()
	local hCaster = self:GetCaster()
	local hModifier = hCaster:FindModifierByName("modifier_sven_horde_stormbolt_hide")

	if hModifier then
		hModifier:Destroy()
	end
end

--------------------------------------------------------------------------------

modifier_sven_horde_stormbolt_hide = class({})

--------------------------------------------------------------------------------

function modifier_sven_horde_stormbolt_hide:IsHidden()			return true end
function modifier_sven_horde_stormbolt_hide:IsPurgable() 		return false end
function modifier_sven_horde_stormbolt_hide:IsPurgeException() 	return false end

--------------------------------------------------------------------------------

function modifier_sven_horde_stormbolt_hide:OnCreated(kv)
	if IsServer() then
		self.nTargetID = kv.nTargetID
	end
end

--------------------------------------------------------------------------------

function modifier_sven_horde_stormbolt_hide:CheckState()
	local hState = {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_UNTARGETABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
	}

	return hState
end

--------------------------------------------------------------------------------

function modifier_sven_horde_stormbolt_hide:DeclareFunctions()
	local hFunctions =  {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
		MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
		MODIFIER_EVENT_ON_PROJECTILE_DODGE
	}

	return hFunctions
end

--------------------------------------------------------------------------------

function modifier_sven_horde_stormbolt_hide:OnProjectileDodge(params)
	if IsServer() then
		if params.target:entindex() == self.nTargetID then
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_sven_horde_stormbolt_hide:GetOverrideAnimation()
	return ACT_DOTA_OVERRIDE_ABILITY_1
end

--------------------------------------------------------------------------------

function modifier_sven_horde_stormbolt_hide:GetModifierInvisibilityLevel()
	return 1.0
end