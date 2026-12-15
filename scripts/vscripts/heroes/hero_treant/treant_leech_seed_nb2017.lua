treant_leech_seed_nb2017 = class({})
LinkLuaModifier( "modifier_treant_leech_seed_nb2017", "heroes/hero_treant/modifier_treant_leech_seed_nb2017", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function treant_leech_seed_nb2017:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_treant/treant_leech_seed.vpcf", context )
end


function treant_leech_seed_nb2017:GetIntrinsicModifierName()
	return "modifier_treant_leech_seed_nb2017"
end

--------------------------------------------------------------------------------

function treant_leech_seed_nb2017:OnProjectileHit( hTarget, vLocation )
	if not hTarget:IsAlive() then
		return 0
	end

	local flHeal = self:GetSpecialValueFor("leech_heal")

	hTarget:Heal(flHeal, self)
	
	return true 
end