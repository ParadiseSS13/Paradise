/obj/item/bot_assembly/hygienebot
	name = "incomplete hygienebot assembly"
	desc = "Clean out the station, once and for all."
	name = "incomplete hygienebot assembly"
	icon_state = "hygienebot"
	throwforce = 5
	created_name = "Hygienebot"

/obj/item/bot_assembly/hygienebot/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	switch(build_step)
		if(ASSEMBLY_FIRST_STEP)
			if(tool.tool_behaviour == TOOL_WELDER) // Construct
				if(!tool.use_tool(src, user, 0, volume = 40))
					return ITEM_INTERACT_COMPLETE
				to_chat(user, SPAN_NOTICE("You weld a water hole in [src]!"))
				build_step++
				return ITEM_INTERACT_COMPLETE

			if(tool.tool_behaviour != TOOL_WRENCH) // Deconstruct
				return NONE
			if(!tool.use_tool(src, user, 0, volume = 40))
				return ITEM_INTERACT_COMPLETE
			new /obj/item/stack/sheet/metal(get_turf(src), 2)
			to_chat(user, SPAN_NOTICE("You disconnect the hygienebot assembly."))
			qdel(src)
			return ITEM_INTERACT_COMPLETE

		if(ASSEMBLY_SECOND_STEP)
			if(!isprox(tool))
				return NONE
			if(isprox(tool)) // Construct
				build_step++
				to_chat(user, SPAN_NOTICE("You add [tool] to [src]."))
				qdel(tool)
				return ITEM_INTERACT_COMPLETE
			if(tool.tool_behaviour != TOOL_WELDER) // Deconstruct
				return NONE

			if(!tool.use_tool(src, user, 0, volume = 30))
				return ITEM_INTERACT_COMPLETE

			to_chat(user, SPAN_NOTICE("You weld closed the water hole in [src]!"))
			build_step--
			return ITEM_INTERACT_COMPLETE

		if(ASSEMBLY_THIRD_STEP)
			if(!can_finish_build(tool, user, 0))
				return ITEM_INTERACT_COMPLETE

			if(tool.tool_behaviour == TOOL_SCREWDRIVER) // deconstruct
				new /obj/item/assembly/prox_sensor(get_turf(src))
				to_chat(user, SPAN_NOTICE("You detach the proximity sensor from [src]."))
				build_step--
				return ITEM_INTERACT_COMPLETE

			if(!istype(tool, /obj/item/pipe)) // Construct
				return NONE

			to_chat(user, SPAN_NOTICE("You start to pipe up [src]..."))
			if(!do_after(user, 4 SECONDS, target = src))
				return ITEM_INTERACT_COMPLETE
			to_chat(user, SPAN_NOTICE("You pipe up [src]. Beep boop!"))
			qdel(tool)
			var/mob/living/basic/bot/hygienebot/new_bot = new(drop_location())
			new_bot.name = created_name
			qdel(src)
			return ITEM_INTERACT_COMPLETE
