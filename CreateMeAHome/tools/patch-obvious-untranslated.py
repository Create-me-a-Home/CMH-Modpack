"""Second-pass cleanup for visible strings that were accidentally left in English."""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets"

PATCHES = {
    ("aether", "fr_fr"): {
        "gui.aether.book_of_lore.of_lore": "du savoir",
        "item.aether.aechor_plant_spawn_egg": "Œuf d’apparition de plante aechor",
        "item.aether.aerbunny_spawn_egg": "Œuf d’apparition d’aerbunny",
        "item.aether.mimic_spawn_egg": "Œuf d’apparition de mimic",
        "item.aether.moa_spawn_egg": "Œuf d’apparition de moa",
    },
    ("aether", "es_es"): {
        "dimension.aether.the_aether": "El Aether",
    },
    ("aquamirae", "fr_fr"): {
        "advancements.aquamirae.consume_poseidons_breakfast.title": "Pouvoir de la mer",
        "advancements.aquamirae.obtain_rune_of_the_storm.title": "Cœur de la tempête",
        "entity.aquamirae.captain_cornelia": "§dFantôme du capitaine Cornelia",
    },
    ("aquamirae", "es_es"): {
        "filled_map.aquamirae.outpost": "§fCarte de l’avant-poste du labyrinthe de glace",
        "filled_map.aquamirae.shelter": "§eCarte de l’abri du labyrinthe de glace",
        "filled_map.aquamirae.ship": "§fCarte du navire du labyrinthe de glace",
    },
    ("candlelight", "fr_fr"): {
        "advancement.candlelight.use_pan_on_tool_rack": "Poêle et musique",
        "block.candlelight.acacia_big_table": "Grande table en acacia",
        "block.candlelight.jungle_table": "Table en acajou",
    },
    ("cmh", "fr_fr"): {
        "cmh.advancement.mastery.home_after_dragon.description": "On est chez soi quand…",
        "cmh.advancement.mastery.home_after_dragon.title": "On est chez soi quand…",
    },
    ("cmh", "es_es"): {
        "cmh.advancement.mastery.create.description": "Domina Create",
        "cmh.advancement.mastery.home.title": "Maestro del hogar",
        "cmh.quest.dimensions.le_garde_du_bastion.title": "El guardián del bastión",
        "cmh.quest.dimensions.le_nether_classique.description": "Atraviesa los páramos del Nether.",
        "cmh.quest.exploration.sous_l_orage.description": "Quédate fuera durante una tormenta y continúa tu viaje",
        "cmh.quest.exploration.sous_l_orage.description_completed": "Bajo la tormenta — completado.",
        "cmh.quest.exploration.sous_la_canopee.description": "Descubre una jungla.",
        "cmh.quest.mastery.ingenieur_create.objective.0": "Dominar Create",
        "cmh.quest.mastery.maitre_du_foyer.title": "Maestro del hogar",
    },
    ("create", "fr_fr"): {
        "tag.block.create.table_cloths": "Nappes",
        "tag.item.create.table_cloths": "Nappes",
    },
    ("farmersdelight", "fr_fr"): {
        "farmersdelight.advancement.master_chef": "Maître cuisinier",
        "farmersdelight.advancement.root": "Les délices du fermier",
        "itemGroup.farmersdelight": "Les délices du fermier",
    },
    ("farmersdelight", "es_es"): {
        "config.farmersdelight.settings.richSoilBoostChance": "Chance d’amélioration du sol riche",
        "farmersdelight.advancement.master_chef": "Maestro de cocina",
        "farmersdelight.advancement.root": "Las delicias del granjero",
        "itemGroup.farmersdelight": "Las delicias del granjero",
    },
    ("herbalbrews", "es_es"): {
        "herbalbrews.advancement.dry_2": "Una historia de té negro",
        "herbalbrews.advancement.tea_kettle": "Hora del té",
    },
    ("nethersdelight", "fr_fr"): {
        "nethersdelight.itemGroup.main": "Les délices du Nether",
    },
    ("regions_unexplored", "fr_fr"): {
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_CHALK_CLIFFS": "Activer les falaises de craie",
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_CLOVER_PLAINS": "Activer les plaines de trèfles",
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_FEN": "Activer les marais",
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_GRAVEL_BEACH": "Activer les plages de gravier",
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_HIGHLAND_FIELDS": "Activer les hautes prairies",
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_MAGNOLIA_WOODLAND": "Activer les bois de magnolias",
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_OLD_GROWTH_BAYOU": "Activer les bayous anciens",
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_OUTBACK": "Activer l’Outback",
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_ROCKY_REEF": "Activer les récifs rocheux",
        "config.regions_unexplored.biomeToggles.overworldBiomes.TOGGLE_STEPPE": "Activer les steppes",
        "config.regions_unexplored.worldGenOptions": "Options de génération du monde",
        "config.regions_unexplored.worldGenOptions.surfaceRules.TOGGLE_CUSTOM_DIRTS": "Activer les terres personnalisées",
    },
    ("supplementaries", "fr_fr"): {
        "enchantment.supplementaries.lumisene_fire_aspect": "Aspect de feu à lumisène",
        "tag.item.supplementaries.wattle_and_daub": "Torchis",
    },
    ("supplementaries", "es_es"): {
        "tag.item.supplementaries.wattle_and_daub": "Adobe y entramado",
    },
}

NATURALIST = {
    "fr_fr": {
        "naturalist.midnightconfig.birdRemoved": "§7Supprimer l’oiseau",
        "naturalist.midnightconfig.bluejaySpawnWeight": "§9Poids d’apparition du geai bleu",
        "naturalist.midnightconfig.duckRemoved": "§7Supprimer le canard",
        "naturalist.midnightconfig.robinSpawnWeight": "§9Poids d’apparition du rouge-gorge",
        "naturalist.subtitles.entity.alligator.death": "L’alligator meurt",
        "naturalist.subtitles.entity.alligator.hurt": "L’alligator souffre",
        "naturalist.subtitles.entity.alligator.ambient": "L’alligator mugit",
        "naturalist.subtitles.entity.alligator.ambient_baby": "Le bébé alligator pépie",
        "naturalist.subtitles.entity.bass.flop": "Le bar frétille",
        "naturalist.subtitles.entity.bird.ambient_bluejay": "Le geai bleu pépie",
        "naturalist.subtitles.entity.bird.ambient_canary": "Le canari pépie",
        "naturalist.subtitles.entity.bird.ambient_cardinal": "Le cardinal pépie",
        "naturalist.subtitles.entity.bird.ambient_robin": "Le rouge-gorge pépie",
        "naturalist.subtitles.entity.bird.death": "L’oiseau meurt",
        "naturalist.subtitles.entity.bird.eat": "L’oiseau mange",
        "naturalist.subtitles.entity.bird.hurt": "L’oiseau souffre",
        "naturalist.subtitles.entity.bird.fly": "L’oiseau voltige",
        "naturalist.subtitles.entity.boar.ambient": "Le sanglier grogne",
        "naturalist.subtitles.entity.boar.death": "Le sanglier meurt",
        "naturalist.subtitles.entity.boar.hurt": "Le sanglier souffre",
        "naturalist.subtitles.entity.catfish.flop": "Le poisson-chat frétille",
        "naturalist.subtitles.entity.deer.ambient": "Le cerf grogne",
        "naturalist.subtitles.entity.deer.ambient_baby": "Le faon bêle",
        "naturalist.subtitles.entity.deer.hurt": "Le cerf souffre",
        "naturalist.subtitles.entity.deer.hurt_baby": "Le faon souffre",
        "naturalist.subtitles.entity.duck.ambient": "Le canard cancane",
        "naturalist.subtitles.entity.duck.ambient_baby": "Le caneton cancane",
        "naturalist.subtitles.entity.duck.death": "Le canard meurt",
        "naturalist.subtitles.entity.duck.death_baby": "Le caneton meurt",
        "naturalist.subtitles.entity.duck.hurt": "Le canard souffre",
        "naturalist.subtitles.entity.duck.hurt_baby": "Le caneton souffre",
        "naturalist.subtitles.entity.elephant.hurt": "L’éléphant souffre",
        "naturalist.subtitles.entity.elephant.ambient": "L’éléphant barrît",
        "naturalist.subtitles.entity.firefly.death": "La luciole meurt",
        "naturalist.subtitles.entity.firefly.hurt": "La luciole souffre",
        "naturalist.subtitles.entity.firefly.hide": "La luciole se cache",
        "naturalist.subtitles.entity.dragonfly.loop": "La libellule vrombit",
        "naturalist.subtitles.entity.giraffe.ambient": "La girafe souffle",
        "naturalist.subtitles.entity.hippo.ambient": "L’hippopotame grogne",
        "naturalist.subtitles.entity.hippo.hurt": "L’hippopotame souffre",
        "naturalist.subtitles.entity.lion.ambient": "Le lion grogne",
        "naturalist.subtitles.entity.lion.hurt": "Le lion souffre",
        "naturalist.subtitles.entity.lion.roar": "Le lion rugit",
        "naturalist.subtitles.entity.rhino.ambient": "Le rhinocéros grogne",
        "naturalist.subtitles.entity.rhino.ambient_baby": "Le bébé rhinocéros roucoule",
        "naturalist.subtitles.entity.rhino.scrape": "Le rhinocéros racle le sol",
        "naturalist.subtitles.entity.snail.crush": "L’escargot s’écrase",
        "naturalist.subtitles.entity.snail.move": "L’escargot avance lentement",
        "naturalist.subtitles.entity.snake.hiss": "Le serpent siffle",
        "naturalist.subtitles.entity.snake.hurt": "Le serpent souffre",
        "naturalist.subtitles.entity.snake.rattle": "Le serpent fait vibrer sa sonnette",
        "naturalist.subtitles.entity.vulture.death": "Le vautour meurt",
        "naturalist.subtitles.entity.vulture.hurt": "Le vautour souffre",
        "naturalist.subtitles.entity.vulture.ambient": "Le vautour croasse",
        "naturalist.subtitles.entity.zebra.ambient": "Le zèbre brait",
        "naturalist.subtitles.entity.zebra.angry": "Le zèbre hennit",
        "naturalist.subtitles.entity.zebra.breathe": "Le zèbre respire",
        "naturalist.subtitles.entity.zebra.death": "Le zèbre meurt",
        "naturalist.subtitles.entity.zebra.eat": "Le zèbre mange",
        "naturalist.subtitles.entity.zebra.hurt": "Le zèbre souffre",
        "naturalist.subtitles.entity.zebra.jump": "Le zèbre saute",
        "naturalist.subtitles.item.bucket.empty_snail": "Le seau vide l’escargot",
        "naturalist.subtitles.item.bucket.fill_snail": "Escargot ramassé",
    },
    "es_es": {
        "naturalist.midnightconfig.birdRemoved": "§7Eliminar pájaro",
        "naturalist.midnightconfig.dragonflyRemoved": "§7Eliminar libélula",
        "naturalist.midnightconfig.duckRemoved": "§7Eliminar pato",
        "naturalist.midnightconfig.lionRemoved": "§7Eliminar león",
        "naturalist.subtitles.entity.giraffe.ambient": "La jirafa respira",
        "naturalist.subtitles.entity.hippo.ambient": "El hipopótamo gruñe",
        "naturalist.subtitles.entity.hippo.hurt": "El hipopótamo sufre",
        "naturalist.subtitles.entity.zebra.breathe": "La cebra respira",
        "naturalist.subtitles.entity.zebra.death": "La cebra muere",
        "naturalist.subtitles.entity.zebra.eat": "La cebra come",
        "naturalist.subtitles.entity.zebra.jump": "La cebra salta",
        "naturalist.subtitles.entity.zebra.angry": "La cebra relincha",
        "naturalist.subtitles.item.bucket.empty_snail": "El cubo vacía al caracol",
        "naturalist.subtitles.item.bucket.fill_snail": "Caracol recogido",
    },
}

for (namespace, locale), values in PATCHES.items():
    path = ASSETS / namespace / "lang" / f"{locale}.json"
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    data.update(values)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

for locale, values in NATURALIST.items():
    path = ASSETS / "naturalist" / "lang" / f"{locale}.json"
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    data.update(values)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

print("patched", sum(len(v) for v in PATCHES.values()) + sum(len(v) for v in NATURALIST.values()), "values")
