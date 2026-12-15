LinkLuaModifier("modifier_skywrath_mage_horde_ancient_seal",	"heroes/hero_skywrath_mage/skywrath_mage_horde_ancient_seal", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

skywrath_mage_horde_ancient_seal = class({})

--------------------------------------------------------------------------------

function skywrath_mage_horde_ancient_seal:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_ancient_seal_debuff.vpcf", context)
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_ancient_seal:GetCooldown(iLevel)
	if self:GetCaster():HasTalent("special_bonus_unique_skywrath") then
		return self.BaseClass.GetCooldown(self, iLevel) - self:GetCaster():GetTalentValue("special_bonus_unique_skywrath")
	else
		return self.BaseClass.GetCooldown(self, iLevel)
	end
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_ancient_seal:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("seal_duration")
	local nScepterRadius = self:GetSpecialValueFor("scepter_radius")

	if hTarget:TriggerSpellAbsorb(self) then
		return 0
	end

	hTarget:AddNewModifier(hCaster, self, "modifier_skywrath_mage_horde_ancient_seal", {duration = flDuration})
	EmitSoundOn("Hero_SkywrathMage.AncientSeal.Target", hTarget)

	if hCaster:HasScepter() then
		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, nScepterRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			if hEnemy ~= hTarget then
				hEnemy:AddNewModifier(hCaster, self, "modifier_skywrath_mage_horde_ancient_seal", {duration = flDuration})
				EmitSoundOn("Hero_SkywrathMage.AncientSeal.Target", hEnemy)
				break
			end
		end
	end

	if hCaster:GetName() == "npc_dota_hero_skywrath_mage" and RollPseudoRandomPercentage(25, 0, self) then
		EmitSoundOnEntityForPlayer("HordeSkywrathMage.AncientSealCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

-------------------------------------------------------------------------------------------------------------------------

modifier_skywrath_mage_horde_ancient_seal = class({})

function modifier_skywrath_mage_horde_ancient_seal:IsPurgable()		return true end

-------------------------------------------------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_ancient_seal:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()

	self.nMagicReduction = hAbility:GetSpecialValueFor("resist_debuff")

	if IsServer() then
		local nSealFX = ParticleManager:CreateParticle("particles/units/heroes/hero_skywrath_mage/skywrath_mage_ancient_seal_debuff.vpcf", PATTACH_OVERHEAD_FOLLOW, hParent)
		ParticleManager:SetParticleControlEnt(nSealFX, 1, hParent, PATTACH_ABSORIGIN_FOLLOW, "attach_origin", hParent:GetAbsOrigin(), true)
		self:AddParticle(nSealFX, false, false, -1, false, true)
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_ancient_seal:DeclareFunctions()
	return {MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_ancient_seal:CheckState()
	return {[MODIFIER_STATE_SILENCED] = true}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_ancient_seal:GetModifierMagicalResistanceBonus()
	return self.nMagicReduction
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_ancient_seal:ShouldUseOverheadOffset()
	return true
end