clinkz_horde_searing_arrows = class({})
LinkLuaModifier("modifier_clinkz_horde_searing_arrows", 	"heroes/hero_clinkz/clinkz_horde_searing_arrows", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

function clinkz_horde_searing_arrows:GetIntrinsicModifierName()
	return "modifier_clinkz_horde_searing_arrows"
end

--------------------------------------------------------------------------------

function clinkz_horde_searing_arrows:GetCastRange( vLocation, hTarget )
	return self:GetCaster():Script_GetAttackRange()
end

--------------------------------------------------------------------------------

function clinkz_horde_searing_arrows:OnProjectileHit(hTarget, vLocation)
	if not hTarget or hTarget:IsNull() or not IsValidEntity(hTarget) or not hTarget:IsAlive() then
		return 0
	end

	local hCaster = self:GetCaster()
	local nAttackDamage = hCaster:GetAverageTrueAttackDamage(nil)
	local nBonusDamage = self:GetSpecialValueFor("damage_bonus")

	if hCaster:HasTalent("special_bonus_unique_clinkz_1") then
		nBonusDamage = nBonusDamage + hCaster:GetTalentValue("special_bonus_unique_clinkz_1")
	end

	local hDamageTable = {
		attacker = hCaster,
		victim = hTarget,
        damage = nAttackDamage + nBonusDamage,
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability = self
	}

	ApplyDamage(hDamageTable)
	hCaster:PerformAttack(hTarget, false, true, true, false, false, false, false)

	EmitSoundOn("Hero_Clinkz.SearingArrows.Impact", hTarget)	
end

--------------------------------------------------------------------------------


modifier_clinkz_horde_searing_arrows = class({})

function modifier_clinkz_horde_searing_arrows:IsPurgable()	return false end
function modifier_clinkz_horde_searing_arrows:IsHidden()	return true end
--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nDamage = hAbility:GetSpecialValueFor("damage_bonus")
	self.nTalentDamage = 0
	self.attack_records = {}
	self:StartIntervalThink(1)

	if IsServer() then
		if hParent:IsIllusion() then
			self:Destroy()
			return
		end

		self.hDamageTable = {
			victim = nil,
			attacker = hParent,
			damage = self.nDamage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}

		self.hTalentProjectile = {
			EffectName = "particles/units/heroes/hero_clinkz/clinkz_searing_arrow.vpcf",
			Ability = hAbility,
			Source = hParent,
			bProvidesVision = false,
			Target = nil,
			iMoveSpeed = hParent:GetProjectileSpeed(),
			bDodgeable = true,
			bReplaceExisting = false,
			iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1
		}
	end
end

--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:OnRefresh(kv)
	self.nDamage = self:GetAbility():GetSpecialValueFor("damage_bonus")
end

--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:OnIntervalThink()
	local hParent = self:GetParent()
	if hParent:HasTalent("special_bonus_unique_clinkz_1") then
		self.nTalentDamage = hParent:GetTalentValue("special_bonus_unique_clinkz_1")
		self:StartIntervalThink(-1)
	end
end

--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_PROPERTY_PROJECTILE_NAME
	}
	return funcs
end

--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:OnAttack( params )
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local bInstant = params.no_attack_cooldown

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if not self:CanUseOrb() then
			return 0
		end

		if not self:IsValidTarget(hTarget) then
			return 0
		end

		if hAttacker:HasTalent("special_bonus_unique_clinkz_3") and not bInstant then
			local hEnemies = FindUnitsInRadius(hAttacker:GetTeam(), hAttacker:GetOrigin(), nil, hAbility:GetCastRange(hAttacker:GetAbsOrigin(), hAttacker), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
			for _, hEnemy in pairs(hEnemies) do
				if hEnemy ~= hTarget then
					self.hTalentProjectile.Target =  hEnemy
					ProjectileManager:CreateTrackingProjectile(self.hTalentProjectile)
					break
				end
			end
		end

		self.attack_records[params.record] = true

		if self:CanUseActiveProjectile() then
			EmitSoundOn("Hero_Clinkz.SearingArrows", hAttacker)
			EmitSoundOn("Hero_Clinkz.SearingArrows.Layer", hAttacker)
		end

		if not bInstant then
			hAbility:UseResources(true, false, false, true)
		end
	end

	return 0
end

--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:GetModifierProcAttack_Feedback( params )
	if IsServer() then
		local hAttacker = self:GetParent()
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hTarget == nil or hAbility == nil then
			return 0
		end

		if not self.attack_records[params.record] then
			return 0
		end

		if hTarget:IsInvulnerable() then
			return 0
		end

		self.hDamageTable.victim = hTarget
		self.hDamageTable.damage = self.nDamage + self.nTalentDamage
		ApplyDamage(self.hDamageTable)

		EmitSoundOn("Hero_Clinkz.SearingArrows.Impact", hTarget)
		EmitSoundOn("Hero_Clinkz.SearingArrows.Impact.Layer", hTarget)	
	end

	return 0
end

function modifier_clinkz_horde_searing_arrows:GetModifierProjectileName(params)
	if IsServer() then
		if (self:CanUseOrb() and self:CanUseProjectile()) or (self:CanUseActiveProjectile() and self:GetParent():GetCurrentActiveAbility() == self:GetAbility()) then
			return "particles/units/heroes/hero_clinkz/clinkz_searing_arrow.vpcf"
		end
	end
end

function modifier_clinkz_horde_searing_arrows:GetPriority()
	if self:CanUseOrb() and self:CanUseProjectile() or self:GetParent():GetCurrentActiveAbility() == self:GetAbility() then
		return MODIFIER_PRIORITY_SUPER_ULTRA
	end
end

function modifier_clinkz_horde_searing_arrows:OnAttackRecordDestroy(params)
	self.attack_records[params.record] = nil
end

--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:CanUseOrb()
	local hAbility = self:GetAbility()
	local hAttacker = self:GetParent()

	if hAbility:IsFullyCastable() == false then
		return false
	end

	if hAttacker:IsSilenced() then
		return false
	end

	if hAttacker:GetCurrentActiveAbility() ~= hAbility and hAbility:GetAutoCastState() == false then
		return false
	end

	if hAbility:GetManaCost(hAbility:GetLevel()) > hAttacker:GetMana() then
		return false
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:IsValidTarget(hTarget)
	local hAttacker = self:GetParent()

	if not hTarget or hTarget:IsNull() or not IsValidEntity(hTarget) or not hTarget:IsAlive() then
		return false
	end

	if hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return false
	end

	if hTarget:IsInvulnerable() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return false
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:CanUseProjectile()
	local hAttacker = self:GetParent()
	local hTarget = hAttacker:GetAggroTarget() or hAttacker:GetCursorCastTarget()
	local hLanceModifier = hAttacker:FindModifierByName("modifier_item_horde_lance")

	if not self:IsValidTarget(hTarget) then
		return false
	end

	if hLanceModifier then
		if hLanceModifier.split_shot_target == true and hLanceModifier.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

--------------------------------------------------------------------------------

function modifier_clinkz_horde_searing_arrows:CanUseActiveProjectile()
	local hAttacker = self:GetParent()
	local hLanceModifier = hAttacker:FindModifierByName("modifier_item_horde_lance")

	if hLanceModifier then
		if hLanceModifier.split_shot_target == true and hLanceModifier.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end