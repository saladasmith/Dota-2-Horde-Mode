-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_horde_abyssal_blade == nil then item_horde_abyssal_blade = class({}) end
LinkLuaModifier( "modifier_item_horde_abyssal_blade", "items/item_horde_abyssal_blade.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_abyssal_blade_stun", "items/item_horde_abyssal_blade.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_abyssal_blade_cooldown", "items/item_horde_abyssal_blade.lua", LUA_MODIFIER_MOTION_NONE )


function item_horde_abyssal_blade:GetIntrinsicModifierName()
	return "modifier_item_horde_abyssal_blade" 
end

function item_horde_abyssal_blade:GetAOERadius()
	return self:GetSpecialValueFor("bash_radius") 
end



function item_horde_abyssal_blade:OnSpellStart()
	local target = self:GetCursorTarget()
	if target:TriggerSpellAbsorb(self) then
		return nil
	end

	local caster = self:GetCaster()
	local stun_dur = self:GetSpecialValueFor("stun_duration")
	local bash_radius = self:GetSpecialValueFor("bash_radius")

	local stun_sfx = "DOTA_Item.AbyssalBlade.Activate"    
	local bash_pfx = "particles/items_fx/abyssal_blade.vpcf"

	local blink_sfx = "Item.AbyssalBlade.Blink"
	local blink_start_pfx = "particles/items_fx/abyssal_blink_start.vpcf"
	local blink_end_pfx = "particles/items_fx/abyssal_blink_end.vpcf"



	EmitSoundOn(blink_sfx, caster)
	local blinkStart = ParticleManager:CreateParticle(blink_start_pfx, PATTACH_ABSORIGIN, caster)
	ParticleManager:ReleaseParticleIndex(blinkStart)
	
	FindClearSpaceForUnit(self:GetCaster(), target:GetAbsOrigin() - self:GetCaster():GetForwardVector() * math.random(-100,100), false)
	
	local blinkEnd = ParticleManager:CreateParticle(blink_end_pfx, PATTACH_ABSORIGIN, caster)
	ParticleManager:ReleaseParticleIndex(blinkEnd)

	EmitSoundOn(stun_sfx, target)
	local enemies = FindUnitsInRadius( caster:GetTeam(), target:GetOrigin(), target, bash_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	if #enemies > 0 then
		for _,enemy in pairs(enemies) do
			if enemy ~= nil then
				enemy:AddNewModifier(caster, self, "modifier_item_horde_abyssal_blade_stun", {duration = stun_dur * (1 - enemy:GetStatusResistance())})
				local stunFx = ParticleManager:CreateParticle(bash_pfx, PATTACH_ABSORIGIN_FOLLOW, enemy)
				ParticleManager:SetParticleControl(stunFx, 0, enemy:GetAbsOrigin())
				ParticleManager:ReleaseParticleIndex(stunFx)
			end
		end
	end

	caster:AddNewModifier(caster, self, "modifier_item_horde_abyssal_blade_cooldown", {duration = self:GetSpecialValueFor("bash_cooldown")})
end

if modifier_item_horde_abyssal_blade == nil then modifier_item_horde_abyssal_blade = class({}) end


function modifier_item_horde_abyssal_blade:IsHidden()		return true end
function modifier_item_horde_abyssal_blade:IsPurgable()		return false end
function modifier_item_horde_abyssal_blade:RemoveOnDeath()	return false end
function modifier_item_horde_abyssal_blade:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end


function modifier_item_horde_abyssal_blade:OnCreated()
	self.bash = false
	self.bash_radius = self:GetAbility():GetSpecialValueFor("bash_radius")
	self.block_chance = self:GetAbility():GetSpecialValueFor("block_chance")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_health = self:GetAbility():GetSpecialValueFor("bonus_health")
	self.bash_cooldown = self:GetAbility():GetSpecialValueFor("bash_cooldown")
	self.bash_duration = self:GetAbility():GetSpecialValueFor("bash_duration")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.bash_chance_melee = self:GetAbility():GetSpecialValueFor("bash_chance_melee")
	self.bonus_health_regen = self:GetAbility():GetSpecialValueFor("bonus_health_regen")
	self.bash_chance_ranged = self:GetAbility():GetSpecialValueFor("bash_chance_ranged")
	self.block_damage_melee = self:GetAbility():GetSpecialValueFor("block_damage_melee")
	self.block_damage_ranged = self:GetAbility():GetSpecialValueFor("block_damage_ranged")
	self.bonus_chance_damage = self:GetAbility():GetSpecialValueFor("bonus_chance_damage")

	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_abyssal_blade:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

function modifier_item_horde_abyssal_blade:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_CONSTANT_BLOCK,
	}
end

function modifier_item_horde_abyssal_blade:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_horde_abyssal_blade:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

function modifier_item_horde_abyssal_blade:GetModifierHealthBonus()
	return self.bonus_health
end

function modifier_item_horde_abyssal_blade:GetModifierConstantHealthRegen()
	return self.bonus_health_regen
end

function modifier_item_horde_abyssal_blade:GetModifierPhysical_ConstantBlock()
	if self:GetAbility() and RollPseudoRandom(self.block_chance, self:GetAbility()) then
		if self:GetParent():IsRangedAttacker() then
			return self.block_damage_ranged
		else
			return self.block_damage_melee
		end
	end
end

function modifier_item_horde_abyssal_blade:OnAttack(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local sAttackerName = hAttacker:GetName()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if not hTarget.IsBuilding or hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		if hAttacker:IsMonkeyClone() or sAttackerName == "npc_dota_hero_spirit_breaker" or sAttackerName == "npc_dota_hero_faceless_void" or sAttackerName == "npc_dota_hero_slardar" or hAttacker:IsIllusion() then
			return 0
		end

		if hAbility:GetSecondaryCharges() ~= 1 or hAttacker:HasModifier("modifier_item_horde_abyssal_blade_cooldown") or hAttacker:HasModifier("modifier_item_ataraxia") then
			return 0
		end

		if not self:GetParent():IsMeleeAttacker() then
			if RollPseudoRandom(self.bash_chance_ranged, self:GetAbility()) then
				self.bash = true
			end
		else
			if RollPseudoRandom(self.bash_chance_melee, self:GetAbility()) then
				self.bash = true
			end
		end
	end
end

function modifier_item_horde_abyssal_blade:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if self.bash ~= true then
			return 0
		end

		self.bash = false

		hAttacker:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_abyssal_blade_cooldown", {duration = self.bash_cooldown})
		
		local damage_table = {
			ability = hAbility,
			attacker = hAttacker,
			victim = nil,
			damage = self.bonus_chance_damage,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION
		}

		hTarget:EmitSound("DOTA_Item.SkullBasher")

		local enemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetOrigin(), hTarget, self.bash_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		if #enemies > 0 then
			for _,enemy in pairs(enemies) do
				damage_table.victim = enemy
				ApplyDamage(damage_table)
				enemy:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_abyssal_blade_stun", {duration = self.bash_duration * (1 - enemy:GetStatusResistance())})
			end
		end
	end
end

----------------------------------------------------------------------------------------------------
if modifier_item_horde_abyssal_blade_stun == nil then modifier_item_horde_abyssal_blade_stun = class({}) end


function modifier_item_horde_abyssal_blade_stun:IsHidden()			return false end
function modifier_item_horde_abyssal_blade_stun:IsStunDebuff()		return true end
function modifier_item_horde_abyssal_blade_stun:IsPurgeException()	return true end
function modifier_item_horde_abyssal_blade_stun:RemoveOnDeath()	return true end

function modifier_item_horde_abyssal_blade_stun:OnCreated(kv)
	if not IsServer() then return 0 end
	local bashedFx = ParticleManager:CreateParticle("particles/items_fx/basher.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
	ParticleManager:SetParticleControlEnt(bashedFx, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(bashedFx, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(bashedFx, 2, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), true)
	if self:GetCaster():ScriptLookupAttachment( "attach_attack2" )~=0 then 
		ParticleManager:SetParticleControlEnt(bashedFx, 3, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack2", self:GetCaster():GetAbsOrigin(), true)
	end
	ParticleManager:ReleaseParticleIndex(bashedFx)
end

function modifier_item_horde_abyssal_blade_stun:GetTexture()	
	return "item_abyssal_blade"
end

function modifier_item_horde_abyssal_blade_stun:CheckState()	
	return {
		[MODIFIER_STATE_STUNNED] = true
	}
end

function modifier_item_horde_abyssal_blade_stun:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION
	}
end

function modifier_item_horde_abyssal_blade_stun:GetOverrideAnimation()
	return ACT_DOTA_DISABLED
end

function modifier_item_horde_abyssal_blade_stun:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_item_horde_abyssal_blade_stun:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end




modifier_item_horde_abyssal_blade_cooldown = modifier_item_horde_abyssal_blade_cooldown or class({})

function modifier_item_horde_abyssal_blade_cooldown:IsHidden() 		return true end
function modifier_item_horde_abyssal_blade_cooldown:IsPurgable() 	return false end
function modifier_item_horde_abyssal_blade_cooldown:RemoveOnDeath()	return true end