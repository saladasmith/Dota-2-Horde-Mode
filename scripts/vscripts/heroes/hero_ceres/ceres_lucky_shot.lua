LinkLuaModifier("modifier_ceres_lucky_shot", 			"heroes/hero_ceres/ceres_lucky_shot.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ceres_lucky_shot_disarm", 	"heroes/hero_ceres/ceres_lucky_shot.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

ceres_lucky_shot = class({})
--------------------------------------------------------------------------------

function ceres_lucky_shot:Precache( context )
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_pangolier.vsndevts", context)
    PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_luckyshot_disarm_cast.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_luckyshot_disarm_debuff.vpcf", context)
end

--------------------------------------------------------------------------------

function ceres_lucky_shot:GetIntrinsicModifierName()
    return "modifier_ceres_lucky_shot"
end

--------------------------------------------------------------------------------


modifier_ceres_lucky_shot = class({})

function modifier_ceres_lucky_shot:IsPurgable()	return false end
function modifier_ceres_lucky_shot:IsHidden()		return true end
--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nChance = hAbility:GetSpecialValueFor("chance_pct")
	self.flDuration = hAbility:GetSpecialValueFor("duration")

	if self:GetParent():IsIllusion() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot:OnRefresh(kv)
	self.nChance = self:GetAbility():GetSpecialValueFor("chance_pct")
	self.flDuration = self:GetAbility():GetSpecialValueFor("duration")
end

--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target

		if hAttacker ~= self:GetParent() or hAttacker:PassivesDisabled() or hTarget:IsBuilding() or hTarget:IsMagicImmune() or not RollPseudoRandom(self.nChance, hAttacker) then
			return 0
		end

		hTarget:AddNewModifier(hAttacker, self:GetAbility(), "modifier_ceres_lucky_shot_disarm", {duration = self.flDuration * (1 - hTarget:GetStatusResistance())})

		--local nDisarmedFX = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_luckyshot_disarm_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker)
		--ParticleManager:SetParticleControl(nDisarmedFX, 1, hTarget:GetAbsOrigin())
		--ParticleManager:ReleaseParticleIndex(nDisarmedFX)
	end
end

--------------------------------------------------------------------------------

modifier_ceres_lucky_shot_disarm = class({})

function modifier_ceres_lucky_shot_disarm:IsPurgable()	return true end
function modifier_ceres_lucky_shot_disarm:IsHidden()		return false end
--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot_disarm:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	self.nArmor = hAbility:GetSpecialValueFor("armor")

	if hCaster:HasTalent("special_bonus_unique_ceres_lucky_shot_armor") then
		self.nArmor = self.nArmor + hCaster:GetTalentValue("special_bonus_unique_ceres_lucky_shot_armor")
	end

	self.nArmor = -self.nArmor

	if IsServer() then
		if hParent:IsConsideredHero() then
			EmitSoundOn("Hero_Pangolier.LuckyShot.Proc", hTarget)
		else
			EmitSoundOn("Hero_Pangolier.LuckyShot.Proc.Creep", hTarget)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot_disarm:CheckState()
	local state = {
		[MODIFIER_STATE_DISARMED] = true
	}

	return state
end

--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot_disarm:DeclareFunctions()
	local funcs =	{
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot_disarm:GetModifierPhysicalArmorBonus()
	return self.nArmor
end

--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot_disarm:GetEffectName()
	return "particles/units/heroes/hero_ceres/ceres_luckyshot_disarm_debuff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot_disarm:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_ceres_lucky_shot_disarm:ShouldUseOverheadOffset()
	return true
end