function Donation:CreateNevermorePet(hHero)
	local hPet = CreateUnitByName("npc_dota_hero_nevermore", hHero:GetAbsOrigin()+RandomVector(200), true, nil, nil, hHero:GetTeamNumber())
    Wearable:WearDefaults(hPet)
    Wearable:_WearProp(hPet, 6996, "head")
    hPet:SetModelScale(0.6)
    hPet:SetOwner(hHero)
    hPet:AddNewModifier(hPet, nil, "modifier_donator_pet", {})

    local hWearable = Entities:CreateByClassname( "wearable_item" )
    hWearable:SetModel( "models/heroes/shadow_fiend/shadow_fiend_arms.vmdl" )
    hWearable:SetTeam( hPet:GetTeamNumber() )
    hWearable:SetOwner( hPet )
    hWearable:FollowEntity( hPet, true )

    hWearable = Entities:CreateByClassname( "wearable_item" )
    hWearable:SetModel( "models/heroes/shadow_fiend/fx_shadow_fiend_arcana_hand.vmdl" )
    hWearable:SetTeam( hPet:GetTeamNumber() )
    hWearable:SetOwner( hPet )
    hWearable:FollowEntity( hPet, true )

    hWearable = Entities:CreateByClassname( "wearable_item" )
    hWearable:SetModel( "models/heroes/shadow_fiend/head_arcana.vmdl" )
    hWearable:SetTeam( hPet:GetTeamNumber() )
    hWearable:SetOwner( hPet )
    hWearable:FollowEntity( hPet, true )

    return hPet
end

--------------------------------------------------------------------------------

function Donation:CreateDemonMarauderPet(hHero)
	local hPet = CreateUnitByName("npc_dota_hero_terrorblade", hHero:GetAbsOrigin()+RandomVector(200), true, nil, nil, hHero:GetTeamNumber())
    Wearable:WearDefaults(hPet)
    Wearable:_WearProp(hPet, 5957, "head")
    Wearable:_WearProp(hPet, 12917, "weapon")
    Wearable:_WearProp(hPet, 9750, "back")            
    hPet:SetModelScale(0.65)
    hPet:SetOwner(hHero)

    local hWearable = Entities:CreateByClassname( "wearable_item" )
    hWearable:SetModel( "models/heroes/terrorblade/horns_arcana.vmdl" )
    hWearable:SetTeam( hPet:GetTeamNumber() )
    hWearable:SetOwner( hPet )
    hWearable:FollowEntity( hPet, true )

    hPet:AddNewModifier(hPet, nil, "modifier_donator_pet", {})

    return hPet
end

--------------------------------------------------------------------------------

function Donation:CreateRylaiPet(hHero)
	local hPet = CreateUnitByName("npc_dota_hero_crystal_maiden", hHero:GetAbsOrigin()+RandomVector(200), true, nil, nil, hHero:GetTeamNumber())
    Wearable:WearDefaults(hPet)
    Wearable:_WearProp(hPet, 7385, "back")
    Wearable:_WearProp(hPet, 6686, "head")
    Wearable:_WearProp(hPet, 13532, "weapon")
    hPet:SetModelScale(0.6)
    hPet:SetOwner(hHero)

    hPet:AddNewModifier(hPet, nil, "modifier_donator_pet", {})

    return hPet
end

--------------------------------------------------------------------------------

function Donation:CreateWispPet(hHero)
	local hPet = CreateUnitByName("npc_dota_hero_wisp", hHero:GetAbsOrigin()+RandomVector(200), true, nil, nil, hHero:GetTeamNumber())
    hPet:SetModelScale(0.75)
    hPet:SetModel("models/items/io/io_ti7/io_ti7.vmdl")
    hPet:SetOriginalModel("models/items/io/io_ti7/io_ti7.vmdl")
    hPet:NotifyWearablesOfModelChange(false)

    ParticleManager:CreateParticle("particles/econ/items/wisp/wisp_ambient_ti7.vpcf", PATTACH_ABSORIGIN_FOLLOW, hPet)
    local nBasicFX = ParticleManager:CreateParticle("particles/units/heroes/hero_wisp/wisp_ambient_a.vpcf", PATTACH_CUSTOMORIGIN, hPet)
    ParticleManager:SetParticleControlEnt(nBasicFX, 0, hPet, PATTACH_POINT_FOLLOW, "attach_hitloc", hPet:GetAbsOrigin(), true)

    hPet:SetOwner(hHero)

    hPet:AddNewModifier(hPet, nil, "modifier_donator_pet", {})

    return hPet
end

--------------------------------------------------------------------------------

function Donation:CreateLinaPet(hHero)
	local hPet = CreateUnitByName("npc_dota_hero_lina", hHero:GetAbsOrigin()+RandomVector(200), true, nil, nil, hHero:GetTeamNumber())
    Wearable:WearDefaults(hPet)
    Wearable:_WearProp(hPet, 14251, "head")
    Wearable:_WearProp(hPet, 6599, "neck")
    Wearable:_WearProp(hPet, 8818, "arms")
    Wearable:_WearProp(hPet, 14247, "belt")
    hPet:SetModelScale(0.55)
    hPet:SetOwner(hHero)

    hPet:AddNewModifier(hPet, nil, "modifier_donator_pet", {})

    return hPet
end

--------------------------------------------------------------------------------

function Donation:CreateButcherPet(hHero)
	local hPet = CreateUnitByName("npc_dota_hero_pudge", hHero:GetAbsOrigin()+RandomVector(200), true, nil, nil, hHero:GetTeamNumber())
	Wearable:WearDefaults(hPet)
	Wearable:_WearProp(hPet, 7756, "back")
	Wearable:_WearProp(hPet, 8010, "weapon")
	Wearable:_WearProp(hPet, 6226, "offhand_weapon")
	Wearable:_WearProp(hPet, 9231, "shoulder")
	hPet:SetModelScale(0.5)
	hPet:SetOwner(hHero)

    hPet:AddNewModifier(hPet, nil, "modifier_donator_pet", {})

    return hPet
end