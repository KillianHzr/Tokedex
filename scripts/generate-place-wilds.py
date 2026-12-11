#!/usr/bin/env python3
"""Writes Sources/Tokedex/Core/Dungeon/PlaceWilds.generated.swift: the wild Pokémon of each v2 place, read from the
encounter tables PokéAPI keeps for the PokéAPI locations that scripts/dungeon-places/pokeapi-locations.tsv gives it,
every game version together, at the stage the games give them.

A place PokéAPI has nothing for, or nothing left after the filter below, is left out of the file: the app falls back to
the type theme of the place's bosses. Responses are cached in .scratch/pokeapi so a rerun does not ask again.

Run with `python3 -I scripts/generate-place-wilds.py` from the repository root.
"""
import csv
import json
import os
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor

API = "https://pokeapi.co/api/v2"
CACHE = ".scratch/pokeapi"
OUT = "Sources/Tokedex/Core/Dungeon/PlaceWilds.generated.swift"
LOCATIONS = "scripts/dungeon-places/pokeapi-locations.tsv"
AGENT = {"User-Agent": "Tokedex-place-wilds"}

# The place itself gives a Pokémon when it is met by walking, surfing, fishing, smashing rocks or shaking trees there,
# in grass, caves, bubbling water, hordes or SOS calls, whatever the game. The rest comes from something else than the
# place: static and scripted encounters, gifts, trades, the Poké Flute, the Devon Scope, the Squirt Bottle, Let's Go
# special spawns, honey trees, the Alola island scan, Max Raid dens and the Galar wanderers.
EXCLUDED_METHODS = {
    "static", "gift", "gift-egg", "npc-trade", "pokeflute", "devon-scope", "squirt-bottle", "overworld-special",
    "overworld-flying-special", "honey-tree", "island-scan", "max-raid", "wanderer",
}
# A condition leaves out its encounter when the player's own doing brings the Pokémon, not the place: the radios (a
# radio station plays it in), the Poké Radar, swarms and the second Game Boy Advance cartridge slot (a game inserted
# in the console). Any condition about an item, a trade, a party, a special encounter or what else was done in the game
# (`item-`, `trade-`, `other-`, `special-encounter-`) is the same kind.
EXCLUDED_CONDITIONS = {
    "radio-hoenn", "radio-sinnoh", "radar-on", "swarm-yes",
    "slot2-ruby", "slot2-sapphire", "slot2-emerald", "slot2-firered", "slot2-leafgreen",
}
EXCLUDED_CONDITION_PREFIXES = ("item-", "trade-", "other-", "special-encounter-")


def comes_from_place(detail):
    """An empty string when the encounter comes from the place, else the reason it does not."""
    if detail["method"]["name"] in EXCLUDED_METHODS:
        return detail["method"]["name"]
    for condition in (c["name"] for c in detail["condition_values"]):
        if condition in EXCLUDED_CONDITIONS or condition.startswith(EXCLUDED_CONDITION_PREFIXES):
            return condition
    return ""


def fetch(kind, name):
    path = f"{CACHE}/{kind}/{name}.json"
    if os.path.exists(path):
        with open(path) as f:
            return json.load(f)
    request = urllib.request.Request(f"{API}/{kind}/{name}", headers=AGENT)
    with urllib.request.urlopen(request, timeout=120) as response:
        data = json.load(response)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        json.dump(data, f)
    return data


def species_of(pokemon_url):
    """The species a PokéAPI Pokémon (a form included) belongs to."""
    pokemon_id = int(pokemon_url.rstrip("/").rsplit("/", 1)[1])
    if pokemon_id <= 1025:
        return pokemon_id
    return int(fetch("pokemon", pokemon_id)["species"]["url"].rstrip("/").rsplit("/", 1)[1])


def place_wilds(location_slugs, dropped):
    """The species a place's locations give, mapped to their stage: every species met in an encounter that comes from
    the place. `dropped` collects what the filter left out, by reason."""
    found = set()
    for slug in location_slugs:
        for area in fetch("location", slug)["areas"]:
            for encounter in fetch("location-area", area["name"])["pokemon_encounters"]:
                kept, reasons = False, set()
                for version in encounter["version_details"]:
                    for detail in version["encounter_details"]:
                        reason = comes_from_place(detail)
                        if reason == "":
                            kept = True
                        else:
                            reasons.add(reason)
                if kept:
                    found.add(species_of(encounter["pokemon"]["url"]))
                else:
                    for reason in reasons:
                        dropped.setdefault(reason, set()).add(encounter["pokemon"]["name"])
    return found


def is_legendary(species_id):
    species = fetch("pokemon-species", species_id)
    return species["is_legendary"] or species["is_mythical"]


def main():
    with open(LOCATIONS) as f:
        places = [(row["id"], [s for s in row["locations"].split(";") if s]) for row in csv.DictReader(f, delimiter="\t")]
    pool = ThreadPoolExecutor(8)
    slugs = sorted({s for _, ss in places for s in ss})
    locations = list(pool.map(lambda s: fetch("location", s), slugs))
    areas = sorted({a["name"] for location in locations for a in location["areas"]})
    list(pool.map(lambda a: fetch("location-area", a), areas))

    lines, dropped_by_place, missing = [], {}, []
    for place_id, location_slugs in places:
        dropped = dropped_by_place.setdefault(place_id, {})
        species = sorted(s for s in place_wilds(location_slugs, dropped) if not is_legendary(s))
        if species:
            lines.append(f"{place_id}|{','.join(map(str, species))}")
        else:
            missing.append(place_id)

    with open(OUT, "w") as f:
        f.write("// Generated by scripts/generate-place-wilds.py from PokéAPI. Do not edit.\n")
        f.write("// placeID|speciesID,speciesID,...\n\n")
        f.write("extension PlaceWilds {\n    static let table = \"\"\"\n")
        f.write("\n".join(lines))
        f.write("\n\"\"\"\n}\n")

    print(f"{len(lines)} places with wild Pokémon, {len(missing)} without: {', '.join(missing)}")
    for place_id, dropped in dropped_by_place.items():
        for reason, names in sorted(dropped.items()):
            print(f"{place_id}: left out ({reason}): {', '.join(sorted(names))}")


if __name__ == "__main__":
    main()
