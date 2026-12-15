obsidian_destroyer_horde_arcane_orb = class({})
LinkLuaModifier("modifier_obsidian_destroyer_horde_arcane_orb", 	"heroes/hero_obsidian_destroyer/obsidian_destroyer_horde_arcane_orb", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_arcane_orb:GetIntrinsicModifierName()
	return "modifier_obsidian_destroyer_horde_arcane_orb"
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_arcane_orb:GetCastRange( vLocation, hTarget )
	return self:GetCaster():Script_GetAttackRange()
end

--------------------------------------------------------------------------------

function obsidian_destroyer_horde_arcane_orb:GetManaCost(iLevel)
	if self:GetCaster() and self:GetCaster():GetMana() then
		return self:GetCaster():GetMana() * self:GetSpecialValueFor("mana_cost_percentage") / 100
	end

	return 100
end


modifier_obsidian_destroyer_horde_arcane_orb = class({})

function modifier_obsidian_destroyer_horde_arcane_orb:IsPurgable()	return false end
function modifier_obsidian_destroyer_horde_arcane_orb:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_arcane_orb:OnCreated( kv )
	local hAbility = self:GetAbility()

	self.mana_pool_damage_pct = hAbility:GetSpecialValueFor("mana_pool_damage_pct") / 100
	self.scepter_splash_pct = hAbility:GetSpecialValueFor("scepter_splash_pct") / 100
	self.scepter_radius = hAbility:GetSpecialValueFor("scepter_radius")
	self.attack_records = {}

	if not IsServer() then return end

	self.hEquilibriumAbility = self:GetParent():FindAbilityByName("obsidian_destroyer_equilibrium")

	self.damageTable = {
		victim = nil,
		attacker = self:GetParent(),
		damage = 0,
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}
end

function modifier_obsidian_destroyer_horde_arcane_orb:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.mana_pool_damage_pct = hAbility:GetSpecialValueFor("mana_pool_damage_pct") / 100
	self.scepter_splash_pct = hAbility:GetSpecialValueFor("scepter_splash_pct") / 100
	self.scepter_radius = hAbility:GetSpecialValueFor("scepter_radius")
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_arcane_orb:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_PROPERTY_PROJECTILE_NAME
	}
	return funcs
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_arcane_orb:OnAttack( params )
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
			EmitSoundOn("Hero_ObsidianDestroyer.ArcaneOrb", hAttacker)
		end

		if params.no_attack_cooldown == false then
			hAbility:UseResources(true, false, false, true)
			if self.hEquilibriumAbility and self.hEquilibriumAbility:IsTrained() and RollPseudoRandom(self.hEquilibriumAbility:GetSpecialValueFor("proc_chance"), self.hEquilibriumAbility) then
				hAttacker:GiveMana(hAttacker:GetMaxMana() * self.hEquilibriumAbility:GetSpecialValueFor("mana_restore") / 100)
				ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_essence_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
				local nManaIncreaseDuration = self.hEquilibriumAbility:GetSpecialValueFor("mana_increase_duration")
				if nManaIncreaseDuration > 0 then
					local hMod = hAttacker:AddNewModifier(hAttacker, self.hEquilibriumAbility, "modifier_obsidian_destroyer_stackingbonusmana", {duration = nManaIncreaseDuration})
					hMod:IncrementStackCount()

					hAttacker:CalculateStatBonus(true)

					Timers:CreateTimer(nManaIncreaseDuration, function()
						if hMod and not hMod:IsNull() then
							hMod:DecrementStackCount()
						end
					end)
				end
			end
		end
	end

	return 0
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_arcane_orb:GetModifierProcAttack_Feedback( params )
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

		self.damageTable.victim = hTarget
		self.damageTable.damage = hAttacker:GetMana() * self.mana_pool_damage_pct

		ApplyDamage(self.damageTable)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hTarget, self.damageTable.damage, nil)
		EmitSoundOn("Hero_ObsidianDestroyer.ArcaneOrb.Impact", hTarget)

		--[[if hAttacker:HasScepter() and params.no_attack_cooldown == false then
			self:ScepterSplashAttack(hTarget)
		end]]
	end

	return 0
end

function modifier_obsidian_destroyer_horde_arcane_orb:ScepterSplashAttack(hTarget)
	local hAttacker = self:GetParent()

	local flDamage = hAttacker:GetMana() * self.mana_pool_damage_pct

	flDamage = flDamage * self.scepter_splash_pct

	local ScepterDamageTable = {
		victim = nil,
		attacker = hAttacker,
		damage = flDamage,
		damage_type = self:GetAbility():GetAbilityDamageType(),
		ability = self:GetAbility()
	}

	local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self.scepter_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		if hEnemy ~= hTarget then
			ScepterDamageTable.victim = hEnemy
			ApplyDamage(ScepterDamageTable)
		end
	end
end

function modifier_obsidian_destroyer_horde_arcane_orb:GetModifierProjectileName(params)
	if IsServer() then
		if (self:CanUseOrb() and self:CanUseProjectile()) or (self:CanUseActiveProjectile() and self:GetParent():GetCurrentActiveAbility() == self:GetAbility()) then
			return "particles/units/heroes/hero_obsidian_destroyer/obsidian_destroyer_arcane_orb.vpcf"
		end
	end
end

function modifier_obsidian_destroyer_horde_arcane_orb:GetPriority()
	if self:CanUseOrb() and self:CanUseProjectile() or self:GetParent():GetCurrentActiveAbility() == self:GetAbility() then
		return MODIFIER_PRIORITY_SUPER_ULTRA
	end
end

function modifier_obsidian_destroyer_horde_arcane_orb:OnAttackRecordDestroy(params)
	if self.attack_records[params.record] then
		self.attack_records[params.record] = nil
	end
end

--------------------------------------------------------------------------------

function modifier_obsidian_destroyer_horde_arcane_orb:CanUseOrb()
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

function modifier_obsidian_destroyer_horde_arcane_orb:IsValidTarget(hTarget)
	local hAttacker = self:GetParent()

	if not hTarget or hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return false
	end

	if hTarget:IsInvulnerable() or hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return false
	end

	return true
end

function modifier_obsidian_destroyer_horde_arcane_orb:CanUseProjectile()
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

function modifier_obsidian_destroyer_horde_arcane_orb:CanUseActiveProjectile()
	local hAttacker = self:GetParent()

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local lance_mod = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if lance_mod.split_shot_target == true and lance_mod.global_apply_modifiers == false then 
			return false
		end
	end

	return true
end
