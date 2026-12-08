USER_TOPIC_VERB(fax_reply_template, R_ADMIN, "Fax Reply Template", mob/living/carbon/human/H, obj/machinery/photocopier/faxmachine/fax)
	if(!istype(H))
		to_chat(client, SPAN_WARNING("This can only be used on instances of type /mob/living/carbon/human"))
		return
	if(!istype(fax))
		to_chat(client, SPAN_WARNING("The originating fax machine no longer exists."))
		return

	var/stypes = list("Handle it yourselves!","Illegible fax","Fax not signed","Not Right Now","You are wasting our time", "Keep up the good work", "ERT Instructions")
	var/stype = input(client, "Which type of standard reply do you wish to send to [H]?","Choose your paperwork", "") as null|anything in stypes
	var/tmsg = "<font face='Verdana' color='black'><center><img src = 'ntlogo.png'><br><br><br><font size='4'><b>[SSmapping.map_datum.fluff_name]</b></font><br><br><br><font size='4'>NAS Trurl Communications Department Report</font></center><br><br>"
	if(stype == "Handle it yourselves!")
		tmsg += "Greetings, esteemed crewmember. Your fax has been <b><i>DECLINED</i></b> automatically by NAS Trurl Fax Registration.<br><br>Please proceed in accordance with Standard Operating Procedure and/or Space Law. You are fully trained to handle this situation without Central Command intervention.<br><br><i><small>This is an automatic message.</small>"
	else if(stype == "Illegible fax")
		tmsg += "Greetings, esteemed crewmember. Your fax has been <b><i>DECLINED</i></b> automatically by NAS Trurl Fax Registration.<br><br>Your fax's grammar, syntax and/or typography are of a sub-par level and do not allow us to understand the contents of the message.<br><br>Please consult your nearest dictionary and/or thesaurus and try again.<br><br><i><small>This is an automatic message.</small>"
	else if(stype == "Fax not signed")
		tmsg += "Greetings, esteemed crewmember. Your fax has been <b><i>DECLINED</i></b> automatically by NAS Trurl Fax Registration.<br><br>Your fax has not been correctly signed and, as such, we cannot verify your identity.<br><br>Please sign your faxes before sending them so that we may verify your identity.<br><br><i><small>This is an automatic message.</small>"
	else if(stype == "Not Right Now")
		tmsg += "Greetings, esteemed crewmember. Your fax has been <b><i>DECLINED</i></b> automatically by NAS Trurl Fax Registration.<br><br>Due to pressing concerns of a matter above your current paygrade, we are unable to provide assistance in whatever matter your fax referenced.<br><br>This can be either due to a power outage, bureaucratic audit, pest infestation, Ascendance Event, corgi outbreak, or any other situation that would affect the proper functioning of the NAS Trurl.<br><br>Please try again later.<br><br><i><small>This is an automatic message.</small>"
	else if(stype == "You are wasting our time")
		tmsg += "Greetings, esteemed crewmember. Your fax has been <b><i>DECLINED</i></b> automatically by NAS Trurl Fax Registration.<br><br>In the interest of preventing further mismanagement of company resources, please avoid wasting our time with such petty drivel.<br><br>Do kindly remember that we expect our workforce to maintain at least a semi-decent level of professionalism. Do not test our patience.<br><br><i><small>This is an automatic message.</i></small>"
	else if(stype == "Keep up the good work")
		tmsg += "Greetings, esteemed crewmember. Your fax has been received successfully by NAS Trurl Fax Registration.<br><br>We at the NAS Trurl appreciate the good work that you have done here, and sincerely recommend that you continue such a display of dedication to the company.<br><br><i><small>This is absolutely not an automated message.</i></small>"
	else if(stype == "ERT Instructions")
		tmsg += "Greetings, esteemed crewmember. Your fax has been <b><i>DECLINED</i></b> automatically by NAS Trurl Fax Registration.<br><br>Please utilize the Card Swipers if you wish to call for an ERT.<br><br><i><small>This is an automated message.</i></small>"
	else
		return
	if(QDELETED(fax)) // the input above blocks, so the fax machine may be gone by now
		to_chat(client, SPAN_WARNING("The originating fax machine no longer exists."))
		return
	tmsg += "</font>"
	var/obj/item/paper/P = new /obj/item/paper(null)
	P.name = "Central Command - paper"
	P.info = tmsg
	P.x = rand(-2, 0)
	P.y = rand(-1, 2)
	P.offset_x += P.x
	P.offset_y += P.y
	P.update_icon()
	var/stampvalue = "cent"
	var/image/stampoverlay = image('icons/obj/bureaucracy.dmi')
	stampoverlay.icon_state = "paper_stamp-[stampvalue]"
	stampoverlay.pixel_x = P.x
	stampoverlay.pixel_y = P.y
	P.stamped = list()
	P.stamped += /obj/item/stamp/centcom
	if(!P.ico)
		P.ico = new
	P.ico += "paper_stamp-[stampvalue]"
	P.stamp_overlays += stampoverlay
	P.stamps += "<hr><img src='large_stamp-[stampvalue].png'>"
	P.update_icon()

	var/datum/fax/admin/sending = new /datum/fax/admin()
	sending.name = P.name
	sending.to_department = fax.department
	sending.origin = "Administrator"
	sending.message = P
	sending.sent_by = client.mob
	sending.sent_at = world.time

	fax.receivefax(sending)
	if(istype(H) && H.stat == CONSCIOUS && (istype(H.l_ear, /obj/item/radio/headset) || istype(H.r_ear, /obj/item/radio/headset)))
		to_chat(H, "<span class='specialnotice bold'>Your headset pings, notifying you that a reply to your fax has arrived.</span>")
	to_chat(client, "You sent a standard '[stype]' fax to [H]")
	log_admin("[key_name(client)] sent [key_name(H)] a standard '[stype]' fax")
	message_admins("[key_name_admin(client)] replied to [key_name_admin(H)] with a standard '[stype]' fax")

USER_TOPIC_VERB(fax_view, R_ADMIN, "Fax View", obj/item/fax)
	if(!istype(fax))
		to_chat(client, SPAN_WARNING("That fax no longer exists."))
		return

	if(istype(fax, /obj/item/paper))
		var/obj/item/paper/P = fax
		P.show_content(client.mob, 1)
	else if(istype(fax, /obj/item/photo))
		var/obj/item/photo/H = fax
		H.show(client.mob)
	else if(istype(fax, /obj/item/paper_bundle))
		//having multiple people turning pages on a paper_bundle can cause issues
		//open a browse window listing the contents instead
		var/data = "<!DOCTYPE html>"
		var/obj/item/paper_bundle/B = fax

		for(var/page = 1, page <= B.amount + 1, page++)
			var/obj/pageobj = B.contents[page]
			data += "<A href='byond://?src=[client.holder.UID()];AdminFaxViewPage=[page];paper_bundle=\ref[B]'>Page [page] - [pageobj.name]</A><BR>"

		client.mob << browse(data, "window=PaperBundle[B.UID()]")
	else
		to_chat(client, SPAN_WARNING("The faxed item is not viewable. This is probably a bug, and should be reported on the tracker: [fax.type]"))

USER_TOPIC_VERB(fax_view_page, R_ADMIN, "Fax View Page", page, obj/item/paper_bundle/bundle)
	if(!istype(bundle) || !isnum(page) || page < 1 || page > length(bundle.contents))
		to_chat(client, SPAN_WARNING("That page no longer exists."))
		return

	if(istype(bundle.contents[page], /obj/item/paper))
		var/obj/item/paper/P = bundle.contents[page]
		P.show_content(client.mob, 1)
	else if(istype(bundle.contents[page], /obj/item/photo))
		var/obj/item/photo/H = bundle.contents[page]
		H.show(client.mob)

USER_TOPIC_VERB(fax_create, R_ADMIN, "Create Fax", mob/sender, obj/machinery/photocopier/faxmachine/fax, faxtype, atom/reply_to)
	var/destination
	var/notify
	var/obj/item/paper/P

	if(sender)
		message_admins("[key_name_admin(client.mob)] has started replying to a fax message from [key_name_admin(sender)]")

	var/use_letterheard = alert(client, "Use letterhead? If so, do not add your own header or a footer. Type and format only your actual message.", null,"Nanotrasen","Syndicate", "No")
	switch(use_letterheard)
		if("Nanotrasen")
			P = new /obj/item/paper/central_command(null)
		if("Syndicate")
			P = new /obj/item/paper/syndicate(null)
		if("No")
			P = new /obj/item/paper(null)
	if(!fax)
		var/list/departmentoptions = GLOB.alldepartments + GLOB.hidden_departments + "All Departments"
		destination = input(client, "To which department?", "Choose a department", "") as null|anything in departmentoptions
		if(!destination)
			qdel(P)
			return

		for(var/obj/machinery/photocopier/faxmachine/F in GLOB.allfaxes)
			if(destination != "All Departments" && F.department == destination)
				fax = F


	var/input = input(client, "Please enter a message to send a fax via secure connection. Use <br> for line breaks. Both pencode and HTML work.", "Outgoing message from Centcomm", "") as message|null
	if(!input)
		qdel(P)
		return
	input = admin_pencode_to_html(input) // Encode everything from pencode to html

	var/customname = clean_input("Pick a title for the fax.", "Fax Title", null, user = client)
	if(!customname)
		customname = "paper"

	var/stampname
	var/stamptype
	var/stampvalue
	var/sendername
	switch(faxtype)
		if("Central Command")
			stamptype = "icon"
			stampvalue = "cent"
			sendername = "NAS Trurl"
		if("Syndicate")
			stamptype = "icon"
			stampvalue = "syndicate"
			sendername = "UNKNOWN"
		if("Administrator")
			stamptype = input(client, "Pick a stamp type.", "Stamp Type") as null|anything in list("icon","text","none")
			if(stamptype == "icon")
				stampname = input(client, "Pick a stamp icon.", "Stamp Icon") as null|anything in list("centcom","syndicate","granted","denied","clown")
				switch(stampname)
					if("centcom")
						stampvalue = "cent"
					if("syndicate")
						stampvalue = "syndicate"
					if("granted")
						stampvalue = "ok"
					if("denied")
						stampvalue = "deny"
					if("clown")
						stampvalue = "clown"
			else if(stamptype == "text")
				stampvalue = clean_input("What should the stamp say?", "Stamp Text", null, user = client)
			else if(stamptype == "none")
				stamptype = ""
			else
				qdel(P)
				return

			sendername = clean_input("What organization does the fax come from? This determines the prefix of the paper (i.e. Central Command- Title). This is optional.", "Organization", null, user = client)

	if(sender)
		notify = alert(client, "Would you like to inform the original sender that a fax has arrived?","Notify Sender","Yes","No")

	// Create the reply message
	if(sendername)
		P.name = "[sendername]- [customname]"
	else
		P.name = "[customname]"
	P.info = input
	P.update_icon()
	P.x = rand(-2, 0)
	P.y = rand(-1, 2)
	P.offset_x += P.x
	P.offset_y += P.y
	if(stamptype)
		var/image/stampoverlay = image('icons/obj/bureaucracy.dmi')
		stampoverlay.pixel_x = P.x
		stampoverlay.pixel_y = P.y

		if(!P.ico)
			P.ico = new
		P.ico += "paper_stamp-[stampvalue]"
		stampoverlay.icon_state = "paper_stamp-[stampvalue]"

		if(stamptype == "icon")
			if(!P.stamped)
				P.stamped = new
			P.stamped += /obj/item/stamp/centcom
			P.stamp_overlays += stampoverlay
			P.stamps += "<hr><img src='large_stamp-[stampvalue].png'>"

		else if(stamptype == "text")
			if(!P.stamped)
				P.stamped = new
			P.stamped += /obj/item/stamp
			P.stamp_overlays += stampoverlay
			P.stamps += "<hr><i>[stampvalue]</i>"

	var/datum/fax/admin/sending = new /datum/fax/admin()
	sending.name = P.name
	sending.from_department = faxtype
	if(destination != "All Departments")
		sending.to_department = fax.department
	else
		sending.to_department = "All Departments"
	sending.origin = "Administrator"
	sending.message = P
	sending.reply_to = reply_to
	sending.sent_by = client.mob
	sending.sent_at = world.time

	if(destination != "All Departments")
		if(!fax.receivefax(sending))
			to_chat(client, SPAN_WARNING("Message transmission failed."))
			return
	else
		for(var/obj/machinery/photocopier/faxmachine/F in GLOB.allfaxes)
			if(is_station_level(F.z))
				spawn(0)
					if(!F.receivefax(sending))
						to_chat(client, SPAN_WARNING("Message transmission to [F.department] failed."))


	to_chat(client, SPAN_NOTICE("Message transmitted successfully."))
	if(notify == "Yes")
		var/mob/living/carbon/human/H = sender
		if(istype(H) && H.stat == CONSCIOUS && (istype(H.l_ear, /obj/item/radio/headset) || istype(H.r_ear, /obj/item/radio/headset)))
			to_chat(sender, "<span class='specialnotice bold'>Your headset pings, notifying you that a reply to your fax has arrived.</span>")
	if(sender)
		log_admin("[key_name(client)] replied to a fax message from [key_name(sender)]: [input]")
		message_admins("[key_name_admin(client)] replied to a fax message from [key_name_admin(sender)] (<a href='byond://?_src_=holder;AdminFaxView=\ref[P]'>VIEW</a>).", 1)
	else
		log_admin("[key_name(client)] sent a fax message to [destination]: [input]")
		message_admins("[key_name_admin(client)] sent a fax message to [destination] (<a href='byond://?_src_=holder;AdminFaxView=\ref[P]'>VIEW</a>).", 1)
