LinkLuaModifier( "modifier_item_horde_maelstrom", 			"items/item_horde_maelstrom.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier( "modifier_item_horde_maelstrom_cooldown", 	"items/item_horde_maelstrom.lua", LUA_MODIFIER_MOTION_NONE)


if item_horde_maelstrom == nil then item_horde_maelstrom = class({}) end

------------------------------------------------------------------------------------------------

function item_horde_maelstrom:Precache(context)
	PrecacheResource("particle", "particles/items_fx/chain_lightning.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/maelstorm_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/maelstorm_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/maelstorm_ti8.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/maelstorm_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/maelstrom_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/maelstrom_nemestice.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/maelstrom/maelstrom_fall2022.vpcf", context)
end

------------------------------------------------------------------------------------------------

function item_horde_maelstrom:GetIntrinsicModifierName()
	return "modifier_item_horde_maelstrom"
end

if modifier_item_horde_maelstrom == nil then modifier_item_horde_maelstrom = class({}) end

function modifier_item_horde_maelstrom:IsHidden() 		return true end
function modifier_item_horde_maelstrom:IsPurgable() 	return false end
function modifier_item_horde_maelstrom:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_horde_maelstrom:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.bonus_damage = self.ability:GetSpecialValueFor("bonus_damage")
	self.bonus_attack_speed = self.ability:GetSpecialValueFor("bonus_attack_speed")
	self.chain_chance = self.ability:GetSpecialValueFor("chain_chance")
	self.chain_damage = self.ability:GetSpecialValueFor("chain_damage")
	self.chain_strikes = self.ability:GetSpecialValueFor("chain_strikes")
	self.chain_radius = self.ability:GetSpecialValueFor("chain_radius")
	self.chain_delay = self.ability:GetSpecialValueFor("chain_delay")
	self.chain_cooldown = self.ability:GetSpecialValueFor("chain_cooldown")

	if IsServer() then
		self.damageTable = {
			victim = nil, 
			attacker = self.parent,
			damage = self.chain_damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self.ability
		}

		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_maelstrom:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

function modifier_item_horde_maelstrom:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_item_horde_maelstrom:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_horde_maelstrom:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

function modifier_item_horde_maelstrom:OnAttackLanded(params)
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hAttacker = params.attacker
	local hTarget = params.target

	if hAttacker ~= self:GetParent() or hAttacker:HasModifier("modifier_item_exalted_mjollnir") or hAttacker:HasModifier("modifier_item_horde_mjollnir") or hAttacker:IsIllusion() or hAttacker:HasModifier("modifier_item_horde_maelstrom_cooldown") then
		return
	end

	if hTarget:IsBuilding() or hTarget:IsOther() or hAbility:GetSecondaryCharges() ~= 1 then
		return
	end
	
	if RollPseudoRandom(self.chain_chance, hAbility) then
		local done = {}
		self:Lightning(hAttacker, hTarget, self.chain_strikes, true, done)
		hAttacker:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_maelstrom_cooldown", {duration = self.chain_cooldown})
	end
end

function modifier_item_horde_maelstrom:Lightning(hOrigin, hVictim, Bounces, Main, victims)
	if not hVictim then
		return 0
	end
	
	local pfx = "particles/items_fx/chain_lightning.vpcf"
	self.damageTable.victim = hVictim

	if self.parent.maelstromFx ~= nil then
    	pfx = self.parent.maelstromFx
    end

    victims[hVictim:entindex()] = true

	local lightningFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, hOrigin)
	ParticleManager:SetParticleControlEnt(lightningFx, 0, hOrigin, PATTACH_POINT_FOLLOW, "attach_hitloc", hOrigin:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(lightningFx, 1, hVictim, PATTACH_POINT_FOLLOW, "attach_hitloc", hVictim:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(lightningFx)
	ApplyDamage(self.damageTable)

	if Main then
		EmitSoundOn("Item.Maelstrom.Chain_Lightning", hOrigin)
	else
		EmitSoundOn("Item.Maelstrom.Chain_Lightning.Jump", hVictim)
	end

	Bounces = Bounces - 1
	local nTarget = self:GetNextTarget(hVictim, victims)
	if Bounces > 0 and nTarget then
		Timers:CreateTimer(self.chain_delay, function() 
			self:Lightning(hVictim, nTarget, Bounces, false, victims)
		end)
	end
end

function modifier_item_horde_maelstrom:GetNextTarget(hOrigin, Victims)
	local enemies = FindUnitsInRadius(self.parent:GetTeamNumber(), hOrigin:GetAbsOrigin(), hOrigin, self.chain_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
	if #enemies > 0 then
		for _, enemy in pairs(enemies) do
			if Victims[enemy:entindex()] ~= true and not enemy:IsBuilding() then
				return enemy
			end
		end
	end
	return nil
end


if modifier_item_horde_maelstrom_cooldown == nil then modifier_item_horde_maelstrom_cooldown = class({}) end

function modifier_item_horde_maelstrom_cooldown:IsHidden() 			return true end
function modifier_item_horde_maelstrom_cooldown:IsPurgable() 		return false end
function modifier_item_horde_maelstrom_cooldown:GetAttributes() 	return MODIFIER_ATTRIBUTE_NONE end