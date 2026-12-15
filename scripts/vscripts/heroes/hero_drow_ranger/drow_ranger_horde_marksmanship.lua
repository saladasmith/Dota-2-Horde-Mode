drow_ranger_horde_marksmanship = class({})
LinkLuaModifier("modifier_drow_ranger_horde_marksmanship",				"heroes/hero_drow_ranger/drow_ranger_horde_marksmanship", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_drow_ranger_horde_marksmanship_reduction",	"heroes/hero_drow_ranger/drow_ranger_horde_marksmanship", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_drow_ranger_horde_marksmanship_aura_bonus",	"heroes/hero_drow_ranger/drow_ranger_horde_marksmanship", LUA_MODIFIER_MOTION_NONE)


function drow_ranger_horde_marksmanship:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_drow/drow_frost_arrow.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_drow/drow_frost_arrow_debuff.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_drow/drow_marksmanship_attack.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_drow/drow_marksmanship_frost_arrow.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/drow/drow_ti9_immortal/drow_ti9_marksman.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/drow/drow_ti9_immortal/drow_ti9_marksman_frost.vpcf", context)
end
--------------------------------------------------------------------------------

function drow_ranger_horde_marksmanship:Spawn()
	if IsServer() then
		self:InitCustomTexture()

		self.pNormal = "particles/units/heroes/hero_drow/drow_marksmanship_attack.vpcf"
		self.pFrost = "particles/units/heroes/hero_drow/drow_marksmanship_frost_arrow.vpcf"
	end
end

function drow_ranger_horde_marksmanship:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function drow_ranger_horde_marksmanship:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pNormal = sIconToEffectPath[CustomEffects.texture][1]
		self.pFrost = sIconToEffectPath[CustomEffects.texture][2]
	end
end

--------------------------------------------------------------------------------

function drow_ranger_horde_marksmanship:GetIntrinsicModifierName()
	return "modifier_drow_ranger_horde_marksmanship"
end

--------------------------------------------------------------------------------

modifier_drow_ranger_horde_marksmanship = class({})

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:IsPurgable()				return false end
function modifier_drow_ranger_horde_marksmanship:IsHidden()					return true end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:OnCreated( kv )
	local hAbility = self:GetAbility()

	self.chance = hAbility:GetSpecialValueFor("chance")
	self.bonus_damage = hAbility:GetSpecialValueFor("bonus_damage")

	if IsServer() then
		self.attack_records = {}
		self.truestrike_records = {}
		self.marksmanship = false

		self.scepter_projectile = {
			EffectName = "particles/units/heroes/hero_drow/drow_base_attack.vpcf",
			Ability = hAbility,
			Source = nil,
			bProvidesVision = false,
			Target = nil,
			iMoveSpeed = self:GetParent():GetProjectileSpeed(),
			bDodgeable = true,
			bReplaceExisting = false,
			iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
		}
	end
end

function modifier_drow_ranger_horde_marksmanship:OnRefresh( kv )
	self.chance = self:GetAbility():GetSpecialValueFor("chance")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
end

--------------------------------------------------------------------------------

--[[function modifier_drow_ranger_horde_marksmanship:IsAura()					return self:GetParent():IsRealHero() and not self:GetParent():IsSoulClone() end
function modifier_drow_ranger_horde_marksmanship:IsAuraActiveOnDeath()		return false end
function modifier_drow_ranger_horde_marksmanship:GetAuraRadius()			return self.agility_range end
function modifier_drow_ranger_horde_marksmanship:GetAuraSearchFlags()		return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_drow_ranger_horde_marksmanship:GetAuraSearchTeam()		return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_drow_ranger_horde_marksmanship:GetAuraSearchType()		return DOTA_UNIT_TARGET_HERO end
function modifier_drow_ranger_horde_marksmanship:GetModifierAura()			return "modifier_drow_ranger_horde_marksmanship_aura_bonus" end
function modifier_drow_ranger_horde_marksmanship:GetAuraEntityReject(hEntity)
	if hEntity:IsRangedAttacker() then
		return false
	end
	
	return true
end]]

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_START,
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,

		MODIFIER_PROPERTY_PROJECTILE_NAME
	}
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:OnAttackStart( params )
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if not self:IsValidTarget(hTarget) then
			return 0
		end

		if hAttacker:PassivesDisabled() or not RollPseudoRandom(self.chance, hAbility) then
			return 0
		end

		self.marksmanship = true
	end

	return 0
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:OnAttack( params )
	if IsServer() then
		local hAttacker = params.attacker

		if hAttacker == nil or hAttacker ~= self:GetParent() then
			return 0
		end

		if not self.marksmanship then
			return 0
		end
		-- In this version splinter attacks / instant attacks aren't allowed to proc marksmanship.
		-- if you don't check for instant attacks here, they will "consume" the proc without proc'ing anything.
		if params.no_attack_cooldown == false then 
			self.attack_records[params.record] = true
			self.marksmanship = false
		end
	end

	return 0
end


--------------------------------------------------------------------------------

--[[function modifier_drow_ranger_horde_marksmanship:GetModifierProcAttack_Feedback( params )
	if IsServer() then
		local hAttacker = self:GetParent()
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hTarget == nil or hAbility == nil then
			return 0
		end

		if not hAttacker:HasScepter() then
			return 0
		end

		if params.no_attack_cooldown then
			return 0
		end

		local count = 0
		local units = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), hTarget, self.scepter_range, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
		for _, unit in pairs(units) do
			if unit ~= hTarget then
				self.scepter_projectile.Source =  hTarget
				self.scepter_projectile.Target =  unit
				ProjectileManager:CreateTrackingProjectile(self.scepter_projectile)
				count = count + 1

				if count >= self.split_count_scepter then
					break
				end
			end
		end
		
	end

	return 0
end]]

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:GetModifierProcAttack_BonusDamage_Physical( params )
	if IsServer() then
		if not self.attack_records[params.record] then
			return 0
		end
		
		local hTarget = params.target
		hTarget:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_drow_ranger_horde_marksmanship_reduction", {duration = 0.1})

		EmitSoundOn("Hero_DrowRanger.Marksmanship.Target", hTarget)
		return self.bonus_damage
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:GetModifierProjectileName(params)
	if IsServer() then
		if self.marksmanship then
			return self:GetMarksmanshipProjectile()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:GetPriority()
	if self.marksmanship then
		return MODIFIER_PRIORITY_SUPER_ULTRA + 10
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:OnAttackRecordDestroy(params)
	if self.attack_records[params.record] then
		self.attack_records[params.record] = nil

		local hTarget = params.target
		local marksmanship_reduction = hTarget:FindModifierByName("modifier_drow_ranger_horde_marksmanship_reduction")

		if marksmanship_reduction then 
			marksmanship_reduction:Destroy() 
		end
	end
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:IsValidTarget(hTarget)
	local hAttacker = self:GetParent()

	if hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return false
	end

	if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return false
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:GetMarksmanshipProjectile()
	local hAttacker = self:GetParent()
	local hAbility = self:GetAbility()
	local hFrostArrowsAbility = hAttacker:FindAbilityByName("drow_ranger_horde_frost_arrows")

	if hFrostArrowsAbility and (hFrostArrowsAbility:GetAutoCastState() == true or hAttacker:GetCurrentActiveAbility() == hFrostArrowsAbility) then
		return hAbility.pFrost
	end

	return hAbility.pNormal
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship:CanUseProjectile()
	local hAttacker = self:GetParent()

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end


--------------------------------------------------------------------------------
--[[
modifier_drow_ranger_horde_marksmanship_aura_bonus = class({})

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship_aura_bonus:IsPurgable()		return false end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship_aura_bonus:OnCreated(kv)
	self.caster = self:GetCaster()
	self.agility_multiplier = self:GetAbility():GetSpecialValueFor("agility_multiplier")
	self.agility_multiplier_ally = self:GetAbility():GetSpecialValueFor("agility_multiplier_ally") / 100
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship_aura_bonus:DeclareFunctions()
	return {MODIFIER_PROPERTY_STATS_AGILITY_BONUS}
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship_aura_bonus:GetModifierBonusStats_Agility()
	if self:GetParent() == self:GetCaster() or self:GetParent():IsSoulClone() then
		if self.agi_check ~= true then
			self.agi_check = true
			local bonus_agility = self:GetParent():GetAgility()
			self.agi_check = false
			return self.agility_multiplier * bonus_agility / 100
		end
	else
		return (self.caster:GetAgility() * self.agility_multiplier / 100) * self.agility_multiplier_ally
	end
end

--------------------------------------------------------------------------------

modifier_drow_ranger_horde_marksmanship_reduction = class({})

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship_reduction:IsPurgable()		return false end
function modifier_drow_ranger_horde_marksmanship_reduction:IsHidden()		return true end
function modifier_drow_ranger_horde_marksmanship_reduction:RemoveOnDeath()	return false end

--------------------------------------------------------------------------------


function modifier_drow_ranger_horde_marksmanship_reduction:DeclareFunctions()
	return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BASE_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_drow_ranger_horde_marksmanship_reduction:GetModifierPhysicalArmorBase_Percentage()
	return 0
end]]