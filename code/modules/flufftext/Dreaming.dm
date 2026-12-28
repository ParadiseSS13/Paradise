///DREAMS


/mob/living/carbon/proc/dream()
	var/list/dreams = custom_dreams(GLOB.dream_strings, src)

	for(var/obj/item/bedsheet/sheet in loc)
		dreams += sheet.dream_messages
	var/list/dream_images = list()
	for(var/i in 1 to rand(3, rand(5, 10)))
		dream_images += pick_n_take(dreams)
		dreaming++
	for(var/i in 1 to length(dream_images))
		addtimer(CALLBACK(src, PROC_REF(experience_dream), dream_images[i], FALSE), ((i - 1) * rand(30,60)))
	return TRUE


/mob/living/carbon/proc/custom_dreams(list/dreamlist, mob/user)
	var/list/newlist = dreamlist.Copy()
	for(var/i in 1 to length(newlist))
		newlist[i] = replacetext(newlist[i], "DREAMER", "[user.name]")
	return newlist


//NIGHTMARES
/mob/living/carbon/proc/nightmare()
	var/list/nightmares = custom_dreams(GLOB.nightmare_strings, src)
	var/list/big_nightmares = custom_dreams(GLOB.extended_nightmare_strings, src)

	var/list/dream_images = list()
	if(prob(20)) // Small chance to have a very big and detailed pre-written nightmare instead of the usual combos of random smaller segments.
		dream_images += pick_n_take(big_nightmares)
		nightmare++
	else
		for(var/obj/item/bedsheet/sheet in loc)
			nightmares += sheet.nightmare_messages
		for(var/i in 1 to rand(3, rand(5, 10)))
			dream_images += pick_n_take(nightmares)
			nightmare++
	for(var/i in 1 to length(dream_images))
		addtimer(CALLBACK(src, PROC_REF(experience_dream), dream_images[i], TRUE), ((i - 1) * rand(30,60)))
	return TRUE

/mob/living/carbon/proc/handle_dreams()
	if(client && !dreaming && prob(5))
		dream()
	else if(client && !nightmare && prob(2))
		nightmare()
		if(ishuman(src))
			if(prob(10))
				emote("nightmare")

/mob/living/carbon/proc/experience_dream(dream_image, isNightmare)
	dreaming--
	nightmare--
	if(stat != UNCONSCIOUS || InCritical())
		return
	if(isNightmare)
		dream_image = SPAN_CULTITALIC("[dream_image]")
	to_chat(src, SPAN_NOTICE("<i>... [dream_image] ...</i>"))
