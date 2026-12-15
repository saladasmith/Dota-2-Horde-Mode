dark_seer_wall_of_replica_nb2017 = class({})
LinkLuaModifier( "modifier_dark_seer_wall_of_replica_nb2017", "heroes/hero_dark_seer/modifier_dark_seer_wall_of_replica_nb2017", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function dark_seer_wall_of_replica_nb2017:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_dark_seer/dark_seer_wall_of_replica.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_dark_seer/dark_seer_wall_of_replica_replicate.vpcf", context )
end

--------------------------------------------------------------------------------

function dark_seer_wall_of_replica_nb2017:OnSpellStart()
	local vWallDirection = self:GetCursorPosition() - self:GetCaster():GetOrigin()
	vWallDirection = vWallDirection:Normalized();

	local kv =
	{
		duration = self:GetSpecialValueFor( "duration" ),
		dir_x = vWallDirection.x,
		dir_y = vWallDirection.y,
		dir_z = vWallDirection.z
	}

	local second = self:GetCursorPosition() - vWallDirection * Vector(-480,-480,0) -- quick maffs

	CreateModifierThinker( self:GetCaster(), self, "modifier_dark_seer_wall_of_replica_nb2017", kv, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false )

	--[[if self:GetCaster():HasTalent("special_bonus_unique_dark_seer_4") then
		CreateModifierThinker( self:GetCaster(), self, "modifier_dark_seer_wall_of_replica_nb2017", kv, second, self:GetCaster():GetTeamNumber(), false )
	end]]
end