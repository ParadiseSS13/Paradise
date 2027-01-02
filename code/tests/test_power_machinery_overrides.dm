// Unit test to ensure vars are properly overridden on powernet machinery
/datum/game_test/power_machinery/Run()
	var/list/failures = list()
	for(var/tpath in subtypesof(/obj/machinery/power))
		var/obj/machinery/power/P = tpath
		var/initial_pcat = initial(P.powermon_cat)
		var/initial_pclass = initial(P.powermon_class)

		// Not using test_assert, I want to log every case not just one
		if(initial_pcat == POWERMON_DEVICE_CAT_NONE)
			failures += "[tpath] does not have powermon_cat overridden"

		if(initial_pclass == POWERMON_DEVICE_CLASS_NONE)
			failures += "[tpath] does not have powermon_class overridden"

	for(var/failure in failures)
		TEST_FAIL(failure)
