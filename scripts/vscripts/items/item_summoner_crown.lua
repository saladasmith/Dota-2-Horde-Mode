LinkLuaModifier("modifier_item_summoner_crown", 			"items/item_summoner_crown", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_summoner_crown_summoned", 	"items/item_summoner_crown", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_summoner_crown_dominated", 	"items/item_summoner_crown", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------------------

item_summoner_crown = class({})
item_summoner_crown_1 = item_summoner_crown
item_summoner_crown_2 = item_summoner_crown_1

------------------------------------------------------------------------------------------

function item_summoner_crown:Precache( context )
    PrecacheResource("particle", "particles/econ/items/antimage/antimage_weapon_basher_ti5/dominated_void.vpcf", context )
    PrecacheResource("particle", "particles/econ/items/antimage/antimage_weapon_basher_ti5/dominated_effect.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/antimage/antimage_weapon_basher_ti5/dominated_teleport.vpcf", context)
end

------------------------------------------------------------------------------------------

function item_summoner_crown:GetIntrinsicModifierName()
	return "modifier_item_summoner_crown"
end

------------------------------------------------------------------------------------------

function item_summoner_crown:OnSpellStart()
	local target = self:GetCursorTarget()
	local caster = self:GetCaster()
	local itemLevel = 1

	if target:IsCreep() and not target:IsConsideredHero() and not target:IsHero() and not target:IsBoss() then

		local units = FindUnitsInRadius( caster:GetTeam(), caster:GetOrigin(), nil, 50000, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		if #units > 0 then
			for _,creep in pairs(units) do
				if creep ~= nil then
					if creep:HasModifier("modifier_item_summoner_crown_dominated") and creep:GetOwner() == caster then
						creep:ForceKill(false)
					end
				end
			end
		end
		local hSourceItem = caster:FindItemInInventory("item_summoner_crown_2") or caster:FindItemInInventory("item_summoner_crown_1")
		if string.find(hSourceItem:GetName(), "2") then
			itemLevel = 2
		end


		local clone = CreateUnitByName(target:GetUnitName(), caster:GetOrigin() + RandomVector( RandomFloat( 200, 300)), true, caster, caster:GetOwner(), caster:GetTeam())
		clone:AddNewModifier(caster, self, "modifier_item_summoner_crown_dominated", {})
		clone:Purge(false, true, false, true, false)
		FindClearSpaceForUnit(clone, clone:GetAbsOrigin(), false)
		target:SetAbsOrigin(target:GetOrigin()+50000)
		target:ForceKill(false)
		local sound_cast = "dominated_teleport"
		EmitSoundOn( sound_cast, clone )
		local particle = ParticleManager:CreateParticle("particles/econ/items/antimage/antimage_weapon_basher_ti5/dominated_void.vpcf", PATTACH_ABSORIGIN_FOLLOW, clone)
		ParticleManager:SetParticleControl(particle, 0, clone:GetAbsOrigin())

		if clone:IsRangedAttacker() then
            if not clone:HasAbility("summoner_splash") then
                clone:AddAbility("summoner_splash")
                clone:FindAbilityByName("summoner_splash"):SetLevel(itemLevel)
            end
        else
            if not clone:HasAbility("summoner_cleave") then
                clone:AddAbility("summoner_cleave")
                clone:FindAbilityByName("summoner_cleave"):SetLevel(itemLevel)
            end
        end
	end
end

------------------------------------------------------------------------------------------

modifier_item_summoner_crown = class({})

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown:IsHidden() 		return true end
function modifier_item_summoner_crown:IsPurgable() 		return false end
function modifier_item_summoner_crown:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown:OnCreated()
	self.nBonusAttributes = self:GetAbility():GetSpecialValueFor("bonus_all_stats")
end

function modifier_item_summoner_crown:OnRefresh()
	self.nBonusAttributes = self:GetAbility():GetSpecialValueFor("bonus_all_stats")
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS
	}
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown:GetModifierBonusStats_Strength()
	return self.nBonusAttributes
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown:GetModifierBonusStats_Agility()
	return self.nBonusAttributes
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown:GetModifierBonusStats_Intellect()
	return self.nBonusAttributes
end

------------------------------------------------------------------------------------------

modifier_item_summoner_crown_summoned = class({})

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:IsHidden() return true end
function modifier_item_summoner_crown_summoned:IsPurgable() return false end
function modifier_item_summoner_crown_summoned:RemoveOnDeath() return true end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local sName = hParent:GetUnitName()

	self.nAGI_AttackSpeed = hAbility:GetSpecialValueFor("speed_bonus_per_agi")
    self.nAGI_Armor = hAbility:GetSpecialValueFor("armor_bonus_per_agi")
	self.nINT_Damage = hAbility:GetSpecialValueFor("damage_bonus_per_int")
	self.nSTR_HealthPct = hAbility:GetSpecialValueFor("hp_bonus_per_str")
	self.nModelScale = hAbility:GetSpecialValueFor("model_scale")

	self.nEfficiency = Summon.efficiency[sName] or 1
	self.nHealthEfficiency = Summon.HealthEfficiency[sName] or Summon.efficiency[sName] or 1
	self.bForceHealth = Summon.bForceHealth[sName]

	if hParent:HasModifier("modifier_item_summoner_crown_dominated") or hParent:HasModifier("modifier_chen_holy_persuasion") then
		self.nEfficiency = 0.35
	elseif hParent:HasModifier("modifier_lycan_feral_impulse") then
		self.nEfficiency = 0.4
	end
	
	self:OnIntervalThink()
	self:StartIntervalThink(1)
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:OnRefresh()
	self:OnCreated()
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:OnIntervalThink()
	if self:ShouldDestroy() then
		self:Destroy()
		return
	end

	local hCaster = self:GetCaster()
	local hParent = self:GetParent()

	self.nAgility = hCaster:GetAgility() * self.nEfficiency
	self.nIntellect = hCaster:GetIntellect(true) * self.nEfficiency
	self.nStrength = hCaster:GetStrength()

	if not self.nHealth then
		self.nHealth = (hParent:GetMaxHealth() * self.nStrength * self.nSTR_HealthPct / 100) * self.nHealthEfficiency
		

		if IsServer() and self.bForceHealth and not self.bForced then
			self.bForced = true
			local nNewHealth = hParent:GetMaxHealth() + self.nHealth
			hParent:SetMaxHealth(nNewHealth)
			hParent:SetBaseMaxHealth(nNewHealth)
			hParent:SetHealth(nNewHealth)
		end
	end
end

------------------------------------------------------------------------------------------
function modifier_item_summoner_crown_summoned:ShouldDestroy()
	if IsClient() then return false end
	local hAbility = self:GetAbility()

	return not hAbility or hAbility:IsNull() or hAbility:GetItemState() ~= 1 or not self:GetCaster():HasItemInInventory(hAbility:GetName())
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,
		MODIFIER_PROPERTY_MODEL_SCALE,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:GetModifierAttackSpeedBonus_Constant()
	return self.nAgility * self.nAGI_AttackSpeed
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:GetModifierPhysicalArmorBonus()
	return self.nAgility * self.nAGI_Armor
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:GetModifierDamageOutgoing_Percentage()
	return self.nIntellect * self.nINT_Damage
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:GetModifierExtraHealthBonus()
	return self.nHealth
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:GetModifierModelScale()
	return self.nModelScale
end

------------------------------------------------------------------------------------------

function modifier_item_summoner_crown_summoned:OnAbilityFullyCast(event)
	if not IsServer() then return end
	local hAbility = event.ability
	local hCaster = event.unit

	if hAbility:GetName() ~= "lone_druid_spirit_bear" or hCaster ~= self:GetCaster() then
		return
	end

	self:Destroy()

	local hParent = self:GetParent()
	local hItem = self:GetAbility()

	Timers:CreateTimer(FrameTime()*2, function()
		hParent:AddNewModifier(hCaster, hItem, "modifier_item_summoner_crown_summoned", {})
	end)
end


modifier_item_summoner_crown_dominated = class({})

--------------------------------------------------------------------------------

function modifier_item_summoner_crown_dominated:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_item_summoner_crown_dominated:OnCreated( kv )
	if not IsServer() then return end
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()
	local hAbility = self:GetAbility()

	local nMinHealth = hAbility:GetSpecialValueFor("dominate_health")

	hParent:SetTeam(hCaster:GetTeamNumber())
	hParent:SetOwner( hCaster )
	hParent:SetControllableByPlayer( hCaster:GetPlayerOwnerID(), true )

	if hParent:GetMaxHealth() < nMinHealth then
		hParent:SetBaseMaxHealth(nMinHealth)
	end

	hParent:SetHealth(hParent:GetBaseMaxHealth())
	hParent:SetMaxHealth(hParent:GetBaseMaxHealth())
	
	hParent:SetBaseMoveSpeed(hAbility:GetSpecialValueFor("dominate_movespeed"))	

	hParent:RespawnUnit()
end

--------------------------------------------------------------------------------

function modifier_item_summoner_crown_dominated:OnDestroy( kv )
	if not IsServer() then return end
	self:GetParent():ForceKill(false)
end

--------------------------------------------------------------------------------

function modifier_item_summoner_crown_dominated:CheckState()
	return {[MODIFIER_STATE_DOMINATED] = true}
end

--------------------------------------------------------------------------------

function modifier_item_summoner_crown_dominated:GetTexture()
	return "item_dominated"
end

--------------------------------------------------------------------------------

function modifier_item_summoner_crown_dominated:GetEffectName()
	return "particles/items5_fx/helm_of_the_dominator_buff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_item_summoner_crown_dominated:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end