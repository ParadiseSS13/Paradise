/datum/admin_blessing
    /// Text shown to the admin in the blessing picker.
    var/display_name
    /// Whether this blessing is only available for human targets.
    var/human_only = FALSE

/datum/admin_blessing/proc/apply(mob/living/M)
    return null

/datum/admin_blessing/to_arrivals
    display_name = "To Arrivals"

/datum/admin_blessing/to_arrivals/apply(mob/living/M)
    M.forceMove(pick(GLOB.latejoin))
    to_chat(M, SPAN_USERDANGER("You are abruptly pulled through space!"))
    return "a teleport to arrivals."

/datum/admin_blessing/moderate_heal
    display_name = "Moderate Heal"

/datum/admin_blessing/moderate_heal/apply(mob/living/M)
    M.adjustBruteLoss(-25)
    M.adjustFireLoss(-25)
    M.adjustToxLoss(-25)
    M.adjustOxyLoss(-25)
    to_chat(M, SPAN_USERDANGER("You feel invigorated!"))
    return "a moderate heal."

/datum/admin_blessing/heal_over_time
    display_name = "Heal Over Time"
    human_only = TRUE

/datum/admin_blessing/heal_over_time/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    H.reagents.add_reagent("salglu_solution", 30)
    H.reagents.add_reagent("salbutamol", 20)
    H.reagents.add_reagent("spaceacillin", 20)
    return "a heal over time."

/datum/admin_blessing/permanent_regeneration
    display_name = "Permanent Regeneration"
    human_only = TRUE

/datum/admin_blessing/permanent_regeneration/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    H.dna.SetSEState(GLOB.regenerateblock, 1)
    singlemutcheck(H, GLOB.regenerateblock, MUTCHK_FORCED)
    H.update_mutations()
    H.gene_stability = 100
    return "permanent regeneration."

/datum/admin_blessing/super_powers
    display_name = "Super Powers"
    human_only = TRUE

/datum/admin_blessing/super_powers/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    var/list/default_mutations = list(GLOB.regenerateblock, GLOB.breathlessblock, GLOB.coldblock)
    for(var/mutation in default_mutations)
        H.dna.SetSEState(mutation, 1)
        singlemutcheck(H, mutation, MUTCHK_FORCED)
        H.update_mutations()
    H.gene_stability = 100
    return "superpowers."

/datum/admin_blessing/scarab_guardian
    display_name = "Scarab Guardian"
    human_only = TRUE

/datum/admin_blessing/scarab_guardian/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    var/obj/item/guardiancreator/biological/scarab = new /obj/item/guardiancreator/biological(H)
    var/list/possible_guardians = list("Chaos", "Standard", "Ranged", "Support", "Explosive", "Random")
    var/typechoice = input("Select Guardian Type", "Type") as null|anything in possible_guardians
    if(isnull(typechoice))
        return null
    if(typechoice != "Random")
        possible_guardians -= "Random"
        scarab.possible_guardians = list()
        scarab.possible_guardians += typechoice
    scarab.activate_self(H)
    spawn(700)
        qdel(scarab)
    return "scarab guardian."

/datum/admin_blessing/sentient_pet
    display_name = "Sentient Pet"
    human_only = TRUE

/datum/admin_blessing/sentient_pet/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    var/pets = subtypesof(/mob/living/simple_animal)
    var/petchoice = input("Select pet type", "Pets") as null|anything in pets
    if(isnull(petchoice))
        return null
    var/list/mob/dead/observer/candidates = SSghost_spawns.poll_candidates("Play as the special event pet [H]?", poll_time = 20 SECONDS, min_hours = 10, source = petchoice)
    var/mob/dead/observer/theghost = null
    if(length(candidates))
        var/mob/living/simple_animal/pet/P = new petchoice(H.loc)
        theghost = pick(candidates)
        P.key = theghost.key
        dust_if_respawnable(theghost)
        P.master_commander = H
        P.universal_speak = TRUE
        P.universal_understand = TRUE
        P.AddElement(/datum/element/wears_collar)
        P.faction = list("neutral")
        var/obj/item/petcollar/C = new(P)
        var/obj/item/card/id/I = H.wear_id
        if(I)
            var/obj/item/card/id/D = new /obj/item/card/id(C)
            D.access = I.access
            D.registered_name = P.name
            D.assignment = "Pet"
            C.access_id = D
        spawn(30)
            var/newname = sanitize(copytext_char(input(P, "You are [P], special event pet of [H]. Change your name to something else?", "Name change", P.name) as null|text, 1, MAX_NAME_LEN))
            if(newname && newname != P.name)
                P.name = newname
                if(P.mind)
                    P.mind.name = newname
        return "pet ([P])."
    else
        to_chat(usr, SPAN_WARNING("WARNING: Nobody volunteered to play the special event pet."))
        return "pet (no volunteers)."

/datum/admin_blessing/human_protector
    display_name = "Human Protector"
    human_only = TRUE

/datum/admin_blessing/human_protector/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    usr.client.create_eventmob_for(H, 0)
    return "syndie protector."

/datum/admin_blessing/all_access
    display_name = "All Access"
    human_only = TRUE

/datum/admin_blessing/all_access/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    var/obj/item/card/id/I = H.wear_id
    if(I)
        var/list/access_to_give = get_all_accesses()
        for(var/this_access in access_to_give)
            if(!(this_access in I.access))
                // don't have it - add it
                I.access |= this_access
    else
        to_chat(usr, SPAN_WARNING("ERROR: [H] is not wearing an ID card."))
    return "all access."

/datum/admin_blessing/cookie
    display_name = "Cookie"
    human_only = TRUE

/datum/admin_blessing/cookie/apply(mob/living/M)
    var/mob/living/carbon/human/H = M
    H.equip_to_slot_or_del(new /obj/item/food/cookie(H), ITEM_SLOT_LEFT_HAND)
    if(!(istype(H.l_hand, /obj/item/food/cookie)))
        H.equip_to_slot_or_del(new /obj/item/food/cookie(H), ITEM_SLOT_RIGHT_HAND)
        if(!(istype(H.r_hand, /obj/item/food/cookie)))
            return null
        else
            H.update_inv_r_hand()
    else
        H.update_inv_l_hand()
    to_chat(M, SPAN_NOTICE("You've got everything you could have ever wanted!!! You received the <b>best cookie</b>!"))
    return "a cookie"

// we're adding all the blessings to a global list so somewhere like Player Panel (topic.dm) can pull from it
/proc/populate_admin_blessings()
    if(length(GLOB.admin_blessings))
        return
    GLOB.admin_blessings += new /datum/admin_blessing/to_arrivals()
    GLOB.admin_blessings += new /datum/admin_blessing/moderate_heal()
    GLOB.admin_blessings += new /datum/admin_blessing/heal_over_time()
    GLOB.admin_blessings += new /datum/admin_blessing/permanent_regeneration()
    GLOB.admin_blessings += new /datum/admin_blessing/super_powers()
    GLOB.admin_blessings += new /datum/admin_blessing/scarab_guardian()
    GLOB.admin_blessings += new /datum/admin_blessing/sentient_pet()
    GLOB.admin_blessings += new /datum/admin_blessing/human_protector()
    GLOB.admin_blessings += new /datum/admin_blessing/all_access()
    GLOB.admin_blessings += new /datum/admin_blessing/cookie()
