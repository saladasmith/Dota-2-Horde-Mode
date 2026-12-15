LinkLuaModifier("modifier_accursed_demon_dark_prominence", 		"heroes/hero_accursed_demon/accursed_demon_dark_prominence.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_accursed_demon_dark_prominence_buff", "heroes/hero_accursed_demon/accursed_demon_dark_prominence.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

accursed_demon_dark_prominence = class({})

--------------------------------------------------------------------------------

function accursed_demon_dark_prominence:Precache( context )
    PrecacheResource("particle", "particles/accursed_demon/accursed_demon_dark_prominence.vpcf", context)
end

--------------------------------------------------------------------------------

function accursed_demon_dark_prominence:Spawn()
	if IsServer() then
		self:GetCaster():SetMaterialGroup("1")
	end
end

--------------------------------------------------------------------------------

function accursed_demon_dark_prominence:OnUpgrade()
	if self:GetLevel() == 1 then
    	self:ToggleAutoCast()
    end
end

--------------------------------------------------------------------------------

function accursed_demon_dark_prominence:GetCastRange(vLocation, hTarget)
	return self:GetCaster():Script_GetAttackRange()
end

-------------------------------------------------------------------------------------------------------------------------

function accursed_demon_dark_prominence:GetIntrinsicModifierName()
    return "modifier_accursed_demon_dark_prominence"
end

--------------------------------------------------------------------------------

modifier_accursed_demon_dark_prominence = modifier_accursed_demon_dark_prominence or class({})

function modifier_accursed_demon_dark_prominence:IsHidden()			return true end
function modifier_accursed_demon_dark_prominence:IsPurgable() 		return false end
function modifier_accursed_demon_dark_prominence:GetAttributes()	return MODIFIER_ATTRIBUTE_PERMANENT end
--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence:OnCreated(kv)
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence:OnIntervalThink()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	if not hParent:IsAlive() then
		return 0
	end

	if hAbility:IsCooldownReady() and not hParent:HasModifier("modifier_accursed_demon_dark_prominence_buff") then
		hParent:AddNewModifier(hParent, hAbility, "modifier_accursed_demon_dark_prominence_buff", {duration = -1})
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence:DeclareFunctions()
	return {MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS}
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence:GetActivityTranslationModifiers(params)
    return "arcana_style"
end

--------------------------------------------------------------------------------

modifier_accursed_demon_dark_prominence_buff = modifier_accursed_demon_dark_prominence_buff or class({})

function modifier_accursed_demon_dark_prominence_buff:IsHidden()		return true end
function modifier_accursed_demon_dark_prominence_buff:IsPurgable() 		return false end
function modifier_accursed_demon_dark_prominence_buff:GetAttributes()	return MODIFIER_ATTRIBUTE_PERMANENT end
--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence_buff:OnCreated(params)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.nStartWidth = hAbility:GetSpecialValueFor("cleave_starting_width")
	self.nEndWidth = hAbility:GetSpecialValueFor("cleave_ending_width")
	self.nDistance = hAbility:GetSpecialValueFor("cleave_distance")
	self.nPctDamage = hAbility:GetSpecialValueFor("cleave_damage")
	self.nBonusDamage = hAbility:GetSpecialValueFor("bonus_damage")

	if hParent:HasTalent("special_bonus_unique_accursed_demon_dark_prominence_cleave") then
		self.nPctDamage = self.nPctDamage + hParent:GetTalentValue("special_bonus_unique_accursed_demon_dark_prominence_cleave")
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence_buff:DeclareFunctions()
	local funcs = {
    	MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
    	MODIFIER_EVENT_ON_ATTACK_START,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
    }

    return funcs
end


--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence_buff:OnAttackStart(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local bInstant = params.no_attack_cooldown

		if hAttacker == nil or hAttacker ~= self:GetParent() or hAttacker:IsIllusion() or hTarget == nil or hAbility == nil then
			return 0
		end

		if hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
			return 0
		end

		if bInstant or hAttacker:GetCurrentActiveAbility() ~= hAbility and hAbility:GetAutoCastState() == false then
			return false
		end

		if hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end
		
		if not hTarget:IsBuilding() then
			self.bProminence = true
			hAttacker:StartGestureWithPlaybackRate(ACT_DOTA_ATTACK_EVENT, hAttacker:GetAttacksPerSecond(false))
			EmitSoundOn("AccursedDemon.DarkProminenceAttacker", hTarget)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence_buff:GetModifierPreAttack_BonusDamage()
	if IsServer() then
		if self:GetAbility():GetAutoCastState() then
			return self.nBonusDamage
		else
			return 0
		end
	end
end


--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence_buff:GetActivityTranslationModifiers(params)
	if self.bProminence then
    	return "favor"
    else
    	return ""
    end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dark_prominence_buff:OnAttackLanded( params )
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local bInstant = params.no_attack_cooldown
		local nDamage = math.floor(params.damage)

		if hAttacker == nil or hAttacker ~= self:GetParent() or hAttacker:IsIllusion() or hTarget == nil or hAbility == nil then
			return 0
		end

		if hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
			return 0
		end

		if bInstant or hAttacker:GetCurrentActiveAbility() ~= hAbility and hAbility:GetAutoCastState() == false then
			return false
		end

		if hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end
		
		if not hTarget:IsBuilding() then
			DoCleaveAttack(hAttacker, hTarget, hAbility, nDamage * self.nPctDamage / 100, self.nStartWidth, self.nEndWidth, self.nDistance, "particles/accursed_demon/accursed_demon_dark_prominence.vpcf")
		end

		EmitSoundOn("AccursedDemon.DarkProminenceAttack", hTarget)

		hAbility:UseResources(true, false, false, true)
		self:Destroy()
	end

	return 0
end