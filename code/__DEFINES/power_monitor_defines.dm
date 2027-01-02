// Device class
#define POWERMON_DEVICE_CAT_NONE "None" // Default - fails CI if a /obj/machinery/power subtype doesnt have a class set
#define POWERMON_DEVICE_CAT_SUPP "Supply" // Devices which add power to the grid
#define POWERMON_DEVICE_CAT_LOAD "Load" // Devices which draw power from the grid
#define POWERMON_DEVICE_CAT_HSUP "Hidden Supply" // Devices which supply power to the grid, but shouldnt show on consoles
#define POWERMON_DEVICE_CAT_HLOD "Hidden Load" // Devices which draw power from the grid, but shouldnt show on consoles

#define POWERMON_DEVICE_CLASS_NONE "Unset" // Default - fails CI if a /obj/machinery/power subtype doesnt have a category set
#define POWERMON_DEVICE_CLASS_APCS "APC"
#define POWERMON_DEVICE_CLASS_GENS "Generation" // PACMAN, reactor, turbine, solar, etc
#define POWERMON_DEVICE_CLASS_STOR "Storage" // SMES
#define POWERMON_DEVICE_CLASS_OTHR "Other" // Emitters, BSH, etc
#define POWERMON_DEVICE_CLASS_HDDN "Hidden" // Powersinks, singulo beacons, etc
