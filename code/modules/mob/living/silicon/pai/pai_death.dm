/mob/living/silicon/pai/death(gibbed, cleanWipe)
	if(can_die())
		if(!cleanWipe)
			force_fold_out()

		visible_message(
			SPAN_WARNING("[src] emits a dull beep before it loses power and collapses."),
			SPAN_WARNING("You hear a dull beep followed by the sound of glass crunching.")
		)
		icon_state = "[chassis]_dead"

	// Only execute the below if we successfully died
	. = ..(gibbed)
	if(!.)
		return FALSE

	diag_hud_set_status()
	diag_hud_set_health()
	update_health_hud()
	if(cleanWipe)
		qdel(src)

/mob/living/silicon/pai/rejuvenate()
	..()
	icon_state = "[chassis]"
	diag_hud_set_status()
	diag_hud_set_health()
	update_health_hud()
