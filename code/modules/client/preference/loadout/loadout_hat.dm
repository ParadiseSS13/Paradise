/*
######################################################################################
##																					##
##								IMPORTANT README									##
##																					##
##	  Changing any /datum/gear typepaths --WILL-- break people's loadouts.			##
##	The typepaths are stored directly in the `characters.gear` column of the DB.	##
##		Please inform the server host if you wish to modify any of these.			##
##																					##
######################################################################################
*/


/datum/gear/hat
	main_typepath = /datum/gear/hat
	slot = ITEM_SLOT_HEAD
	sort_category = "Headwear"

/datum/gear/hat/hhat_yellow
	display_name = "Hardhat, yellow"
	path = /obj/item/clothing/head/hardhat
	allowed_roles = list("Chief Engineer", "Station Engineer", "Life Support Specialist")

/datum/gear/hat/hhat_orange
	display_name = "Hardhat, orange"
	path = /obj/item/clothing/head/hardhat/orange
	allowed_roles = list("Chief Engineer", "Station Engineer", "Life Support Specialist")

/datum/gear/hat/hhat_blue
	display_name = "Hardhat, blue"
	path = /obj/item/clothing/head/hardhat/dblue
	allowed_roles = list("Chief Engineer", "Station Engineer", "Life Support Specialist")

/datum/gear/hat/warning_cone
	display_name = "Warning cone"
	path = /obj/item/clothing/head/cone

/datum/gear/hat/that
	display_name = "Top hat"
	path = /obj/item/clothing/head/that

/datum/gear/hat/zepelli
	display_name = "Chequered diamond hat"
	path = /obj/item/clothing/head/zepelli

/datum/gear/hat/beaverhat
	display_name = "Beaver hat"
	path = /obj/item/clothing/head/beaverhat

/datum/gear/hat/bowlerhat
	display_name = "Bowler hat"
	path = /obj/item/clothing/head/bowlerhat

/datum/gear/hat/flatcap
	display_name = "Flat cap"
	path = /obj/item/clothing/head/flatcap

/datum/gear/hat/boaterhat
	display_name = "Boater hat"
	path = /obj/item/clothing/head/boaterhat

/datum/gear/hat/witch
	display_name = "Witch hat"
	path = /obj/item/clothing/head/wizard/marisa/fake

/datum/gear/hat/piratecaphat
	display_name = "Pirate captain hat"
	path = /obj/item/clothing/head/pirate

/datum/gear/hat/fez
	display_name = "Fez"
	path = /obj/item/clothing/head/fez

/datum/gear/hat/rasta
	display_name = "Rasta hat"
	path = /obj/item/clothing/head/beanie/rasta

/datum/gear/hat/cuban_hat
	display_name = "Rhumba hat"
	path = /obj/item/clothing/head/cuban_hat

/datum/gear/hat/ushanka
	display_name = "Ushanka"
	path = /obj/item/clothing/head/ushanka

/datum/gear/hat/bfedora
	display_name = "Fedora, black"
	path = /obj/item/clothing/head/fedora

/datum/gear/hat/wfedora
	display_name = "Fedora, white"
	path = /obj/item/clothing/head/fedora/whitefedora

/datum/gear/hat/brfedora
	display_name = "Fedora, brown"
	path = /obj/item/clothing/head/fedora/brownfedora

/datum/gear/hat/capcsec
	display_name = "Security cap, corporate"
	path = /obj/item/clothing/head/soft/sec/corp
	allowed_roles = list("Head of Security", "Warden", "Security Officer", "Detective")

/datum/gear/hat/capsec
	display_name = "Security cap"
	path = /obj/item/clothing/head/soft/sec
	allowed_roles = list("Head of Security", "Warden", "Security Officer", "Detective")

/datum/gear/hat/capjanigrey
	display_name = "Cap, janitor grey"
	path = /obj/item/clothing/head/soft/janitorgrey
	allowed_roles = list("Janitor")

/datum/gear/hat/capjanipurple
	display_name = "Cap, janitor purple"
	path = /obj/item/clothing/head/soft/janitorpurple
	allowed_roles = list("Janitor")

/datum/gear/hat/caphydroblue
	display_name = "Cap, hydroponics blue"
	path = /obj/item/clothing/head/soft/hydroponics
	allowed_roles = list("Botanist")

/datum/gear/hat/caphydrobrown
	display_name = "Cap, hydroponics brown"
	path = /obj/item/clothing/head/soft/hydroponics_alt
	allowed_roles = list("Botanist")

/datum/gear/hat/capengi
	display_name = "Cap, engineer"
	path = /obj/item/clothing/head/soft/engineer
	allowed_roles = list("Chief Engineer", "Station Engineer")

/datum/gear/hat/capatmos
	display_name = "Cap, atmospheric technician"
	path = /obj/item/clothing/head/soft/atmos
	allowed_roles = list("Chief Engineer", "Life Support Specialist")

/datum/gear/hat/caprobo
	display_name = "Cap, roboticist"
	path = /obj/item/clothing/head/soft/robotics
	allowed_roles = list("Research Director", "Roboticist")

/datum/gear/hat/capred
	display_name = "Cap, red"
	path = /obj/item/clothing/head/soft/red

/datum/gear/hat/capblue
	display_name = "Cap, blue"
	path = /obj/item/clothing/head/soft/blue

/datum/gear/hat/capgreen
	display_name = "Cap, green"
	path = /obj/item/clothing/head/soft/green

/datum/gear/hat/capblack
	display_name = "Cap, black"
	path = /obj/item/clothing/head/soft/black

/datum/gear/hat/cappurple
	display_name = "Cap, purple"
	path = /obj/item/clothing/head/soft/purple

/datum/gear/hat/capwhite
	display_name = "Cap, white"
	path = /obj/item/clothing/head/soft/white

/datum/gear/hat/caporange
	display_name = "Cap, orange"
	path = /obj/item/clothing/head/soft/orange

/datum/gear/hat/capgrey
	display_name = "Cap, grey"
	path = /obj/item/clothing/head/soft

/datum/gear/hat/capyellow
	display_name = "Cap, yellow"
	path = /obj/item/clothing/head/soft/yellow

/datum/gear/hat/capbaseballtsf
	display_name = "Cap, trans-solar federation baseball"
	path = /obj/item/clothing/head/soft/baseball_tsf

/datum/gear/hat/capbaseballnt
	display_name = "Cap, nanotrasen baseball"
	path = /obj/item/clothing/head/soft/baseball_nt

/datum/gear/hat/cowboyhat
	display_name = "Cowboy hat, brown"
	path = /obj/item/clothing/head/cowboyhat

/datum/gear/hat/cowboyhat/tan
	display_name = "Cowboy hat, tan"
	path = /obj/item/clothing/head/cowboyhat/tan

/datum/gear/hat/cowboyhat/black
	display_name = "Cowboy hat, black"
	path = /obj/item/clothing/head/cowboyhat/black

/datum/gear/hat/cowboyhat/white
	display_name = "Cowboy hat, white"
	path = /obj/item/clothing/head/cowboyhat/white

/datum/gear/hat/cowboyhat/pink
	display_name = "Cowboy hat, pink"
	path = /obj/item/clothing/head/cowboyhat/pink

/datum/gear/hat/cowboyhat/sec
	display_name = "Cowboy hat, security"
	path = /obj/item/clothing/head/cowboyhat/sec
	allowed_roles = list("Head of Security", "Warden", "Security Officer", "Detective")

/datum/gear/hat/cowboyhat/hydro
	display_name = "Cowboy hat, botany"
	path = /obj/item/clothing/head/cowboyhat/hydro
	allowed_roles = list("Botanist")

/datum/gear/hat/cowboyhat/engie
	display_name = "Cowboy hat, engineering"
	path = /obj/item/clothing/head/cowboyhat/engie
	allowed_roles = list("Station Engineer", "Atmospheric Technician", "Chief Engineer")

/datum/gear/hat/cowboyhat/research
	display_name = "Cowboy hat, research"
	path = /obj/item/clothing/head/cowboyhat/research
	allowed_roles = list("Research Director", "Scientist", "Xenobiologist", "Roboticist", "Geneticist")

/datum/gear/hat/cowboyhat/med
	display_name = "Cowboy hat, medical"
	path = /obj/item/clothing/head/cowboyhat/med
	allowed_roles = list("Chief Medical Officer", "Medical Doctor", "Paramedic", "Chemist", "Virologist", "Psychologist", "Coroner")

/datum/gear/hat/cowboyhat/supply
	display_name = "Cowboy hat, supply"
	path = /obj/item/clothing/head/cowboyhat/supply
	allowed_roles = list("Quartermaster", "Cargo Technician", "Shaft Miner", "Explorer", "Smith")

/datum/gear/hat/cowboyhat/command
	display_name = "Cowboy hat, command"
	path = /obj/item/clothing/head/cowboyhat/command
	allowed_roles = list("Captain", "Head of Personnel", "Head of Security", "Chief Engineer", "Research Director", "Chief Medical Officer", "Quartermaster", "Nanotrasen Representative", "Magistrate", "Blueshield Officer", "Nanotrasen Career Trainer")

/datum/gear/hat/beret_purple
	display_name = "Beret, purple"
	path = /obj/item/clothing/head/beret/purple_normal

/datum/gear/hat/beret_black
	display_name = "Beret, black"
	path = /obj/item/clothing/head/beret/black

/datum/gear/hat/beret_white
	display_name = "Beret, white"
	path = /obj/item/clothing/head/beret/white

/datum/gear/hat/beret_blue
	display_name = "Beret, blue"
	path = /obj/item/clothing/head/beret/blue

/datum/gear/hat/beret_red
	display_name = "Beret, red"
	path = /obj/item/clothing/head/beret

/datum/gear/hat/beret_job
	main_typepath = /datum/gear/hat/beret_job
	subtype_selection_cost = FALSE

/datum/gear/hat/beret_job/captain
	display_name = "Beret, captain's"
	path = /obj/item/clothing/head/beret/captain
	allowed_roles = list("Captain")

/datum/gear/hat/beret_job/captain_white
	display_name = "Beret, captain's white"
	path = /obj/item/clothing/head/beret/captain/white
	allowed_roles = list("Captain")

/datum/gear/hat/beret_job/sec
	display_name = "Beret, security"
	path = /obj/item/clothing/head/beret/sec
	allowed_roles = list("Head of Security", "Warden", "Security Officer", "Detective")

/datum/gear/hat/beret_job/warden
	display_name = "Beret, warden"
	path = /obj/item/clothing/head/beret/warden
	allowed_roles = list("Warden")

/datum/gear/hat/beret_job/hos
	display_name = "Beret, head of security"
	path = /obj/item/clothing/head/beret/hos
	allowed_roles = list("Head of Security")

/datum/gear/hat/beret_job/jani
	display_name = "Beret, janitor"
	path = /obj/item/clothing/head/beret/janitor
	allowed_roles = list("Janitor")

/datum/gear/hat/beret_job/hydroponics
	display_name = "Beret, hydroponics blue"
	path = /obj/item/clothing/head/beret/hydroponics
	allowed_roles = list("Botanist")

/datum/gear/hat/beret_job/hydroponics_alt
	display_name = "Beret, hydroponics brown"
	path = /obj/item/clothing/head/beret/hydroponics_alt
	allowed_roles = list("Botanist")

/datum/gear/hat/beret_job/hop
	display_name = "Beret, head of personnel"
	path = /obj/item/clothing/head/beret/hop
	allowed_roles = list("Head of Personnel")

/datum/gear/hat/beret_job/cargo
	display_name = "Beret, cargo"
	path = /obj/item/clothing/head/beret/cargo
	allowed_roles = list("Quartermaster", "Cargo Technician", "Shaft Miner")

/datum/gear/hat/beret_job/expedition
	display_name = "Beret, expedition"
	path = /obj/item/clothing/head/beret/expedition
	allowed_roles = list("Quartermaster", "Explorer")

/datum/gear/hat/beret_job/smith
	display_name = "Beret, smith"
	path = /obj/item/clothing/head/beret/smith
	allowed_roles = list("Quartermaster", "Smith")

/datum/gear/hat/beret_job/qm
	display_name = "Beret, quartermaster"
	path = /obj/item/clothing/head/beret/qm
	allowed_roles = list("Quartermaster")

/datum/gear/hat/beret_job/sci
	display_name = "Beret, science"
	path = /obj/item/clothing/head/beret/sci
	allowed_roles = list("Research Director", "Scientist", "Xenobiologist")

/datum/gear/hat/beret_job/sci_alt
	display_name = "Beret, science corporate"
	path = /obj/item/clothing/head/beret/sci_alt
	allowed_roles = list("Research Director", "Scientist", "Xenobiologist")

/datum/gear/hat/beret_job/robowhite
	display_name = "Beret, bioengineer"
	path = /obj/item/clothing/head/beret/robowhite
	allowed_roles = list("Research Director", "Roboticist")

/datum/gear/hat/beret_job/roboblack
	display_name = "Beret, robotics"
	path = /obj/item/clothing/head/beret/roboblack
	allowed_roles = list("Research Director", "Roboticist")

/datum/gear/hat/beret_job/gene
	display_name = "Beret, geneticist"
	path = /obj/item/clothing/head/beret/gene
	allowed_roles = list("Research Director", "Geneticist")

/datum/gear/hat/beret_job/gene_alt
	display_name = "Beret, geneticist corporate"
	path = /obj/item/clothing/head/beret/gene_alt
	allowed_roles = list("Research Director", "Geneticist")

/datum/gear/hat/beret_job/gene_wine
	display_name = "Beret, geneticist wine"
	path = /obj/item/clothing/head/beret/gene_wine
	allowed_roles = list("Research Director", "Geneticist")

/datum/gear/hat/beret_job/rd
	display_name = "Beret, research director"
	path = /obj/item/clothing/head/beret/rd
	allowed_roles = list("Research Director")

/datum/gear/hat/beret_job/md
	display_name = "Beret, doctor"
	path = /obj/item/clothing/head/beret/med
	allowed_roles = list("Chief Medical Officer", "Medical Doctor", "Chemist", "Coroner", "Psychologist", "Virologist")

/datum/gear/hat/beret_job/md_alt
	display_name = "Beret, doctor corporate"
	path = /obj/item/clothing/head/beret/med_alt
	allowed_roles = list("Chief Medical Officer", "Medical Doctor", "Chemist", "Coroner", "Psychologist", "Virologist")


/datum/gear/hat/beret_job/para
	display_name = "Beret, EMT"
	path = /obj/item/clothing/head/beret/paramedic
	allowed_roles = list("Chief Medical Officer", "Paramedic")

/datum/gear/hat/beret_job/chem
	display_name = "Beret, chemist"
	path = /obj/item/clothing/head/beret/chem
	allowed_roles = list("Chief Medical Officer", "Chemist")

/datum/gear/hat/beret_job/chem_alt
	display_name = "Beret, chemist corporate"
	path = /obj/item/clothing/head/beret/chem_alt
	allowed_roles = list("Chief Medical Officer", "Chemist")

/datum/gear/hat/beret_job/chem_orange
	display_name = "Beret, chemist orange"
	path = /obj/item/clothing/head/beret/chem_orange
	allowed_roles = list("Chief Medical Officer", "Chemist")

/datum/gear/hat/beret_job/coroner
	display_name = "Beret, coroner"
	path = /obj/item/clothing/head/beret/coroner
	allowed_roles = list("Chief Medical Officer", "Coroner")

/datum/gear/hat/beret_job/coroner_alt
	display_name = "Beret, coroner corporate"
	path = /obj/item/clothing/head/beret/coroner_alt
	allowed_roles = list("Chief Medical Officer", "Coroner")

/datum/gear/hat/beret_job/coroner_black
	display_name = "Beret, coroner black"
	path = /obj/item/clothing/head/beret/coroner_black
	allowed_roles = list("Chief Medical Officer", "Coroner")

/datum/gear/hat/beret_job/psych
	display_name = "Beret, psychologist"
	path = /obj/item/clothing/head/beret/psych
	allowed_roles = list("Chief Medical Officer", "Psychologist")

/datum/gear/hat/beret_job/psych_alt
	display_name = "Beret, psychologist corporate"
	path = /obj/item/clothing/head/beret/psych_alt
	allowed_roles = list("Chief Medical Officer", "Psychologist")

/datum/gear/hat/beret_job/psych_teal
	display_name = "Beret, psychologist teal"
	path = /obj/item/clothing/head/beret/psych_teal
	allowed_roles = list("Chief Medical Officer", "Psychologist")

/datum/gear/hat/beret_job/viro
	display_name = "Beret, virologist"
	path = /obj/item/clothing/head/beret/viro
	allowed_roles = list("Virologist")

/datum/gear/hat/beret_job/viro_alt
	display_name = "Beret, virologist corporate"
	path = /obj/item/clothing/head/beret/viro_alt
	allowed_roles = list("Virologist")

/datum/gear/hat/beret_job/viro_green
	display_name = "Beret, virologist green"
	path = /obj/item/clothing/head/beret/viro_green
	allowed_roles = list("Virologist")

/datum/gear/hat/beret_job/cmo
	display_name = "Beret, chief medical officer"
	path = /obj/item/clothing/head/beret/cmo
	allowed_roles = list("Chief Medical Officer")

/datum/gear/hat/beret_job/eng
	display_name = "Beret, engineering"
	path = /obj/item/clothing/head/beret/eng
	allowed_roles = list("Chief Engineer", "Station Engineer")

/datum/gear/hat/beret_job/atmos
	display_name = "Beret, atmospherics"
	path = /obj/item/clothing/head/beret/atmos
	allowed_roles = list("Chief Engineer", "Life Support Specialist")

/datum/gear/hat/surgicalcap_purple
	display_name = "Surgical cap, purple"
	path = /obj/item/clothing/head/surgery/purple
	allowed_roles = list("Chief Medical Officer", "Medical Doctor")

/datum/gear/hat/surgicalcap_green
	display_name = "Surgical cap, green"
	path = /obj/item/clothing/head/surgery/green
	allowed_roles = list("Chief Medical Officer", "Medical Doctor")

/datum/gear/hat/flowerpin
	display_name = "Hair flower"
	path = /obj/item/clothing/head/hairflower

/datum/gear/hat/capsolgov
	display_name = "Cap, Sol Gov"
	path = /obj/item/clothing/head/soft/solgov

/datum/gear/hat/cool_bandana
	display_name = "Badass Bandana"
	path = /obj/item/clothing/head/cool_bandana

/datum/gear/hat/rabbitears
	display_name = "Rabbit ears"
	path = /obj/item/clothing/head/rabbitears

/datum/gear/hat/kittyears
	display_name = "Kitty ears"
	path = /obj/item/clothing/head/kitty

/datum/gear/hat/kittyears/mouse
	display_name = "mouse ears"
	path = /obj/item/clothing/head/kitty/mouse

/datum/gear/hat/chaplain
	main_typepath = /datum/gear/hat/chaplain
	allowed_roles = list("Chaplain")

/datum/gear/hat/chaplain/turban_orange
	display_name = "Turban, orange"
	path = /obj/item/clothing/head/turban_orange

/datum/gear/hat/chaplain/turban_green
	display_name = "Turban, green"
	path = /obj/item/clothing/head/turban_green

/datum/gear/hat/chaplain/hijab
	display_name = "Hijab"
	path = /obj/item/clothing/head/hijab

/datum/gear/hat/chaplain/eboshi
	display_name = "Eboshi"
	path = /obj/item/clothing/head/eboshi

/datum/gear/hat/chaplain/kippah
	display_name = "Kippah"
	path = /obj/item/clothing/head/kippah

/datum/gear/hat/wizard
	display_name = "Wizard hat"
	path = /obj/item/clothing/head/wizard/fake

/datum/gear/hat/chef
	main_typepath = /datum/gear/hat/chef
	allowed_roles = list("Chef")

/datum/gear/hat/chef/white
	display_name = "Chef hat, white"
	path = /obj/item/clothing/head/chefhat

/datum/gear/hat/chef/bw
	display_name = "Chef hat, black and white"
	path = /obj/item/clothing/head/chefhat/bw

/datum/gear/hat/chef/black
	display_name = "Chef hat, black"
	path = /obj/item/clothing/head/chefhat/black

/datum/gear/hat/chef/red
	display_name = "Chef hat, red"
	path = /obj/item/clothing/head/chefhat/red
