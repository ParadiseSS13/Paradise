/// Checks the Power Setup Drone can find this station's engine and its required machines.
/// Runs on every station map. Fails when a map change removes engine machines or their loop helpers
/datum/game_test/engine_drone_finds_engine

/datum/game_test/engine_drone_finds_engine/Run()
	var/mob/living/basic/bot/engine_drone/drone = allocate(/mob/living/basic/bot/engine_drone)
	var/list/checklists = drone.find_checklists(with_engines = TRUE)
	var/engines_found = 0
	for(var/datum/engine_checklist/checklist as anything in checklists)
		if(!checklist.is_engine)
			continue
		engines_found++
		for(var/machine_name in checklist.missing_machines(drone))
			TEST_FAIL("The Power Setup Drone found no [machine_name] for the [checklist.name]. Cooling loop pumps need an /obj/effect/mapping_helpers/engine_loop/pump on their tile.")
	QDEL_LIST_CONTENTS(checklists)
	if(!engines_found)
		TEST_FAIL("The Power Setup Drone found no engine on this station.")
