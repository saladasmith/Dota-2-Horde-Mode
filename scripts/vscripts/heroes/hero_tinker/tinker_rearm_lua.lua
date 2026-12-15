tinker_rearm_lua = class({})

--------------------------------------------------------------------------------

LinkLuaModifier( "modifier_tinker_rearm_lua_resistance", "heroes/hero_tinker/tinker_rearm_lua", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function tinker_rearm_lua:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_tinker/tinker_rearm.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_tinker/tinker_rearm_b.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_tinker/tinker_rearm_c.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tinker.vsndevts", context)
end

--------------------------------------------------------------------------------

function tinker_rearm_lua:Spawn()
	if IsServer() then
		if self:GetCaster():IsRealHero() then
			ListenToGameEvent("dota_player_learned_ability", Dynamic_Wrap(tinker_rearm_lua, "OnPlayerLearnedAbility"), self)
		end
	end
end

--------------------------------------------------------------------------------

function tinker_rearm_lua:IsStealable()
	return false
end

--------------------------------------------------------------------------------

function tinker_rearm_lua:OnPlayerLearnedAbility( event )
	if not self or self:IsNull() then return end
	local hHero = PlayerResource:GetSelectedHeroEntity(event.PlayerID)
	local sAbilityName = event.abilityname

	if hHero ~= self:GetCaster() or sAbilityName ~= "tinker_keen_teleport" then
		return 0
	end

	self:SetLevel(self:GetCaster():FindAbilityByName("tinker_keen_teleport"):GetLevel())
end

--------------------------------------------------------------------------------

function tinker_rearm_lua:OnUpgrade()
	if IsServer() then
		local hTeleportAbility = self:GetCaster():FindAbilityByName("tinker_keen_teleport")
		if hTeleportAbility then
			hTeleportAbility:SetLevel(self:GetLevel())
		end
	end
end

--------------------------------------------------------------------------------
-- Ability Start
function tinker_rearm_lua:OnSpellStart()
	-- effects
	local caster = self:GetCaster()
	caster:EmitSound("Hero_Tinker.Rearm")


	-- all the effect versions i found are omega buggy and over coded for some reason, this works fine.
	self.cast_main_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_tinker/tinker_rearm.vpcf", PATTACH_POINT_FOLLOW, caster)
		ParticleManager:SetParticleControlEnt(self.cast_main_pfx, 0, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(self.cast_main_pfx, 1, caster, PATTACH_POINT_FOLLOW, "attach_attack1", caster:GetAbsOrigin(), true)
	self.cast_pfx1 = ParticleManager:CreateParticle("particles/units/heroes/hero_tinker/tinker_rearm_b.vpcf", PATTACH_POINT_FOLLOW, caster)
		ParticleManager:SetParticleControlEnt(self.cast_pfx1, 1, caster, PATTACH_POINT_FOLLOW, "attach_attack2", caster:GetAbsOrigin(), true)
	self.cast_pfx2 = ParticleManager:CreateParticle("particles/units/heroes/hero_tinker/tinker_rearm_b.vpcf", PATTACH_POINT_FOLLOW, caster)
		ParticleManager:SetParticleControlEnt(self.cast_pfx2, 1, caster, PATTACH_POINT_FOLLOW, "attach_attack3", caster:GetAbsOrigin(), true)
	self.cast_sparkle_pfx1 = ParticleManager:CreateParticle("particles/units/heroes/hero_tinker/tinker_rearm_c.vpcf", PATTACH_POINT_FOLLOW, caster)
		ParticleManager:SetParticleControlEnt(self.cast_sparkle_pfx1, 1, caster, PATTACH_POINT_FOLLOW, "attach_attack2", caster:GetAbsOrigin(), true)
	self.cast_sparkle_pfx2 = ParticleManager:CreateParticle("particles/units/heroes/hero_tinker/tinker_rearm_c.vpcf", PATTACH_POINT_FOLLOW, caster)
		ParticleManager:SetParticleControlEnt(self.cast_sparkle_pfx2, 1, caster, PATTACH_POINT_FOLLOW, "attach_attack3", caster:GetAbsOrigin(), true)
end

--------------------------------------------------------------------------------

function tinker_rearm_lua:GetCastAnimation()
	local level = self:GetLevel()
	if level == 1 then
		return ACT_DOTA_TINKER_REARM1
	elseif level == 2 then
		return ACT_DOTA_TINKER_REARM2
	else
		return ACT_DOTA_TINKER_REARM3
	end
end

--------------------------------------------------------------------------------
-- Ability Channeling
function tinker_rearm_lua:OnChannelFinish( bInterrupted )
	local caster = self:GetCaster()

	caster:FadeGesture(ACT_DOTA_TINKER_REARM1)
	caster:FadeGesture(ACT_DOTA_TINKER_REARM2)
	caster:FadeGesture(ACT_DOTA_TINKER_REARM3)

	ParticleManager:DestroyParticle(self.cast_main_pfx, false)
	ParticleManager:DestroyParticle(self.cast_pfx1, false)
	ParticleManager:DestroyParticle(self.cast_pfx2, false)
	ParticleManager:DestroyParticle(self.cast_sparkle_pfx1, false)
	ParticleManager:DestroyParticle(self.cast_sparkle_pfx2, false)
	ParticleManager:ReleaseParticleIndex(self.cast_main_pfx)
	ParticleManager:ReleaseParticleIndex(self.cast_pfx1)
	ParticleManager:ReleaseParticleIndex(self.cast_pfx2)
	ParticleManager:ReleaseParticleIndex(self.cast_sparkle_pfx1)
	ParticleManager:ReleaseParticleIndex(self.cast_sparkle_pfx2)
	
	-- stop effects

	if bInterrupted then return end

	caster:AddNewModifier(caster, self, "modifier_tinker_rearm_lua_resistance", {duration = self:GetSpecialValueFor("armor_duration")})

	-- find all refreshable abilities
	for i=0,caster:GetAbilityCount()-1 do
		local ability = caster:GetAbilityByIndex( i )
		if ability and ability:GetAbilityType()~=ABILITY_TYPE_ATTRIBUTES and ability:GetAbilityName() ~= "horde_high_five" then
			ability:RefreshCharges()
			ability:EndCooldown()
		end
	end

	-- find all refreshable items
	for i=0,15 do
		local item = caster:GetItemInSlot(i)
		if item then
			if item:GetPurchaser()==caster and not self:IsItemException( item ) then
				item:EndCooldown()
			end
		end
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------

modifier_tinker_rearm_lua_resistance = class({})

--------------------------------------------------------------------------------

function modifier_tinker_rearm_lua_resistance:OnCreated()
	local ability = self:GetAbility()

	self.magic_resistance = ability:GetSpecialValueFor("magic_resistance")
end

--------------------------------------------------------------------------------

function modifier_tinker_rearm_lua_resistance:DeclareFunctions()
	return {MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS}
end

--------------------------------------------------------------------------------

function modifier_tinker_rearm_lua_resistance:GetModifierMagicalResistanceBonus()
	return self.magic_resistance
end

--------------------------------------------------------------------------------
-- Helper
function tinker_rearm_lua:IsItemException( item )
	return self.ItemException[item:GetName()]
end
tinker_rearm_lua.ItemException = {
	["item_horde_aeon_disk"] = true,
	["item_glimmerdark_shield"] = true,
	["item_arcane_boots"] = true,
	["item_arcane_guardian_greaves"] = true,
	["item_black_king_bar"] = true,
	["item_hand_of_midas"] = true,
	["item_helm_of_the_dominator"] = true,
	["item_summoner_crown_1"] = true,
	["item_summoner_crown_2"] = true,
	["item_helm_of_the_overlord"] = true,
	["item_insight_armor"] = true,
	["item_horde_meteor_hammer"] = true,
	["item_horde_meteor_hammer_2"] = true,
	["item_necronomicon"] = true,
	["item_necronomicon_2"] = true,
	["item_necronomicon_3"] = true,
	["item_refresher"] = true,
	["item_refresher_shard"] = true,
	["item_pipe"] = true,
	["item_sphere"] = true,
	["item_arcane_bloodthorn"] = true,
	["item_magic_scepter"] = true,
	["item_hallowed_scepter"] = true,
	["item_sheepstick_horde"] = true,
	["item_bloodthorn"] = true,
	["item_horde_heavens_halberd"] = true,
	["item_exalted_heavens_halberd"] = true,
	["item_wraith_pact"] = true,
}