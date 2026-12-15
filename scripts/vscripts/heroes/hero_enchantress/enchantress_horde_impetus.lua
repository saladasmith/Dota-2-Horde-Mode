enchantress_horde_impetus = class({})
LinkLuaModifier("modifier_enchantress_horde_impetus", 		"heroes/hero_enchantress/enchantress_horde_impetus", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

function enchantress_horde_impetus:GetIntrinsicModifierName()
	return "modifier_enchantress_horde_impetus"
end

--------------------------------------------------------------------------------

function enchantress_horde_impetus:Spawn()
	if IsServer() then
		self:InitCustomTexture()
	end
end

function enchantress_horde_impetus:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function enchantress_horde_impetus:GetCastRange( vLocation, hTarget )
	return self:GetCaster():Script_GetAttackRange() + self:GetSpecialValueFor("attack_range_bonus")
end

--------------------------------------------------------------------------------

function enchantress_horde_impetus:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end

	local hCaster = self:GetCaster()
	local nDistanceToDamagePct = self:GetSpecialValueFor("distance_damage_pct")

	hCaster:PerformAttack(hTarget, false, true, true, false, false, false, false)	


	if hCaster:HasTalent("special_bonus_unique_enchantress_4") then
		nDistanceToDamagePct = nDistanceToDamagePct + hCaster:GetTalentValue("special_bonus_unique_enchantress_4")
	end

	local flDamage = math.min((hTarget:GetAbsOrigin() - hCaster:GetAbsOrigin()):Length2D(), self:GetSpecialValueFor("distance_cap")) * nDistanceToDamagePct / 100

	local hDamageTable = {
		victim = hTarget,
		attacker = hCaster,
		damage = flDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	ApplyDamage(hDamageTable)
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hTarget, hDamageTable.damage, nil)
	EmitSoundOn("Hero_Enchantress.ImpetusDamage", hTarget)
end

--------------------------------------------------------------------------------



modifier_enchantress_horde_impetus = class({})

function modifier_enchantress_horde_impetus:IsPurgable()	return false end
function modifier_enchantress_horde_impetus:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_enchantress_horde_impetus:OnCreated( kv )
	if IsServer() then
		self.attack_records = {}
		self.hImpetusProjectile = {
			EffectName = "particles/units/heroes/hero_enchantress/enchantress_impetus.vpcf",
			Ability = self:GetAbility(),
			Source = self:GetParent(),
			bProvidesVision = false,
			Target = nil,
			iMoveSpeed = self:GetParent():GetProjectileSpeed(),
			bDodgeable = true,
			bReplaceExisting = false,
			iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
		}

	
		if self:GetParent():IsIllusion() then
			self:Destroy()
			return
		end
	end
end

--------------------------------------------------------------------------------

function modifier_enchantress_horde_impetus:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_PROPERTY_PROJECTILE_NAME,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
	return funcs
end

--------------------------------------------------------------------------------

function modifier_enchantress_horde_impetus:OnAbilityFullyCast(keys)
	if keys.unit == self:GetParent() and keys.ability:GetName() == "enchantress_bunny_hop" then
		local hAbility = self:GetAbility()
		local hAttacker = self:GetParent()
		local nCount = 3

		if hAbility:IsTrained() then
			local hEnemies = FindUnitsInRadius(hAttacker:GetTeam(), hAttacker:GetOrigin(), nil, hAttacker:Script_GetAttackRange() + 200, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_FARTHEST, false)
			for _, hEnemy in pairs(hEnemies) do
				self.hImpetusProjectile.Target =  hEnemy
				ProjectileManager:CreateTrackingProjectile(self.hImpetusProjectile)
				EmitSoundOn("Hero_Enchantress.Impetus", hAttacker)
				
				nCount = nCount - 1
				if nCount == 0 then
					break
				end
			end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_enchantress_horde_impetus:OnAttack( params )
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if not self:CanUseOrb() then
			return 0
		end

		if not self:IsValidTarget(hTarget) then
			return 0
		end

		self.attack_records[params.record] = true

		if self:CanUseActiveProjectile() then
			EmitSoundOn("Hero_Enchantress.Impetus", hAttacker)
		end

		if params.no_attack_cooldown == false then
			hAbility:UseResources(true, false, false, true)
		end
	end

	return 0
end

--------------------------------------------------------------------------------

function modifier_enchantress_horde_impetus:GetModifierProcAttack_Feedback( params )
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

		local nDistanceToDamagePct = hAbility:GetSpecialValueFor("distance_damage_pct")
		if hAttacker:HasAbility("special_bonus_unique_enchantress_4") and hAttacker:FindAbilityByName("special_bonus_unique_enchantress_4"):GetLevel() > 0 then
			nDistanceToDamagePct = nDistanceToDamagePct + hAttacker:FindAbilityByName("special_bonus_unique_enchantress_4"):GetSpecialValueFor("value")
		end

		local flDamage = math.min((hTarget:GetAbsOrigin() - hAttacker:GetAbsOrigin()):Length2D(), hAbility:GetSpecialValueFor("distance_cap")) * nDistanceToDamagePct / 100

		local damageTable = {
			victim = hTarget,
			attacker = hAttacker,
			damage = flDamage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}

		ApplyDamage(damageTable)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hTarget, damageTable.damage, nil)
		EmitSoundOn("Hero_Enchantress.ImpetusDamage", hTarget)	
	end

	return 0
end

function modifier_enchantress_horde_impetus:GetModifierProjectileName(params)
	if IsServer() then
		if (self:CanUseOrb() and self:CanUseProjectile()) or (self:CanUseActiveProjectile() and self:GetParent():GetCurrentActiveAbility() == self:GetAbility()) then
			return "particles/units/heroes/hero_enchantress/enchantress_impetus.vpcf"
		end
	end
end

function modifier_enchantress_horde_impetus:GetPriority()
	if self:CanUseOrb() and self:CanUseProjectile() or self:GetParent():GetCurrentActiveAbility() == self:GetAbility() then
		return MODIFIER_PRIORITY_SUPER_ULTRA
	end
end

function modifier_enchantress_horde_impetus:OnAttackRecordDestroy(params)
	self.attack_records[params.record] = nil
end

--------------------------------------------------------------------------------

function modifier_enchantress_horde_impetus:CanUseOrb()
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

function modifier_enchantress_horde_impetus:IsValidTarget(hTarget)
	local hAttacker = self:GetParent()

	if not hTarget or hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return false
	end

	if hTarget:IsInvulnerable() or hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return false
	end

	return true
end

function modifier_enchantress_horde_impetus:CanUseProjectile()
	local hAttacker = self:GetParent()
	local hTarget = hAttacker:GetAggroTarget() or hAttacker:GetCursorCastTarget()

	if not self:IsValidTarget(hTarget) then
		return false
	end

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end

function modifier_enchantress_horde_impetus:CanUseActiveProjectile()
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