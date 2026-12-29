#define CONSTRUCTION_COMPLETE 0 //No construction done - functioning as normal
#define CONSTRUCTION_PANEL_OPEN 1 //Maintenance panel is open, still functioning
#define CONSTRUCTION_WIRES_EXPOSED 2 //Cover plate is removed, wires are available
#define CONSTRUCTION_GUTTED 3 //Wires are removed, circuit ready to remove
#define CONSTRUCTION_NOCIRCUIT 4 //Circuit board removed, can safely weld apart

/obj/machinery/door/firedoor
	name = "firelock"
	desc = "A convenable firelock. Equipped with a manual lever for operating in case of emergency."
	icon = 'icons/obj/doors/doorfireglass.dmi'
	icon_state = "door_open"
	opacity = FALSE
	density = FALSE
	max_integrity = 300
	resistance_flags = FIRE_PROOF
	glass = TRUE
	explosion_block = 1
	safe = FALSE
	layer = BELOW_OPEN_DOOR_LAYER
	closingLayer = CLOSED_FIREDOOR_LAYER
	auto_close_time = 5 SECONDS
	assemblytype = /obj/structure/firelock_frame
	blocks_emissive = EMISSIVE_BLOCK_GENERIC
	armor = list(MELEE = 30, BULLET = 30, LASER = 20, ENERGY = 20, BOMB = 10, RAD = 100, FIRE = 95, ACID = 70)
	superconductivity = ZERO_HEAT_TRANSFER_COEFFICIENT
	cares_about_temperature = TRUE
	smoothing_groups = list(SMOOTH_GROUP_AIRLOCK)
	/// How long does opening by hand take?
	var/manual_open_time = 5 SECONDS
	var/can_crush = TRUE
	var/nextstate = null
	/// Whether the "bolts" are "screwed". Used for deconstruction sequence. Has nothing to do with airlock bolting.
	var/boltslocked = TRUE
	var/active_alarm = FALSE
	var/heat_resistance = 15000
	var/list/affecting_areas

/obj/machinery/door/firedoor/Initialize(mapload)
	. = ..()
	CalculateAffectingAreas()
	var/direction = get_current_direction()
	dir = direction ? direction : NORTH
	update_icon()

/obj/machinery/door/firedoor/get_current_direction()
	// Prioritize walls to avoid adjacent airlock shenanigans.
	if(manual_dir == TRUE)
		return
	for(var/direction in GLOB.cardinal)
		if(iswallturf(get_step(src, direction)))
			return direction
	for(var/direction in GLOB.cardinal)
		var/obj/effect/spawner/window/W = locate(/obj/effect/spawner/window) in get_step(src, direction)
		if(W?.useFull)
			return direction
	for(var/direction in GLOB.cardinal)
		if((locate(/obj/structure/window/full) in get_step(src, direction)))
			return direction
	for(var/direction in GLOB.cardinal)
		var/turf/T = get_step(src, direction)
		for(var/obj/machinery/door/airlock/A in T.contents)
			if(A != src)
				return direction
	var/turf/T = get_turf(src)
	for(var/obj/machinery/door/D in T.contents)
		if(D != src)
			return D.dir
	return dir // Fallback from mapping.

/obj/machinery/door/firedoor/examine(mob/user)
	. = ..()
	if(!density)
		. += SPAN_NOTICE("It is open, but could be <b>pried</b> closed.")
	else if(!welded)
		. += SPAN_NOTICE("It is closed, but could be <i>pried</i> open. Deconstruction would require it to be <b>welded</b> shut.")
	else if(boltslocked)
		. += SPAN_NOTICE("It is <i>welded</i> shut. The floor bolts have been locked by <b>screws</b>.")
	else
		. += SPAN_NOTICE("The bolt locks have been <i>unscrewed</i>, but the bolts themselves are still <b>wrenched</b> to the floor.")

/obj/machinery/door/firedoor/proc/CalculateAffectingAreas()
	remove_from_areas()
	affecting_areas = get_adjacent_open_areas(src) | get_area(src)
	for(var/I in affecting_areas)
		var/area/A = I
		LAZYADD(A.firedoors, src)

/obj/machinery/door/firedoor/closed
	icon_state = "door_closed"
	opacity = TRUE
	density = TRUE

//see also turf/AfterChange for adjacency shennanigans

/obj/machinery/door/firedoor/proc/remove_from_areas()
	if(affecting_areas)
		for(var/I in affecting_areas)
			var/area/A = I
			LAZYREMOVE(A.firedoors, src)

/obj/machinery/door/firedoor/Destroy()
	remove_from_areas()
	affecting_areas.Cut()
	return ..()

/obj/machinery/door/firedoor/Bumped(atom/AM)
	if(panel_open || operating)
		return
	if(!density)
		return ..()
	return 0

/obj/machinery/door/firedoor/power_change()
	. = ..()
	if(!(stat & NOPOWER))
		latetoggle()
	if(!.)
		return
	adjust_light()
	update_icon()

/obj/machinery/door/firedoor/proc/adjust_light()
	if(stat & (NOPOWER|BROKEN) || operating)
		set_light(0)
		return
	if(active_alarm)
		set_light(1, 0.5, COLOR_RED_LIGHT)
	else
		set_light(1, LIGHTING_MINIMUM_POWER)

/obj/machinery/door/firedoor/extinguish_light(force = FALSE)
	set_light(0)
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/door/firedoor/attack_hand(mob/user)
	if(operating || !density)
		return

	if(welded)
		to_chat(user, SPAN_WARNING("[src] is welded shut!"))
		return

	add_fingerprint(user)
	user.changeNext_move(CLICK_CD_MELEE)

	user.visible_message(
		SPAN_NOTICE("[user] tries to open [src] manually."),
		SPAN_NOTICE("You operate the manual lever on [src]."))

	if(do_after(user, manual_open_time, target = src))
		user.visible_message(
			SPAN_NOTICE("[user] opens [src]."),
			SPAN_NOTICE("You open [src]."))
		open()

/obj/machinery/door/firedoor/item_interaction(mob/living/user, obj/item/used, list/modifiers)
	add_fingerprint(user)

	if(operating)
		return ITEM_INTERACT_COMPLETE

	return ..()

/obj/machinery/door/firedoor/try_to_activate_door(mob/user)
	return

/obj/machinery/door/firedoor/screwdriver_act(mob/user, obj/item/I)
	if(user.a_intent == INTENT_HARM)
		return
	if(operating || !welded)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	user.visible_message(
		SPAN_NOTICE("[user] [boltslocked ? "unlocks" : "locks"] [src]'s bolts."),
		SPAN_NOTICE("You [boltslocked ? "unlock" : "lock"] [src]'s floor bolts.")
	)
	boltslocked = !boltslocked

/obj/machinery/door/firedoor/wrench_act(mob/user, obj/item/I)
	if(user.a_intent == INTENT_HARM)
		return
	if(operating || !welded)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(boltslocked)
		to_chat(user, SPAN_NOTICE("There are screws locking the bolts in place!"))
		return
	user.visible_message(
		SPAN_NOTICE("[user] starts undoing [src]'s bolts..."),
		SPAN_NOTICE("You start unfastening [src]'s floor bolts...")
	)
	if(!I.use_tool(src, user, 50, volume = I.tool_volume) || boltslocked)
		return
	user.visible_message(
		SPAN_NOTICE("[user] unfastens [src]'s bolts."),
		SPAN_NOTICE("You undo [src]'s floor bolts.")
	)
	deconstruct(TRUE)

/obj/machinery/door/firedoor/welder_act(mob/user, obj/item/I)
	if(!density)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(welded)
		WELDER_ATTEMPT_UNWELD_MESSAGE
	else
		WELDER_ATTEMPT_WELD_MESSAGE
	if(!I.use_tool(src, user, 40, volume = I.tool_volume))
		return
	if(!density) //In case someone opens it while it's getting welded
		return
	if(welded)
		WELDER_UNWELD_SUCCESS_MESSAGE
	else
		WELDER_WELD_SUCCESS_MESSAGE
	welded = !welded
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/door/firedoor/emag_act(mob/user)
	if(!density)
		return
	autoclose = FALSE
	return ..()

/obj/machinery/door/firedoor/try_to_crowbar(obj/item/I, mob/user)
	if(welded || operating)
		return
	if(density)
		open()
	else
		close()

/obj/machinery/door/firedoor/attack_ai(mob/user)
	forcetoggle()

/obj/machinery/door/firedoor/attack_ghost(mob/user)
	if(user.can_advanced_admin_interact())
		forcetoggle(TRUE)

/obj/machinery/door/firedoor/attack_alien(mob/user)
	add_fingerprint(user)
	if(welded)
		to_chat(user, SPAN_WARNING("[src] refuses to budge!"))
		return
	open()

/obj/machinery/door/firedoor/do_animate(animation)
	// Do we play the animation with no back door?
	var/obscured_animation = FALSE
	var/obj/machinery/door/airlock/same_turf_airlock = locate() in loc
	if(same_turf_airlock)
		obscured_animation = TRUE
	switch(animation)
		if("opening")
			if(obscured_animation)
				new /obj/effect/temp_visual/dir_setting/firedoor_back_opening(get_turf(src), dir)
			flick("door_opening[obscured_animation ? "_obscured" : ""]", src)
			playsound(src, 'sound/machines/airlock_ext_open.ogg', 30, 1)
		if("closing")
			if(obscured_animation)
				new /obj/effect/temp_visual/dir_setting/firedoor_back_closing(get_turf(src), dir)
			flick("door_closing[obscured_animation ? "_obscured" : ""]", src)
			playsound(src, 'sound/machines/airlock_ext_close.ogg', 30, 1)

/obj/machinery/door/firedoor/update_icon_state()
	if(density)
		icon_state = "door_closed"
	else if(active_alarm && (locate(/obj/machinery/door/airlock) in loc))
		icon_state = "door_open_obscured"
	else
		icon_state = "door_open"

/obj/machinery/door/firedoor/update_overlays()
	. = ..()
	overlays.Cut()
	underlays.Cut()
	handle_underlay()
	if(welded)
		. += "welded[density ? "" : "_open"]"
	var/under_airlock = locate(/obj/machinery/door/airlock) in loc
	// Draw the hidden stripes under the airlock
	if(active_alarm && under_airlock && !density && !operating)
		. += image('icons/obj/doors/doorfire.dmi', icon_state = "door_open_hidden", layer = BLASTDOOR_LAYER)
		if(hasPower() && light)
			. += emissive_appearance('icons/obj/doors/doorfire.dmi', "alarmlight_hidden_lightmask", BLASTDOOR_LAYER)
			. += image('icons/obj/doors/doorfire.dmi', icon_state = "alarmlight_hidden", layer = BLASTDOOR_LAYER)
	if(active_alarm && hasPower())
		if(light && !operating)
			. += emissive_appearance('icons/obj/doors/doorfire.dmi', "alarmlights[density ? "_closed" : "_open"]_lightmask")
			. += image('icons/obj/doors/doorfire.dmi', "alarmlights[density ? "_closed" : "_open"]")
			if(!under_airlock)
				. += emissive_appearance('icons/obj/doors/doorfire.dmi', "alarmlight_hidden_lightmask")
				. += image('icons/obj/doors/doorfire.dmi', "alarmlight_hidden")

/obj/machinery/door/firedoor/proc/handle_underlay()
	var/turf/north_turf = get_step(src, NORTH)
	var/smooth_with_north = FALSE
	if(iswallturf(north_turf)) // All walls should smooth with airlocks.
		smooth_with_north = TRUE
	else
		for(var/obj/structure/each_obj in north_turf.contents)
			if(!istype(each_obj))
				continue
			if(istype(each_obj, /obj/structure/window/full) && each_obj.density) // All fulltile windows smooth with airlocks.
				smooth_with_north = TRUE
				break
	if(smooth_with_north)
		if(!(locate(/obj/machinery/door/airlock) in loc))
			underlays += image('icons/obj/doors/doorfire.dmi', "north_wall_underlay")
	else
		if(!operating && !density)
			// The lit stripes go first or the plain ones cover them
			if(active_alarm && hasPower() && light)
				underlays += emissive_appearance('icons/obj/doors/doorfire.dmi', "alarmlight_underlay_lightmask")
				underlays += image('icons/obj/doors/doorfire.dmi', "alarmlight_underlay")
			underlays += image('icons/obj/doors/doorfire.dmi', "door_open_underlay")

/obj/machinery/door/firedoor/proc/activate_alarm()
	active_alarm = TRUE
	adjust_light()
	update_icon()

/obj/machinery/door/firedoor/proc/deactivate_alarm()
	active_alarm = FALSE
	if(!density)
		layer = initial(layer)
	adjust_light()
	update_icon()

/obj/machinery/door/firedoor/open()
	var/direction = get_current_direction()
	dir = direction ? direction : NORTH
	update_icon(UPDATE_ICON_STATE)
	if(welded)
		return
	. = ..()
	latetoggle()
	if(active_alarm)
		layer = closingLayer // Active firedoors take precedence and remain visible over closed airlocks.
	adjust_light()
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/door/firedoor/close()
	var/direction = get_current_direction()
	dir = direction ? direction : NORTH
	update_icon(UPDATE_ICON_STATE)
	update_icon(UPDATE_OVERLAYS)
	. = ..()
	latetoggle()
	adjust_light()
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/door/firedoor/autoclose()
	if(active_alarm)
		. = ..()

/obj/machinery/door/firedoor/proc/latetoggle()
	if(operating || !hasPower() || !nextstate)
		return
	if(nextstate == FD_OPEN)
		INVOKE_ASYNC(src, PROC_REF(open))
	if(nextstate == FD_CLOSED)
		INVOKE_ASYNC(src, PROC_REF(close))
	nextstate = null

/obj/machinery/door/firedoor/proc/forcetoggle(magic = FALSE)
	if(!magic && (operating || !hasPower()))
		return
	if(density)
		open()
	else
		close()

/obj/machinery/door/firedoor/deconstruct(disassembled = TRUE)
	if(!(flags & NODECONSTRUCT))
		var/obj/structure/firelock_frame/F = new assemblytype(get_turf(src))
		if(disassembled)
			F.constructionStep = CONSTRUCTION_PANEL_OPEN
		else
			F.constructionStep = CONSTRUCTION_WIRES_EXPOSED
			F.obj_integrity = F.max_integrity * 0.5
		F.update_icon()
	qdel(src)

/obj/machinery/door/firedoor/CanPass(atom/movable/mover, border_dir)
	if(..())
		return TRUE
	if(isliving(mover) && !locked)
		var/mob/living/living_mover = mover
		if(HAS_TRAIT(living_mover, TRAIT_CONTORTED_BODY) && IS_HORIZONTAL(living_mover))
			return TRUE

/obj/machinery/door/firedoor/border_only
	icon = 'icons/obj/doors/edge_doorfire.dmi'
	flags = ON_BORDER
	can_crush = FALSE

/obj/machinery/door/firedoor/border_only/Initialize(mapload)
	. = ..()

	var/static/list/loc_connections = list(
		COMSIG_ATOM_EXIT = PROC_REF(on_atom_exit),
	)

	AddElement(/datum/element/connect_loc, loc_connections)

/obj/machinery/door/firedoor/border_only/closed
	icon_state = "door_closed"
	opacity = TRUE
	density = TRUE

/obj/machinery/door/firedoor/border_only/CanPass(atom/movable/mover, border_dir)
	if(istype(mover) && mover.checkpass(PASSGLASS))
		return TRUE
	if(border_dir == dir) //Make sure looking at appropriate border
		return !density
	else
		return TRUE

/obj/machinery/door/firedoor/border_only/proc/on_atom_exit(datum/source, atom/movable/leaving, direction)
	SIGNAL_HANDLER // COMSIG_ATOM_EXIT

	if(istype(leaving) && leaving.checkpass(PASSGLASS))
		return

	if(direction == dir && density)
		leaving.Bump(src)
		return COMPONENT_ATOM_BLOCK_EXIT

/obj/machinery/door/firedoor/border_only/CanAtmosPass(direction)
	if(direction == dir)
		return operating || !density
	return TRUE

/obj/machinery/door/firedoor/border_only/get_superconductivity(direction)
	if(direction == dir && density)
		return FALSE
	return ..()

/obj/machinery/door/firedoor/temperature_expose(exposed_temperature, exposed_volume)
	..()
	if(exposed_temperature > (T0C + heat_resistance))
		take_damage(round(exposed_volume / 100), BURN, 0, 0)

/obj/machinery/door/firedoor/heavy
	name = "heavy firelock"
	icon = 'icons/obj/doors/doorfire.dmi'
	glass = FALSE
	explosion_block = 2
	assemblytype = /obj/structure/firelock_frame/heavy
	max_integrity = 550
	heat_resistance = 20000

/obj/item/firelock_electronics
	name = "firelock electronics"
	icon = 'icons/obj/doors/door_assembly.dmi'
	icon_state = "firelock_electronics"
	desc = "A circuit board used in construction of firelocks."
	w_class = WEIGHT_CLASS_SMALL
	materials = list(MAT_METAL = 100, MAT_GLASS = 100)
	origin_tech = "engineering=2;programming=1"
	usesound = 'sound/items/deconstruct.ogg'

/obj/structure/firelock_frame
	name = "firelock frame"
	desc = "A partially completed firelock."
	icon = 'icons/obj/doors/doorfire.dmi'
	icon_state = "frame1"
	density = TRUE
	cares_about_temperature = TRUE
	var/constructionStep = CONSTRUCTION_NOCIRCUIT
	var/reinforced = 0
	var/heat_resistance = 1000

/obj/structure/firelock_frame/examine(mob/user)
	. = ..()
	switch(constructionStep)
		if(CONSTRUCTION_PANEL_OPEN)
			. += SPAN_NOTICE("It is <i>unbolted</i> from the floor. A small <b>loosely connected</b> metal plate is covering the wires.")
			if(!reinforced)
				. += SPAN_NOTICE("It could be reinforced with plasteel.")
		if(CONSTRUCTION_WIRES_EXPOSED)
			. += SPAN_NOTICE("The maintenance plate has been <i>pried away</i>, and <b>wires</b> are trailing.")
		if(CONSTRUCTION_GUTTED)
			. += SPAN_NOTICE("The maintenance panel is missing <i>wires</i> and the circuit board is <b>loosely connected</b>.")
		if(CONSTRUCTION_NOCIRCUIT)
			. += SPAN_NOTICE("There are no <i>firelock electronics</i> in the frame. The frame could be <b>cut</b> apart.")

/obj/structure/firelock_frame/update_icon_state()
	icon_state = "frame[constructionStep]"

/obj/structure/firelock_frame/item_interaction(mob/living/user, obj/item/C, list/modifiers)
	switch(constructionStep)
		if(CONSTRUCTION_PANEL_OPEN)
			if(istype(C, /obj/item/stack/sheet/plasteel))
				var/obj/item/stack/sheet/plasteel/P = C
				if(reinforced)
					to_chat(user, SPAN_WARNING("[src] is already reinforced."))
					return ITEM_INTERACT_COMPLETE
				if(P.get_amount() < 2)
					to_chat(user, SPAN_WARNING("You need more plasteel to reinforce [src]."))
					return ITEM_INTERACT_COMPLETE
				user.visible_message(
					SPAN_NOTICE("[user] begins reinforcing [src]..."),
					SPAN_NOTICE("You begin reinforcing [src]...")
				)
				playsound(get_turf(src), C.usesound, 50, 1)
				if(do_after(user, 60 * C.toolspeed, target = src))
					if(constructionStep != CONSTRUCTION_PANEL_OPEN || reinforced || P.get_amount() < 2 || !P)
						return ITEM_INTERACT_COMPLETE
					user.visible_message(
						SPAN_NOTICE("[user] reinforces [src]."),
						SPAN_NOTICE("You reinforce [src].")
					)
					playsound(get_turf(src), C.usesound, 50, 1)
					P.use(2)
					reinforced = 1
				return ITEM_INTERACT_COMPLETE
		if(CONSTRUCTION_GUTTED)
			if(iscoil(C))
				var/obj/item/stack/cable_coil/B = C
				if(B.get_amount() < 5)
					to_chat(user, SPAN_WARNING("You need more wires to add wiring to [src]."))
					return ITEM_INTERACT_COMPLETE
				user.visible_message(
					SPAN_NOTICE("[user] begins wiring [src]..."),
					SPAN_NOTICE("You begin adding wires to [src]...")
				)
				playsound(get_turf(src), B.usesound, 50, 1)
				if(do_after(user, 60 * B.toolspeed, target = src))
					if(constructionStep != CONSTRUCTION_GUTTED || B.get_amount() < 5 || !B)
						return ITEM_INTERACT_COMPLETE
					user.visible_message(
						SPAN_NOTICE("[user] adds wires to [src]."),
						SPAN_NOTICE("You wire [src].")
					)
					playsound(get_turf(src), B.usesound, 50, 1)
					B.use(5)
					constructionStep = CONSTRUCTION_WIRES_EXPOSED
					update_icon()
				return ITEM_INTERACT_COMPLETE
		if(CONSTRUCTION_NOCIRCUIT)
			if(istype(C, /obj/item/firelock_electronics))
				user.visible_message(
					SPAN_NOTICE("[user] starts adding [C] to [src]..."),
					SPAN_NOTICE("You begin adding a circuit board to [src]...")
				)
				playsound(get_turf(src), C.usesound, 50, 1)
				if(!do_after(user, 40 * C.toolspeed, target = src))
					return ITEM_INTERACT_COMPLETE
				if(constructionStep != CONSTRUCTION_NOCIRCUIT)
					return ITEM_INTERACT_COMPLETE
				user.drop_item()
				qdel(C)
				user.visible_message(
					SPAN_NOTICE("[user] adds a circuit to [src]."),
					SPAN_NOTICE("You insert and secure [C].")
				)
				playsound(get_turf(src), C.usesound, 50, 1)
				constructionStep = CONSTRUCTION_GUTTED
				update_icon()
				return ITEM_INTERACT_COMPLETE
	return ..()

/obj/structure/firelock_frame/crowbar_act(mob/user, obj/item/I)
	if(!(constructionStep in list(CONSTRUCTION_WIRES_EXPOSED, CONSTRUCTION_PANEL_OPEN, CONSTRUCTION_GUTTED)))
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(constructionStep == CONSTRUCTION_WIRES_EXPOSED)
		user.visible_message(
			SPAN_NOTICE("[user] starts prying a metal plate into [src]..."),
			SPAN_NOTICE("You begin prying the cover plate back onto [src]...")
		)
		if(!I.use_tool(src, user, 50, volume = I.tool_volume))
			return
		if(constructionStep != CONSTRUCTION_WIRES_EXPOSED)
			return
		user.visible_message(
			SPAN_NOTICE("[user] pries the metal plate into [src]."),
			SPAN_NOTICE("You pry [src]'s cover plate into place, hiding the wires.")
		)
		constructionStep = CONSTRUCTION_PANEL_OPEN
	else if(constructionStep == CONSTRUCTION_PANEL_OPEN)
		user.visible_message(
			SPAN_NOTICE("[user] starts prying something out from [src]..."),
			SPAN_NOTICE("You begin prying out the wire cover...")
		)
		if(!I.use_tool(src, user, 50, volume = I.tool_volume))
			return
		if(constructionStep != CONSTRUCTION_PANEL_OPEN)
			return
		user.visible_message(
			SPAN_NOTICE("[user] pries out a metal plate from [src], exposing the wires."),
			SPAN_NOTICE("You remove the cover plate from [src], exposing the wires.")
		)
		constructionStep = CONSTRUCTION_WIRES_EXPOSED
	else if(constructionStep == CONSTRUCTION_GUTTED)
		user.visible_message(
			SPAN_NOTICE("[user] begins removing the circuit board from [src]..."),
			SPAN_NOTICE("You begin prying out the circuit board from [src]...")
		)
		if(!I.use_tool(src, user, 50, volume = I.tool_volume))
			return
		if(constructionStep != CONSTRUCTION_GUTTED)
			return
		user.visible_message(
			SPAN_NOTICE("[user] removes [src]'s circuit board."),
			SPAN_NOTICE("You remove the circuit board from [src].")
		)
		new /obj/item/firelock_electronics(get_turf(src))
		constructionStep = CONSTRUCTION_NOCIRCUIT
	update_icon()

/obj/structure/firelock_frame/wirecutter_act(mob/user, obj/item/I)
	if(constructionStep != CONSTRUCTION_WIRES_EXPOSED)
		return
	. = TRUE
	if(!I.tool_start_check(src, user, 0))
		return

	user.visible_message(
		SPAN_NOTICE("[user] starts cutting the wires from [src]..."),
		SPAN_NOTICE("You begin removing [src]'s wires...")
	)
	if(!I.use_tool(src, user, 50, volume = I.tool_volume))
		return
	if(constructionStep != CONSTRUCTION_WIRES_EXPOSED)
		return
	user.visible_message(
		SPAN_NOTICE("[user] removes the wires from [src]."),
		SPAN_NOTICE("You remove the wiring from [src], exposing the circuit board.")
	)
	var/obj/item/stack/cable_coil/B = new(get_turf(src))
	B.amount = 5
	constructionStep = CONSTRUCTION_GUTTED
	update_icon()

/obj/structure/firelock_frame/wrench_act(mob/user, obj/item/I)
	if(constructionStep != CONSTRUCTION_PANEL_OPEN)
		return
	. = TRUE
	if(locate(/obj/machinery/door/firedoor) in get_turf(src))
		to_chat(user, SPAN_WARNING("There's already a firelock there."))
		return
	if(!I.tool_start_check(src, user, 0))
		return
	user.visible_message(
		SPAN_NOTICE("[user] starts bolting down [src]..."),
		SPAN_NOTICE("You begin bolting [src]...")
	)
	if(!I.use_tool(src, user, 50, volume = I.tool_volume))
		return
	if(locate(/obj/machinery/door/firedoor) in get_turf(src))
		return
	user.visible_message(
		SPAN_NOTICE("[user] finishes the firelock."),
		SPAN_NOTICE("You finish the firelock.")
	)
	if(reinforced)
		new /obj/machinery/door/firedoor/heavy(get_turf(src))
	else
		new /obj/machinery/door/firedoor(get_turf(src))
	qdel(src)

/obj/structure/firelock_frame/temperature_expose(exposed_temperature, exposed_volume)
	..()
	if(exposed_temperature > (T0C + heat_resistance))
		take_damage(round(exposed_volume / 100), BURN, 0, 0)

/obj/structure/firelock_frame/welder_act(mob/user, obj/item/I)
	if(constructionStep != CONSTRUCTION_NOCIRCUIT)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	WELDER_ATTEMPT_SLICING_MESSAGE
	if(!I.use_tool(src, user, 40, amount = 1, volume = I.tool_volume))
		return
	if(constructionStep != CONSTRUCTION_NOCIRCUIT)
		return
	WELDER_SLICING_SUCCESS_MESSAGE
	new /obj/item/stack/sheet/metal(drop_location(), 3)
	if(reinforced)
		new /obj/item/stack/sheet/plasteel(drop_location(), 2)
	qdel(src)

/obj/structure/firelock_frame/heavy
	name = "heavy firelock frame"
	reinforced = 1

#undef CONSTRUCTION_COMPLETE
#undef CONSTRUCTION_PANEL_OPEN
#undef CONSTRUCTION_WIRES_EXPOSED
#undef CONSTRUCTION_GUTTED
#undef CONSTRUCTION_NOCIRCUIT
