LinkLuaModifier("modifier_bounty_hunter_horde_shuriken_toss_slow", 	"heroes/hero_bounty_hunter/bounty_hunter_horde_shuriken_toss", LUA_MODIFIER_MOTION_NONE)
require("libraries/popups_alt")
---------------------------------------------------------------------------------------------------------------------

bounty_hunter_horde_shuriken_toss = class({})

---------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_suriken_toss.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_bounty_hunter.vsndevts", context)
end

---------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:Spawn()
	if IsClient() then return end
	self.Shuriken_Projectiles = {}
end

---------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:GetCastRange(vLocation, hTarget)
	if self:GetCaster():HasScepter() then
		return self:GetSpecialValueFor("scepter_cast_range")
	else
		return self.BaseClass.GetCastRange(self, vLocation, hTarget)
	end
end

---------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	self:LaunchShuriken(target, caster, self:GetSpecialValueFor("bounce_count"), {})

	if caster:GetName() == "npc_dota_hero_bounty_hunter" and RollPseudoRandomPercentage(25, 0, self) then
		EmitSoundOnEntityForPlayer("HordeBountyHunter.ShurikenTossCast", caster, caster:GetPlayerOwnerID())
	end
end

---------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:LaunchShuriken(hTarget, hOrigin, nBounces, hBouncedUnits)
	local hShuriken = {
		EffectName = "particles/units/heroes/hero_bounty_hunter/bounty_hunter_suriken_toss.vpcf",
		Ability = self,
		Source = hOrigin,
		bProvidesVision = false,
		Target = hTarget,
		iMoveSpeed = self:GetSpecialValueFor("speed"),
		bDodgeable = true,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
	}

	if hOrigin == self:GetCaster() then
		hShuriken.iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1
	end

	local nID = ProjectileManager:CreateTrackingProjectile(hShuriken)
	hOrigin:EmitSound("Hero_BountyHunter.Shuriken")

	self.Shuriken_Projectiles[nID] = {
		nBounces = nBounces,
		nTargetID = hTarget:entindex(),
		PassedUnits = {},
		BouncedUnits = hBouncedUnits
	}
end

---------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:OnProjectileThinkHandle(iProjectileHandle)
	if self:GetSpecialValueFor("passthrough_damage") <= 0 or not self.Shuriken_Projectiles[iProjectileHandle] then return end

	local hCaster = self:GetCaster()
	local vLoc = ProjectileManager:GetTrackingProjectileLocation(iProjectileHandle)
	local hMainTarget = EntIndexToHScript(self.Shuriken_Projectiles[iProjectileHandle]["nTargetID"])
	local nSlowDuration = self:GetSpecialValueFor("slow_duration")
	
	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vLoc, nil, self:GetSpecialValueFor("passthrough_width"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	local tDamageTable = {
		attacker = hCaster,
		victim = nil,
		damage = self:GetSpecialValueFor("bonus_damage"),
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	for _, hEnemy in pairs(hEnemies) do
		if hEnemy ~= hMainTarget and self.Shuriken_Projectiles[iProjectileHandle]["PassedUnits"][hEnemy:entindex()] ~= true then
			self.Shuriken_Projectiles[iProjectileHandle]["PassedUnits"][hEnemy:entindex()] = true

			tDamageTable.victim = hEnemy
			ApplyDamage(tDamageTable)

			hEnemy:AddNewModifier(hCaster, self, "modifier_bounty_hunter_horde_shuriken_toss_slow", {duration = nSlowDuration * (1 - hEnemy:GetStatusResistance())})
			hEnemy:EmitSound("Hero_BountyHunter.Shuriken.Impact")
		end
	end
end

---------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:OnProjectileHitHandle(hTarget, vLocation, iProjectileHandle)
	if not hTarget then
		return 0
	end

	self.Shuriken_Projectiles[iProjectileHandle]["BouncedUnits"][hTarget:entindex()] = true

	local hCaster = self:GetCaster()
	local bonus_damage = self:GetSpecialValueFor("bonus_damage")
	local nBouncesLeft = self.Shuriken_Projectiles[iProjectileHandle]["nBounces"]

	ApplyDamage({
		victim = hTarget,
		attacker = hCaster,
		damage = bonus_damage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	})

	hTarget:AddNewModifier(hCaster, self, "modifier_bounty_hunter_horde_shuriken_toss_slow", {duration = self:GetSpecialValueFor("slow_duration")})

	if hCaster:HasScepter() and hCaster:HasAbility("bounty_hunter_horde_jinada") then
		self:ApplyJinada(hTarget)
	end

	hTarget:EmitSound("Hero_BountyHunter.Shuriken.Impact")

	if nBouncesLeft > 0 then
		self:FindNextTarget(hTarget, iProjectileHandle, nBouncesLeft)
	end	
end

---------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:FindNextTarget(hOrigin, iProjectileHandle, nBouncesLeft)
	local hEnemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), hOrigin:GetAbsOrigin(), hOrigin, self:GetSpecialValueFor("bounce_aoe"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)

	for _, hEnemy in pairs(hEnemies) do
		if hEnemy ~= hOrigin and self.Shuriken_Projectiles[iProjectileHandle]["BouncedUnits"][hEnemy:entindex()] ~= true then
			self:LaunchShuriken(hEnemy, hOrigin, nBouncesLeft - 1, self.Shuriken_Projectiles[iProjectileHandle]["BouncedUnits"])
			break
		end
	end

	self:ClearID(iProjectileHandle)
end

---------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:ApplyJinada(hTarget)
	local hCaster = self:GetCaster()
	local hJinada = hCaster:FindAbilityByName("bounty_hunter_horde_jinada")

	if not hJinada:IsTrained() then return end

	local hJinadaMultiplier = self:GetSpecialValueFor("scepter_jinada_effect") / 100
	local nGoldSteal = math.floor(hJinada:GetSpecialValueFor("gold_steal") * hJinadaMultiplier)
	
    PlayerResource:ModifyGold(hCaster:GetPlayerID(), nGoldSteal, false, DOTA_ModifyGold_Unspecified)
	PopupNumbers(hTarget, "gold", Vector(255, 200, 33), 2.0, nGoldSteal, POPUP_SYMBOL_PRE_PLUS, nil)

	local nJinadaFX = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_jinada.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
    ParticleManager:SetParticleControlEnt(nJinadaFX, 0, hTarget, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(nJinadaFX, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc",  hCaster:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(nJinadaFX)
    EmitSoundOn("DOTA_Item.Hand_Of_Midas", hTarget)

	ApplyDamage({
		victim = hTarget,
		attacker = hCaster,
		damage = hJinada:GetSpecialValueFor("bonus_damage"),
		damage_type = DAMAGE_TYPE_PHYSICAL,
		ability = hJinada
	})
end

--------------------------------------------------------------------------------

function bounty_hunter_horde_shuriken_toss:ClearID(iProjectileHandle)
	if self.Shuriken_Projectiles[iProjectileHandle] then
		for i=0, #self.Shuriken_Projectiles[iProjectileHandle] do
			self.Shuriken_Projectiles[iProjectileHandle][i] = nil
		end
	end
	self.Shuriken_Projectiles[iProjectileHandle] = nil
end

--------------------------------------------------------------------------------

modifier_bounty_hunter_horde_shuriken_toss_slow = modifier_bounty_hunter_horde_shuriken_toss_slow or class({})

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_shuriken_toss_slow:OnCreated()
	self.nMoveSlow = -self:GetAbility():GetSpecialValueFor("slow")
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_shuriken_toss_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_shuriken_toss_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSlow
end