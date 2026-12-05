/datum/admin_smite
    /// Text shown to the admin in the smite picker.
    var/display_name
    /// Whether this smite is only available for human targets.
    var/human_only = FALSE

/datum/admin_smite/proc/apply(mob/living/M)
    return null

/datum/admin_smite/lightning_bolt
    display_name = "Lightning bolt"

/datum/admin_smite/lightning_bolt/apply(mob/living/M)
    M.electrocute_act(50, "Lightning Bolt", flags = SHOCK_NOGLOVES)
    playsound(get_turf(M), 'sound/magic/lightningshock.ogg', 50, TRUE, -1)
    var/turf/simulated/T = get_turf(M)
    new /obj/effect/temp_visual/thunderbolt(T)
    M.adjustFireLoss(30)
    to_chat(M, SPAN_USERDANGER("The gods have punished you for your sins!"))
    return "a lightning bolt."

/datum/admin_smite/fire_death
    display_name = "Fire Death"

/datum/admin_smite/fire_death/apply(mob/living/M)
    to_chat(M, SPAN_USERDANGER("You feel hotter than usual. Maybe you should lowe-wait, is that your hand melting?"))
    var/turf/simulated/T = get_turf(M)
    var/obj/effect/hotspot/hotspot = new /obj/effect/hotspot/fake(T)
    hotspot.temperature = 1000
    hotspot.recolor()
    M.adjustFireLoss(150)
    return "a firey death."

/datum/admin_smite/gib
    display_name = "Gib"

/datum/admin_smite/gib/apply(mob/living/M)
    M.gib(FALSE)
    return "gibbed."

/datum/admin_smite/dust
    display_name = "Dust"

/datum/admin_smite/dust/apply(mob/living/M)
    M.dust()
    return "dust"

/datum/admin_smite/perma_plushify
    display_name = "Permanently Plushify"

/datum/admin_smite/perma_plushify/apply(mob/living/M)
    M.plushify(curse_time = -1)
    return "permanently plushified"

/datum/admin_smite/temp_plushify
    display_name = "Temporarily Plushify"

/datum/admin_smite/temp_plushify/apply(mob/living/M)
    M.plushify(curse_time = 10)
    return "temporarily plushified"

/datum/admin_smite/brain_damage
    display_name = "Brain Damage"
    human_only = TRUE

/datum/admin_smite/brain_damage/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    H.adjustBrainLoss(75)
    return "75 brain damage"

/datum/admin_smite/honk_tumor
    display_name = "Honk Tumor"
    human_only = TRUE

/datum/admin_smite/honk_tumor/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    if(!H.get_int_organ(/obj/item/organ/internal/honktumor))
        var/obj/item/organ/internal/organ = new /obj/item/organ/internal/honktumor
        to_chat(H, SPAN_USERDANGER("Life seems funnier, somehow."))
        organ.insert(H)
    return "a honk tumor"

/datum/admin_smite/hallucinate
    display_name = "Hallucinate"
    human_only = TRUE

/datum/admin_smite/hallucinate/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    H.Hallucinate(1000 SECONDS)
    return "hallucinations"

/datum/admin_smite/cold
    display_name = "Cold"
    human_only = TRUE

/datum/admin_smite/cold/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    H.reagents.add_reagent("frostoil", 40)
    H.reagents.add_reagent("ice", 40)
    return "cold"

/datum/admin_smite/hunger
    display_name = "Hunger"
    human_only = TRUE

/datum/admin_smite/hunger/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    H.set_nutrition(NUTRITION_LEVEL_CURSED)
    return "starvation"

/datum/admin_smite/cluwne
    display_name = "Cluwne"
    human_only = TRUE

/datum/admin_smite/cluwne/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    H.makeCluwne()
    ADD_TRAIT(H, TRAIT_BADDNA, "smiting")
    return "cluwned"

/datum/admin_smite/mutagen_cookie
    display_name = "Mutagen Cookie"
    human_only = TRUE

/datum/admin_smite/mutagen_cookie/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    var/obj/item/food/cookie/evilcookie = new /obj/item/food/cookie
    evilcookie.reagents.add_reagent("mutagen", 10)
    evilcookie.desc = "It has a faint green glow."
    evilcookie.bitesize = 100
    evilcookie.flags = NODROP | DROPDEL
    H.drop_l_hand()
    H.equip_to_slot_or_del(evilcookie, ITEM_SLOT_LEFT_HAND)
    return "a mutagen cookie"

/datum/admin_smite/hunter
    display_name = "Hunter"
    human_only = TRUE

/datum/admin_smite/hunter/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    ADD_TRAIT(H, TRAIT_BADDNA, "smiting")
    usr.client.create_eventmob_for(H, 1)
    return "hunter"

/datum/admin_smite/crew_traitor
    display_name = "Crew Traitor"
    human_only = TRUE

/datum/admin_smite/crew_traitor/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    if(!H.mind)
        to_chat(usr, SPAN_WARNING("ERROR: This mob ([H]) has no mind!"))
        return null
    var/list/possible_traitors = list()
    for(var/mob/living/player in GLOB.alive_mob_list)
        if(player.client && player.mind && player.stat != DEAD && player != H)
            if(ishuman(player) && !player.mind.special_role)
                if(player.client && (ROLE_TRAITOR in player.client.prefs.be_special) && !jobban_isbanned(player, ROLE_TRAITOR) && !jobban_isbanned(player, "Syndicate"))
                    possible_traitors += player.mind
    for(var/datum/mind/player in possible_traitors)
        if(player.current)
            if(ismindshielded(player.current))
                possible_traitors -= player
    if(length(possible_traitors))
        var/datum/mind/new_traitor_mind = pick(possible_traitors)

        var/datum/objective/assassinate/kill_objective = new()
        kill_objective.target = H.mind
        kill_objective.explanation_text = "Assassinate [H.mind.name], the [H.mind.assigned_role]"
        new_traitor_mind.add_mind_objective(kill_objective)

        var/datum/antagonist/traitor/T = new()
        T.give_objectives = FALSE
        to_chat(new_traitor_mind.current, "[SPAN_DANGER("ATTENTION:")] It is time to pay your debt to the Syndicate...")
        to_chat(new_traitor_mind.current, "<b>Goal: [SPAN_DANGER("KILL [H.real_name]")], currently in [get_area(H.loc)]</b>")
        new_traitor_mind.add_antag_datum(T)
        message_admins("[key_name_admin(new_traitor_mind)] was chosen to be the traitor for a smite!")
        log_admin("[key_name(new_traitor_mind)] was made into a traitor to hunt [key_name(H)] for 'Crew Traitor' smite.")
    else
        to_chat(usr, SPAN_WARNING("ERROR: Unable to find any valid candidate to send after [H]."))
        return null
    return "crew traitor"

/datum/admin_smite/floor_cluwne
    display_name = "Floor Cluwne"
    human_only = TRUE

/datum/admin_smite/floor_cluwne/apply(mob/living/M)
    var/turf/T = get_turf(M)
    var/mob/living/simple_animal/hostile/floor_cluwne/FC = new /mob/living/simple_animal/hostile/floor_cluwne(T)
    FC.smiting = TRUE
    FC.Acquire_Victim(M)
    return "floor cluwne"

/datum/admin_smite/shamebrero
    display_name = "Shamebrero"
    human_only = TRUE

/datum/admin_smite/shamebrero/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    if(H.head)
        H.drop_item_to_ground(H.head, force = TRUE)
    var/obj/item/clothing/head/sombrero/shamebrero/S = new(H.loc)
    H.equip_to_slot_or_del(S, ITEM_SLOT_HEAD)
    return "shamebrero"

/datum/admin_smite/nugget
    display_name = "Nugget"
    human_only = TRUE

/datum/admin_smite/nugget/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    H.Weaken(12 SECONDS, TRUE)
    H.AdjustJitter(40 SECONDS)
    to_chat(H, SPAN_DANGER("You feel as if your limbs are being ripped from your body!"))
    addtimer(CALLBACK(H, TYPE_PROC_REF(/mob/living/carbon/human, make_nugget)), 6 SECONDS)
    return "nugget"

/datum/admin_smite/bread
    display_name = "Bread"
    human_only = TRUE

/datum/admin_smite/bread/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    var/mob/living/simple_animal/shade/sword/generic_item/breadshade = new(H.loc)
    var/bready = pick(/obj/item/food/customizable/cook/bread, /obj/item/food/sliceable/meatbread, /obj/item/food/sliceable/xenomeatbread, /obj/item/food/sliceable/spidermeatbread, /obj/item/food/sliceable/bananabread, /obj/item/food/sliceable/tofubread, /obj/item/food/sliceable/bread, /obj/item/food/sliceable/creamcheesebread, /obj/item/food/sliceable/banarnarbread, /obj/item/food/flatbread, /obj/item/food/baguette)
    var/obj/item/bread = new bready(get_turf(H))
    breadshade.forceMove(bread)
    breadshade.key = H.key
    breadshade.name = "Bread spirit"
    breadshade.RegisterSignal(bread, COMSIG_PARENT_QDELETING, TYPE_PROC_REF(/mob/living/simple_animal/shade/sword/generic_item, handle_item_deletion))
    qdel(H)
    to_chat(breadshade, SPAN_WARNING("Get bready for combat, you've been baked into a piece of bread! Before you break down and rye thinking that your life is over, people are after you waiting for a snack! If you'd rather not be toast, lunge away from any hungry crew else you bite the crust. At the yeast you may survive a little longer..."))
    return "baked"

/datum/admin_smite/rod
    display_name = "Rod"
    human_only = TRUE

/datum/admin_smite/rod/apply(mob/living/M)
    var/starting_turf_x = M.x + rand(10, 15) * pick(1, -1)
    var/starting_turf_y = M.y + rand(10, 15) * pick(1, -1)
    var/turf/start = locate(starting_turf_x, starting_turf_y, M.z)
    new /obj/effect/immovablerod/smite(start, M)
    return "a rod"

// we're adding all the smites to a global list so somewhere like Player Panel (topic.dm) can pull from it
/proc/populate_admin_smites()
    if(length(GLOB.admin_smites))
        return
    GLOB.admin_smites += new /datum/admin_smite/lightning_bolt()
    GLOB.admin_smites += new /datum/admin_smite/fire_death()
    GLOB.admin_smites += new /datum/admin_smite/gib()
    GLOB.admin_smites += new /datum/admin_smite/dust()
    GLOB.admin_smites += new /datum/admin_smite/plushify()
    GLOB.admin_smites += new /datum/admin_smite/brain_damage()
    GLOB.admin_smites += new /datum/admin_smite/honk_tumor()
    GLOB.admin_smites += new /datum/admin_smite/hallucinate()
    GLOB.admin_smites += new /datum/admin_smite/cold()
    GLOB.admin_smites += new /datum/admin_smite/hunger()
    GLOB.admin_smites += new /datum/admin_smite/cluwne()
    GLOB.admin_smites += new /datum/admin_smite/mutagen_cookie()
    GLOB.admin_smites += new /datum/admin_smite/hunter()
    GLOB.admin_smites += new /datum/admin_smite/crew_traitor()
    GLOB.admin_smites += new /datum/admin_smite/floor_cluwne()
    GLOB.admin_smites += new /datum/admin_smite/shamebrero()
    GLOB.admin_smites += new /datum/admin_smite/nugget()
    GLOB.admin_smites += new /datum/admin_smite/bread()
    GLOB.admin_smites += new /datum/admin_smite/rod()
