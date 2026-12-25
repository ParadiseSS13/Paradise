/obj/item/mounted/frame/intercom
	name = "Intercom Frame"
	desc = "Used for building intercoms."
	icon = 'icons/obj/mountable_frames.dmi'
	icon_state = "intercom_frame"

	mount_requirements = MOUNTED_FRAME_SIMFLOOR | MOUNTED_FRAME_NOSPACE

/obj/item/mounted/frame/intercom/do_build(turf/on_wall, mob/user)
	var/obj/item/radio/intercom/new_intercom = new /obj/item/radio/intercom(get_turf(src), get_dir(user, on_wall), 0)
	transfer_fingerprints_to(new_intercom)
	qdel(src)
