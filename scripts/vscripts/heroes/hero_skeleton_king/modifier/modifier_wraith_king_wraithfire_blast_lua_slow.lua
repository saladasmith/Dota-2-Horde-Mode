modifier_wraith_king_wraithfire_blast_lua_slow = class({})
--------------------------------------------------------------------------------

function modifier_wraith_king_wraithfire_blast_lua_slow:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.dot_damage = hAbility:GetSpecialValueFor( "blast_dot_damage" )
	self.dot_slow = hAbility:GetSpecialValueFor( "blast_slow" )

	if IsServer() then
		self.tick = 0
		self.duration = kv.duration
		self.interval = self:GetRemainingTime() / kv.duration
		self:StartIntervalThink( self.interval )

		local nDebuffFX = ParticleManager:CreateParticle(kv.pDebuff, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		self:AddParticle(nDebuffFX, false, false, -1, false, false)

		self.hDamageTable = {
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self.dot_damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = hAbility
		}
	end
end

--------------------------------------------------------------------------------

function modifier_wraith_king_wraithfire_blast_lua_slow:OnRefresh(kv)
	local hAbility = self:GetAbility()
	self.dot_damage = hAbility:GetSpecialValueFor( "blast_dot_damage" )
	self.dot_slow = hAbility:GetSpecialValueFor( "blast_slow" )


	if IsServer() then
		self.tick = 0
		self.duration = kv.duration
		self.interval = self:GetRemainingTime() / kv.duration
		self:StartIntervalThink( self.interval )
	end
end

--------------------------------------------------------------------------------

function modifier_wraith_king_wraithfire_blast_lua_slow:OnDestroy()
	if IsServer() then
		if self.tick < self.duration then
			self:OnIntervalThink()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_wraith_king_wraithfire_blast_lua_slow:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_wraith_king_wraithfire_blast_lua_slow:GetModifierMoveSpeedBonus_Percentage( params )
	return self.dot_slow
end

--------------------------------------------------------------------------------

function modifier_wraith_king_wraithfire_blast_lua_slow:OnIntervalThink()
	if IsServer() then
		ApplyDamage(self.hDamageTable)
	end

	self.tick = self.tick + 1
end