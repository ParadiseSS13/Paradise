// MARK: Pizzas
/obj/item/food/sliceable/pizza
	icon = 'icons/obj/food/pizza.dmi'
	slices_num = 6
	filling_color = "#BAA14C"
	tastes = list("crust" = 1, "tomato" = 1, "cheese" = 1)

// Margherita
/obj/item/food/sliceable/pizza/margheritapizza
	name = "margherita pizza"
	desc = "The golden standard of pizzas."
	icon_state = "margheritapizza"
	slice_path = /obj/item/food/sliced/margherita_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/margherita_pizza
	name = "margherita slice"
	desc = "A slice of the classic pizza."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "margheritapizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2)
	tastes = list("crust" = 1, "tomato" = 1, "cheese" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// Meat Pizza
/obj/item/food/sliceable/pizza/meatpizza
	name = "meat pizza"
	desc = "A pizza with meat topping."
	icon_state = "meatpizza"
	slice_path = /obj/item/food/sliced/meat_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "protein" = 12)
	tastes = list("crust" = 1, "cheese" = 1, "meat" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/meat_pizza
	name = "meat pizza slice"
	desc = "A slice of a meaty pizza."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "meatpizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "protein" = 2)
	tastes = list("crust" = 1, "cheese" = 1, "meat" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// Mushroom Pizza
/obj/item/food/sliceable/pizza/mushroompizza
	name = "mushroom pizza"
	desc = "Very special pizza."
	icon_state = "mushroompizza"
	slice_path = /obj/item/food/sliced/mushroom_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "plantmatter" = 12)
	tastes = list("crust" = 1, "cheese" = 1, "mushroom" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/mushroom_pizza
	name = "mushroom pizza slice"
	desc = "Maybe it is the last slice of pizza in your life."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "mushroompizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "plantmatter" = 2)
	tastes = list("crust" = 1, "cheese" = 1, "mushroom" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// Vegetable Pizza
/obj/item/food/sliceable/pizza/vegetablepizza
	name = "vegetable pizza"
	desc = "No Tomato Sapiens were harmed during the making of this pizza."
	icon_state = "vegetablepizza"
	slice_path = /obj/item/food/sliced/vegetable_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "plantmatter" = 12, "oculine" = 12)
	tastes = list("crust" = 1, "tomato" = 1, "carrot" = 1, "vegetables" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/vegetable_pizza
	name = "vegetable pizza slice"
	desc = "A slice of the most green pizza of all pizzas not containing green ingredients."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "vegetablepizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "plantmatter" = 2, "oculine" = 2)
	tastes = list("crust" = 1, "tomato" = 1, "carrot" = 1, "vegetables" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// Hawaiian Pizza
/obj/item/food/sliceable/pizza/hawaiianpizza
	name = "hawaiian pizza"
	desc = "Love it or hate it, this pizza divides opinions. Complete with juicy pineapple."
	icon_state = "hawaiianpizza"
	slice_path = /obj/item/food/sliced/hawaiian_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "plantmatter" = 12, "protein" = 12, "pineapplejuice" = 6)
	tastes = list("crust" = 1, "cheese" = 1, "pineapple" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/hawaiian_pizza
	name = "hawaiian pizza slice"
	desc = "A slice of polarizing pizza."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "hawaiianpizzaslice"
	filling_color = "#e5b437"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "plantmatter" = 2, "protein" = 2, "pineapplejuice" = 1)
	tastes = list("crust" = 1, "cheese" = 1, "pineapple" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// Mac 'n' Cheese Pizza
/obj/item/food/sliceable/pizza/macpizza
	name = "mac 'n' cheese pizza"
	desc = "Gastronomists have yet to classify this dish as 'pizza'."
	icon_state = "macpizza"
	slice_path = /obj/item/food/sliced/mac_pizza
	filling_color = "#ffe45d"
	list_reagents = list("bread" = 12, "cheese" = 24, "plantmatter" = 12)
	tastes = list("crust" = 1, "cheese" = 2, "pasta" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/mac_pizza
	name = "mac 'n' cheese pizza slice"
	desc = "A delicious slice of pizza topped with macaroni & cheese... wait, what the hell? Who would do this?!"
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "macpizzaslice"
	filling_color = "#ffe45d"
	list_reagents = list("bread" = 2, "cheese" = 4, "plantmatter" = 2)
	tastes = list("crust" = 1, "tomato" = 1, "cheese" = 2, "pasta" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// Pepperoni Pizza
/obj/item/food/sliceable/pizza/pepperonipizza
	name = "pepperoni pizza"
	desc = "What did the pepperoni say to the pizza?"
	icon_state = "pepperonipizza"
	slice_path = /obj/item/food/sliced/pepperoni_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "protein" = 12)
	filling_color = "#ffe45d"
	tastes = list("cheese" = 3, "pepperoni" = 3, "grease" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/pepperoni_pizza
	name = "pepperoni pizza slice"
	desc = "Nice to meat you!"
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "pepperonipizzaslice"
	filling_color = "#ffe45d"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "protein" = 2)
	tastes = list("cheese" = 3, "pepperoni" = 3, "grease" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// Cheese Pizza
/obj/item/food/sliceable/pizza/cheesepizza
	name = "cheese pizza"
	desc = "Cheese, bread, cheese, tomato, and cheese."
	icon_state = "cheesepizza"
	slice_path = /obj/item/food/sliced/cheese_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 36)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/cheese_pizza
	name = "cheese pizza slice"
	desc = "Dangerously cheesy?"
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "cheesepizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 6)
	tastes = list("crust" = 1, "tomato" = 1, "cheese" = 3)
	goal_difficulty = FOOD_GOAL_EASY

// Donk-pocket Pizza
/obj/item/food/sliceable/pizza/donkpocketpizza
	name = "donk-pocket pizza"
	desc = "Who thought this would be a good idea?"
	icon_state = "donkpocketpizza"
	slice_path = /obj/item/food/sliced/donk_pocket_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "protein" = 12, "weak_omnizine" = 6)
	tastes = list("crust" = 1, "meat" = 1, "laziness" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/donk_pocket_pizza
	name = "donk-pocket pizza slice"
	desc = "Smells like lukewarm donk-pocket."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "donkpocketpizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "protein" = 2, "weak_omnizine" = 1)
	tastes = list("crust" = 1, "meat" = 1, "laziness" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// Dank Pizza
/obj/item/food/sliceable/pizza/dankpizza
	name = "dank pizza"
	desc = "The hippie's pizza of choice."
	icon_state = "dankpizza"
	slice_path = /obj/item/food/sliced/dank_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "plantmatter" = 12, "cbd" = 6, "thc" = 6)
	tastes = list("crust" = 1, "cheese" = 1, "special herbs" = 2)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/dank_pizza
	name = "dank pizza slice"
	desc = "So good, man..."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "dankpizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "plantmatter" = 2, "cbd" = 1, "thc" = 1)
	tastes = list("crust" = 1, "cheese" = 1, "special herbs" = 2)
	goal_difficulty = FOOD_GOAL_EASY

// Firecracker Pizza
/obj/item/food/sliceable/pizza/firecrackerpizza
	name = "firecracker pizza"
	desc = "Tastes HOT HOT HOT!"
	icon_state = "firecrackerpizza"
	slice_path = /obj/item/food/sliced/fire_cracker_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "plantmatter" = 12, "capsaicin" = 12)
	tastes = list("crust" = 1, "cheese" = 1, "HOTNESS" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/fire_cracker_pizza
	name = "firecracker pizza slice"
	desc = "A spicy slice of something quite nice."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "firecrackerpizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "plantmatter" = 2, "capsaicin" = 2)
	tastes = list("crust" = 1, "cheese" = 1, "HOTNESS" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// "Pesto" Pizza
/obj/item/food/sliceable/pizza/pestopizza
	name = "\"pesto\" pizza"
	desc = "Wait a second...this doesn't taste like pesto!"
	icon_state = "pestopizza"
	slice_path = /obj/item/food/sliced/pesto_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "wasabi" = 12)
	tastes = list("tomato" = 1, "cheese" = 1, "wasabi" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/pesto_pizza
	name = "\"pesto\" pizza slice"
	desc = "Delicious and suspicious(ly green)."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "pestopizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "wasabi" = 2)
	tastes = list("tomato" = 1, "cheese" = 1, "wasabi" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// Garlic Pizza
/obj/item/food/sliceable/pizza/garlicpizza
	name = "garlic pizza"
	desc = "Ahh, garlic. A universally loved ingredient, except possibly by vampires."
	icon_state = "garlicpizza"
	slice_path = /obj/item/food/sliced/garlic_pizza
	list_reagents = list("bread" = 12, "tomatojuice" = 6, "cheese" = 12, "garlic" = 12)
	tastes = list("crust" = 1, "cheese" = 1, "garlic" = 1)
	goal_difficulty = FOOD_GOAL_DUPLICATE

/obj/item/food/sliced/garlic_pizza
	name = "garlic pizza slice"
	desc = "What's not to love?"
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "garlicpizzaslice"
	filling_color = "#BAA14C"
	list_reagents = list("bread" = 2, "tomatojuice" = 1, "cheese" = 2, "garlic" = 2)
	tastes = list("crust" = 1, "cheese" = 1, "garlic" = 1)
	goal_difficulty = FOOD_GOAL_EASY

// MARK: Pizza boxes
/obj/item/pizzabox
	name = "pizza box"
	desc = "A box suited for pizzas."
	icon = 'icons/obj/food/pizza.dmi'
	icon_state = "pizzabox1"
	new_attack_chain = TRUE

	var/open = FALSE // Is the box open?
	var/is_messy = FALSE // Fancy mess on the lid
	var/obj/item/food/sliceable/pizza/pizza // Content pizza
	var/list/boxes = list() // If the boxes are stacked, they come here
	/// The name that shows on the box lid, describing the pizza type.
	var/box_tag = ""
	/// The type of pizza that's spawned in the box.
	var/pizza_type
	materials = list(MAT_CARDBOARD = 2000)

/obj/item/pizzabox/Initialize(mapload)
	. = ..()
	if(!isnull(pizza_type))
		pizza = new pizza_type(src)

	update_appearance(UPDATE_DESC|UPDATE_ICON)

/obj/item/pizzabox/update_desc()
	. = ..()
	if(open && pizza)
		desc = "A box suited for pizzas. It appears to have a [pizza.name] inside."
	else if(length(boxes) > 0)
		desc = "A pile of boxes suited for pizzas. There appears to be [length(boxes) + 1] boxes in the pile."
		var/obj/item/pizzabox/top_box = boxes[length(boxes)]
		var/top_tag = top_box.box_tag
		if(top_tag != "")
			desc = "[desc] The box on top has a tag, it reads: '[top_tag]'."
	else
		desc = "A box suited for pizzas."
		if(box_tag != "")
			desc = "[desc] The box has a tag, it reads: '[box_tag]'."

/obj/item/pizzabox/update_icon_state()
	if(open)
		if(is_messy)
			icon_state = "pizzabox_messy"
		else
			icon_state = "pizzabox_open"
		return
	icon_state = "pizzabox[boxes.len+1]"

/obj/item/pizzabox/update_overlays()
	. = ..()
	if(open && pizza)
		var/image/pizzaimg = image('icons/obj/food/pizza.dmi', src, pizza.icon_state)
		pizzaimg.pixel_y = -3
		. += pizzaimg
		return
	// Stupid code because byondcode sucks
	var/set_tag = FALSE
	if(length(boxes) > 0)
		var/obj/item/pizzabox/top_box = boxes[length(boxes)]
		if(top_box.box_tag != "")
			set_tag = TRUE
	else
		if(box_tag != "")
			set_tag = TRUE
	if(!open && set_tag)
		var/image/tag = image('icons/obj/food/pizza.dmi', src, "pizzabox_tag")
		tag.pixel_y = length(boxes) * 3
		. += tag

/obj/item/pizzabox/attack_hand(mob/user)
	if(open && pizza)
		user.put_in_hands(pizza)
		user.visible_message(
			SPAN_NOTICE("[user] takes [pizza] out of [src]."),
			SPAN_NOTICE("You take [pizza] out of [src].")
		)
		pizza = null
		update_appearance(UPDATE_DESC|UPDATE_ICON)
		add_fingerprint(user) // Make the detective investigate who took the last slice of pizza. That'll end well.
		return

	if(length(boxes) > 0)
		if(user.is_in_inactive_hand(src))
			..()
			return
		var/obj/item/pizzabox/box = boxes[length(boxes)]
		boxes -= box
		user.put_in_hands(box)
		to_chat(user, SPAN_NOTICE("You remove the topmost [src] from your hand."))
		box.update_appearance(UPDATE_DESC|UPDATE_ICON)
		update_appearance(UPDATE_DESC|UPDATE_ICON)
		add_fingerprint(user)
		return
	..()

/obj/item/pizzabox/AltClick(mob/user)
	..()
	if(length(boxes) || !Adjacent(user))
		return
	open = !open
	update_appearance(UPDATE_DESC|UPDATE_ICON)

/obj/item/pizzabox/activate_self(mob/user)
	if(..())
		return ITEM_INTERACT_COMPLETE

	if(length(boxes) > 0)
		return ITEM_INTERACT_COMPLETE

	open = !open
	if(open && pizza)
		is_messy = TRUE
	update_appearance(UPDATE_DESC|UPDATE_ICON)
	add_fingerprint(user)
	return ITEM_INTERACT_COMPLETE

/obj/item/pizzabox/item_interaction(mob/user, obj/item/used, list/modifiers)
	if(istype(used, /obj/item/pizzabox/))
		var/obj/item/pizzabox/box = used
		if(box.open || open)
			to_chat(user, SPAN_WARNING("Close [open ? src : box] first!"))
			return ITEM_INTERACT_COMPLETE

		// Make a list of all boxes to be added.
		var/list/boxestoadd = list()
		boxestoadd += box
		for(var/obj/item/pizzabox/i in box.boxes)
			boxestoadd += i
		if((boxes.len + 1) + length(boxestoadd) > 5)
			to_chat(user, SPAN_WARNING("The stack is too high!"))
			return ITEM_INTERACT_COMPLETE

		user.drop_item()
		box.forceMove(src)
		box.boxes = list() // Clear the box boxes so we don't have boxes inside boxes. - Xzibit
		boxes.Add(boxestoadd)
		box.update_appearance(UPDATE_DESC|UPDATE_ICON)
		update_appearance(UPDATE_DESC|UPDATE_ICON)
		to_chat(user, SPAN_NOTICE("You put [box] on top of [src]."))
		add_fingerprint(user)
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/food/sliceable/pizza))
		if(!open)
			to_chat(user, SPAN_WARNING("You try to push [used] through the lid but it doesn't work!"))
			return ITEM_INTERACT_COMPLETE

		if(pizza)
			to_chat(user, SPAN_WARNING("There's already \a [pizza] inside [src]!"))
			return ITEM_INTERACT_COMPLETE

		user.drop_item()
		used.forceMove(src)
		pizza = used

		update_appearance(UPDATE_DESC|UPDATE_ICON)

		to_chat(user, SPAN_NOTICE("You put [used] in [src]."))
		add_fingerprint(user)
		return ITEM_INTERACT_COMPLETE

	if(is_pen(used))
		if(open)
			to_chat(user, SPAN_WARNING("You can't label [src] while it's open!"))
			return ITEM_INTERACT_COMPLETE

		var/new_text = tgui_input_text(usr, "Enter what you want to set the tag to:", "Write")
		if(!new_text)
			return ITEM_INTERACT_COMPLETE

		var/obj/item/pizzabox/boxtotagto = src
		if(length(boxes) > 0)
			boxtotagto = boxes[length(boxes)]
		boxtotagto.box_tag = copytext(new_text, 1, 30)
		update_appearance(UPDATE_DESC|UPDATE_ICON)
		add_fingerprint(user)
		return ITEM_INTERACT_COMPLETE

	return ..()

/obj/item/pizzabox/margherita
	pizza_type = /obj/item/food/sliceable/pizza/margheritapizza
	box_tag = "margherita deluxe"

/obj/item/pizzabox/vegetable
	pizza_type = /obj/item/food/sliceable/pizza/vegetablepizza
	box_tag = "gourmet vegetable"

/obj/item/pizzabox/mushroom
	pizza_type = /obj/item/food/sliceable/pizza/mushroompizza
	box_tag = "mushroom special"

/obj/item/pizzabox/meat
	pizza_type = /obj/item/food/sliceable/pizza/meatpizza
	box_tag = "meatlover's supreme"

/obj/item/pizzabox/hawaiian
	pizza_type = /obj/item/food/sliceable/pizza/hawaiianpizza
	box_tag = "Hawaiian feast"

/obj/item/pizzabox/pepperoni
	pizza_type = /obj/item/food/sliceable/pizza/pepperonipizza
	box_tag = "classic pepperoni"

/obj/item/pizzabox/garlic
	pizza_type = /obj/item/food/sliceable/pizza/garlicpizza
	box_tag = "triple garlic"

/obj/item/pizzabox/firecracker
	pizza_type = /obj/item/food/sliceable/pizza/firecrackerpizza
	box_tag = "extra spicy pie"

#define PIZZA_BOMB_NOT_ARMED 0
#define PIZZA_BOMB_TIMER_SET 1
#define PIZZA_BOMB_PRIMED	 2
#define PIZZA_BOMB_DISARMED  3

// MARK: Pizza bombs
/obj/item/pizzabox/pizza_bomb
	/// Adjustable timer
	var/timer = 1 SECONDS
	var/pizza_bomb_status = PIZZA_BOMB_NOT_ARMED
	var/wires = list("orange", "green", "blue", "yellow", "aqua", "purple")
	var/correct_wire
	var/mob/armer //Used for admin purposes
	var/mob/opener //Ditto

/obj/item/pizzabox/pizza_bomb/Initialize(mapload)
	correct_wire = pick(wires)
	var/obj/item/pizzabox/mimic_box = pick(subtypesof(/obj/item/pizzabox) - typesof(/obj/item/pizzabox/pizza_bomb))
	box_tag = mimic_box.box_tag
	return ..()

/obj/item/pizzabox/pizza_bomb/Destroy()
	armer = null
	opener = null
	return ..()

/obj/item/pizzabox/pizza_bomb/update_name()
	. = ..()
	if(!open)
		name = "pizza box"
		return
	name = "pizza bomb"

/obj/item/pizzabox/pizza_bomb/update_desc()
	if(!open)
		return ..()

	switch(pizza_bomb_status)
		if(PIZZA_BOMB_DISARMED)
			desc = "A devious contraption, made of a small explosive payload hooked up to pressure-sensitive wires. It's disarmed."
		if(PIZZA_BOMB_PRIMED)
			desc = "OH GOD THAT'S NOT A PIZZA"
		else
			desc = "It seems inactive."

/obj/item/pizzabox/pizza_bomb/update_icon_state()
	if(!open)
		return ..()

	switch(pizza_bomb_status)
		if(PIZZA_BOMB_DISARMED)
			icon_state = "pizzabox_bomb_[correct_wire]"
		if(PIZZA_BOMB_PRIMED)
			icon_state = "pizzabox_bomb_active"
		else
			icon_state = "pizzabox_bomb"

/obj/item/pizzabox/pizza_bomb/AltClick(mob/user)
	activate_self(user)

/obj/item/pizzabox/pizza_bomb/activate_self(mob/user)
	if(!user)
		return ..()

	if(pizza_bomb_status == PIZZA_BOMB_NOT_ARMED)
		open = TRUE
		update_appearance(UPDATE_NAME|UPDATE_DESC|UPDATE_ICON)

		var/new_timer = tgui_input_number(user, "Set a timer, from one second to ten seconds.", "Timer", timer / 10, 10, 1)
		if(isnull(new_timer) || !in_range(src, user) || issilicon(user) || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || user.restrained())
			open = FALSE
			update_appearance(UPDATE_NAME|UPDATE_DESC|UPDATE_ICON)
			return ITEM_INTERACT_COMPLETE

		timer = new_timer SECONDS
		pizza_bomb_status = PIZZA_BOMB_TIMER_SET
		armer = user
		to_chat(user, SPAN_NOTICE("You set the timer to [timer / 10] before activating the payload and closing [src]."))

		message_admins("[key_name_admin(usr)] has set a timer on a pizza bomb to [timer/10] seconds at [ADMIN_JMP(loc)].")
		log_game("[key_name(usr)] has set the timer on a pizza bomb to [timer / 10] seconds ([loc.x],[loc.y],[loc.z]).")
		investigate_log("[key_name(usr)] has armed a [name] for detonation at ([loc.x],[loc.y],[loc.z])", INVESTIGATE_BOMB)
		add_attack_logs(user, src, "has armed for detonation", ATKLOG_FEW)

		open = FALSE
		update_appearance(UPDATE_NAME|UPDATE_DESC|UPDATE_ICON)
		add_fingerprint(user)
		return ITEM_INTERACT_COMPLETE

	if(pizza_bomb_status != PIZZA_BOMB_TIMER_SET)
		if(pizza_bomb_status != PIZZA_BOMB_PRIMED)
			// Can only toggle disarmed boxes.
			open = !open
			update_appearance(UPDATE_NAME|UPDATE_DESC|UPDATE_ICON)
			add_fingerprint(user)
		return ITEM_INTERACT_COMPLETE

	open = TRUE
	opener = user

	audible_message(SPAN_WARNING("[bicon(src)] *beep* *beep* *beep*"))
	playsound(src, 'sound/machines/triple_beep.ogg', 40, extrarange = -10)
	to_chat(user, SPAN_USERDANGER("That's no pizza! That's a bomb!"))
	if(HAS_TRAIT(src, TRAIT_CMAGGED))
		atom_say("Pizza time!")
		playsound(src, 'sound/voice/pizza_time.ogg', 50, FALSE) ///Sound effect made by BlackDog

	message_admins("[key_name_admin(usr)] has triggered a pizza bomb armed by [key_name_admin(armer)] at [ADMIN_JMP(loc)].")
	log_game("[key_name(usr)] has triggered a pizza bomb armed by [key_name(armer)] ([loc.x],[loc.y],[loc.z]).")
	investigate_log("[key_name(usr)] has opened a [name] for detonation at ([loc.x],[loc.y],[loc.z])", INVESTIGATE_BOMB)
	add_attack_logs(user, src, "has opened for detonation", ATKLOG_FEW)

	pizza_bomb_status = PIZZA_BOMB_PRIMED
	update_appearance(UPDATE_NAME|UPDATE_DESC|UPDATE_ICON)
	addtimer(CALLBACK(src, PROC_REF(go_boom)), timer)
	add_fingerprint(user) // Good luck getting this fingerprint before it explodes, though.
	return ITEM_INTERACT_COMPLETE

/obj/item/pizzabox/pizza_bomb/proc/go_boom()
	if(pizza_bomb_status == PIZZA_BOMB_DISARMED)
		visible_message(SPAN_DANGER("[bicon(src)] Sparks briefly jump out of the [correct_wire] wire on [src], but it's disarmed!"))
		return
	atom_say("Enjoy the pizza!")
	visible_message(SPAN_USERDANGER("[src] violently explodes!"))
	message_admins("A pizza bomb set by [key_name_admin(armer)] and opened by [key_name_admin(opener)] has detonated at [ADMIN_JMP(loc)].")
	log_game("Pizza bomb set by [key_name(armer)] and opened by [key_name(opener)]) detonated at ([loc.x],[loc.y],[loc.z]).")
	explosion(loc, 1, 2, 4, flame_range = 2, cause = "Pizza bomb") //Identical to a minibomb
	qdel(src)

/obj/item/pizzabox/pizza_bomb/cmag_act(mob/user)
	if(!HAS_TRAIT(src, TRAIT_CMAGGED))
		to_chat(user, SPAN_NOTICE("You smear the bananium ooze all over the pizza bomb's internals! You think you smell a bit of tomato sauce."))
		ADD_TRAIT(src, TRAIT_CMAGGED, CLOWN_EMAG)
		return TRUE
	return FALSE

/obj/item/pizzabox/pizza_bomb/item_interaction(mob/user, obj/item/used, list/modifiers)
	if(!open)
		return ITEM_INTERACT_COMPLETE

	if(pizza_bomb_status == PIZZA_BOMB_PRIMED)
		to_chat(user, SPAN_DANGER("Oh God, what wire do you cut?!"))
		var/chosen_wire = tgui_input_list(user, "OH GOD OH GOD", "WHAT WIRE?!", wires)
		if(!in_range(src, user) || issilicon(user) || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || user.restrained() || !chosen_wire)
			return ITEM_INTERACT_COMPLETE

		playsound(src, used.usesound, 50, TRUE, 1)
		user.visible_message(
			SPAN_WARNING("[user] cuts the [chosen_wire] wire!"),
			SPAN_DANGER("You cut the [chosen_wire] wire!"),
			SPAN_HEAR("You hear a wire snip!")
		)
		if(chosen_wire == correct_wire)
			audible_message(SPAN_WARNING("[bicon(src)] [src] suddenly stops beeping and seems lifeless."))
			to_chat(user, SPAN_NOTICE("You did it!"))

			pizza_bomb_status = PIZZA_BOMB_DISARMED
			update_appearance(UPDATE_NAME|UPDATE_DESC|UPDATE_ICON)
			add_fingerprint(user)
			return ITEM_INTERACT_COMPLETE

		to_chat(user, SPAN_USERDANGER("WRONG WIRE!"))
		go_boom()
		return ITEM_INTERACT_COMPLETE

	if(pizza_bomb_status == PIZZA_BOMB_DISARMED)
		if(!in_range(user, src))
			to_chat(user, SPAN_WARNING("You can't see the box well enough to cut the wires out!"))
			return ITEM_INTERACT_COMPLETE

		user.visible_message(SPAN_NOTICE("[user] starts removing the payload and wires from [src]."))
		if(!used.use_tool(src, user, 4 SECONDS, volume = 50))
			return ITEM_INTERACT_COMPLETE

		user.unequip(src)
		user.visible_message(SPAN_NOTICE("[user] removes the insides of [src]!"))
		var/obj/item/stack/cable_coil/C = new /obj/item/stack/cable_coil(src.loc)
		C.amount = 3
		C.add_fingerprint(user)
		var/obj/item/bombcore/miniature/minibomb = new(loc)
		minibomb.add_fingerprint(user)
		var/obj/item/pizzabox/plain_box = new(loc)
		transfer_fingerprints_to(plain_box)
		plain_box.add_fingerprint(user)
		qdel(src)
		return ITEM_INTERACT_COMPLETE

/obj/item/pizzabox/pizza_bomb/autoarm
	pizza_bomb_status = PIZZA_BOMB_TIMER_SET
	timer = 3 SECONDS

#undef PIZZA_BOMB_NOT_ARMED
#undef PIZZA_BOMB_TIMER_SET
#undef PIZZA_BOMB_PRIMED
#undef PIZZA_BOMB_DISARMED
