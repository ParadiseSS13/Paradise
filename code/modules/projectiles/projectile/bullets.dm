/obj/projectile/bullet
	name = "bullet"
	damage = 60
	hitsound_wall = "ricochet"
	impact_effect_type = /obj/effect/temp_visual/impact_effect

/// beanbag, heavy stamina damage
/obj/projectile/bullet/weakbullet
	name = "beanbag slug"
	damage = 5
	stamina = 40

/obj/projectile/bullet/weakbullet/on_hit(atom/target, blocked = 0)
	. = ..()
	if(isliving(target))
		var/mob/living/L = target
		if(L.move_resist < INFINITY)
			var/atom/throw_target = get_edge_target_turf(L, get_dir(src, get_step_away(L, starting)))
			L.throw_at(throw_target, 1, 2)

/obj/projectile/bullet/weakbullet/booze

/obj/projectile/bullet/weakbullet/booze/on_hit(atom/target, blocked = 0)
	if(..(target, blocked))
		var/mob/living/M = target
		M.AdjustDizzy(40 SECONDS)
		M.AdjustSlur(40 SECONDS)
		M.AdjustConfused(40 SECONDS)
		M.AdjustEyeBlurry(40 SECONDS)
		M.AdjustDrowsy(40 SECONDS)
		for(var/datum/reagent/consumable/ethanol/A in M.reagents.reagent_list)
			M.AdjustParalysis(4 SECONDS)
			M.AdjustDizzy(20 SECONDS)
			M.AdjustSlur(20 SECONDS)
			M.AdjustConfused(20 SECONDS)
			M.AdjustEyeBlurry(20 SECONDS)
			M.AdjustDrowsy(20 SECONDS)
			A.volume += 5 //Because we can

/obj/projectile/bullet/weakbullet2
	name = "rubber bullet"
	damage = 5
	stamina = 35
	icon_state = "bullet-r"

/obj/projectile/bullet/weakbullet3
	damage = 20

/obj/projectile/bullet/weakbullet4
	name = "rubber bullet"
	damage = 5
	stamina = 30
	icon_state = "bullet-r"

/obj/projectile/bullet/huntsman32
	damage = 20

/obj/projectile/bullet/huntsman32/on_hit(atom/target, blocked = 0)
	if(..(target, blocked) && isliving(target))
		var/mob/living/L = target
		if(L.mob_size >= MOB_SIZE_LARGE)
			L.apply_damage(80, BRUTE)

/obj/projectile/bullet/toxinbullet
	damage = 15
	damage_type = TOX
	color = COLOR_GREEN


/obj/projectile/bullet/incendiary
	immolate = 1

/obj/projectile/bullet/incendiary/firebullet
	damage = 10

/obj/projectile/bullet/armourpiercing
	damage = 17
	armor_penetration_flat = 10

/obj/projectile/bullet/armourpiercing/wt550
	damage = 15
	armor_penetration_percentage = 50
	armor_penetration_flat = 25

/obj/projectile/bullet/pellet
	name = "pellet"
	damage = 12.5
	tile_dropoff = 0.75
	tile_dropoff_s = 1.25
	armor_penetration_flat = -20

/obj/projectile/bullet/pellet/rubber
	name = "rubber pellet"
	damage = 3
	stamina = 12.5
	icon_state = "bullet-r"
	armor_penetration_flat = -10

/obj/projectile/bullet/pellet/rubber/on_hit(atom/target, blocked = 0)
	. = ..()
	if(!ishuman(target))
		return
	var/mob/living/carbon/human/H = target
	// initial range - range gives approximate tile distance from user
	if(initial(range) - range <= 5 && H.getStaminaLoss() >= 60)
		H.KnockDown(8 SECONDS)

/obj/projectile/bullet/pellet/rubber/stinger
	name = "stingball"
	damage = 1

/obj/projectile/bullet/pellet/assassination
	damage = 12
	tile_dropoff = 1	// slightly less damage and greater damage falloff compared to normal buckshot

/obj/projectile/bullet/pellet/assassination/on_hit(atom/target, blocked = 0)
	if(..(target, blocked))
		var/mob/living/M = target
		M.AdjustSilence(4 SECONDS)	// HELP MIME KILLING ME IN MAINT

/obj/projectile/bullet/dueling
	damage = 10

/obj/projectile/bullet/dueling/on_hit(atom/target, blocked = 0)
	if(..(target, blocked))
		var/target_valid = FALSE
		var/source_valid = FALSE
		var/mob/living/M = target
		for(var/datum/status_effect/S in M.status_effects)
			if(istype(S, STATUS_EFFECT_DUELING))
				target_valid = TRUE
		if(!target_valid)
			return
		var/mob/living/F = firer
		for(var/datum/status_effect/S in F.status_effects)
			if(istype(S, STATUS_EFFECT_DUELING))
				source_valid = TRUE
		if(!source_valid)
			return
		M.apply_damage(90, BRUTE, def_zone)
		M.AdjustKnockDown(5 SECONDS)
		M.remove_status_effect(STATUS_EFFECT_DUELING)
		F.remove_status_effect(STATUS_EFFECT_DUELING)

/obj/projectile/bullet/midbullet
	damage = 20
	stamina = 45 // Three rounds from the c20r knocks unarmoured people down, four for people with bulletproof

/obj/projectile/bullet/midbullet_r
	damage = 5
	stamina = 75 //Still two rounds to knock people down

/obj/projectile/bullet/midbullet2
	damage = 25

/obj/projectile/bullet/midbullet3
	damage = 30

/obj/projectile/bullet/midbullet3/hp
	damage = 40
	armor_penetration_flat = -40

/obj/projectile/bullet/midbullet3/ap
	damage = 27
	armor_penetration_flat = 40

/obj/projectile/bullet/midbullet3/fire
	immolate = 1

/obj/projectile/bullet/midbullet3/overgrown
	icon = 'icons/obj/ammo.dmi'
	icon_state = "peashooter_bullet"
	damage = 25

/obj/projectile/bullet/midbullet3/overgrown/prehit(atom/target)
	if(HAS_TRAIT(target, TRAIT_I_WANT_BRAINS))
		damage += 10
	return ..()

/obj/projectile/bullet/heavybullet
	damage = 35

/obj/projectile/bullet/heavybullet2
	damage = 40

/// taser slugs for shotguns, nothing special
/obj/projectile/bullet/stunshot
	name = "stunshot"
	damage = 5
	weaken = 10 SECONDS
	stutter = 10 SECONDS
	jitter = 40 SECONDS
	range = 7
	icon_state = "spark"
	color = "#FFFF00"

/obj/projectile/bullet/incendiary/shell
	name = "incendiary slug"
	damage = 20

/obj/projectile/bullet/incendiary/shell/Move()
	..()
	var/turf/location = get_turf(src)
	if(location)
		var/obj/effect/hotspot/hotspot = new /obj/effect/hotspot/fake(location)
		hotspot.temperature = 1000
		hotspot.recolor()
		location.hotspot_expose(700, 50)

/obj/projectile/bullet/incendiary/shell/dragonsbreath
	name = "dragonsbreath round"
	damage = 5

/obj/projectile/bullet/meteorshot
	name = "meteor"
	icon = 'icons/obj/meteor.dmi'
	icon_state = "dust"
	damage = 30
	knockdown = 8 SECONDS
	hitsound = 'sound/effects/meteorimpact.ogg'

/obj/projectile/bullet/meteorshot/on_hit(atom/target, blocked = 0)
	..()
	if(ismovable(target))
		var/atom/movable/M = target
		if(M.move_resist < INFINITY)
			var/atom/throw_target = get_edge_target_turf(M, get_dir(src, get_step_away(M, src)))
			M.throw_at(throw_target, 3, 2)

/obj/projectile/bullet/meteorshot/New()
	..()
	SpinAnimation()

/obj/projectile/bullet/mime
	damage = 40
	var/special_effects = TRUE

/obj/projectile/bullet/mime/on_hit(atom/target, blocked = 0)
	..(target, blocked)
	if(special_effects)
		if(iscarbon(target))
			var/mob/living/carbon/M = target
			M.Silence(20 SECONDS)
		else if(istype(target, /obj/mecha/combat/honker))
			var/obj/mecha/chassis = target
			chassis.occupant_message("A mimetech anti-honk bullet has hit \the [chassis]!")
			chassis.use_power(chassis.get_charge() / 2)
			for(var/obj/item/mecha_parts/mecha_equipment/weapon/honker in chassis.equipment)
				honker.set_ready_state(0)

/obj/projectile/bullet/mime/nonlethal
	damage = 0 /// We deal no normal damage...
	stamina = 40 /// ...Rather a large amount of stamina damage. Used in the mime mecha

/obj/projectile/bullet/mime/fake
	damage = 0
	nodamage = TRUE
	special_effects = FALSE
	log_override = TRUE

/obj/projectile/bullet/dart
	name = "dart"
	icon_state = "cbbolt"
	damage = 6
	var/penetrate_thick = FALSE

/obj/projectile/bullet/dart/New()
	..()
	create_reagents(50)
	reagents.set_reacting(FALSE)

/obj/projectile/bullet/dart/on_hit(atom/target, blocked = 0, hit_zone)
	if(iscarbon(target))
		var/mob/living/carbon/M = target
		if(blocked != INFINITY)
			if(M.can_inject(null, FALSE, hit_zone, penetrate_thick)) // Pass the hit zone to see if it can inject by whether it hit the head or the body.
				..()

				reagents.reaction(M, REAGENT_INGEST, 0.1)
				reagents.trans_to(M, reagents.total_volume)
				return TRUE
			else
				blocked = INFINITY
				target.visible_message(SPAN_DANGER("[src] was deflected!"), \
									SPAN_USERDANGER("You were protected against [src]!"))
	..(target, blocked, hit_zone)
	reagents.set_reacting(TRUE)
	reagents.handle_reactions()
	return TRUE

/obj/projectile/bullet/dart/metalfoam

/obj/projectile/bullet/dart/metalfoam/New()
	..()
	reagents.add_reagent("aluminum", 15)
	reagents.add_reagent("fluorosurfactant", 5)
	reagents.add_reagent("sacid", 5)

//This one is for future syringe guns update
/obj/projectile/bullet/dart/syringe
	name = "syringe"
	icon = 'icons/obj/chemical.dmi'
	icon_state = "syringeproj"

/obj/projectile/bullet/dart/syringe/heavyduty
	damage = 20

/obj/projectile/bullet/dart/syringe/pierce_ignore
	penetrate_thick = TRUE

/obj/projectile/bullet/dart/syringe/tranquilizer

/obj/projectile/bullet/dart/syringe/tranquilizer/New()
	..()
	reagents.add_reagent("haloperidol", 15)

/obj/projectile/bullet/dart/syringe/holy

/obj/projectile/bullet/dart/syringe/holy/New()
	..()
	reagents.add_reagent("holywater", 10)

/obj/projectile/bullet/neurotoxin
	name = "neurotoxin spit"
	icon_state = "neurotoxin"
	damage = 5
	damage_type = TOX
	stamina = 40
	knockdown = 10 SECONDS

/obj/projectile/bullet/neurotoxin/on_hit(atom/target, blocked = 0)
	if(isalien(target))
		knockdown = 0
		nodamage = TRUE
	. = ..() // Execute the rest of the code.

/obj/projectile/bullet/anti_alien_toxin
	name = "neurotoxin spit"
	icon_state = "neurotoxin"
	damage = 15 // FRENDLY FIRE FRENDLY FIRE
	damage_type = BURN

/obj/projectile/bullet/anti_alien_toxin/on_hit(atom/target, blocked = 0)
	if(isalien(target))
		stun = 10 SECONDS
	. = ..()

/obj/projectile/bullet/cap
	name = "cap"
	damage = 0
	nodamage = 1

/obj/projectile/bullet/cap/fire()
	loc = null
	qdel(src)

/obj/projectile/bullet/rebar/hydrogen
	name = "metallic hydrogen bolt"
	icon_state = "rebar_hydrogen"
	damage = 40
	speed = 3
	pass_flags = PASSMOB
	armor_penetration_flat = 30
	range = 205
	damage_type = BRUTE
	dismemberment = 0

/obj/projectile/bullet/rebar/hydrogen/on_hit(atom/target, blocked = 0, hit_zone)
	return ..()
