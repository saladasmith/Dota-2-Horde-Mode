wraith_king_wraithfire_blast_lua = class({})
LinkLuaModifier("modifier_wraith_king_wraithfire_blast_lua_slow", 			"heroes/hero_skeleton_king/modifier/modifier_wraith_king_wraithfire_blast_lua_slow", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_wraith_king_wraithfire_blast_reincarnate_lua", 	"heroes/hero_skeleton_king/modifier/modifier_wraith_king_wraithfire_blast_reincarnate_lua", LUA_MODIFIER_MOTION_NONE )
-------------------------------------------------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:Precache( context )
	PrecacheResource("particle", "particles/generic_gameplay/generic_stunned.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast_debuff.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast_warmup.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/wraith_king/wraith_king_ti6_bracer/wraith_king_ti6_hellfireblast_warmup.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/wraith_king/wraith_king_ti6_bracer/wraith_king_ti6_hellfireblast.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/wraith_king/wraith_king_ti6_bracer/wraith_king_ti6_hellfireblast_debuff.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:Spawn()
    if IsServer() then
        self:InitCustomTexture()
        self.pWarmup = "particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast_warmup.vpcf"
        self.pBlast = "particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast.vpcf"
        self.pDebuff = "particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast_debuff.vpcf"
    end
end

-------------------------------------------------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:GetAbilityTextureName()
    return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:CosmeticChanged()
    local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
    if CustomEffects and CustomEffects.texture then
        self.pWarmup = sIconToEffectPath[CustomEffects.texture][1]
        self.pBlast = sIconToEffectPath[CustomEffects.texture][2]
        self.pDebuff = sIconToEffectPath[CustomEffects.texture][3]
    end
end

-------------------------------------------------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:GetIntrinsicModifierName()
	return "modifier_wraith_king_wraithfire_blast_reincarnate_lua"
end

-------------------------------------------------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:GetAOERadius()
	return self:GetSpecialValueFor( "bolt_aoe" )
end

--------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:OnAbilityPhaseStart()
	if IsServer() then
		self.nWarmupFX = ParticleManager:CreateParticle(self.pWarmup, PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
		ParticleManager:SetParticleControlEnt(self.nWarmupFX, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack2", self:GetCaster():GetAbsOrigin(), true)
	end

	return true
end

--------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:OnAbilityPhaseInterrupted()
	if IsServer() then
		if self.nWarmupFX then
			ParticleManager:DestroyParticle(self.nWarmupFX, true)
			self.nWarmupFX = nil
		end
	end
end

-------------------------------------------------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:OnSpellStart()
	if self.nWarmupFX then
		ParticleManager:ReleaseParticleIndex(self.nWarmupFX)
		self.nWarmupFX = nil
	end

	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nSpeed = self:GetSpecialValueFor("blast_speed")
	local nRadius = self:GetSpecialValueFor("bolt_aoe")

	local hWraithfireProjectile = {
		EffectName = self.pBlast,
		Ability = self,
		iMoveSpeed = nSpeed,
		Source = hCaster,
		Target = nil,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_2
	}

	local hEnemies = FindUnitsInRadius( hCaster:GetTeamNumber(), hTarget:GetOrigin(), hTarget, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
	for _, hEnemy in pairs(hEnemies) do
		hWraithfireProjectile.Target = hEnemy
		ProjectileManager:CreateTrackingProjectile(hWraithfireProjectile)
	end

	EmitSoundOn("Hero_SkeletonKing.Hellfire_Blast", hCaster)
end

-------------------------------------------------------------------------------------------------------------------------

function wraith_king_wraithfire_blast_lua:OnProjectileHit( hTarget, vLocation )
	if not hTarget then
		return 0
	end
	
	local hCaster = self:GetCaster()

	if not hTarget or hTarget:IsInvulnerable() or hTarget:IsMagicImmune() then
		return true
	end

	if hTarget:TriggerSpellAbsorb(self) then
		return true
	end

	local flDuration = self:GetSpecialValueFor( "blast_dot_duration" )
	local flStunDuration = self:GetSpecialValueFor( "blast_stun_duration" )
	local nDamage = self:GetAbilityDamage()

	if hCaster:HasTalent("special_bonus_unique_wraith_king_11") then
		flStunDuration = flStunDuration + hCaster:GetTalentValue("special_bonus_unique_wraith_king_11")
	end
	
	local hDamageTable = {
		victim = hTarget,
		attacker = hCaster,
		damage = nDamage,
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self
	}

	ApplyDamage(hDamageTable)

	hTarget:AddNewModifier(hCaster, self, "modifier_stunned", {duration = flStunDuration * (1 - hTarget:GetStatusResistance())})
	hTarget:AddNewModifier(hCaster, self, "modifier_wraith_king_wraithfire_blast_lua_slow", {duration = flDuration * (1 - hTarget:GetStatusResistance()), pDebuff = self.pDebuff})

	EmitSoundOn("Hero_SkeletonKing.Hellfire_BlastImpact", hTarget)

	return true
end