LinkLuaModifier("modifier_bounty_hunter_horde_jinada", 		"heroes/hero_bounty_hunter/bounty_hunter_horde_jinada", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bounty_hunter_horde_jinada_buff", "heroes/hero_bounty_hunter/bounty_hunter_horde_jinada", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

bounty_hunter_horde_jinada = class({})

--------------------------------------------------------------------------------

function bounty_hunter_horde_jinada:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_hand_l.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_hand_r.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_bounty_hunter/bounty_hunter_jinada.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/bounty_hunter/bounty_hunter_ti9_immortal/bh_ti9_immortal_jinada_active_r.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/bounty_hunter/bounty_hunter_ti9_immortal/bh_ti9_immortal_jinada.vpcf", context)
end

--------------------------------------------------------------------------------

function bounty_hunter_horde_jinada:Spawn()
    if IsServer() then
        self:InitCustomTexture()
        self.pRight = "particles/units/heroes/hero_bounty_hunter/bounty_hunter_hand_r.vpcf"
		self.pJinada = "particles/units/heroes/hero_bounty_hunter/bounty_hunter_jinada.vpcf"
    end
end

-------------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_jinada:GetAbilityTextureName()
    return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function bounty_hunter_horde_jinada:CosmeticChanged()
    local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
    if CustomEffects and CustomEffects.texture then
        self.pRight = sIconToEffectPath[CustomEffects.texture][1]
        self.pJinada = sIconToEffectPath[CustomEffects.texture][2]
    end
end

--------------------------------------------------------------------------------

function bounty_hunter_horde_jinada:OnUpgrade()
	if self:GetLevel() == 1 then
    	self:ToggleAutoCast()
    end
end

--------------------------------------------------------------------------------

function bounty_hunter_horde_jinada:GetCastRange(vLocation, hTarget)
	return self:GetCaster():Script_GetAttackRange()
end

-------------------------------------------------------------------------------------------------------------------------

function bounty_hunter_horde_jinada:GetIntrinsicModifierName()
    return "modifier_bounty_hunter_horde_jinada"
end

--------------------------------------------------------------------------------

modifier_bounty_hunter_horde_jinada = modifier_bounty_hunter_horde_jinada or class({})

function modifier_bounty_hunter_horde_jinada:IsHidden()			return true end
function modifier_bounty_hunter_horde_jinada:IsPurgable() 		return false end
function modifier_bounty_hunter_horde_jinada:GetAttributes()	return MODIFIER_ATTRIBUTE_PERMANENT end
--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_jinada:OnCreated(kv)
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_jinada:OnIntervalThink()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	if not hParent:IsAlive() then
		return 0
	end

	if hAbility:IsCooldownReady() and not hParent:HasModifier("modifier_bounty_hunter_horde_jinada_buff") then
		hParent:AddNewModifier(hParent, hAbility, "modifier_bounty_hunter_horde_jinada_buff", {duration = -1})
	end
end

--------------------------------------------------------------------------------

modifier_bounty_hunter_horde_jinada_buff = modifier_bounty_hunter_horde_jinada_buff or class({})

function modifier_bounty_hunter_horde_jinada_buff:IsHidden()		return true end
function modifier_bounty_hunter_horde_jinada_buff:IsPurgable() 		return false end
function modifier_bounty_hunter_horde_jinada_buff:GetAttributes()	return MODIFIER_ATTRIBUTE_PERMANENT end
--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_jinada_buff:OnCreated(params)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nGoldSteal = hAbility:GetSpecialValueFor("gold_steal")
	self.pJinada = hAbility.pJinada
	self.pRight = hAbility.pRight

	if IsServer() then	
		if not hParent.bDifferentWeapon then
			local RightGlowFx = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_hand_r.vpcf", PATTACH_ABSORIGIN, hParent)
			ParticleManager:SetParticleControlEnt(RightGlowFx, 0, hParent, PATTACH_POINT_FOLLOW, "attach_weapon1", hParent:GetAbsOrigin(), true)
			self:AddParticle(RightGlowFx, false, false, -1, false, false)

			local LeftGlowFx = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_hand_l.vpcf", PATTACH_ABSORIGIN, hParent)
			ParticleManager:SetParticleControlEnt(LeftGlowFx, 0, hParent, PATTACH_POINT_FOLLOW, "attach_weapon2", hParent:GetAbsOrigin(), true)
			self:AddParticle(LeftGlowFx, false, false, -1, false, false)
		elseif self.pRight == "particles/econ/items/bounty_hunter/bounty_hunter_ti9_immortal/bh_ti9_immortal_jinada_active_r.vpcf" then
			local RightGlowFx = ParticleManager:CreateParticle(self.pRight, PATTACH_ABSORIGIN_FOLLOW, hParent.bounty_weapon)
			ParticleManager:SetParticleControlEnt(RightGlowFx, 4, hParent.bounty_weapon, PATTACH_POINT_FOLLOW, "attach_elbow_fx", hParent:GetAbsOrigin(), true)
			ParticleManager:SetParticleControl(RightGlowFx, 7, hParent:GetAbsOrigin())
			self:AddParticle(RightGlowFx, false, false, -1, false, false)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_jinada_buff:OnRefresh()
	local hAbility = self:GetAbility()

	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nGoldSteal = hAbility:GetSpecialValueFor("gold_steal")
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_jinada_buff:DeclareFunctions()
	return {
    	MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_jinada_buff:GetModifierPreAttack_BonusDamage()
	if IsServer() then
		if self:GetAbility():GetAutoCastState() then
			return self.nDamage
		else
			return 0
		end
	else
		return self.nDamage
	end
end

--------------------------------------------------------------------------------

function modifier_bounty_hunter_horde_jinada_buff:OnAttackLanded( params )
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local hTossAbility = hAttacker:FindAbilityByName("bounty_hunter_horde_shuriken_toss")

		if hAttacker == nil or hAttacker ~= self:GetParent() or hAttacker:IsIllusion() or hTarget == nil or hAbility == nil or hAttacker:PassivesDisabled() then
			return 0
		end

		if hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
			return 0
		end

		if hAttacker:GetCurrentActiveAbility() ~= hAbility and hAbility:GetAutoCastState() == false then
			return false
		end

		if hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end
		
		if not hTarget:IsBuilding() then
			PlayerResource:ModifyGold(hAttacker:GetPlayerID(), self.nGoldSteal, false, DOTA_ModifyGold_Unspecified)

			local nJinadaFX = ParticleManager:CreateParticle(self.pJinada, PATTACH_ABSORIGIN_FOLLOW, hTarget)
	        ParticleManager:SetParticleControlEnt(nJinadaFX, 0, hTarget, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	        ParticleManager:SetParticleControlEnt(nJinadaFX, 1, hAttacker, PATTACH_POINT_FOLLOW, "attach_hitloc",  hAttacker:GetAbsOrigin(), true)
	        ParticleManager:ReleaseParticleIndex(nJinadaFX)
	        PopupNumbers(hTarget, "gold", Vector(255, 200, 33), 2.0, self.nGoldSteal, POPUP_SYMBOL_PRE_PLUS, nil)

	        EmitSoundOn("DOTA_Item.Hand_Of_Midas", hTarget)

	        if hAttacker:HasTalent("special_bonus_unique_bounty_hunter_jinada_toss") then
	        	if hTossAbility and hTossAbility:IsTrained() and RollPseudoRandom(hAttacker:GetTalentValue("special_bonus_unique_bounty_hunter_jinada_toss"), hAbility) then
	        		hAttacker:SetCursorCastTarget(hTarget)
	        		hTossAbility:OnSpellStart()
	        	end
	        end
		end

		EmitSoundOn("Hero_BountyHunter.Jinada", hTarget)

		self:GetAbility():UseResources(false, false, false, true)
		self:Destroy()
	end

	return 0
end