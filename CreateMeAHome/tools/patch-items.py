"""Translate descriptive item names that were still identical to English."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets"

PATCHES = {
    ("aether", "fr_fr"): {
        "item.aether.aechor_petal": "Pétale d’aechor",
        "item.aether.blue_gummy_swet": "Swet gélatineux bleu",
        "item.aether.nature_staff": "Bâton de nature",
        "item.aether.pig_slayer": "Tueur de cochons",
        "item.aether.poison_dart": "Dard empoisonné",
        "item.aether.skyroot_hoe": "Houe en skyroot",
        "item.aether.valkyrie_hoe": "Houe de valkyrie",
        "item.aether.valkyrie_lance": "Lance de valkyrie",
        "item.aether.zanite_axe": "Hache en zanite",
        "item.aether.zanite_hoe": "Houe en zanite",
    },
    ("aether", "es_es"): {
        "item.aether.aechor_petal": "Pétalo de aechor",
        "item.aether.blue_gummy_swet": "Swet gomoso azul",
        "item.aether.nature_staff": "Bastón de naturaleza",
        "item.aether.pig_slayer": "Matacerdos",
        "item.aether.poison_dart": "Dardo venenoso",
        "item.aether.skyroot_hoe": "Azada de raicielo",
        "item.aether.valkyrie_hoe": "Azada de valquiria",
        "item.aether.valkyrie_lance": "Lanza de valquiria",
        "item.aether.zanite_axe": "Hacha de zanita",
        "item.aether.zanite_hoe": "Azada de zanita",
    },
    ("aquamirae", "fr_fr"): {
        "item.aquamirae.divider": "Diviseur",
        "item.aquamirae.fin": "Aileron",
        "item.aquamirae.fin_cutter": "Coupe-aileron",
        "item.aquamirae.maze_rose": "Rose du labyrinthe",
        "item.minecraft.potion.effect.spectral_potion": "Potion spectrale",
    },
    ("aquamirae", "es_es"): {
        "item.aquamirae.divider": "Divisor",
        "item.aquamirae.fin": "Aleta",
        "item.aquamirae.fin_cutter": "Cortaaletas",
        "item.aquamirae.maze_rose": "Rosa del laberinto",
        "item.minecraft.potion.effect.spectral_potion": "Poción espectral",
    },
    ("bakery", "fr_fr"): {"item.bakery.toast": "Pain grillé"},
    ("bakery", "es_es"): {"item.bakery.donut": "Rosquilla", "item.bakery.toast": "Tostada"},
    ("cmh", "fr_fr"): {"item.cmh.grass_seeds": "Graines d’herbe"},
    ("cmh", "es_es"): {"item.cmh.grass_seeds": "Semillas de césped"},
    ("createdeco", "es_es"): {"item.createdeco.netherite_coin": "Moneda de netherita"},
    ("handcrafted", "fr_fr"): {"item.handcrafted.hammer": "Marteau"},
    ("handcrafted", "es_es"): {"item.handcrafted.hammer": "Martillo"},
    ("naturalist", "fr_fr"): {
        "item.naturalist.bug_net": "Filet à insectes",
        "item.naturalist.bushmeat": "Viande de brousse",
    },
    ("naturalist", "es_es"): {
        "item.minecraft.tipped_arrow.effect.glowing": "Flecha de resplandor",
        "item.naturalist.bug_net": "Red para insectos",
        "item.naturalist.bushmeat": "Carne de caza",
    },
    ("natures_spirit", "es_es"): {"item.natures_spirit.olives": "Aceitunas"},
    ("nethersdelight", "fr_fr"): {
        "item.nethersdelight.ground_strider": "Strider terrestre",
        "item.nethersdelight.propelpearl": "Perle de propulsion",
    },
    ("nethersdelight", "es_es"): {
        "item.nethersdelight.ground_strider": "Strider terrestre",
        "item.nethersdelight.propelpearl": "Perla propulsora",
    },
    ("oceansdelight", "fr_fr"): {
        "item.oceansdelight.guardian": "Gardien",
        "item.oceansdelight.guardian_tail": "Queue de gardien",
    },
    ("oceansdelight", "es_es"): {"item.oceansdelight.fugu_roll": "Rouleau de fugu"},
    ("regions_unexplored", "es_es"): {"item.regions_unexplored.palm_boat": "Barca de palmera"},
    ("supplementaries", "fr_fr"): {
        "item.supplementaries.pancake_disc": "Crêpe",
        "item.supplementaries.way_sign": "%s : panneau directionnel",
    },
    ("supplementaries", "es_es"): {
        "item.supplementaries.pancake_disc": "Tortita",
        "item.supplementaries.way_sign": "Señal de camino de %s",
    },
}

for (namespace, locale), values in PATCHES.items():
    path = ASSETS / namespace / "lang" / f"{locale}.json"
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    data.update(values)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

print("patched", sum(len(values) for values in PATCHES.values()), "item names")
