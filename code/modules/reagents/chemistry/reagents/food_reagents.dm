/////////////////////////Food Reagents////////////////////////////
// Part of the food code. Nutriment is used instead of the old "heal_amt" code. Also is where all the food
// 	condiments, additives, and such go.
/datum/reagent/consumable
	name = "Consumable"
	id = "consumable"
	harmless = TRUE
	taste_description = "generic food"
	taste_mult = 4
	var/nutriment_factor = 1 * REAGENTS_METABOLISM
	var/diet_flags = DIET_OMNI | DIET_HERB | DIET_CARN

/datum/reagent/consumable/on_mob_life(mob/living/M)
	if(ishuman(M) && !M.mind?.has_antag_datum(/datum/antagonist/vampire) && !HAS_TRAIT(M, TRAIT_I_WANT_BRAINS))
		var/mob/living/carbon/human/H = M
		if(H.can_eat(diet_flags)) // Make sure the species has it's dietflag set, otherwise it can't digest any nutrients.
			H.adjust_nutrition(nutriment_factor) // For hunger and fatness.
	return ..()

// MARK: Universal
/// Pure nutriment, universally digestable and thus slightly less effective
/datum/reagent/consumable/nutriment
	name = "Nutriment"
	id = "nutriment"
	description = "A questionable mixture of various pure nutrients commonly found in processed foods. Easilly digested by all species."
	nutriment_factor = 15 * REAGENTS_METABOLISM
	color = "#664330" // rgb: 102, 67, 48
	var/brute_heal = 1
	var/burn_heal = 0

/datum/reagent/consumable/nutriment/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(ishuman(M) && !M.mind?.has_antag_datum(/datum/antagonist/vampire) && !HAS_TRAIT(M, TRAIT_I_WANT_BRAINS))
		var/mob/living/carbon/human/H = M
		if(H.can_eat(diet_flags)) // Make sure the species has it's dietflag set, otherwise it can't digest any nutrients.
			if(prob(50))
				update_flags |= M.adjustBruteLoss(-brute_heal, FALSE)
				update_flags |= M.adjustFireLoss(-burn_heal, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/nutriment/on_new(list/supplied_data)
	// taste data can sometimes be ("salt" = 3, "chips" = 1)
	// and we want it to be in the form ("salt" = 0.75, "chips" = 0.25)
	// which is called "normalizing"
	if(!supplied_data)
		supplied_data = data
	// if data isn't an associative list, this has some WEIRD side effects
	// TODO probably check for assoc list?
	data = counterlist_normalise(supplied_data)

/datum/reagent/consumable/nutriment/on_merge(list/newdata, newvolume)
	if(!islist(newdata) || !length(newdata))
		return
	var/list/taste_amounts = list()
	var/list/other_taste_amounts = newdata.Copy()
	if(data)
		taste_amounts = data.Copy()
	counterlist_scale(taste_amounts, volume)
	counterlist_combine(taste_amounts, other_taste_amounts)
	counterlist_normalise(taste_amounts)
	data = taste_amounts

/datum/reagent/consumable/nutriment/vitamin
	name = "Vitamin"
	id = "vitamin"
	description = "All the best vitamins, minerals, and carbohydrates the body needs in pure form. Easilly digested by all species."
	burn_heal = 1

/datum/reagent/consumable/nutriment/vitamin/on_mob_life(mob/living/M)
	if(M.satiety < 600)
		M.satiety += 30
	return ..()

/datum/reagent/consumable/butter
	name = "butter"
	id = "butter"
	description = "A dairy product produced by seperating cream from milk and churning it, producing a semi-solid emulsion. It is used as a condiment, spread, and general cullinary ingrediant."
	color = "#fff98f" // rgb: 255, 249, 143
	nutriment_factor = 5 * REAGENTS_METABOLISM
	taste_description = "butter"
	yuck_description = "grime in your gears"

/datum/reagent/consumable/cheese
	name = "Cheese"
	id = "cheese"
	description = "Milk that has been curdled, drained, optionally scalded, and finally ripened with cheese molds. \
	There are endless varieties of cheese with a diverse range of flavors and textures, and it is a staple food on many worlds. Pour it out to make it solid."
	color = "#FFFF00"
	taste_description = "cheese"
	yuck_description = "grime in your gears"

/datum/reagent/consumable/cheese/on_mob_life(mob/living/M)
	if(prob(20))
		M.reagents.add_reagent("cholesterol", rand(1,2))
	return ..()

/datum/reagent/consumable/cheese/reaction_turf(turf/T, volume)
	if(volume >= 5 && !isspaceturf(T))
		new /obj/item/food/sliced/cheesewedge(T)

/datum/reagent/consumable/cheese_curds
	name = "Cheese Curds"
	id = "cheese_curds"
	description = "Milk that has been curdled by a cheese culture and then processed to remove the whey. \
	Curd is the first stage of producing cheese, but it can also be eaten as-is or used as a cullinary ingrediant."
	color = "#FFFF00"
	taste_description = "salty cheese"
	yuck_description = "clogs in your servos"

/datum/reagent/consumable/cream_cheese
	name = "cream cheese"
	id = "cream_cheese"
	description = "An unripened fresh cheese produced using milk and cream. Used as a spread, cullinary ingrediant, or sometimes eaten by itself."
	color = "#f7f7f5"
	nutriment_factor = 5 * REAGENTS_METABOLISM
	taste_description = "sour"
	yuck_description = "grime in your gears"

/datum/reagent/consumable/fake_cheese
	name = "Cheese substitute"
	id = "fake_cheese"
	description = "A cheese-like substance derived loosely from actual cheese."
	reagent_state = LIQUID
	color = "#B2B139"
	overdose_threshold = 50
	addiction_chance = 2
	addiction_chance_additional = 10
	addiction_threshold = 5
	minor_addiction = TRUE
	harmless = FALSE
	taste_description = "cheese?"
	yuck_description = "grime in your gears"

/datum/reagent/consumable/fake_cheese/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(8))
		to_chat(M, SPAN_WARNING("You feel something squirming in your stomach. Your thoughts turn to cheese and you begin to sweat."))
		update_flags |= M.adjustToxLoss(rand(1,2), FALSE)
	return list(0, update_flags)

/datum/reagent/consumable/weird_cheese
	name = "Weird cheese"
	id = "weird_cheese"
	description = "Hell, I don't even know if this IS cheese. Whatever it is, it ain't normal. If you want to, pour it out to make it solid."
	color = "#50FF00"
	addiction_chance = 1
	addiction_chance_additional = 10
	addiction_threshold = 5
	minor_addiction = TRUE
	taste_description = "cheeeeeese...?"
	yuck_description = "grime in your gears"

/datum/reagent/consumable/weird_cheese/on_mob_life(mob/living/M)
	if(prob(75))
		M.reagents.add_reagent("cholesterol", rand(1,3))
	return ..()

/datum/reagent/consumable/weird_cheese/reaction_turf(turf/T, volume)
	if(volume >= 5 && !isspaceturf(T))
		new /obj/item/food/weirdcheesewedge(T)

/datum/reagent/consumable/discount_sauce
	name = "Discount sauce"
	id = "discount_sauce"
	description = "Nice and tasty sauce mixed with multiple kinds of stuff! Very affordable!"
	reagent_state = LIQUID
	color = "#f4fffab3" // rgb: 255, 254, 244
	nutriment_factor = 5 * REAGENTS_METABOLISM
	taste_description = "sweet iron"
	yuck_description = "high class machine oil"

/datum/reagent/consumable/discount_sauce/on_mob_life(mob/living/M)
	if(prob(25))
		M.reagents.add_reagent("cholesterol", rand(1,3))
	if(prob(20))
		M.reagents.add_reagent("porktonium", 5)
	if(prob(30))
		M.reagents.add_reagent("omnizine", 5)
	return ..()

/datum/reagent/consumable/bbqsauce
	name = "BBQ Sauce"
	id = "bbqsauce"
	description = "A sweet, smoky, savory, sauce used as a condiment, marinade, or basting for many foods. \
	There are many formulations, but they usually include vinegar, ground tomatoes, mayonnaise, spices, and sugar or molasses."
	nutriment_factor = 5 * REAGENTS_METABOLISM
	reagent_state = LIQUID
	color = "#78280A" // rbg: 120, 40, 10
	taste_mult = 2.5
	taste_description = "smokey sweetness"
	yuck_description = "stickiness in your tubes"
	goal_department = "Kitchen"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/corn_syrup
	name = "Corn Syrup"
	id = "corn_syrup"
	description = "A sweet syrup derived from corn starch that has had its starches converted into maltose and other sugars."
	nutriment_factor = 5 * REAGENTS_METABOLISM
	reagent_state = LIQUID
	color = "#ada537"
	taste_description = "cheap sugar substitute"
	yuck_description = "stickiness in your tubes"

/datum/reagent/consumable/corn_syrup/on_mob_life(mob/living/M)
	M.reagents.add_reagent("sugar", 1.2)
	return ..()

/datum/reagent/consumable/vhfcs
	name = "Very-high-fructose corn syrup"
	id = "vhfcs"
	description = "An incredibly sweet syrup, created from corn syrup treated with enzymes to convert its sugars into fructose."
	nutriment_factor = 15 * REAGENTS_METABOLISM
	reagent_state = LIQUID
	color = "#484917"
	taste_description = "diabetes"
	yuck_description = "stickiness in your tubes"

/datum/reagent/consumable/vhfcs/on_mob_life(mob/living/M)
	M.reagents.add_reagent("sugar", 2.4)
	return ..()

/datum/reagent/consumable/gravy
	name = "Gravy"
	id = "gravy"
	description = "A savory sauce made from a simple meat-dripping roux and milk."
	reagent_state = LIQUID
	color = "#B4641B"
	taste_description = "gravy"
	yuck_description = "stickiness in your tubes"
	goal_department = "Kitchen"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/honey
	name = "Honey"
	id = "honey"
	description = "A sweet substance produced by bees through partial digestion. Bee barf."
	reagent_state = LIQUID
	color = "#d3a308"
	nutriment_factor = 15 * REAGENTS_METABOLISM
	taste_description = "sweetness"
	yuck_description = "stickiness in your tubes"

/datum/reagent/consumable/honey/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.reagents.add_reagent("sugar", 3)
	if(prob(20))
		update_flags |= M.adjustBruteLoss(-3, FALSE)
		update_flags |= M.adjustFireLoss(-1, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/mayonnaise
	name = "Mayonnaise"
	id = "mayonnaise"
	description = "A rich tangy sauce used as a condiment for many foods. It is a thick emulsion of oil, egg yolk, and vinegar."
	reagent_state = LIQUID
	color = "#DFDFDF" // rgb: 223, 223, 223
	taste_description = "mayonnaise"
	yuck_description = "stickiness in your tubes"
	goal_department = "Kitchen"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/sugar
	name = "Sugar"
	id = "sugar"
	description = "The organic compound commonly known as table sugar and sometimes called saccharose. This white, odorless, crystalline powder has a pleasing, sweet taste."
	color = "#FFFFFF" // rgb: 255, 255, 255
	nutriment_factor = 5 * REAGENTS_METABOLISM
	overdose_threshold = 200 // Hyperglycaemic shock
	taste_description = "sweetness"
	yuck_description = "sticky grit"
	taste_mult = 1.5
	allowed_overdose_process = TRUE

/datum/reagent/consumable/sugar/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustDrowsy(-10 SECONDS)
	if(current_cycle >= 90)
		M.AdjustJitter(4 SECONDS)
	if(prob(4))
		M.reagents.add_reagent("epinephrine", 1.2)
	return ..() | update_flags

/datum/reagent/consumable/sugar/overdose_start(mob/living/M)
	to_chat(M, SPAN_DANGER("You pass out from hyperglycemic shock!"))
	M.emote("faint")
	..()

/datum/reagent/consumable/sugar/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	M.Paralyse(6 SECONDS * severity)
	M.Weaken(8 SECONDS * severity)
	if(prob(8))
		update_flags |= M.adjustToxLoss(severity, FALSE)
	return list(0, update_flags)

/datum/reagent/consumable/sprinkles
	name = "Sprinkles"
	id = "sprinkles"
	description = "Multi-colored little bits of sugar, commonly found on donuts. Loved by cops."
	color = "#FF00FF" // rgb: 255, 0, 255
	taste_description = "crunchy sweetness"
	yuck_description = "sticky grit in your tubes"

/datum/reagent/consumable/sprinkles/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(ishuman(M) && (M.job in list("Security Officer", "Detective", "Warden", "Head of Security", "Internal Affairs Agent", "Magistrate")))
		update_flags |= M.adjustBruteLoss(-1, FALSE)
		update_flags |= M.adjustFireLoss(-1, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/yogurt
	name = "yogurt"
	id = "yogurt"
	description = "Some yogurt, produced by bacterial fermentation of milk. Yum."
	reagent_state = LIQUID
	color = "#FFFFFF"
	taste_description = "yogurt"
	yuck_description = "grime in your gears"

/// MARK: Carnivore 
/// Meat-based protein, digestable by carnivores and omnivores. Of highly reduced value to herbivores.
/datum/reagent/consumable/nutriment/protein
	name = "Protein"
	id = "protein"
	description = "Various essential proteins and fats commonly found in animal flesh and blood. The preferred nutritional source for carnivorous species."
	diet_flags = DIET_CARN | DIET_OMNI

/datum/reagent/consumable/nutriment/protein/on_mob_life(mob/living/M)
	if(ishuman(M) && !M.mind?.has_antag_datum(/datum/antagonist/vampire) && !HAS_TRAIT(M, TRAIT_I_WANT_BRAINS))
		var/mob/living/carbon/human/H = M
		if(H.can_eat(diet_flags))
			if(prob(50) && !H.can_eat(DIET_OMNI))
				H.reagents.add_reagent("vitamin", 1) // Pure carnivores are better at digesting this.
		else if(prob(10))
			H.reagents.add_reagent("nutriment", 1) // Consolation nutrition for herbivores.
	return ..()

/datum/reagent/consumable/nutriment/protein/chicken_soup
	name = "Chicken soup"
	id = "chicken_soup"
	description = "An old household remedy for mild illnesses."
	reagent_state = LIQUID
	color = "#B4B400"
	metabolization_rate = 0.2
	nutriment_factor = 2.5 * REAGENTS_METABOLISM
	taste_description = "broth"
	yuck_description = "grime in your gears"
	diet_flags = DIET_CARN | DIET_OMNI

/datum/reagent/consumable/nutriment/protein/egg
	name = "Egg"
	id = "egg"
	description = "A runny and viscous mixture of egg white and egg yolk."
	reagent_state = LIQUID
	color = "#F0C814"
	taste_description = "eggs"
	yuck_description = "grime in your gears"
	diet_flags = DIET_CARN | DIET_OMNI

/datum/reagent/consumable/egg/on_mob_life(mob/living/M)
	if(prob(15))
		M.reagents.add_reagent("cholesterol", rand(1,2))
	return ..()

/datum/reagent/consumable/nutriment/protein/meatslurry
	name = "Meat Slurry"
	id = "meatslurry"
	description = "A paste comprised of highly-processed organic material. Uncomfortably similar to deviled ham spread."
	color = "#EBD7D7"
	nutriment_factor = 15 * REAGENTS_METABOLISM
	taste_description = "meat?"
	yuck_description = "grime in your gears"
	diet_flags = DIET_CARN | DIET_OMNI

/datum/reagent/consumable/meatslurry/on_mob_life(mob/living/M)
	if(prob(20))
		M.reagents.add_reagent("cholesterol", rand(1,3))
	return ..()

/datum/reagent/consumable/meatslurry/reaction_turf(turf/T, volume)
	if(prob(10) && volume >= 5 && !isspaceturf(T))
		new /obj/effect/decal/cleanable/blood/gibs/cleangibs(T)
		playsound(T, 'sound/effects/splat.ogg', 50, TRUE, -3)

/datum/reagent/consumable/porktonium
	name = "Porktonium"
	id = "porktonium"
	description = "A highly-radioactive pork byproduct first discovered in hotdogs."
	color = "#AB5D5D"
	metabolization_rate = 0.2
	overdose_threshold = 133
	harmless = FALSE
	taste_description = "bacon"
	yuck_description = "grit in your tubes"
	diet_flags = DIET_CARN | DIET_OMNI

/datum/reagent/consumable/porktonium/overdose_process(mob/living/M, severity)
	M.reagents.add_reagent("cholesterol", rand(1,3))
	if(prob(8))
		M.reagents.add_reagent("radium", 15)
		M.reagents.add_reagent("cyanide", 10)
	return list(0, STATUS_UPDATE_NONE)

/// MARK: Herbivore
/// Plant-based biomatter, digestable by herbivores and omnivores. Of highly reduced value to carnivores.
/datum/reagent/consumable/nutriment/plantmatter
	name = "Plant matter"
	id = "plantmatter"
	description = "Vitamin-rich fibers and natural sugars commonly found in fresh produce. The preferred nutritional source for herbivorous species."
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/nutriment/plantmatter/on_mob_life(mob/living/M)
	if(ishuman(M) && !M.mind?.has_antag_datum(/datum/antagonist/vampire) && !HAS_TRAIT(M, TRAIT_I_WANT_BRAINS))
		var/mob/living/carbon/human/H = M
		if(H.can_eat(diet_flags))
			if(prob(50) && !H.can_eat(DIET_OMNI))
				H.reagents.add_reagent("vitamin", 1) // Pure herbivores are better at digesting this.
		else if(prob(10))
			H.reagents.add_reagent("nutriment", 1) // Consolation nutrition for carnivores.
	return ..()

/datum/reagent/consumable/nutriment/plantmatter/beans
	name = "Beans"
	id = "beans"
	description = "A dish made of mashed beans cooked with lard."
	color = "#684435"
	taste_description = "burritos"
	yuck_description = "clogs in your servos"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/blackpepper
	name = "Black Pepper"
	id = "blackpepper"
	description = "A powder ground from peppercorns. *AAAACHOOO*"
	taste_description = "pepper"
	yuck_description = "grit in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/nutriment/plantmatter/bread
	name = "Bread"
	id = "bread"
	description = "A staple food across many worlds, produced by baking a mixture of water and flour. It is often leavened using yeast or baking soda. Pour it out to make it solid."
	color = "#9C5013"
	taste_description = "bread"
	yuck_description = "grit in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI


/datum/reagent/consumable/bread/reaction_turf(turf/T, volume)
	if(volume >= 5 && !isspaceturf(T))
		new /obj/item/food/sliced/bread(T)

/datum/reagent/consumable/capsaicin
	name = "Capsaicin Oil"
	id = "capsaicin"
	description = "A toxin produced by chilli pepeprs to deter attempts to eat them by producing an irritating burning sensation on any organic tissue it touches. \
	Humans (and later, other species) decided that this toxin was so delicious that they not only incorporated it into a staggering variety of cullinary dishes, \
	but also began breeding ever more potent chillis so that they could experiance increasingly more potent versions of said dishes, \
	which make the original chillis produced by nature seem dull and bland by comparison."
	reagent_state = LIQUID
	color = "#B31008" // rgb: 179, 16, 8
	addiction_chance = 1
	addiction_chance_additional = 10
	addiction_threshold = 2
	minor_addiction = TRUE
	taste_description = SPAN_WARNING("HOTNESS")
	yuck_description = "cosmetic component damage"
	taste_mult = 1.5
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/capsaicin/on_mob_life(mob/living/M)
	switch(current_cycle)
		if(1 to 15)
			M.bodytemperature += 5 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(holder.has_reagent("frostoil"))
				holder.remove_reagent("frostoil", 5)
			if(isslime(M))
				M.bodytemperature += rand(5,20)
		if(15 to 25)
			M.bodytemperature += 10 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(isslime(M))
				M.bodytemperature += rand(10,20)
		if(25 to 35)
			M.bodytemperature += 15 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(isslime(M))
				M.bodytemperature += rand(15,20)
		if(35 to INFINITY)
			M.bodytemperature += 20 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(isslime(M))
				M.bodytemperature += rand(20,25)
	return ..()

/datum/reagent/consumable/condensedcapsaicin
	name = "Condensed Capsaicin"
	id = "condensedcapsaicin"
	description = "Capsaicin oil that has been distilled and purified far in excess of what even the most ambitious chilli growers have ever achieved. \
	It too unpalatable for most living beings to seriously use as a condiment. Instead, it finds use as a chemical weapon: pepper spray."
	reagent_state = LIQUID
	color = "#B31008" // rgb: 179, 16, 8
	taste_description = SPAN_USERDANGER("PURE FIRE")
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/condensedcapsaicin/on_mob_life(mob/living/M)
	if(holder.has_reagent("frostoil"))
		holder.remove_reagent("frostoil", 10)
	if(prob(5))
		M.visible_message(SPAN_WARNING("[M] [pick("dry heaves!","coughs!","splutters!")]"))
	return ..()

/datum/reagent/consumable/condensedcapsaicin/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(method == REAGENT_TOUCH)
		if(ishuman(M))
			var/mob/living/carbon/human/victim = M
			var/mouth_covered = victim.is_mouth_covered()
			var/eyes_covered = victim.is_eyes_covered()

			if(!mouth_covered && !(victim.flags & GODMODE))
				victim.apply_status_effect(STATUS_EFFECT_PEPPERSPRAYED)
			if(!eyes_covered)
				to_chat(victim, SPAN_DANGER("Your eyes burns!"))
				victim.Stun(0.5 SECONDS)
				victim.EyeBlurry(20 SECONDS)
				victim.EyeBlind(8 SECONDS)

/datum/reagent/consumable/cherryjelly
	name = "Cherry Jelly"
	id = "cherryjelly"
	description = "Totally the best. Only to be spread on foods with excellent lateral symmetry."
	reagent_state = LIQUID
	color = "#801E28" // rgb: 128, 30, 40
	taste_description = "cherry jelly"
	yuck_description = "stickiness in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/bluecherryjelly
	name = "Blue Cherry Jelly"
	id = "bluecherryjelly"
	description = "Blue and tastier kind of cherry jelly."
	reagent_state = LIQUID
	color = "#00F0FF"
	taste_description = "the blues"
	yuck_description = "stickiness in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/chocolate
	name = "Chocolate"
	id = "chocolate"
	description = "Chocolate is a delightful product derived from the seeds of the theobroma cacao tree."
	nutriment_factor = 5 * REAGENTS_METABOLISM		// Same as pure cocoa powder, because it makes no sense that chocolate won't fill you up and make you fat.
	color = "#2E2418"
	drink_icon = "chocolateglass"
	drink_name = "Glass of chocolate"
	drink_desc = "Tasty!"
	taste_description = "chocolate"
	yuck_description = "stickiness in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/chocolate/on_mob_life(mob/living/M)
	M.reagents.add_reagent("sugar", 0.8)
	return ..()

/datum/reagent/consumable/chocolate/reaction_turf(turf/T, volume)
	if(volume >= 5 && !isspaceturf(T))
		new /obj/item/food/choc_pile(T)

/datum/reagent/consumable/cocoa
	name = "Cocoa Powder"
	id = "cocoa"
	description = "A fatty, bitter paste made from cocoa beans."
	nutriment_factor = 5 * REAGENTS_METABOLISM
	color = "#5F3A13"
	taste_description = "bitter cocoa"
	yuck_description = "powder coating"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/cornoil
	name = "Corn Oil"
	id = "cornoil"
	description = "An oil derived from various types of corn."
	reagent_state = LIQUID
	nutriment_factor = 20 * REAGENTS_METABOLISM
	color = "#302000" // rgb: 48, 32, 0
	taste_description = "oil"
	yuck_description = "lubricant"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/corn_starch
	name = "Corn Starch"
	id = "corn_starch"
	description = "The powdered starch of maize, derived from the kernel's endosperm. Used as a thickener for gravies and puddings."
	color = "#ffeb91"
	taste_description = "flour"
	yuck_description = "powder coating"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/onion
	name = "Concentrated Onion Juice"
	id = "onionjuice"
	description = "A strong tasting substance that can induce partial blindness."
	reagent_state = LIQUID
	color = "#c0c9a0"
	taste_description = "pungency"
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/onion/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume)
	if(method == REAGENT_TOUCH)
		if(!M.is_mouth_covered() && !M.is_eyes_covered())
			if(!M.get_organ_slot("eyes"))	// Can't blind somebody with no eyes.
				to_chat(M, SPAN_WARNING("Your eye sockets feel wet."))
			else
				if(!M.AmountEyeBlurry())
					to_chat(M, SPAN_WARNING("Tears well up in your eyes!"))
				M.EyeBlind(4 SECONDS)
				M.EyeBlurry(10 SECONDS)
	..()

/datum/reagent/consumable/flour
	name = "Flour"
	id = "flour"
	description = "This is what you rub all over yourself to pretend to be a ghost."
	color = "#FFFFFF" // rgb: 0, 0, 0
	taste_description = "flour"
	yuck_description = "powder coating"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/flour/reaction_turf(turf/T, volume)
	if(!isspaceturf(T))
		new /obj/effect/decal/cleanable/flour(T)

/datum/reagent/consumable/nutriment/plantmatter/fungus
	name = "Space fungus"
	id = "fungus"
	description = "Scrapings of some unknown fungus found growing on the station walls."
	color = "#C87D28"
	taste_description = "mold"
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB // Mmm, yummy fungus...

/datum/reagent/consumable/nutriment/plantmatter/fungus/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(!ishuman(M))
		return

	var/mob/living/carbon/human/H = M
	if(H.can_eat(diet_flags)) // Fuck you, omnivores! This is a herbivore-only food!
		return
	
	if(isvox(H)) // Unless you're a shitbird. They absolutely eat fungus from the walls.
		return

	if(method == REAGENT_INGEST)
		var/ranchance = rand(1,10)
		if(ranchance == 1)
			to_chat(M, SPAN_WARNING("You feel very sick."))
			M.reagents.add_reagent("toxin", rand(1,5))
		else if(ranchance <= 5)
			to_chat(M, SPAN_WARNING("That tasted absolutely FOUL."))
			M.ForceContractDisease(new /datum/disease/food_poisoning(0))
		else
			to_chat(M, SPAN_WARNING("Yuck!"))

// So vox can digest this despite not being a pure herbavore.
/datum/reagent/consumable/nutriment/plantmatter/fungus/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(!isvox(M))
		return ..() | update_flags

	var/mob/living/carbon/human/H = M
	H.adjust_nutrition(nutriment_factor)
	if(prob(50))
		update_flags |= H.adjustBruteLoss(-brute_heal, FALSE)
		update_flags |= H.adjustFireLoss(-burn_heal, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/frostoil
	name = "Frost Oil"
	id = "frostoil"
	description = "A special oil that noticeably chills the body. Extracted from chilly peppers."
	reagent_state = LIQUID
	color = "#8BA6E9" // rgb: 139, 166, 233
	taste_description = "<span><font color='lightblue'>cold</font></span>"
	yuck_description = "cosmetic component damage"
	process_flags = ORGANIC | SYNTHETIC
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/frostoil/on_mob_life(mob/living/M)
	switch(current_cycle)
		if(1 to 15)
			M.bodytemperature -= 10 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(holder.has_reagent("capsaicin"))
				holder.remove_reagent("capsaicin", 5)
			if(isslime(M))
				M.bodytemperature -= rand(5,20)
		if(15 to 25)
			M.bodytemperature -= 15 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(isslime(M))
				M.bodytemperature -= rand(10,20)
		if(25 to 35)
			M.bodytemperature -= 20 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(prob(1))
				M.emote("shiver")
			if(isslime(M))
				M.bodytemperature -= rand(15,20)
		if(35 to INFINITY)
			M.bodytemperature -= 20 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(prob(1))
				M.emote("shiver")
			if(isslime(M))
				M.bodytemperature -= rand(20,25)
	return ..()

/datum/reagent/consumable/frostoil/reaction_turf(turf/T, volume)
	if(volume >= 5)
		for(var/mob/living/simple_animal/slime/M in T)
			M.adjustToxLoss(rand(15, 30))

/datum/reagent/consumable/nutriment/plantmatter/garlic
	name = "Garlic Juice"
	id = "garlic"
	description = "Crushed garlic. Chefs love it, but it can make you smell bad."
	reagent_state = LIQUID
	color = "#FEFEFE"
	taste_description = "garlic"
	metabolization_rate = 0.15 * REAGENTS_METABOLISM
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/garlic/on_mob_life(mob/living/carbon/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(H.job == "Chef" && prob(20)) // Stays in the system much longer than sprinkles/banana juice, so heals slower to partially compensate.
			update_flags |= H.adjustBruteLoss(-1, FALSE)
			update_flags |= H.adjustFireLoss(-1, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/nutriment/plantmatter/guacamole
	name = "guacamole"
	id = "guacamole"
	description = "greenish pasta with a good fruit flavor"
	color = "#32CD32"
	nutriment_factor = 5 * REAGENTS_METABOLISM
	taste_description = "avocado"
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/ketchup
	name = "Ketchup"
	id = "ketchup"
	description = "A sweet and sour sauce used as a condiment for many foods. It is primarally made of ground tomatoes with added flavoring from sugar, vinegar, and various seasonings and spices."
	reagent_state = LIQUID
	nutriment_factor = 5 * REAGENTS_METABOLISM
	color = "#731008" // rgb: 115, 16, 8
	taste_description = "ketchup"
	yuck_description = "stickiness in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/nutriment/plantmatter/mashedpotatoes
	name = "Mashed potatoes"
	id = "mashedpotatoes"
	description = "A starchy food paste made from boiled potatoes."
	color = "#D6D9C1"
	taste_description = "potatoes"
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/nutriment/plantmatter/mint
	name = "Mint"
	id = "mint"
	description = "A light green liquid extracted from mint leaves."
	color = "#A7EE9F"
	taste_description = "mint"
	yuck_description = "cool grit in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/nutriment/plantmatter/mugwort
	name = "Mugwort"
	id = "mugwort"
	description = "A rather bitter herb once thought to hold magical protective properties."
	reagent_state = LIQUID
	color = "#21170E"
	process_flags = ORGANIC | SYNTHETIC
	taste_description = "tea"
	yuck_description = "grit in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/mugwort/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(ishuman(M) && (M.mind?.special_role == SPECIAL_ROLE_WIZARD || M.mind?.special_role == SPECIAL_ROLE_WIZARD_ADEPT))
		update_flags |= M.adjustToxLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustOxyLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustBruteLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		for(var/datum/reagent/R in M.reagents.reagent_list)
			if(!R.harmless)
				M.reagents.remove_reagent(R.id, 5) // Purge those meme chems!
	return ..() | update_flags

/datum/reagent/consumable/nutriment/plantmatter/olivepaste
	name = "Olive Paste"
	id = "olivepaste"
	description = "A mushy pile of freshly ground olives."
	color = "#adcf77" //rgb: 173, 207, 119
	taste_description = "mushy olives"
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/oliveoil
	name = "Olive Oil"
	id = "oliveoil"
	description = "A high quality oil derived from olives. Suitable for dishes or mixtures requiring oil."
	reagent_state = LIQUID
	nutriment_factor = 10 * REAGENTS_METABOLISM
	color = "#DBCF5C" //rgb: 219, 207, 92
	taste_description = "olive oil"
	yuck_description = "lubricant"
	goal_department = "Kitchen"
	goal_difficulty = REAGENT_GOAL_NORMAL
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/cornoil/reaction_turf(turf/simulated/T, volume)
	if(!istype(T))
		return
	if(volume >= 3)
		T.MakeSlippery()
	T.quench(1000, 2)

/datum/reagent/consumable/nutriment/plantmatter/peanutbutter
	name = "Peanut Butter"
	id = "peanutbutter"
	description = "A rich, creamy spread made by grinding peanuts."
	color = "#D9A066" // rgb: 217, 160, 102
	taste_description = "peanuts"
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/dry_ramen
	name = "Dry Ramen"
	id = "dry_ramen"
	description = "Space age food, since August 25, 1958. Contains dried noodles, vegetables, and chemicals that boil in contact with water."
	color = "#302000" // rgb: 48, 32, 0
	taste_description = "dry ramen coated with what might just be your tears"
	yuck_description = "jams in your servos"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/hot_ramen
	name = "Hot Ramen"
	id = "hot_ramen"
	description = "The noodles are boiled, the flavors are artificial, just like being back in school."
	reagent_state = LIQUID
	nutriment_factor = 5 * REAGENTS_METABOLISM
	color = "#302000" // rgb: 48, 32, 0
	taste_description = "cheap ramen and memories"
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/hot_ramen/on_mob_life(mob/living/M)
	if(M.bodytemperature < 310)//310 is the normal bodytemp. 310.055
		M.bodytemperature = min(310, M.bodytemperature + (10 * TEMPERATURE_DAMAGE_COEFFICIENT))
	return ..()

/datum/reagent/consumable/hell_ramen
	name = "Hell Ramen"
	id = "hell_ramen"
	description = "The noodles are boiled, the flavors are artificial, just like being back in school...IN HELL"
	reagent_state = LIQUID
	nutriment_factor = 5 * REAGENTS_METABOLISM
	color = "#302000" // rgb: 48, 32, 0
	taste_description = "SPICY ramen"
	yuck_description = "acidic grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/hell_ramen/on_mob_life(mob/living/M)
	M.bodytemperature += 10 * TEMPERATURE_DAMAGE_COEFFICIENT
	return ..()

/datum/reagent/consumable/nutriment/plantmatter/rice
	name = "Rice"
	id = "rice"
	description = "A cereal grain used as a staple food acros many worlds. Many different varieties exist for different cullinary uses."
	nutriment_factor = 3 * REAGENTS_METABOLISM
	color = "#FFFFFF" // rgb: 0, 0, 0
	taste_description = "rice"
	yuck_description = "stickiness in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/soysauce
	name = "Soysauce"
	id = "soysauce"
	description = "A salty, umami sauce used as a condiment for many foods. It is made from a mixture of soybean paste, roasted grain, brine, fermented using kōji mold."
	reagent_state = LIQUID
	nutriment_factor = 2 * REAGENTS_METABOLISM
	color = "#792300" // rgb: 121, 35, 0
	taste_description = "soy"
	yuck_description = "subtle grit"
	goal_department = "Kitchen"
	goal_difficulty = REAGENT_GOAL_NORMAL
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/soybeanoil
	name = "Space-soybean oil"
	id = "soybeanoil"
	description = "An oil derived from extra-terrestrial soybeans."
	reagent_state = LIQUID
	color = "#B1B0B0"
	taste_description = "oil"
	yuck_description = "lubricant"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/soybeanoil/on_mob_life(mob/living/M)
	if(prob(20))
		M.reagents.add_reagent("cholesterol", rand(1,3))
	if(prob(8))
		M.reagents.add_reagent("porktonium", 5)
	return ..()

/datum/reagent/consumable/hydrogenated_soybeanoil
	name = "Partially hydrogenated space-soybean oil"
	id = "hydrogenated_soybeanoil"
	description = "An oil derived from extra-terrestrial soybeans, with additional hydrogen atoms added to convert it into a saturated form."
	reagent_state = LIQUID
	color = "#B1B0B0"
	metabolization_rate = 0.2
	overdose_threshold = 75
	harmless = FALSE
	taste_description = "oil"
	allowed_overdose_process = TRUE
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/hydrogenated_soybeanoil/on_mob_life(mob/living/M)
	if(prob(30))
		M.reagents.add_reagent("cholesterol", rand(1,3))
	if(prob(10))
		M.reagents.add_reagent("porktonium", 5)
	if(volume >= 75)
		metabolization_rate = 0.4
	else
		metabolization_rate = 0.2
	return ..()

/datum/reagent/consumable/hydrogenated_soybeanoil/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(33))
		to_chat(M, SPAN_WARNING("You feel horribly weak."))
	if(prob(10))
		to_chat(M, SPAN_WARNING("You cannot breathe!"))
		update_flags |= M.adjustOxyLoss(5, FALSE)
	if(prob(5))
		to_chat(M, SPAN_WARNING("You feel a sharp pain in your chest!"))
		update_flags |= M.adjustOxyLoss(25, FALSE)
		M.Stun(10 SECONDS)
		M.Paralyse(20 SECONDS)
	return list(0, update_flags)

/datum/reagent/consumable/tapioca_powder
	name = "Tapioca Powder"
	id = "tapioca"
	description = "A starchy powder made by grinding up cassava. Would be good mixed with water."
	color = "#DFDFDF" // rgb: 223, 223, 223
	taste_description = "starchy powder"
	yuck_description = "powder coating"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/drytapioca_pearls
	name = "Dry Tapioca Pearls"
	id = "drytapioca"
	description = "Small, hard balls of dried tapioca powder."
	color = "#DFDFDF" // rgb: 223, 223, 223
	taste_description = "dry starchy pearls"
	yuck_description = "grit in your tubes"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/nutriment/plantmatter/vanilla
	name = "Vanilla"
	id = "vanilla"
	description = "A fatty, bitter paste made from vanilla pods."
	nutriment_factor = 5 * REAGENTS_METABOLISM
	color = "#FEFEFE"
	taste_description = "bitter vanilla"
	yuck_description = "grime in your gears"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/nutriment/plantmatter/wasabi
	name = "Wasabi"
	id = "wasabi"
	description = "A pungent green paste often served with sushi. Consuming too much causes an uncomfortable burning sensation in the nostrils."
	color = "#80942F"
	taste_description = "pungency"
	yuck_description = "cosmetic component damage"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/wasabi/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(method == REAGENT_INGEST)
		if(volume <= 1)
			to_chat(M, SPAN_NOTICE("Your nostrils tingle briefly."))
		else
			to_chat(M, SPAN_WARNING("Your nostrils burn uncomfortably!"))
			M.adjustFireLoss(1)

// MARK: Non-nutritional
/datum/reagent/questionmark
	name = "????" // Food poisoning!
	id = "????"
	description = "A gross and unidentifiable substance."
	reagent_state = LIQUID
	color = "#63DE63"
	taste_description = "burned food"
	yuck_description = "cosmetic component damage"

/datum/reagent/questionmark/reaction_mob(mob/living/carbon/human/H, method = REAGENT_TOUCH, volume)
	if(istype(H) && method == REAGENT_INGEST)
		if(H.dna.species.taste_sensitivity < TASTE_SENSITIVITY_NO_TASTE) // If you can taste it, then you know how awful it is.
			to_chat(H, SPAN_DANGER("Ugh! Eating that was a terrible idea!"))
			if(!H.HasDisease(/datum/disease/food_poisoning))
				H.fakevomit(no_text = TRUE)
		if(HAS_TRAIT(H, TRAIT_NOHUNGER)) // If you don't eat, then you can't get food poisoning.
			return
		H.ForceContractDisease(new /datum/disease/food_poisoning(0))

/datum/reagent/consumable/potass_chloride
	name = "Potassium Salt"
	id = "potass_chloride"
	description = "Potassium chloride, for folks who need to watch their sodium intake."
	nutriment_factor = 0
	color = "#B1B0B0"
	harmless = FALSE
	overdose_threshold = 100
	taste_mult = 2
	taste_description = "salt"
	yuck_description = "grit in your tubes"

/datum/reagent/consumable/potass_chloride/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(50))
		update_flags |= M.adjustBrainLoss(1, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/sodiumchloride
	name = "Salt"
	id = "sodiumchloride"
	description = "Sodium chloride, common table salt."
	nutriment_factor = 0
	color = "#B1B0B0"
	harmless = FALSE
	overdose_threshold = 100
	taste_mult = 2
	taste_description = "salt"
	yuck_description = "grit in your tubes"

/datum/reagent/consumable/sodiumchloride/overdose_process(mob/living/M, severity)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(70))
		update_flags |= M.adjustBrainLoss(1, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/enzyme
	name = "Universal Enzyme"
	id = "enzyme"
	description = "A special catalyst that makes certain culinary chemical reactions happen instantly instead of taking hours or days."
	nutriment_factor = 0
	reagent_state = LIQUID
	color = "#282314" // rgb: 54, 94, 48
	taste_description = "sweetness"
	yuck_description = "cosmetic component damage"
	goal_department = "Kitchen"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/msg
	name = "Monosodium glutamate"
	id = "msg"
	description = "Monosodium Glutamate is a sodium salt known chiefly for its use as a controversial flavor enhancer."
	color = "#F5F5F5"
	metabolization_rate = 0.2
	taste_description = "excellent cuisine"
	yuck_description = "grit in your tubes"
	taste_mult = 4

/datum/reagent/msg/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(5))
		if(prob(10))
			update_flags |= M.adjustToxLoss(rand(2,4), FALSE)
		if(prob(7))
			to_chat(M, SPAN_WARNING("A horrible migraine overpowers you."))
			M.Stun(rand(4 SECONDS, 10 SECONDS))
	return ..() | update_flags

/datum/reagent/cholesterol
	name = "Cholesterol"
	id = "cholesterol"
	description = "Pure cholesterol. Probably not very good for you."
	color = "#FFFAC8"
	taste_description = "heart attack"
	yuck_description = "grime in your gears"

/datum/reagent/cholesterol/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(volume >= 25 && prob(volume * 0.15))
		to_chat(M, SPAN_WARNING("Your chest feels [pick("weird","uncomfortable","nasty","gross","odd","unusual","warm")]!"))
		update_flags |= M.adjustToxLoss(rand(1, 2), FALSE)
	else if(volume >= 45 && prob(volume * 0.08))
		to_chat(M, SPAN_WARNING("Your chest [pick("hurts","stings","aches","burns")]!"))
		update_flags |= M.adjustToxLoss(rand(2, 4), FALSE)
		M.Stun(2 SECONDS)
	else if(volume >= 150 && prob(volume * 0.01))
		to_chat(M, SPAN_WARNING("Your chest is burning with pain!"))
		M.Weaken(2 SECONDS)
		M.ForceContractDisease(new /datum/disease/critical/heart_failure(0))
	return ..() | update_flags

/datum/reagent/ectoplasm
	name = "Ectoplasm"
	id = "ectoplasm"
	description = "A bizarre gelatinous substance supposedly derived from ghosts."
	reagent_state = LIQUID
	color = "#8EAE7B"
	process_flags = ORGANIC | SYNTHETIC // Because apparently ghosts in the shell.
	taste_description = "spooks"
	yuck_description = "stickiness in your tubes"

/datum/reagent/ectoplasm/on_mob_life(mob/living/M)
	var/spooky_message = pick("You notice something moving out of the corner of your eye, but nothing is there...", "Your eyes twitch, you feel like something you can't see is here...", "You've got the heebie-jeebies.", "You feel uneasy.", "You shudder as if cold...", "You feel something gliding across your back...")
	if(prob(8))
		to_chat(M, SPAN_WARNING("[spooky_message]"))
	return ..()

/datum/reagent/ectoplasm/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(method == REAGENT_INGEST)
		M.reagents.add_reagent("sodiumchloride", rand(10, 20))	// The salt!
		var/spooky_eat = pick("A wave of seething anger briefly passes over you!", "This is all bullshit!", "You internally seethe and mald.", "You briefly see a dense halo of spirits taunting you!")
		to_chat(M, SPAN_WARNING("[spooky_eat]"))

/datum/reagent/ectoplasm/reaction_turf(turf/T, volume)
	if(volume >= 10 && !isspaceturf(T))
		new /obj/item/food/ectoplasm(T)

/datum/reagent/soap
	name = "Soap"
	id = "soapreagent"
	description = "Soap, fit to clean the mouth of a sailor."
	color = "#FFFFFF"
	taste_description = "soap"
	yuck_description = "grime in your gears"
	process_flags = ORGANIC | SYNTHETIC

/datum/reagent/soap/on_mob_add(mob/living/L)
	ADD_TRAIT(L, TRAIT_SOAPY_MOUTH, id)

/datum/reagent/soap/on_mob_life(mob/living/M)
	if(isdrask(M))
		M.reagents.add_reagent("vitamin", 1) // Mmm, yummy soap.
	return ..()

/datum/reagent/soap/on_mob_delete(mob/living/L)
	REMOVE_TRAIT(L, TRAIT_SOAPY_MOUTH, id)

		///Vomit///

/datum/reagent/vomit
	name = "Vomit"
	id = "vomit"
	description = "Looks like someone lost their lunch. And then collected it. Yuck."
	reagent_state = LIQUID
	color = "#FFFF00"
	taste_description = "puke"
	yuck_description = "acidic grime in your gears"

/datum/reagent/vomit/reaction_turf(turf/T, volume)
	if(volume >= 5 && !isspaceturf(T))
		T.add_vomit_floor()

/datum/reagent/greenvomit
	name = "Green vomit"
	id = "green_vomit"
	description = "Whoa, that can't be natural. That's horrible."
	reagent_state = LIQUID
	color = "#78FF74"
	taste_description = "puke"
	yuck_description = "acidic grime in your gears"

/datum/reagent/greenvomit/reaction_turf(turf/T, volume)
	if(volume >= 5 && !isspaceturf(T))
		T.add_vomit_floor(FALSE, TRUE)

/datum/reagent/consumable/vinegar
	name = "Vinegar"
	id = "vinegar"
	nutriment_factor = 0
	description = "Useful for pickling, or putting on chips."
	taste_description = "vinegar"
	reagent_state = LIQUID
	color = "#ffffff"
	goal_department = "Kitchen"
	yuck_description = "cosmetic component damage"
	goal_difficulty = REAGENT_GOAL_NORMAL

// MARK: Lavaland
/datum/reagent/consumable/entpoly
	name = "Entropic Polypnium"
	id = "entpoly"
	description = "An ichor, derived from a certain mushroom, makes for a bad time."
	reagent_state = LIQUID
	color = "#1d043d"
	taste_description = "bitter mushroom"
	yuck_description = "acute stack failure"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/entpoly/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(current_cycle >= 10)
		M.Paralyse(4 SECONDS)
	if(prob(20))
		M.LoseBreath(8 SECONDS)
		update_flags |= M.adjustBrainLoss(2 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustToxLoss(3 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustStaminaLoss(10 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.EyeBlurry(10 SECONDS)
	return ..() | update_flags

/datum/reagent/consumable/tinlux
	name = "Tinea Luxor"
	id = "tinlux"
	description = "A stimulating ichor which causes luminescent fungi to grow on the skin."
	reagent_state = LIQUID
	color = "#b5a213"
	var/light_activated = FALSE
	taste_description = "tingling mushroom"
	yuck_description = "acidic prickles"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/tinlux/on_mob_life(mob/living/M)
	if(!light_activated)
		M.set_light(2)
		light_activated = TRUE
	return ..()

/datum/reagent/consumable/tinlux/on_mob_delete(mob/living/M)
	M.set_light(0)

/datum/reagent/consumable/vitfro
	name = "Vitrium Froth"
	id = "vitfro"
	description = "A bubbly paste that heals wounds of the skin."
	color = "#d3a308"
	nutriment_factor = 3 * REAGENTS_METABOLISM
	taste_description = "fruity mushroom"
	yuck_description = "sticky film on your surface"
	diet_flags = DIET_HERB | DIET_OMNI

/datum/reagent/consumable/vitfro/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(prob(80))
		update_flags |= M.adjustBruteLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		update_flags |= M.adjustFireLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags
