LinkLuaModifier("modifier_pugna_horde_nether_ward", "heroes/hero_pugna/pugna_horde_nether_ward", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

pugna_horde_nether_ward = class({})

--------------------------------------------------------------------------------

function pugna_horde_nether_ward:Precache(context)
	PrecacheResource("particle", "particles/units/heroes/hero_pugna/pugna_ward_attack_sphere.vpcf", context )
    PrecacheResource("particle", "particles/econ/items/pugna/pugna_ward_ti5/pugna_ward_attack_light_ti_5.vpcf", context)
end

--------------------------------------------------------------------------------

function pugna_horde_nether_ward:Spawn()
	if IsServer() then
		self.hNetherWards = self.hNetherWards or {}
	end
end

--------------------------------------------------------------------------------

function pugna_horde_nether_ward:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local nDamage = self:GetSpecialValueFor("damage")
	local flBAT = self:GetSpecialValueFor("base_attack_time")
	local nHealth = self:GetSpecialValueFor("attacks_to_destroy")
	local flDuration = self:GetDuration()
	local nIndex = self:ClearWard()
	
	if hCaster:HasTalent("special_bonus_unique_pugna_ward_damage") then
		nDamage = nDamage + hCaster:GetIntellect(true) * hCaster:GetTalentValue("special_bonus_unique_pugna_ward_damage") / 100
	end

	CreateUnitByNameAsync("npc_dota_pugna_nether_ward_1_horde", vPosition, true, hCaster, hCaster, hCaster:GetTeamNumber(),
		function(hWard)
			hWard:SetControllableByPlayer(hCaster:GetPlayerID(), true)
			hWard:SetBaseAttackTime(flBAT)
			hWard:SetBaseDamageMin(nDamage)
			hWard:SetBaseDamageMax(nDamage)
			hWard:SetMaxHealth(nHealth)
			hWard:SetHealth(nHealth)
			hWard:SetBaseMaxHealth(nHealth)
			hWard:AddNewModifier(hCaster, self, "modifier_kill", {duration = flDuration})
			hWard:AddNewModifier(hCaster, self, "modifier_pugna_horde_nether_ward", {duration = -1, nIndex = nIndex})

			hWard.nCreationTime = GameRules:GetGameTime()

			self.hNetherWards[nIndex] = hWard

			EmitSoundOn("Hero_Pugna.NetherWard", hWard)

			if hCaster:GetName() == "npc_dota_hero_pugna" and RollPseudoRandomPercentage(50, 0, self) then
				EmitSoundOnEntityForPlayer("HordePugna.NetherWardCast", hCaster, hCaster:GetPlayerOwnerID())
			end

			local hUnits = FindUnitsInRadius(hCaster:GetTeamNumber(), hWard:GetAbsOrigin(), nil, 100, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false)
			for _, hUnit in pairs(hUnits) do
				FindClearSpaceForUnit(hUnit, hUnit:GetAbsOrigin(), true)
			end
		end
	)
end

--------------------------------------------------------------------------------

function pugna_horde_nether_ward:ClearWard(forced)
	local nLimit = self:GetSpecialValueFor("unit_limit")

	local nIndex = 0
	for i = 0, nLimit - 1 do
		if self.hNetherWards[i] == nil then
			return i
		else
			if self.hNetherWards[i].nCreationTime < self.hNetherWards[nIndex].nCreationTime then
				nIndex = i
			end
		end
	end

	if self.hNetherWards[nIndex] then
		self.hNetherWards[nIndex]:ForceKill(false)
	end

	self.hNetherWards[nIndex] = nil
	
	return nIndex
end

--------------------------------------------------------------------------------

modifier_pugna_horde_nether_ward = class({})

--------------------------------------------------------------------------------

function modifier_pugna_horde_nether_ward:IsHidden()		return true end
function modifier_pugna_horde_nether_ward:IsPurgable() 		return false end

--------------------------------------------------------------------------------

function modifier_pugna_horde_nether_ward:OnCreated(kv)
	if IsServer() then
		local hAbility = self:GetAbility()
		self.nIndex = kv.nIndex

		self.nLifesteal = hAbility:GetSpecialValueFor("health_restore_pct") / 100
		self.nManasteal = hAbility:GetSpecialValueFor("mana_restore_pct") / 100
	end
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_nether_ward:OnDestroy()
	if IsServer() then
		self:GetAbility().hNetherWards[self.nIndex] = nil
	end
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_nether_ward:CheckState()
	return {[MODIFIER_STATE_MAGIC_IMMUNE] = true}
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_nether_ward:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_DISABLE_HEALING
	}
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_nether_ward:OnAttackLanded(params)
	if not IsServer() then return end
	
	local hAttacker = params.attacker
	local hTarget = params.target
	local hWard = self:GetParent()
	local hCaster = self:GetCaster()

	if not hAttacker or not hTarget or (hAttacker ~= hWard and hTarget ~= hWard) then
		return 0
	end

	if hTarget == hWard then
		if hWard:GetHealth() > 1 then
			hWard:SetHealth(hWard:GetHealth() - 1)
		else
			hWard:ForceKill(false)
		end
	elseif hAttacker == hWard then
		local sAttachment = (hWard:ScriptLookupAttachment("attach_attack1") ~= 0) and "attach_attack1" or "attach_hitloc"
		local nAttackFX = ParticleManager:CreateParticle("particles/econ/items/pugna/pugna_ward_ti5/pugna_ward_attack_light_ti_5.vpcf", PATTACH_ABSORIGIN, hWard)
		ParticleManager:SetParticleControlEnt(nAttackFX, 0, hWard, PATTACH_POINT_FOLLOW, sAttachment, hWard:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(nAttackFX, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(nAttackFX)
		EmitSoundOn("Hero_Pugna.Attack", hWard)
		EmitSoundOn("Hero_Pugna.ProjectileImpact", hTarget)

		if self:GetCaster():HasTalent("special_bonus_unique_pugna_ward_aoe") then
			self:DoSplashAttack(hTarget)
		end

		if self.nLifesteal > 0 then
			hCaster:HealWithParams(params.damage * self.nLifesteal, self:GetAbility(), false, true, hWard, false)
			hCaster:GiveMana(params.damage * self.nManasteal)

			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items_fx/arcane_boots_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))
		end
	end
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_nether_ward:DoSplashAttack(hTarget)
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()
	local nAreaPct = hCaster:GetTalentValue("special_bonus_unique_pugna_ward_aoe")
	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, 225, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	local hDamageTable = {
		victim = nil,
		attacker = hParent,
		damage = hParent:GetAverageTrueAttackDamage(nil) * nAreaPct / 100,
		damage_type = DAMAGE_TYPE_PHYSICAL,
		ability = self:GetAbility()
	}

	local nSplashFX = ParticleManager:CreateParticle("particles/units/heroes/hero_pugna/pugna_ward_attack_sphere.vpcf", PATTACH_ABSORIGIN, hTarget)
	ParticleManager:SetParticleControlEnt(nSplashFX, 1, hTarget, PATTACH_POINT, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nSplashFX)
	
	for _, hEnemy in pairs(hEnemies) do
		if hEnemy ~= hTarget then
			hDamageTable.victim = hEnemy
			ApplyDamage(hDamageTable)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_nether_ward:GetModifierIncomingDamage_Percentage()
	return -100
end

--------------------------------------------------------------------------------

function modifier_pugna_horde_nether_ward:GetDisableHealing()
	return 1
end