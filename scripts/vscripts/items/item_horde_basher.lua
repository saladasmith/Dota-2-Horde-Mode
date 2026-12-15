-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_horde_basher == nil then item_horde_basher = class({}) end
LinkLuaModifier( "modifier_item_horde_basher", "items/item_horde_basher.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_basher_stun", "items/item_horde_basher.lua", LUA_MODIFIER_MOTION_NONE )


function item_horde_basher:GetIntrinsicModifierName()
	return "modifier_item_horde_basher" 
end



if modifier_item_horde_basher == nil then modifier_item_horde_basher = class({}) end


function modifier_item_horde_basher:IsHidden()		return true end
function modifier_item_horde_basher:IsPurgable()	return false end
function modifier_item_horde_basher:RemoveOnDeath()	return false end
function modifier_item_horde_basher:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_horde_basher:AllowIllusionDuplicate()
	return false
end

function modifier_item_horde_basher:OnCreated()
	self.bash = false
	if not self:GetAbility() then self:Destroy() end
	self.bash_radius = self:GetAbility():GetSpecialValueFor("bash_radius")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bash_duration = self:GetAbility():GetSpecialValueFor("bash_duration")
	self.bonus_strength = self:GetAbility():GetSpecialValueFor("bonus_strength")
	self.bash_chance_melee = self:GetAbility():GetSpecialValueFor("bash_chance_melee")
	self.bash_chance_ranged = self:GetAbility():GetSpecialValueFor("bash_chance_ranged")
	self.bonus_chance_damage = self:GetAbility():GetSpecialValueFor("bonus_chance_damage")

	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_basher:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

function modifier_item_horde_basher:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

function modifier_item_horde_basher:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_horde_basher:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

function modifier_item_horde_basher:OnAttack(params)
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

		if hAttacker:HasModifier("modifier_item_horde_abyssal_blade") or hAttacker:HasModifier("modifier_item_ataraxia") or hAttacker:IsMonkeyClone() or hAttacker:IsIllusion() then
			return 0
		end

		if sAttackerName == "npc_dota_hero_spirit_breaker" or sAttackerName == "npc_dota_hero_faceless_void" or sAttackerName == "npc_dota_hero_slardar" then
			return 0
		end

		if hAbility:GetSecondaryCharges() ~= 1 or not hAbility:IsCooldownReady() then
			return 0 
		end

		if not self:GetParent():IsMeleeAttacker() then
			if RollPseudoRandom(self.bash_chance_ranged, hAbility) then
				self.bash = true
			end
		else
			if RollPseudoRandom(self.bash_chance_melee, hAbility) then
				self.bash = true
			end
		end
	end
end

function modifier_item_horde_basher:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil or self.bash ~= true then
			return 0
		end

		self.bash = false

		hAbility:UseResources(false, false, false, true)

		local damage_table = {
			ability = hAbility,
			attacker = hAttacker,
			damage = self.bonus_chance_damage,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION
		}

		hTarget:EmitSound("DOTA_Item.SkullBasher")
		local enemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetOrigin(), hTarget, self.bash_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		if #enemies > 0 then
			for _,enemy in pairs(enemies) do
				if enemy ~= nil then
					damage_table.victim = enemy
					ApplyDamage(damage_table)
					enemy:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_basher_stun", {duration = self.bash_duration * (1 - enemy:GetStatusResistance())})					
				end
			end
		end
		
	end
end

----------------------------------------------------------------------------------------------------
if modifier_item_horde_basher_stun == nil then modifier_item_horde_basher_stun = class({}) end


function modifier_item_horde_basher_stun:IsHidden()			return false end
function modifier_item_horde_basher_stun:IsStunDebuff()		return true end
function modifier_item_horde_basher_stun:IsPurgeException()	return true end
function modifier_item_horde_basher_stun:RemoveOnDeath()	return true end

function modifier_item_horde_basher_stun:OnCreated(kv)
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


function modifier_item_horde_basher_stun:GetTexture()	
	return "item_basher"
end

function modifier_item_horde_basher_stun:CheckState()	
	return {
		[MODIFIER_STATE_STUNNED] = true
	}
end

function modifier_item_horde_basher_stun:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION
	}
end

function modifier_item_horde_basher_stun:GetOverrideAnimation()
	return ACT_DOTA_DISABLED
end

function modifier_item_horde_basher_stun:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_item_horde_basher_stun:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end
