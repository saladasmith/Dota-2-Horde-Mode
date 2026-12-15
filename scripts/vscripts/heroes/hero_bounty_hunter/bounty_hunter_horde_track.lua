LinkLuaModifier("modifier_bounty_hunter_horde_track_debuff", 	"heroes/hero_bounty_hunter/bounty_hunter_horde_track", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bounty_hunter_horde_track_buff_aura", "heroes/hero_bounty_hunter/bounty_hunter_horde_track", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

bounty_hunter_horde_track = class({})
--------------------------------------------------------------------------------

function bounty_hunter_horde_track:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_suriken_toss.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_cast.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_shield.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_trail.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_haste.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/bounty_hunter/bounty_hunter_hunters_hoard/bounty_hunter_hoard.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/bounty_hunter/bounty_hunter_hunters_hoard/bounty_hunter_hoard_shield.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/bounty_hunter/bounty_hunter_hunters_hoard/bounty_hunter_hoard_track_trail.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/bounty_hunter/bounty_hunter_hunters_hoard/bounty_hunter_hoard_track_haste.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_track:Spawn()
    if IsServer() then
        self:InitCustomTexture()
        self.pCast = "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_cast.vpcf"
		self.pShield = "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_shield.vpcf"
		self.pTrail = "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_trail.vpcf"
		self.pHaste = "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_haste.vpcf"
    end
end

-------------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_track:GetAbilityTextureName()
    return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function bounty_hunter_horde_track:CosmeticChanged()
    local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
    if CustomEffects and CustomEffects.texture then
        self.pCast = sIconToEffectPath[CustomEffects.texture][1]
        self.pShield = sIconToEffectPath[CustomEffects.texture][2]
        self.pTrail = sIconToEffectPath[CustomEffects.texture][3]
        self.pHaste = sIconToEffectPath[CustomEffects.texture][4]
    end
end

--------------------------------------------------------------------------------

function bounty_hunter_horde_track:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("duration")

	local hKVs = 
	{
		duration = flDuration * (1 - hTarget:GetStatusResistance()),
		pShield = self.pShield,
		pTrail = self.pTrail
	}

	hTarget:AddNewModifier(hCaster, self, "modifier_bounty_hunter_horde_track_debuff", hKVs)
	EmitSoundOn("Hero_BountyHunter.Target", hTarget)

	local trackCastFx = ParticleManager:CreateParticle(self.pCast, PATTACH_CUSTOMORIGIN, hCaster)
	ParticleManager:SetParticleControlEnt(trackCastFx, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", hCaster:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(trackCastFx, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(trackCastFx)

	if hCaster:GetName() == "npc_dota_hero_bounty_hunter" and RollPseudoRandomPercentage(50, 0, self) then
		EmitSoundOnEntityForPlayer("HordeBountyHunter.TrackCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_bounty_hunter_horde_track_debuff = class({})

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_track_debuff:IsAura()						return true end
function modifier_bounty_hunter_horde_track_debuff:GetAuraRadius()				return self.nRadius end
function modifier_bounty_hunter_horde_track_debuff:GetAuraSearchFlags()			return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end
function modifier_bounty_hunter_horde_track_debuff:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_bounty_hunter_horde_track_debuff:GetAuraSearchType()			return DOTA_UNIT_TARGET_HERO end
function modifier_bounty_hunter_horde_track_debuff:GetModifierAura()			return "modifier_bounty_hunter_horde_track_buff_aura" end
function modifier_bounty_hunter_horde_track_debuff:IsPermanent()				return false end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_track_debuff:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	self.nRadius = hAbility:GetSpecialValueFor("bonus_gold_radius")
	self.nIncomingDamage = hAbility:GetSpecialValueFor("target_damage_amp")
	self.nSelfGold = hAbility:GetSpecialValueFor("bonus_gold_self")
	self.nAllyGold = hAbility:GetSpecialValueFor("bonus_gold")

	if IsClient() then return end
	local nTrackShieldFX = ParticleManager:CreateParticle(kv.pShield, PATTACH_OVERHEAD_FOLLOW, hCaster)
	ParticleManager:SetParticleControlEnt(nTrackShieldFX, 0, hParent, PATTACH_OVERHEAD_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
	self:AddParticle(nTrackShieldFX, true, false, -1, false, false)

	local nTrackTrailFX = ParticleManager:CreateParticle(kv.pTrail, PATTACH_ABSORIGIN_FOLLOW, hCaster)
	ParticleManager:SetParticleControlEnt(nTrackTrailFX, 0, hParent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
	self:AddParticle(nTrackTrailFX, true, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_track_debuff:OnDestroy()
	if IsClient() then return end
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	if hParent:IsAlive() or not hParent:IsHordeBoss() then return end
	
	PlayerResource:ModifyGold(hCaster:GetPlayerOwnerID(), self.nSelfGold, true, DOTA_ModifyGold_AbilityGold)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, hCaster, self.nSelfGold, nil)

	for nPlayerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
		if PlayerResource:IsValidPlayerID(nPlayerID) and PlayerResource:GetSelectedHeroEntity(nPlayerID) and nPlayerID ~= hCaster:GetPlayerOwnerID() then
			PlayerResource:ModifyGold(nPlayerID, self.nAllyGold, true, DOTA_ModifyGold_AbilityGold)			
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, PlayerResource:GetSelectedHeroEntity(nPlayerID), self.nAllyGold, nil)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_track_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_PROVIDES_FOW_POSITION
	}
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_track_debuff:GetModifierIncomingDamage_Percentage() 
	return self.nIncomingDamage
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_track_debuff:GetModifierProvidesFOWVision()
	return 1
end

--------------------------------------------------------------------------------

modifier_bounty_hunter_horde_track_buff_aura = class({})
function modifier_bounty_hunter_horde_track_buff_aura:IsPurgable() 			return false end
function modifier_bounty_hunter_horde_track_buff_aura:IsPurgeException() 	return false end
function modifier_bounty_hunter_horde_track_buff_aura:IsDebuff()			return false end
function modifier_bounty_hunter_horde_track_buff_aura:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_track_buff_aura:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nAllyMoveSpeed = hAbility:GetSpecialValueFor("active_move_speed_pct")

	if self:GetCaster():HasTalent("special_bonus_unique_bounty_hunter_track_movespeed") then
		self.nAllyMoveSpeed = self.nAllyMoveSpeed + self:GetCaster():GetTalentValue("special_bonus_unique_bounty_hunter_track_movespeed")
	end

	if IsServer() then
		local nHasteFX = ParticleManager:CreateParticle(hAbility.pHaste, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		self:AddParticle(nHasteFX, false, false, -1, false, false)
	end
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_track_buff_aura:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_track_buff_aura:GetModifierMoveSpeedBonus_Percentage()
	return self.nAllyMoveSpeed
end