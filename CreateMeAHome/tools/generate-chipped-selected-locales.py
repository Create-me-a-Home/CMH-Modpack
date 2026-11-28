"""Generate the useful, non-block Chipped translations.

Chipped contains thousands of purely decorative block variants.  This keeps
the translations focused on its visible workstation UI and item tags, where
English text is otherwise especially noticeable in-game.
"""

from __future__ import annotations

import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
LANG = ROOT / "resourcepacks" / "Create Me a Home Overrides" / "assets" / "chipped" / "lang"
EN = json.loads((LANG / "en_us.json").read_text(encoding="utf-8"))

EXACT = {
    "fr_fr": {
        "block.chipped.anguished_carved_pumpkin": "Citrouille sculptée angoissée",
        "block.chipped.anguished_jack_o_lantern": "Citrouille-lanterne angoissée",
        "block.chipped.autumnkin": "Citrouille d’automne",
        "block.chipped.bad_time_carved_pumpkin": "Citrouille sculptée de mauvais augure",
        "block.chipped.bad_time_jack_o_lantern": "Citrouille-lanterne de mauvais augure",
        "block.chipped.creepy_carved_pumpkin": "Citrouille sculptée inquiétante",
        "block.chipped.creepy_jack_o_lantern": "Citrouille-lanterne inquiétante",
        "block.chipped.lumpkin": "Citrouille bosselée",
        "block.chipped.overgrown_autumnkin": "Citrouille d’automne envahie",
        "block.chipped.overgrown_lumpkin": "Citrouille bosselée envahie",
        "block.chipped.overgrown_pimpkin": "Citrouille chic envahie",
        "block.chipped.overgrown_pumpkin": "Citrouille envahie",
        "block.chipped.pimpkin": "Citrouille chic",
        "block.chipped.spooky_carved_pumpkin": "Citrouille sculptée effrayante",
        "block.chipped.spooky_jack_o_lantern": "Citrouille-lanterne effrayante",
        "block.chipped.alchemy_bench": "Table d’alchimie",
        "block.chipped.botanist_workbench": "Établi du botaniste",
        "block.chipped.carpenters_table": "Établi du menuisier",
        "block.chipped.glassblower": "Souffleur de verre",
        "block.chipped.loom_table": "Métier à tisser",
        "block.chipped.mason_table": "Table du maçon",
        "block.chipped.tinkering_table": "Table de bricolage",
        "container.chipped.alchemy_bench": "Table d’alchimie",
        "container.chipped.botanist_workbench": "Établi du botaniste",
        "container.chipped.carpenters_table": "Établi du menuisier",
        "container.chipped.glassblower": "Établi du souffleur de verre",
        "container.chipped.loom_table": "Établi du berger",
        "container.chipped.mason_table": "Établi du maçon",
        "container.chipped.tinkering_table": "Table de bricolage",
        "itemGroup.chipped.main": "Chipped",
        "text.chipped.craft": "Fabriquer",
        "text.chipped.craft_all": "Tout fabriquer",
        "text.chipped.horizontal": "Horizontal",
        "text.chipped.preview": "Aperçu",
        "text.chipped.single": "Un seul",
        "text.chipped.two_by_two": "Deux par deux",
        "text.chipped.vertical": "Vertical",
    },
    "es_es": {
        "block.chipped.anguished_carved_pumpkin": "Calabaza tallada angustiada",
        "block.chipped.anguished_jack_o_lantern": "Calabaza-linterna angustiada",
        "block.chipped.autumnkin": "Calabaza otoñal",
        "block.chipped.bad_time_carved_pumpkin": "Calabaza tallada de mal agüero",
        "block.chipped.bad_time_jack_o_lantern": "Calabaza-linterna de mal agüero",
        "block.chipped.creepy_carved_pumpkin": "Calabaza tallada inquietante",
        "block.chipped.creepy_jack_o_lantern": "Calabaza-linterna inquietante",
        "block.chipped.lumpkin": "Calabaza abultada",
        "block.chipped.overgrown_autumnkin": "Calabaza otoñal cubierta de maleza",
        "block.chipped.overgrown_lumpkin": "Calabaza abultada cubierta de maleza",
        "block.chipped.overgrown_pimpkin": "Calabaza elegante cubierta de maleza",
        "block.chipped.overgrown_pumpkin": "Calabaza cubierta de maleza",
        "block.chipped.pimpkin": "Calabaza elegante",
        "block.chipped.spooky_carved_pumpkin": "Calabaza tallada espeluznante",
        "block.chipped.spooky_jack_o_lantern": "Calabaza-linterna espeluznante",
        "block.chipped.alchemy_bench": "Mesa de alquimia",
        "block.chipped.botanist_workbench": "Mesa de trabajo del botánico",
        "block.chipped.carpenters_table": "Mesa del carpintero",
        "block.chipped.glassblower": "Soplador de vidrio",
        "block.chipped.loom_table": "Telar",
        "block.chipped.mason_table": "Mesa del cantero",
        "block.chipped.tinkering_table": "Mesa de bricolaje",
        "container.chipped.alchemy_bench": "Mesa de alquimia",
        "container.chipped.botanist_workbench": "Mesa de trabajo del botánico",
        "container.chipped.carpenters_table": "Mesa de trabajo del carpintero",
        "container.chipped.glassblower": "Mesa de trabajo del soplador de vidrio",
        "container.chipped.loom_table": "Mesa de trabajo del pastor",
        "container.chipped.mason_table": "Mesa de trabajo del cantero",
        "container.chipped.tinkering_table": "Mesa de bricolaje",
        "itemGroup.chipped.main": "Chipped",
        "text.chipped.craft": "Fabricar",
        "text.chipped.craft_all": "Fabricar todo",
        "text.chipped.horizontal": "Horizontal",
        "text.chipped.preview": "Vista previa",
        "text.chipped.single": "Individual",
        "text.chipped.two_by_two": "Dos por dos",
        "text.chipped.vertical": "Vertical",
    },
}

WORDS = {
    "fr_fr": {
        "acacia": "acacia", "ancient": "ancien", "andesite": "andésite", "barrel": "tonneau", "basalt": "basalte",
        "birch": "bouleau", "black": "noir", "blue": "bleu", "bone": "os", "bookshelf": "bibliothèque",
        "bricks": "briques", "brown": "brun", "carpet": "tapis", "cherry": "cerisier", "clay": "argile",
        "coal": "charbon", "cobblestone": "pierres", "concrete": "béton", "crimson": "carmin", "crying": "des pleurs",
        "cyan": "cyan", "dark": "sombre", "deepslate": "ardoise des abîmes", "diamond": "diamant", "diorite": "diorite",
        "dirt": "terre", "door": "porte", "doors": "portes", "dripstone": "spéléothème", "emerald": "émeraude",
        "end": "de l’End", "exposed": "exposé", "glass": "verre", "glazed": "émaillé", "gold": "or", "granite": "granite",
        "gravel": "gravier", "gray": "gris", "green": "vert", "hay": "foin", "ice": "glace", "iron": "fer",
        "jungle": "acajou", "lantern": "lanterne", "lapis": "lapis-lazuli", "leaves": "feuilles", "light": "clair",
        "lime": "citron vert", "log": "bûche", "logs": "bûches", "magenta": "magenta", "magma": "magma",
        "mangrove": "palétuvier", "melon": "pastèque", "moss": "mousse", "mud": "boue", "mushroom": "champignon",
        "nether": "du Nether", "netherrack": "netherrack", "netherite": "netherite", "oak": "chêne", "obsidian": "obsidienne",
        "orange": "orange", "packed": "compactée", "pink": "rose", "planks": "planches", "pointed": "pointu",
        "prismarine": "prismarine", "pumpkin": "citrouille", "purple": "violet", "purpur": "purpur", "quartz": "quartz",
        "raw": "brut", "red": "rouge", "redstone": "redstone", "sand": "sable", "sandstone": "grès", "sea": "mer",
        "soul": "des âmes", "spruce": "sapin", "stone": "pierre", "stripped": "écorcée", "terracotta": "terre cuite",
        "torch": "torche", "trapdoor": "trappe", "tuff": "tuf", "vine": "liane", "warped": "distordue", "white": "blanc",
        "wool": "laine", "yellow": "jaune", "blocks": "blocs", "block": "bloc", "panes": "vitres", "pane": "vitre",
        "planks": "planches", "doors": "portes", "trapdoors": "trappes", "leaves": "feuilles", "logs": "bûches",
    },
    "es_es": {
        "acacia": "acacia", "ancient": "antiguo", "andesite": "andesita", "barrel": "barril", "basalt": "basalto",
        "birch": "abedul", "black": "negro", "blue": "azul", "bone": "hueso", "bookshelf": "estantería",
        "bricks": "ladrillos", "brown": "marrón", "carpet": "alfombra", "cherry": "cerezo", "clay": "arcilla",
        "coal": "carbón", "cobblestone": "piedra", "concrete": "hormigón", "crimson": "carmesí", "crying": "llorosa",
        "cyan": "cian", "dark": "oscuro", "deepslate": "pizarra profunda", "diamond": "diamante", "diorite": "diorita",
        "dirt": "tierra", "door": "puerta", "doors": "puertas", "dripstone": "espeleotema", "emerald": "esmeralda",
        "end": "del End", "exposed": "expuesto", "glass": "cristal", "glazed": "vidriada", "gold": "oro", "granite": "granito",
        "gravel": "grava", "gray": "gris", "green": "verde", "hay": "heno", "ice": "hielo", "iron": "hierro",
        "jungle": "jungla", "lantern": "linterna", "lapis": "lapislázuli", "leaves": "hojas", "light": "claro",
        "lime": "lima", "log": "tronco", "logs": "troncos", "magenta": "magenta", "magma": "magma",
        "mangrove": "mangle", "melon": "melón", "moss": "musgo", "mud": "barro", "mushroom": "champiñón",
        "nether": "del Nether", "netherrack": "netherrack", "netherite": "netherita", "oak": "roble", "obsidian": "obsidiana",
        "orange": "naranja", "packed": "compactado", "pink": "rosa", "planks": "tablones", "pointed": "puntiagudo",
        "prismarine": "prismarina", "pumpkin": "calabaza", "purple": "morado", "purpur": "purpur", "quartz": "cuarzo",
        "raw": "en bruto", "red": "rojo", "redstone": "redstone", "sand": "arena", "sandstone": "arenisca", "sea": "mar",
        "soul": "de almas", "spruce": "abeto", "stone": "piedra", "stripped": "descortezado", "terracotta": "terracota",
        "torch": "antorcha", "trapdoor": "trampilla", "tuff": "toba", "vine": "enredadera", "warped": "distorsionado", "white": "blanco",
        "wool": "lana", "yellow": "amarillo", "blocks": "bloques", "block": "bloque", "panes": "paneles de cristal", "pane": "panel de cristal",
        "planks": "tablones", "doors": "puertas", "trapdoors": "trampillas", "leaves": "hojas", "logs": "troncos",
    },
}


def word_translate(value: str, locale: str) -> str:
    words = WORDS[locale]
    return re.sub(r"[A-Za-z]+", lambda m: words.get(m.group(0).lower(), m.group(0)), value)


for locale in ("fr_fr", "es_es"):
    result = dict(EXACT[locale])
    (LANG / f"{locale}.json").write_text(
        json.dumps(dict(sorted(result.items())), ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(locale, len(result))
