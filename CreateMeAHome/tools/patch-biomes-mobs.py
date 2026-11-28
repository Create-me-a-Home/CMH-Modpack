"""Translate descriptive biome and mob names left in English."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets"

PATCHES = {
    ("aether", "fr_fr"): {
        "entity.aether.aerbunny": "Aéro-lapin",
        "entity.aether.aechor_plant": "Plante aechor",
        "entity.aether.aerwhale": "Baleine céleste",
        "entity.aether.blue_swet": "Swet bleu",
        "entity.aether.cloud_crystal": "Cristal de nuage",
        "entity.aether.cloud_minion": "Serviteur des nuages",
        "entity.aether.cockatrice": "Cocatrix",
        "entity.aether.poison_dart": "Dard empoisonné",
        "entity.aether.sentry": "Sentinelle",
        "entity.aether.sun_spirit": "Esprit solaire",
        "entity.aether.valkyrie": "Valkyrie",
        "entity.aether.phyg": "Cochon volant",
        "entity.aether.sheepuff": "Mouton-ballon",
        "entity.aether.zephyr_snowball": "Boule de neige de Zephyr",
    },
    ("aether", "es_es"): {
        "entity.aether.aerbunny": "Aero-conejo",
        "entity.aether.aechor_plant": "Planta aechor",
        "entity.aether.aerwhale": "Ballena aérea",
        "entity.aether.blue_swet": "Swet azul",
        "entity.aether.cloud_crystal": "Cristal de nube",
        "entity.aether.cloud_minion": "Esbirro de nube",
        "entity.aether.cockatrice": "Cocatriz",
        "entity.aether.mimic": "Mímico",
        "entity.aether.poison_dart": "Dardo venenoso",
        "entity.aether.sentry": "Centinela",
        "entity.aether.sheepuff": "Sheepuff",
        "entity.aether.sun_spirit": "Espíritu solar",
        "entity.aether.valkyrie": "Valquiria",
        "entity.aether.phyg": "Cerdo volador",
        "entity.aether.sheepuff": "Oveja-globo",
        "entity.aether.zephyr_snowball": "Bola de nieve de Zephyr",
    },
    ("aquamirae", "fr_fr"): {
        "entity.aquamirae.golden_moth": "§ePapillon doré",
        "entity.aquamirae.maw": "Gueule",
        "entity.aquamirae.maze_rose": "Rose du labyrinthe",
    },
    ("aquamirae", "es_es"): {
        "entity.aquamirae.golden_moth": "§ePolilla dorada",
        "entity.aquamirae.maw": "Fauces",
        "entity.aquamirae.maze_rose": "Rosa del laberinto",
    },
    ("meadow", "fr_fr"): {"entity.meadow.rocky_sheep": "Mouton des rochers"},
    ("meadow", "es_es"): {"entity.meadow.rocky_sheep": "Oveja rocosa"},
    ("naturalist", "fr_fr"): {
        "entity.naturalist.alligator": "Alligator",
        "entity.naturalist.lion": "Lion",
    },
    ("naturalist", "es_es"): {
        "entity.naturalist.boar": "Jabalí",
        "entity.naturalist.cardinal": "Cardenal",
        "item.naturalist.boar_spawn_egg": "Huevo de aparición de jabalí",
    },
    ("natures_spirit", "fr_fr"): {"biome.natures_spirit.chaparral": "Chaparral"},
    ("natures_spirit", "es_es"): {
        "biome.natures_spirit.chaparral": "Chaparral",
        "biome.natures_spirit.tundra": "Tundra",
    },
    ("regions_unexplored", "fr_fr"): {
        "biome.regions_unexplored.alpha_grove": "Bosquet alpha",
        "biome.regions_unexplored.bayou": "Bayou",
        "biome.regions_unexplored.clover_plains": "Plaines de trèfles",
        "biome.regions_unexplored.fen": "Marais",
        "biome.regions_unexplored.grassy_beach": "Plage herbeuse",
        "biome.regions_unexplored.gravel_beach": "Plage de gravier",
        "biome.regions_unexplored.magnolia_woodland": "Bois de magnolias",
        "biome.regions_unexplored.outback": "Outback",
        "biome.regions_unexplored.prairie": "Prairie",
        "biome.regions_unexplored.prismachasm": "Prismachasme",
        "biome.regions_unexplored.redstone_abyss": "Abysse redstonien",
        "biome.regions_unexplored.steppe": "Steppe",
    },
    ("regions_unexplored", "es_es"): {
        "biome.regions_unexplored.alpha_grove": "Arboleda alfa",
        "biome.regions_unexplored.bayou": "Bayú",
        "biome.regions_unexplored.blackstone_basin": "Cuenca de piedra negra",
        "biome.regions_unexplored.blackwood_taiga": "Taiga de madera negra",
        "biome.regions_unexplored.boreal_taiga": "Taiga boreal",
        "biome.regions_unexplored.chalk_cliffs": "Acantilados de creta",
        "biome.regions_unexplored.clover_plains": "Llanuras de tréboles",
        "biome.regions_unexplored.fen": "Ciénaga",
        "biome.regions_unexplored.hyacinth_deeps": "Profundidades de jacinto",
        "biome.regions_unexplored.icy_heights": "Alturas heladas",
        "biome.regions_unexplored.magnolia_woodland": "Bosque de magnolias",
        "biome.regions_unexplored.marsh": "Pantano",
        "biome.regions_unexplored.prismachasm": "Prismacisma",
        "biome.regions_unexplored.redstone_abyss": "Abismo redstoniano",
        "biome.regions_unexplored.rocky_meadow": "Pradera rocosa",
        "biome.regions_unexplored.rocky_reef": "Arrecife rocoso",
    },
    ("vinery", "fr_fr"): {"entity.vinery.mule": "Mule"},
    ("vinery", "es_es"): {"entity.vinery.mule": "Mula"},
}

for (namespace, locale), values in PATCHES.items():
    path = ASSETS / namespace / "lang" / f"{locale}.json"
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    data.update(values)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

print("patched", sum(len(values) for values in PATCHES.values()), "biome/mob values")
