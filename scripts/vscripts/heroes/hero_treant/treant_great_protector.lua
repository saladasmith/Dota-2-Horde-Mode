treant_great_protector = class({})
LinkLuaModifier( "modifier_treant_great_protector", "heroes/hero_treant/treant_great_protector", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function treant_great_protector:Spawn()
	if IsServer() then
		self:SetLevel(1)
	end
end

--------------------------------------------------------------------------------

function treant_great_protector:OnInventoryContentsChanged()
	if self:GetCaster():HasScepter() then
		self:SetHidden(false)
	else
		self:SetHidden(true)
	end
end

--------------------------------------------------------------------------------

function treant_great_protector:OnSpellStart()
	local hCaster = self:GetCaster()

	EmitSoundOn("Hero_Treant.NaturesGuise.On", hCaster)
	hCaster:AddNewModifier(hCaster, self, "modifier_treant_great_protector", {duration = self:GetSpecialValueFor("duration")})
end

--------------------------------------------------------------------------------

modifier_treant_great_protector = class({})

--------------------------------------------------------------------------------

function modifier_treant_great_protector:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_treant_great_protector:OnCreated(kv)
	if IsServer() then
		local hAbility = self:GetAbility()
		local nBaseStrength = hAbility:GetSpecialValueFor("bonus_strength")
		local nPctStrength = hAbility:GetSpecialValueFor("bonus_strength_pct")
		local nCurrentStrength = self:GetParent():GetStrength()

		self.nSpeedLimit = hAbility:GetSpecialValueFor("move_speed")
		self.nModelScale = hAbility:GetSpecialValueFor("model_scale")
		self.nHealTicks = 0		

		self.nBonusStrength = nBaseStrength + nCurrentStrength * nPctStrength / 100

		self:SetHasCustomTransmitterData( true )
		self:StartIntervalThink( 0.05 )
	end
end

--------------------------------------------------------------------------------

function modifier_treant_great_protector:AddCustomTransmitterData( )
	return
	{
		nBonusStrength = self.nBonusStrength,
		nSpeedLimit = self.nSpeedLimit,
	}
end

--------------------------------------------------------------------------------

function modifier_treant_great_protector:HandleCustomTransmitterData( data )
	self.nBonusStrength = data.nBonusStrength
	self.nSpeedLimit = data.nSpeedLimit
end

--------------------------------------------------------------------------------

function modifier_treant_great_protector:OnRemoved()
	if IsServer() then
		local flHealth = self:GetParent():GetHealth() 
		local flMaxHealth = self:GetParent():GetMaxHealth()
		local flHealthPct = flHealth / flMaxHealth

		self:GetParent():CalculateStatBonus(true)

		local flNewHealth = self:GetParent():GetHealth()  
		local flNewMaxHealth = self:GetParent():GetMaxHealth()

		local flNewDesiredHealth = flNewMaxHealth * flHealthPct
		if flNewHealth ~= flNewDesiredHealth then
			self:GetParent():ModifyHealth( flNewDesiredHealth, self:GetAbility(), false, 0 )
		end	
	end
end

--------------------------------------------------------------------------------

function modifier_treant_great_protector:OnIntervalThink()
	if IsServer() then
		if not self:GetParent() or not self:GetParent():IsAlive() then
			return 0
		end
		
		self:GetParent():Heal( ( self.nBonusStrength * 20 ) * 0.05, self:GetAbility() )
		self.nHealTicks = self.nHealTicks + 1

		if self.nHealTicks >= 20 then
			self:StartIntervalThink( -1 )
		end
	end
end

--------------------------------------------------------------------------------

function modifier_treant_great_protector:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_MODEL_SCALE,
		MODIFIER_PROPERTY_EXTRA_STRENGTH_BONUS,
		MODIFIER_PROPERTY_MOVESPEED_LIMIT
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_treant_great_protector:GetModifierModelScale( params )
	return self.nModelScale
end

--------------------------------------------------------------------------------

function modifier_treant_great_protector:GetModifierExtraStrengthBonus( params )
	return self.nBonusStrength
end

--------------------------------------------------------------------------------

function modifier_treant_great_protector:GetModifierMoveSpeed_Limit( params )
	return self.nSpeedLimit
end