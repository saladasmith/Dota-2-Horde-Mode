LinkLuaModifier("modifier_axe_horde_counter_helix",					"heroes/hero_axe/axe_horde_counter_helix", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_axe_horde_counter_helix_shard_debuff",	"heroes/hero_axe/axe_horde_counter_helix", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

axe_horde_counter_helix = class({})

-------------------------------------------------------------------------------------------------------------------------

function axe_horde_counter_helix:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_axe/axe_attack_blur_counterhelix.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_axe/axe_counterhelix.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function axe_horde_counter_helix:Spawn()
	if IsServer() then
		self:InitCustomTexture()
		self.pBlur = "particles/units/heroes/hero_axe/axe_attack_blur_counterhelix.vpcf"
		self.pAttackSound = "Hero_Axe.Attack"
		self.pHeroIcon = "npc_dota_hero_axe"
	end
end

-------------------------------------------------------------------------------------------------------------------------

function axe_horde_counter_helix:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function axe_horde_counter_helix:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pBlur = sIconToEffectPath[CustomEffects.texture][1]
		self.pAttackSound = sIconToEffectPath[CustomEffects.texture][2]
		self.pHeroIcon = sIconToEffectPath[CustomEffects.texture][3]
	end

	if IsServer() then
		CustomGameEventManager:Send_ServerToAllClients("update_cosmetic_hero_image", {playerid = self:GetCaster():GetPlayerOwnerID(), icon = self.pHeroIcon})

		Timers:CreateTimer(FrameTime(), function()
			local hModifier = self:GetCaster():FindModifierByName("modifier_axe_horde_counter_helix")
			if hModifier then
				hModifier:CosmeticChanged()
			else
				return 0.5
			end
		end)
	end
end

-------------------------------------------------------------------------------------------------------------------------

function axe_horde_counter_helix:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("radius")
end

-------------------------------------------------------------------------------------------------------------------------

function axe_horde_counter_helix:GetEffectiveCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("radius")
end

-------------------------------------------------------------------------------------------------------------------------

function axe_horde_counter_helix:GetIntrinsicModifierName()
	return "modifier_axe_horde_counter_helix"
end

-------------------------------------------------------------------------------------------------------------------------

modifier_axe_horde_counter_helix = class({})

function modifier_axe_horde_counter_helix:IsPurgable()	return false end
-------------------------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.radius = hAbility:GetSpecialValueFor("radius")
	self.str_damage = hAbility:GetSpecialValueFor("str_damage") / 100

	self.nAttacks = hAbility:GetSpecialValueFor("trigger_attacks")

	if IsServer() then
		self:SetStackCount(self.nAttacks)

		self.pBlur = hAbility.pBlur
		self.pAttackSound = hAbility.pAttackSound

		self.damage = hAbility:GetSpecialValueFor("damage")
		self.damageTable = {
			attacker = self:GetCaster(),
			damage_type = hAbility:GetAbilityDamageType(),
			--damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
			ability = hAbility,
		}
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.damage = hAbility:GetSpecialValueFor("damage")
	self.radius = hAbility:GetSpecialValueFor("radius")
	self.str_damage = hAbility:GetSpecialValueFor("str_damage") / 100
	self.nAttacks = hAbility:GetSpecialValueFor("trigger_attacks")
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND
	}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix:OnAttackLanded( params )
	if IsClient() then return 0 end

	local hTarget = params.target
	local hAttacker = params.attacker
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	local bIsValidAxeAttack = false
	local bIsValidEnemyAttack = false

	if hParent:HasScepter() and hAttacker == hParent and not hTarget:IsBuilding() and not hTarget:IsOther() and hParent:GetTeamNumber() ~= hTarget:GetTeamNumber() then
		bIsValidAxeAttack = true
	end

	if hTarget == hParent and hAttacker:GetTeamNumber() ~= hTarget:GetTeamNumber() and not hAttacker:IsBuilding() and not hAttacker:IsOther() then
		bIsValidEnemyAttack = true
	end

	if hTarget:PassivesDisabled() or not hAbility:IsCooldownReady() then
		return 0 
	end

	if not bIsValidAxeAttack and not bIsValidEnemyAttack then return 0 end

	self:DecrementStackCount()

	if self:GetStackCount() < 1 then
		self:Counter(true)
		self:SetStackCount(self.nAttacks)
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix:Counter(bUseCooldown)
	if IsServer() then
		local hCaster = self:GetParent()
		local hAbility = self:GetAbility()
		local vOrigin = hCaster:GetAbsOrigin()

		self.damageTable.damage = self.damage + hCaster:GetStrength() * self.str_damage

		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			self.damageTable.victim = hEnemy
			ApplyDamage( self.damageTable )

			if hCaster:HasScepter() then
				hEnemy:AddNewModifier(hCaster, hAbility, "modifier_axe_horde_counter_helix_shard_debuff", {duration = hAbility:GetSpecialValueFor("shard_duration") * (1 - hEnemy:GetStatusResistance())})
			end
		end

		if bUseCooldown then
			hAbility:UseResources(false, false, false, true)
		end

		hCaster:StartGesture(ACT_DOTA_CAST_ABILITY_3)
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_axe/axe_counterhelix.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))
		
		local nBlurFX = ParticleManager:CreateParticle(self.pBlur, PATTACH_ABSORIGIN_FOLLOW, hCaster)
		ParticleManager:SetParticleControlEnt(nBlurFX, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", vOrigin, true)
		ParticleManager:SetParticleControlEnt(nBlurFX, 2, hCaster, PATTACH_POINT_FOLLOW, "attach_attack2", vOrigin, true)
		ParticleManager:SetParticleControlEnt(nBlurFX, 3, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", vOrigin, true)
		ParticleManager:SetParticleControlEnt(nBlurFX, 5, hCaster, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", vOrigin, true)
		ParticleManager:ReleaseParticleIndex(nBlurFX)

		EmitSoundOn("Hero_Axe.CounterHelix", hCaster)
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix:GetAttackSound()
    return self.pAttackSound
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix:CosmeticChanged()
	local hAbility = self:GetAbility()

    self.pAttackSound = hAbility.pAttackSound
    self.pBlur = hAbility.pBlur
end


----------------------------------------------------------------------------------------------------
if modifier_axe_horde_counter_helix_shard_debuff == nil then modifier_axe_horde_counter_helix_shard_debuff = class({}) end

function modifier_axe_horde_counter_helix_shard_debuff:IsPurgable()		return true end
function modifier_axe_horde_counter_helix_shard_debuff:RemoveOnDeath()	return true end
function modifier_axe_horde_counter_helix_shard_debuff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
-----------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix_shard_debuff:OnCreated(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.nDamagePct = -hAbility:GetSpecialValueFor("shard_damage_reduction")
	self.nMaxStacks = hAbility:GetSpecialValueFor("shard_max_stacks")
	self.nReduction = 0

	if IsServer() then
		self:SetStackCount(1)
	end
end

function modifier_axe_horde_counter_helix_shard_debuff:OnRefresh(kv)
	if IsServer() then
		if self:GetStackCount() < self.nMaxStacks then
			self:IncrementStackCount()
		end
	end
end


-----------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix_shard_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix_shard_debuff:OnTooltip()
	return self.nDamagePct * self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------

function modifier_axe_horde_counter_helix_shard_debuff:GetModifierDamageOutgoing_Percentage(params)
	local hAttacker = params.attacker
	local hTarget = params.target
	
	if hAttacker ~= self:GetParent() or hTarget ~= self:GetCaster() then
		return 0
	end

	return self.nDamagePct * self:GetStackCount()
end