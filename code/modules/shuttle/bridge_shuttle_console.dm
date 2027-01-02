/obj/machinery/computer/shuttle/bridge
	name = "Bridge Shuttle Console"
	desc = "Used to call and send various station shuttles."
	circuit = /obj/item/circuitboard/bridge_shuttle
	req_access = list(ACCESS_HEADS)
	shuttleIds = list("engineering", "mining", "laborcamp")
	possibleDestinations2 = alist(
		"engineering" = list("engineering_home", "engineering_away"),
		"mining" = list("mining_home", "mining_away"),
		"laborcamp" = list("laborcamp_home", "laborcamp_away")
	)
