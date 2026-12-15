modifier_jungle_boss_enraged = class({})

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:IsPurgable()			return false end
function modifier_jungle_boss_enraged:IsPurgeException()	return false end
function modifier_jungle_boss_enraged:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:OnCreated(kv)
	local hParent = self:GetParent()

	self.nCooldownReduction = 35
	self.nMoveSpeedBonusPct = 300
	self.bUnlockMoveSpeed = 1
	self.nMoveSpeedLimit = 700
	self.nBonusDamage = hParent:GetDamageMax()

	EmitSoundOn("JungleBoss.Enraged", hParent)

	if IsServer() then
		Timers:CreateTimer(1.5, function()
			if hParent:GetUnitName() == "npc_dota_creature_map_boss_legion" then
				EmitSoundOn("JC_Enraged", hParent)
			else
				EmitSoundOn("ID_Enraged", hParent)
			end
		end)
	end
end

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE_STACKING
	}
	
	return hFunctions
end

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:GetModifierPercentageCooldownStacking()
	return self.nCooldownReduction
end

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:GetModifierPreAttack_BonusDamage()
	return self.nBonusDamage
end

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:GetModifierIgnoreMovespeedLimit()
	return self.bUnlockMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:GetModifierMoveSpeed_Limit()
	return self.nMoveSpeedLimit
end

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeedBonusPct
end

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:GetEffectName()
	return "particles/generic_gameplay/boss_enraged_form.vpcf"
end

--------------------------------------------------------------------------------

function modifier_jungle_boss_enraged:GetTexture()
	return "horde_devour"
end