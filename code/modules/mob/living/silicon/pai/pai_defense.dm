/mob/living/silicon/pai/attack_by(obj/item/used, mob/living/user, params)
	if(..())
		return FINISH_ATTACK

	if(used.force)
		visible_message(SPAN_DANGER("[user] attacks [src] with [used]!"))
		adjustBruteLoss(used.force)
	else
		visible_message(SPAN_WARNING("[user] bonks [src] harmlessly with [used]."))
	spawn(1)
		if(stat != DEAD)
			close_up()

// See software.dm for ui_act()
/mob/living/silicon/pai/attack_animal(mob/living/simple_animal/M)
	. = ..()
	if(.)
		var/damage = rand(M.melee_damage_lower, M.melee_damage_upper)
		add_attack_logs(M, src, "Animal attacked for [damage] damage")
		adjustBruteLoss(damage)

/mob/living/silicon/pai/attack_hand(mob/user as mob)
	if(stat == DEAD)
		return
	if(user.a_intent == INTENT_HELP)
		user.visible_message(SPAN_NOTICE("[user] pets [src]."))
		playsound(loc, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
	else
		visible_message(SPAN_DANGER("[user.name] boops [src] on the head."))
		spawn(1)
			close_up()

/mob/living/silicon/pai/bullet_act(obj/projectile/Proj)
	..(Proj)
	if(stat != DEAD)
		spawn(1)
			close_up()
	return 2
