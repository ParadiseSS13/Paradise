from pathlib import Path

from avulto import DME, DMM


INTERCOM_PATH = "/obj/item/radio/intercom"
KNOWN_VARS = {"id", "name", "dir", "pixel_x", "pixel_y", "broadcasting", "listening", "frequency"}

if __name__ == "__main__":
    updatepaths_rules = {}
    # paths with no attributes come last
    bare_rules = {}
    paths_to_check = set()

    dme = DME.from_file("paradise.dme")

    root_path = Path("_maps/map_files")

    for filepath in root_path.glob("**/*.dmm"):
        dmm = DMM.from_file(filepath)
        for coord in dmm.coords():
            tile = dmm.tiledef(*coord)

            for idx in tile.find(INTERCOM_PATH):
                prefab_path = tile.prefab_path(idx)
                unknown_vars = set(tile.prefab_vars(idx)) - KNOWN_VARS
                if unknown_vars:
                    print(f"unexpected vars {unknown_vars} for {prefab_path} (on {filepath.stem}@{coord})")

                pixel_x = tile.get_prefab_var(idx, "pixel_x", None)
                pixel_y = tile.get_prefab_var(idx, "pixel_y", None)

                attr_list = []
                new_attrs = []

                if pixel_x is None:
                    pixel_x = 0
                else:
                    attr_list.append(f"pixel_x={pixel_x}")

                if pixel_y is None:
                    pixel_y = 0
                else:
                    attr_list.append(f"pixel_y={pixel_y}")

                if "id" in tile.prefab_vars(idx):
                    attr_list.append(f"id=\"{tile.prefab_var(idx, 'id')}\"")
                    new_attrs.append(f"id=\"{tile.prefab_var(idx, 'id')}\"")

                if "range" in tile.prefab_vars(idx):
                    attr_list.append(f"range=\"{tile.prefab_var(idx, 'range')}\"")
                    new_attrs.append(f"range=\"{tile.prefab_var(idx, 'range')}\"")

                if "req_access" in tile.prefab_vars(idx):
                    key_list = [str(x) for x in tile.prefab_var(idx, 'req_access').keys()]
                    attr_list.append(f"req_access=list({','.join(key_list)})")
                    new_attrs.append(f"req_access=list({','.join(key_list)})")

                if "req_one_access" in tile.prefab_vars(idx):
                    key_list = [str(x) for x in tile.prefab_var(idx, 'req_one_access').keys()]
                    attr_list.append(f"req_one_access=list({','.join(key_list)})")
                    new_attrs.append(f"req_one_access=list({','.join(key_list)})")

                if "name" in tile.prefab_vars(idx):
                    name = tile.prefab_var(idx, "name")
                    if not name.endswith("bump") and not name.endswith("placement"):
                        attr_list.append(f"name=\"{name}\"")
                        new_attrs.append(f"name=\"{name}\"")

                if "broadcasting" in tile.prefab_vars(idx):
                    broadcasting = tile.prefab_var(idx, "broadcasting")
                    attr_list.append(f"broadcasting={broadcasting}")
                    new_attrs.append(f"broadcasting={broadcasting}")

                attrs = ";".join(sorted(attr_list))
                subpath = None

                # with no offsets, we're probably on a table or something,
                # just make it look like we are
                if pixel_x == 0 and pixel_y == 0:
                    subpath = "/directional/north"
                    new_attrs.append(f"pixel_y=0")

                if -50 < pixel_x < -10:
                    subpath = "/directional/west"
                elif 10 < pixel_x < 50:
                    subpath = "/directional/east"

                if -50 < pixel_y < -10:
                    subpath = "/directional/south"
                elif 10 < pixel_y < 50:
                    subpath = "/directional/north"

                if subpath is None:
                    print(f"Could not find subpath for {prefab_path=} {pixel_x=},{pixel_y=} (on {filepath.stem}@{coord})")
                else:
                    result_path = f"{prefab_path}{subpath}"
                    paths_to_check.add(result_path)
                    if new_attrs:
                        result_path = f"{result_path}{{{';'.join(sorted(new_attrs))}}}"
                    if attrs:
                        updatepaths_rules[f"{prefab_path}{{{attrs}}}"] = result_path
                    else:
                        bare_rules[f"{prefab_path}"] = result_path

    for path_to_check in paths_to_check:
        if path_to_check not in dme.types:
            print(f"invalid path {path_to_check}")

    with open("tools/UpdatePaths/scripts/XXXXX_intercom_offsets.txt", "w") as f:
        for key in sorted(updatepaths_rules):
            f.write(f"{key} : {updatepaths_rules[key]}\n")
        for key in sorted(bare_rules):
            f.write(f"{key} : {bare_rules[key]}\n")

