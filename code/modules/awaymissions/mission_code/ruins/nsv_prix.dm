
/// MARK: SHUTTLE THINGS
/area/shuttle/pirx
	name = "NSV Pirx"
	requires_power = TRUE

/obj/docking_port/stationary/pirx_away
	id = "pirx_away"
	name = "Unknown Exoplanet"
	dwidth = 11
	width = 21
	height = 35

/obj/docking_port/stationary/pirx_home
	id = "pirx_home"
	name = "NSS Cerebron Port 1"
	dwidth = 11
	width = 21
	height = 35

/obj/docking_port/mobile/pirx
	dir = WEST
	preferred_direction = EAST
	dwidth = 11
	height = 35
	id = "pirx"
	name = "NSV Pirx"
	timid = TRUE
	width = 21
	// we want them to feel like they are truly traveling far away
	callTime = 300


/obj/machinery/computer/shuttle/pirx
	name = "NSV Pirx Shuttle Console"
	desc = "Used to pilot the NSV Pirx."
	resistance_flags = INDESTRUCTIBLE
	shuttleIds = list("pirx")
	// able to dock at the station and then whereever the event locations is
	possibleDestinations2 = alist("pirx" = list("pirx_home","pirx_away"))

/obj/machinery/computer/shuttle/pirx/proc/malfunction()
	src.atom_say("ERR#R ERRO#: EX$TR&M3 EN%2GY SP1KE DET##...")

	sleep(10)

	// oh yeah, it's flickering time
	for(var/area/A in get_areas(/area/shuttle/pirx))
		for(var/turf/T in A)
			for(var/obj/machinery/light/L in T)
				L.forced_flicker()
			for(var/obj/machinery/computer/C in T)
				C.flicker()

	// *shakes you violently*
	for(var/mob/M in GLOB.player_list)
		if(get_dist(M, src) <= 40)
			shake_camera(M, 20, 5)

	sleep(50)

	src.atom_say("Bzzt... bzzzt...")
	do_sparks(5, FALSE, src)

	// shit, we're stranded
	src.possibleDestinations2 = alist("pirx" = list("pirx_away"))

/obj/machinery/computer/shuttle/pirx/proc/restore()

	src.atom_say("Alert! Connection Reconnected!")
	sleep(30)
	src.atom_say("Connecting...")

	sleep(30)
	src.atom_say("Destination found! Pathfinding module online.")
	playsound(get_turf(src), 'sound/machines/ping.ogg', 50, TRUE)
	src.possibleDestinations2 = alist("pirx" = list("pirx_home","pirx_away"))

/// MARK: LOOT
/obj/item/pirx_crystal
	name = "Strange Teal Crystal"
	icon_state = "teal_crystal"
	desc = "A strange, teal crystal recovered from an unknown ice planet. It crackles with potential energy."
	w_class = WEIGHT_CLASS_NORMAL
	resistance_flags = INDESTRUCTIBLE
	new_attack_chain = TRUE
	var/cooldown_timer = 0
	origin_tech = "materials=8;engineering=8;plasmatech=8;powerstorage=8;bluespace=8;biotech=8;combat=8;magnets=8;programming=8;syndicate=8"

/obj/item/pirx_crystal/activate_self(mob/user)
	if(!user)
		return ..()
	var/mob/living/L = user
	if(!L)
		return ITEM_INTERACT_COMPLETE
	if(!COOLDOWN_FINISHED(src, cooldown_timer))
		user.visible_message(SPAN_WARNING("[src]] is inert for now."))
		return ITEM_INTERACT_COMPLETE
	var/action = pick(1, 2, 3, 4, 5, 6)
	switch(action)
		if(1)
			do_teleport(user, user, 6, safe_turf_pick = TRUE)
			do_sparks(3, FALSE, get_turf(user))
			user.visible_message(SPAN_NOTICE("[src] sparks and pulls you through space!"))
		if(2)
			var/datum/effect_system/smoke_spread/smoke = new /datum/effect_system/smoke_spread()
			smoke.set_up(1, FALSE, get_turf(user))
			smoke.start()
			user.visible_message(SPAN_NOTICE("[src] lets out a plume of smoke!"))
		if(3)
			var/datum/gas_mixture/mix = new()
			mix.set_toxins(10)
			mix.set_temperature(T20C)
			var/turf/T = get_turf(user)
			T.blind_release_air(mix)
			user.visible_message(SPAN_WARNING("[src] releases a cloud of plasma!"))
		if(4)
			L.electrocute_act(15)
			do_sparks(3, FALSE, get_turf(user))
			user.visible_message(SPAN_NOTICE("[src] lets out a jolt of energy!"))
		if(5)
			L.electrocute_act(50)
			do_sparks(3, FALSE, get_turf(user))
			user.visible_message(SPAN_NOTICE("[src] lets out a big burst of energy!"))
		if(6)
			shake_camera(user, 20, 1)
			playsound(get_turf(user), 'sound/magic/lightningbolt.ogg', 50, TRUE)
			user.visible_message(SPAN_NOTICE("[src] vibrates and the world seems to shudder!"))
			L.heal_organ_damage(20, 20)
			user.visible_message(SPAN_NOTICE("[user] activates [src] and feels their wounds knit shut!"))
	COOLDOWN_START(src, cooldown_timer, 1 MINUTES)
	return ITEM_INTERACT_COMPLETE


/// HOSTILE CREATURES
/mob/living/simple_animal/hostile/asteroid/elite/pandora/pirx

	maxHealth = 1250
	health = 1250

	var/enraged = FALSE
	var/blinking = FALSE

/mob/living/simple_animal/hostile/asteroid/elite/pandora/pirx/Life(seconds, times_fired)
	. = ..()
	if(!enraged && health < maxHealth * 0.5)
		enraged = TRUE
		move_to_delay = 5
	if(enraged)
		if(isnull(get_filter("ray")))
			ray_filter_helper(1, 40, "#660099", 6, 20, 16)
			animate(get_filter("ray"), offset = 10, y = 8, time = 10 SECONDS, loop = -1)
			animate(offset = 0, time = 10 SECONDS)
	else
		remove_filter("ray")

/mob/living/simple_animal/hostile/asteroid/elite/pandora/pirx/OpenFire()
	if(blinking)
		return
	if(enraged && target && get_dist(src, target) > 2)
		pirx_blink(target)
		return
	..()

/mob/living/simple_animal/hostile/asteroid/elite/pandora/pirx/do_attack_animation(atom/A, visual_effect_icon, obj/item/used_item, no_effect)
	if(enraged)
		return
	..()

/mob/living/simple_animal/hostile/asteroid/elite/pandora/pirx/proc/pirx_blink(mob/victim)
	if(blinking || !victim)
		return
	if(victim.z != z)
		return
	var/turf/T = get_turf(victim)
	var/turf/source = get_turf(src)
	if(!T || !source)
		return
	new /obj/effect/temp_visual/hierophant/telegraph(T, src)
	new /obj/effect/temp_visual/hierophant/telegraph(source, src)
	playsound(T,'sound/magic/wand_teleport.ogg', 80, TRUE)
	playsound(source,'sound/machines/airlock_open.ogg', 80, TRUE)
	blinking = TRUE
	SLEEP_CHECK_DEATH(2)
	new /obj/effect/temp_visual/hierophant/telegraph/teleport(T, src)
	new /obj/effect/temp_visual/hierophant/telegraph/teleport(source, src)
	for(var/t in RANGE_TURFS(1, T))
		var/obj/effect/temp_visual/hierophant/blast/B = new(t, src, FALSE)
		B.damage = 30
	for(var/t in RANGE_TURFS(1, source))
		var/obj/effect/temp_visual/hierophant/blast/B = new(t, src, FALSE)
		B.damage = 30
	animate(src, alpha = 0, time = 2, easing = EASE_OUT)
	SLEEP_CHECK_DEATH(1)
	visible_message(SPAN_HIEROPHANT_WARNING("[src] fades out!"))
	density = FALSE
	SLEEP_CHECK_DEATH(2)
	forceMove(T)
	SLEEP_CHECK_DEATH(1)
	animate(src, alpha = 255, time = 2, easing = EASE_IN)
	SLEEP_CHECK_DEATH(1)
	density = TRUE
	visible_message(SPAN_HIEROPHANT_WARNING("[src] fades in!"))
	SLEEP_CHECK_DEATH(1)
	blinking = FALSE


/mob/living/simple_animal/hostile/asteroid/elite/broodmother/pirx
	desc = "A goliath broodmother, an excellent example of sexual dimorphism, the female looks vastly different than the male goliaths. This one seems extra pissed off."
	maxHealth = 1500
	health = 1500
	melee_damage_lower = 50
	melee_damage_upper = 50
	speed = 3
	move_to_delay = 3
	attack_action_types = list(/datum/action/innate/elite_attack/tentacle_patch,
								/datum/action/innate/elite_attack/spawn_children,
								/datum/action/innate/elite_attack/rage,
								/datum/action/innate/elite_attack/call_children)

	var/enraged = FALSE
	var/obj/item/gps/internal_gps = /obj/item/gps/internal/pirx
	loot = list(/obj/item/pirx_crystal)

/mob/living/simple_animal/hostile/asteroid/elite/broodmother/pirx/Initialize(mapload)
	. = ..()
	internal_gps = new internal_gps(src)

/mob/living/simple_animal/hostile/asteroid/elite/broodmother/pirx/Life(seconds, times_fired)
	. = ..()
	if(!.)
		return
	if(!enraged && health < maxHealth * 0.5)
		enraged = TRUE
		color = "#FF0000"
		speed = 4
		move_to_delay = 2

/obj/item/gps/internal/pirx
	gpstag = "Pulsing Signal"
	desc = "A unknown emanating from somewhere on the ice planet."

/// MARK: decor and planet stuff
/area/ruin/unpowered/pirx
	name = "Unknown Planet"
	// no need to worry about where the NAD is when you're far far far from base
	nad_allowed = TRUE

/turf/simulated/floor/lava/plasma/snow
	desc = "A flow of liquid plasma chilled by snow."
	baseturf = /turf/simulated/floor/lava/plasma/snow
	canSmoothWith = list(SMOOTH_GROUP_FLOOR_LAVA, SMOOTH_GROUP_FLOOR_SNOW)
	temperature = 270
	oxygen = 0
	nitrogen = MOLES_N2STANDARD

/turf/simulated/floor/snow/nitrogen
	temperature = TCMB
	oxygen = 0
	nitrogen = MOLES_N2STANDARD

/obj/structure/lightable/bonfire/pirx
	name = "bonfire"
	desc = "For grilling, broiling, charring, smoking, heating, roasting, toasting, simmering, searing, melting, and occasionally burning things. All without oxygen!"
	anchored = TRUE

/obj/structure/lightable/bonfire/pirx/CheckOxygen()
	return TRUE

/obj/structure/lightable/bonfire/pirx/Initialize(mapload)
	. = ..()
	StartBurning()

/obj/structure/lightable/torch/pirx
	name = "torch"
	desc = "A standing torch, somehow burning with oxygen. Don't think about it too much."
	light_strength = 4
	light_color = "#660099"
	anchored = TRUE

/obj/structure/lightable/torch/pirx/CheckOxygen()
	return TRUE

/obj/structure/lightable/torch/pirx/Initialize(mapload)
	. = ..()
	StartBurning()
