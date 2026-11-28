"""Polish biome, mob and spawn-egg names across the pack."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets"

PATCHES = {
    ("aether", "fr_fr"): {
        "entity.aether.cold_parachute": "Parachute glacé",
        "entity.aether.enchanted_dart": "Fléchette enchantée",
        "entity.aether.fire_minion": "Serviteur de feu",
        "entity.aether.floating_block": "Bloc flottant",
        "entity.aether.flying_cow": "Vache volante",
        "entity.aether.golden_dart": "Fléchette dorée",
        "entity.aether.golden_parachute": "Parachute doré",
        "entity.aether.golden_swet": "Swet doré",
        "entity.aether.hammer_projectile": "Projectile de marteau",
        "entity.aether.lightning_knife": "Couteau foudroyant",
        "entity.aether.poison_needle": "Aiguille empoisonnée",
        "entity.aether.slider": "Glisseur",
        "entity.aether.tnt_present": "Cadeau de TNT",
        "entity.aether.valkyrie_queen": "Reine valkyrie",
        "itemGroup.aether.spawn_eggs": "Œufs d’apparition de l’Aether",
    },
    ("aether", "es_es"): {
        "entity.aether.cold_parachute": "Paracaídas helado",
        "entity.aether.enchanted_dart": "Dardo encantado",
        "entity.aether.golden_dart": "Dardo dorado",
        "entity.aether.golden_parachute": "Paracaídas dorado",
        "entity.aether.hammer_projectile": "Proyectil de martillo",
        "entity.aether.lightning_knife": "Cuchillo de relámpago",
        "entity.aether.poison_needle": "Aguja venenosa",
        "entity.aether.slider": "Deslizador",
        "entity.aether.tnt_present": "Regalo de TNT",
        "entity.aether.valkyrie_queen": "Reina valquiria",
    },
    ("aquamirae", "fr_fr"): {
        "entity.aquamirae.poisoned_chakra": "Chakra empoisonné",
        "entity.aquamirae.spinefish": "Poisson-épine",
    },
    ("aquamirae", "es_es"): {
        "entity.aquamirae.captain_cornelia": "§dFantasma de la capitana Cornelia",
        "entity.aquamirae.poisoned_chakra": "Chakra envenenado",
        "entity.aquamirae.spinefish": "Pez espinoso",
    },
    ("meadow", "fr_fr"): {
        "entity.meadow.pine_boat": "Bateau en pin",
        "entity.meadow.pine_chest_boat": "Bateau en pin avec coffre",
        "entity.meadow.wooly_sheep": "Mouton laineux",
    },
    ("meadow", "es_es"): {
        "entity.meadow.pine_boat": "Barca de pino",
        "entity.meadow.pine_chest_boat": "Barca de pino con cofre",
        "entity.meadow.wooly_sheep": "Oveja lanuda",
    },
    ("naturalist", "fr_fr"): {
        "entity.naturalist.lizard_tail": "Queue de lézard",
    },
    ("naturalist", "es_es"): {
        "entity.naturalist.lizard_tail": "Cola de lagarto",
    },
    ("natures_spirit", "fr_fr"): {
        "biome.natures_spirit.floral_ridges": "Crêtes fleuries",
        "biome.natures_spirit.lively_dunes": "Dunes animées",
        "biome.natures_spirit.marigold_meadows": "Prairies de soucis",
        "biome.natures_spirit.prairie": "Prairie",
        "biome.natures_spirit.sugi_forest": "Forêt de cryptomérias",
    },
    ("natures_spirit", "es_es"): {
        "biome.natures_spirit.floral_ridges": "Crestas floridas",
        "biome.natures_spirit.lively_dunes": "Dunas vivaces",
        "biome.natures_spirit.prairie": "Pradera",
    },
    ("regions_unexplored", "fr_fr"): {
        "biome.regions_unexplored.barley_fields": "Champs d’orge",
        "biome.regions_unexplored.chalk_cliffs": "Falaises de craie",
        "biome.regions_unexplored.cold_boreal_taiga": "Taïga boréale froide",
        "biome.regions_unexplored.frozen_pine_taiga": "Taïga de pins gelée",
        "biome.regions_unexplored.highland_fields": "Champs d’altitude",
        "biome.regions_unexplored.maple_forest": "Forêt d’érables",
        "biome.regions_unexplored.mauve_hills": "Collines mauves",
        "biome.regions_unexplored.pine_taiga": "Taïga de pins",
        "biome.regions_unexplored.redstone_caves": "Grottes de redstone",
        "biome.regions_unexplored.sparse_redwoods": "Forêt clairsemée de séquoias",
    },
    ("regions_unexplored", "es_es"): {
        "biome.regions_unexplored.barley_fields": "Campos de cebada",
        "biome.regions_unexplored.cold_boreal_taiga": "Taiga boreal fría",
        "biome.regions_unexplored.frozen_pine_taiga": "Taiga de pinos helada",
        "biome.regions_unexplored.highland_fields": "Campos de las tierras altas",
        "biome.regions_unexplored.maple_forest": "Bosque de arces",
        "biome.regions_unexplored.mauve_hills": "Colinas malva",
        "biome.regions_unexplored.pine_taiga": "Taiga de pinos",
        "biome.regions_unexplored.redstone_caves": "Cuevas de redstone",
        "biome.regions_unexplored.sparse_redwoods": "Bosque disperso de secuoyas",
    },
    ("supplementaries", "es_es"): {
        "entity.supplementaries.brick_projectile": "Proyectil de ladrillo",
        "entity.supplementaries.cannonball": "Bala de cañón",
        "entity.supplementaries.falling_ash": "Ceniza que cae",
        "entity.supplementaries.falling_lantern": "Farol que cae",
        "entity.supplementaries.falling_urn": "Urna que cae",
        "entity.supplementaries.rope_arrow": "Flecha con cuerda",
        "entity.supplementaries.slimeball_projectile": "Proyectil de bola de slime",
        "entity.supplementaries.slingshot_projectile": "Proyectil de tirachinas",
        "entity.supplementaries.throwable_brick": "Proyectil de ladrillo",
    },
    ("vinery", "es_es"): {
        "entity.minecraft.villager.vinery.winemaker": "Enólogo",
        "entity.minecraft.villager.winemaker": "Enólogo",
        "entity.vinery.dark_cherry_boat": "Barca de cerezo oscuro",
        "entity.vinery.dark_cherry_chest_boat": "Barca de cerezo oscuro con cofre",
        "entity.vinery.wandering_winemaker": "Enólogo errante",
    },
}

for (namespace, locale), values in PATCHES.items():
    path = ASSETS / namespace / "lang" / f"{locale}.json"
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    data.update(values)

    # Keep every spawn egg consistent with the translated entity name.
    for key in list(data):
        if not key.startswith("item.") or not key.endswith("_spawn_egg"):
            continue
        parts = key.split(".")
        if len(parts) < 3:
            continue
        entity_id = parts[-1][:-10]
        entity_key = f"entity.{parts[1]}.{entity_id}"
        if entity_key not in data:
            continue
        name = data[entity_key]
        name = name[:1].lower() + name[1:]
        if locale == "fr_fr":
            article = "d’" if name[:1] in "aeiouyhàâäéèêëîïôöùûüœ" else "de "
            data[key] = f"Œuf d’apparition {article}{name}"
        else:
            data[key] = f"Huevo de aparición de {name}"

    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

print("polished", sum(len(values) for values in PATCHES.values()), "explicit names")
