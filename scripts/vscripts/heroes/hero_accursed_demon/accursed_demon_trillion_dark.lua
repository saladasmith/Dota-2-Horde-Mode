LinkLuaModifier("modifier_accursed_demon_trillion_dark", 	"heroes/hero_accursed_demon/accursed_demon_trillion_dark.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

accursed_demon_trillion_dark = class({})

--------------------------------------------------------------------------------

function accursed_demon_trillion_dark:Precache( context )
    PrecacheResource("particle", "particles/accursed_demon/accursed_demon_demon_edge_buff.vpcf", context)
end

--------------------------------------------------------------------------------

function accursed_demon_trillion_dark:Spawn()
	if IsServer() then
		self.Orb_Projectiles = {}
		self:SetLevel(1)
		self:SetActivated(false)
	end
end

--------------------------------------------------------------------------------

function accursed_demon_trillion_dark:OnInventoryContentsChanged()
	if self:GetCaster():HasShard() then
		self:SetActivated(true)
	end
end

--------------------------------------------------------------------------------

function accursed_demon_trillion_dark:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")
	local nShardPct = self:GetSpecialValueFor("shard_duration_pct")

	if not hCaster:HasModifier("modifier_accursed_demon_assault_mode") then
		flDuration = flDuration * nShardPct / 100
	end

	hCaster:AddNewModifier(hCaster, self, "modifier_accursed_demon_trillion_dark", {duration = flDuration})
end

--------------------------------------------------------------------------------

function accursed_demon_trillion_dark:OnProjectileHit_ExtraData(hTarget, vLocation,  hExtra)
	if not hTarget or not hTarget:IsAlive() then
		return 0
	end

	local hCaster = self:GetCaster()
	local nDamagePct = self:GetSpecialValueFor("attack_damage_pct")
	hTarget = EntIndexToHScript(hExtra.nTargetID)

	local hDamageTable = {
		victim = hTarget,
		attacker = hCaster,
		damage = hCaster:GetAverageTrueAttackDamage(nil) * nDamagePct / 100,
		damage_type = self:GetAbilityDamageType(),
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		ability = self,
	}
	
	ApplyDamage(hDamageTable)
	PopupDamage(hTarget, math.floor(hDamageTable.damage))
	EmitSoundOn("AccursedDemon.TrillionDarkTarget", hTarget)

	hCaster:Heal(hDamageTable.damage, self)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal_lanecreeps.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))
end

--------------------------------------------------------------------------------

modifier_accursed_demon_trillion_dark = modifier_accursed_demon_trillion_dark or class({})

function modifier_accursed_demon_trillion_dark:IsPurgable() 		return false end
function modifier_accursed_demon_trillion_dark:IsPurgeException()	return true end

--------------------------------------------------------------------------------

function modifier_accursed_demon_trillion_dark:OnCreated(params)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.nRadius = hAbility:GetSpecialValueFor("radius")
	
	if IsServer() then
		self.hOrbProjectile = {
			vSourceLoc = nil,
			Target = nil,
			iMoveSpeed = hAbility:GetSpecialValueFor("orb_speed"),
			flExpireTime = GameRules:GetGameTime() + 5,
			bDodgeable = true,
			bIgnoreObstructions = true,
			EffectName = "particles/accursed_demon/accursed_demon_trillion_dark.vpcf",
			Ability = hAbility,
			ExtraData = {
				nTargetID = 0
			}
		}

		self:StartIntervalThink(hAbility:GetSpecialValueFor("interval"))
		self:OnIntervalThink()
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_trillion_dark:OnIntervalThink()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	for _, hEnemy in pairs(hEnemies) do
		local vRand = RandomVector(300)
		vRand.z = 0
		local vLoc = hParent:GetAttachmentOrigin(hParent:ScriptLookupAttachment("attach_hitloc")) + vRand
		self.hOrbProjectile.vSourceLoc = vLoc
		self.hOrbProjectile.Target = hEnemy
		self.hOrbProjectile.ExtraData.nTargetID = hEnemy:entindex()

		ProjectileManager:CreateTrackingProjectile(self.hOrbProjectile)
		EmitSoundOnLocationWithCaster(vLoc, "AccursedDemon.TrillionDarkSpawn", hParent)
		break
	end
end