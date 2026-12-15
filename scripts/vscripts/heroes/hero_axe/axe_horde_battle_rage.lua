LinkLuaModifier("modifier_axe_horde_battle_rage", 			"heroes/hero_axe/axe_horde_battle_rage", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_axe_horde_battle_rage_scepter", 	"heroes/hero_axe/axe_horde_battle_rage", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

axe_horde_battle_rage = class({})

--------------------------------------------------------------------------------

function axe_horde_battle_rage:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_axe/axe_battle_rage.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_axe/axe_battle_rage_cast.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/axe/axe_cinder/axe_cinder_battle_rage_cast.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/axe/axe_cinder/axe_cinder_battle_rage.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/mekanism_ti8_wave.vpcf", context)
end

--------------------------------------------------------------------------------

function axe_horde_battle_rage:Spawn()
	if IsServer() then
		self:InitCustomTexture()

		self.pCast = "particles/units/heroes/hero_axe/axe_battle_rage_cast.vpcf"
		self.pHunger = "particles/units/heroes/hero_axe/axe_battle_rage.vpcf"
	end
end

--------------------------------------------------------------------------------

function axe_horde_battle_rage:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function axe_horde_battle_rage:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pCast = sIconToEffectPath[CustomEffects.texture][1]
		self.pHunger = sIconToEffectPath[CustomEffects.texture][2]
	end
end

--------------------------------------------------------------------------------

function axe_horde_battle_rage:GetIntrinsicModifierName()
	return "modifier_axe_horde_battle_rage_scepter"
end

--------------------------------------------------------------------------------

function axe_horde_battle_rage:OnAbilityPhaseStart()
	self.castFx = ParticleManager:CreateParticle(self.pCast, PATTACH_POINT_FOLLOW, self:GetCaster())
	ParticleManager:SetParticleControlEnt(self.castFx, 0, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), true)
	return true
end

--------------------------------------------------------------------------------

function axe_horde_battle_rage:OnAbilityPhaseInterrupted()
	ParticleManager:DestroyParticle(self.castFx, false)
	ParticleManager:ReleaseParticleIndex(self.castFx)
end

--------------------------------------------------------------------------------

function axe_horde_battle_rage:OnSpellStart()
	ParticleManager:ReleaseParticleIndex(self.castFx)

	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local duration = self:GetSpecialValueFor("duration")

	EmitSoundOn("Axe.Horde_Battle_Rage", target)
	target:AddNewModifier(caster, self, "modifier_axe_horde_battle_rage", {duration = duration, particle = self.pHunger})

	if not caster:HasShard() then return end

	target:Purge(false, true, false, true, true)
	ParticleManager:ReleaseParticleIndex(
		ParticleManager:CreateParticle("particles/econ/events/ti8/mekanism_ti8_wave.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
	)
end

--------------------------------------------------------------------------------

modifier_axe_horde_battle_rage = class({})
function modifier_axe_horde_battle_rage:IsPurgable()	return false end
--------------------------------------------------------------------------------

function modifier_axe_horde_battle_rage:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.heal_multiplier = hAbility:GetSpecialValueFor("heal_multiplier")
	self.speed_bonus = hAbility:GetSpecialValueFor("speed_bonus")

	if IsServer() then
		self.pHunger = kv.particle

		local nHungerFX = ParticleManager:CreateParticle(self.pHunger, PATTACH_OVERHEAD_FOLLOW, self:GetParent())
		self:AddParticle(nHungerFX, false, false, -1, false, true)
	end
end

--------------------------------------------------------------------------------

function modifier_axe_horde_battle_rage:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.heal_multiplier = hAbility:GetSpecialValueFor("heal_multiplier")
	self.speed_bonus = hAbility:GetSpecialValueFor("speed_bonus")
end

--------------------------------------------------------------------------------

function modifier_axe_horde_battle_rage:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

--------------------------------------------------------------------------------

function modifier_axe_horde_battle_rage:GetModifierMoveSpeedBonus_Percentage()
	return self.speed_bonus
end

--------------------------------------------------------------------------------

function modifier_axe_horde_battle_rage:OnTakeDamage(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.unit
		local flDamage = params.damage
		local nCategory = params.damage_category
		local nFlags = params.damage_flags

		if hAttacker ~= self:GetParent() or hTarget == nil or hAttacker == hTarget then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		if bit.band(nFlags, DOTA_DAMAGE_FLAG_REFLECTION) == DOTA_DAMAGE_FLAG_REFLECTION then
			return 0
		end
		
		if bit.band(nFlags, DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL) == DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL and nCategory ~= DOTA_DAMAGE_CATEGORY_ATTACK then
			return 0
		end

		local flHeal = math.max(flDamage, 0) * self.heal_multiplier / 100
		hAttacker:HealWithParams(flHeal, self:GetAbility(), false, true, self:GetCaster(), true)
		
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
	end
end

--------------------------------------------------------------------------------

function modifier_axe_horde_battle_rage:OnTooltip()
	return self.heal_multiplier
end

--------------------------------------------------------------------------------

modifier_axe_horde_battle_rage_scepter = class({})

function modifier_axe_horde_battle_rage_scepter:IsHidden()		return true end
function modifier_axe_horde_battle_rage_scepter:IsPurgable() 	return false end
--------------------------------------------------------------------------------

function modifier_axe_horde_battle_rage_scepter:OnCreated()
	if IsServer() then
		if not self:GetParent():HasAbility("axe_berserkers_call") then self:Destroy() end
	end
end

--------------------------------------------------------------------------------

function modifier_axe_horde_battle_rage_scepter:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end

--------------------------------------------------------------------------------

function modifier_axe_horde_battle_rage_scepter:OnAbilityFullyCast(params)
	if params.unit == self:GetParent() and params.ability:GetName() == "axe_berserkers_call" and self:GetParent():HasScepter() then
		local hAbility = self:GetAbility()
		local hParent = self:GetParent()

		local nRadius = hAbility:GetSpecialValueFor("radius")
		local flDuration = hAbility:GetSpecialValueFor("duration")
		local units = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, 0, 0, false)
		for _, unit in  pairs(units) do
			unit:AddNewModifier(hParent, hAbility, "modifier_axe_horde_battle_rage", {duration = flDuration, particle = hAbility.pHunger})
			EmitSoundOn("Axe.Horde_Battle_Rage", unit)
		end
	end
end