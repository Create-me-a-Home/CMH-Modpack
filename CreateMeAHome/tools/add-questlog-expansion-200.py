import json
import re
import unicodedata
from pathlib import Path


PACK = Path(__file__).resolve().parents[1]
QUEST_ROOT = PACK / "config/questlog/quests"
ADV_ROOT = PACK / "kubejs/data/cmh/advancements"
TIP_ROOT = PACK / "resourcepacks/Create Me a Home Overrides/assets/cmh_tips/tips"
LANG = PACK / "resourcepacks/Create Me a Home Overrides/assets/cmh_tips/lang/fr_fr.json"

CHAPTERS = {
    "home": "home",
    "food": "farming",
    "create": "engineering",
    "exploration": "exploration",
    "community": "community",
    "industry": "industry",
    "rail": "transport",
    "dimensions": "dimensions",
    "life": "life",
    "mastery": "mastery",
}

ANCHORS = {
    "home": "cmh:home/un_endroit_a_soi",
    "food": "cmh:food/un_vrai_champ",
    "create": "cmh:create/premier_alliage",
    "exploration": "cmh:exploration/garder_le_nord",
    "community": "cmh:community/la_premiere_piece",
    "industry": "cmh:industry/stock_local_limite",
    "rail": "cmh:rail/poser_la_premiere_traverse",
    "dimensions": "cmh:dimensions/de_l_autre_cote",
    "life": "cmh:life/instantane",
    "mastery": "cmh:mastery/create_me_a_home",
}

ITEMS = {
    "home": [
        ("minecraft:lantern", "Poser une lumiere durable", "Place une lumiere lisible pres d'une entree importante."),
        ("minecraft:barrel", "Un rangement de proximite", "Installe un rangement utile dans une piece vraiment utilisee."),
        ("minecraft:flower_pot", "Un detail vivant", "Ajoute un detail vegetal dans un lieu de passage."),
        ("minecraft:item_frame", "Etiquette visuelle", "Marque un stockage avec un repere visuel clair."),
        ("minecraft:bookshelf", "Coin lecture", "Ajoute des livres dans une piece calme."),
        ("minecraft:campfire", "Foyer exterieur", "Cree un point chaud dehors pour les retours de voyage."),
        ("minecraft:painting", "Mur habite", "Accroche une decoration qui rend la maison moins technique."),
        ("minecraft:scaffolding", "Chantier propre", "Prepare un acces temporaire pour un chantier vertical."),
        ("minecraft:cartography_table", "Table des trajets", "Installe un coin cartes pres d'un depart frequent."),
        ("minecraft:bell", "Signal du foyer", "Place un signal visible pour rassembler ou s'orienter."),
    ],
    "food": [
        ("farmersdelight:cutting_board", "Planche de service", "Prepare une vraie zone de decoupe en cuisine."),
        ("farmersdelight:skillet", "Cuisson rapide", "Ajoute un outil de cuisson utile aux repas courts."),
        ("farmersdelight:cooking_pot", "Marmite commune", "Installe une marmite pour les repas prepares."),
        ("minecraft:composter", "Retour a la terre", "Recycle les surplus agricoles sans encombrer les coffres."),
        ("minecraft:hay_block", "Reserve d'hiver", "Stocke une reserve visible pour les saisons lentes."),
        ("minecraft:beehive", "Pollinisation douce", "Integre des abeilles pres d'un champ protege."),
        ("minecraft:sweet_berries", "Haie comestible", "Ajoute une recolte simple sur un chemin rural."),
        ("minecraft:cake", "Dessert de table", "Pose un vrai dessert dans un lieu partage."),
        ("minecraft:milk_bucket", "Ingredient frais", "Ramene du lait pour ouvrir plus de recettes."),
        ("minecraft:egg", "Basse cour utile", "Garde une source reguliere d'oeufs."),
    ],
    "create": [
        ("create:shaft", "Axe de service", "Fabrique des axes de reserve pour les futures machines."),
        ("create:cogwheel", "Dent par dent", "Prepare des engrenages avant d'agrandir un reseau."),
        ("create:belt_connector", "Ligne courte", "Fabrique de quoi relier deux postes proches."),
        ("create:andesite_funnel", "Entree simple", "Ajoute une entree controlee a une machine."),
        ("create:depot", "Point d'attente", "Place un depot lisible dans une chaine de fabrication."),
        ("create:basin", "Bassin dedie", "Reserve un bassin a une recette frequente."),
        ("create:mechanical_press", "Pression utile", "Fabrique une presse pour compacter proprement."),
        ("create:mechanical_mixer", "Melange regulier", "Ajoute un mixer pour les recettes repetitives."),
        ("create:encased_fan", "Air de traitement", "Prepare un ventilateur pour laver, fumer ou souffler."),
        ("create:precision_mechanism", "Piece fine", "Obtiens un mecanisme de precision sans perdre la lisibilite de la ligne."),
    ],
    "exploration": [
        ("naturescompass:naturescompass", "Boussole de biome", "Prepare une recherche de biome avec un outil adapte."),
        ("minecraft:spyglass", "Observer avant d'entrer", "Utilise une longue-vue pour reperer un lieu dangereux."),
        ("minecraft:filled_map", "Carte locale", "Cree une carte d'une zone que tu comptes reutiliser."),
        ("minecraft:boat", "Depart par l'eau", "Prepare un trajet fluvial ou cotier."),
        ("minecraft:saddle", "Compagnon de route", "Equipe une monture pour les longs trajets terrestres."),
        ("minecraft:lead", "Ramener sans stress", "Prepare de quoi ramener un animal utile."),
        ("minecraft:bundle", "Petits souvenirs", "Garde les trouvailles rares dans un contenant dedie."),
        ("minecraft:clock", "Temps de retour", "Emporte un repere de temps pour les sorties longues."),
        ("minecraft:compass", "Nord partage", "Garde un repere simple dans ton sac d'exploration."),
        ("minecraft:lodestone", "Point fixe", "Cree un repere durable loin de la base."),
    ],
    "community": [
        ("minecraft:sign", "Regle visible", "Ajoute une information utile dans un lieu public."),
        ("minecraft:chest", "Coffre commun", "Installe un coffre de secours accessible."),
        ("minecraft:emerald", "Prix lisible", "Prepare une monnaie ou valeur de reference pour un stand."),
        ("numismatic-overhaul:bronze_coin", "Petite caisse", "Garde quelques pieces pour les achats imprevus."),
        ("minecraft:lectern", "Annonce publique", "Pose un support pour une note de serveur."),
        ("minecraft:banner", "Identite de quartier", "Marque un quartier avec une banniere identifiable."),
        ("minecraft:paper", "Commande locale", "Note une demande simple pour un autre joueur."),
        ("minecraft:name_tag", "Nommer un lieu", "Donne un nom clair a un animal, lieu ou service."),
        ("minecraft:bell", "Point de rendez-vous", "Definis un endroit ou les joueurs se retrouvent."),
        ("minecraft:map", "Carte partagee", "Affiche une carte utile dans un espace commun."),
    ],
    "industry": [
        ("minecraft:hopper", "Flux contenu", "Ajoute une entree ou sortie qui ne deborde pas."),
        ("minecraft:redstone_torch", "Signal local", "Cree un controle simple et comprehensible."),
        ("minecraft:comparator", "Lire le stock", "Utilise un signal pour reagir a un niveau de stockage."),
        ("minecraft:lever", "Arret manuel", "Ajoute une coupure visible sur une installation."),
        ("minecraft:barrel", "Tampon limite", "Ajoute un tampon qui limite la surcharge."),
        ("minecraft:minecart", "Transport court", "Teste un transport local avant de l'automatiser."),
        ("minecraft:observer", "Detection propre", "Utilise une detection pour eviter la surveillance constante."),
        ("minecraft:target", "Signal propre", "Cree un test de redstone facile a relire."),
        ("minecraft:dropper", "Sortie controlee", "Ajoute une sortie qui ne jette pas tout au hasard."),
        ("minecraft:blast_furnace", "Atelier chaud", "Isole une production chaude dans une zone adaptee."),
    ],
    "rail": [
        ("create:track", "Reserve de voie", "Prepare une pile de voies avant de partir construire."),
        ("create:train_station", "Arret lisible", "Place une station nommee dans un vrai lieu."),
        ("create:track_signal", "Priorite claire", "Ajoute un signal avant une zone partagee."),
        ("create:track_observer", "Voir passer", "Installe une detection sur un trajet utile."),
        ("create:controls", "Cabine de conduite", "Prepare de quoi conduire un train proprement."),
        ("create:portable_storage_interface", "Quai logistique", "Ajoute une interface de chargement claire."),
        ("minecraft:rail", "Ancienne voie utile", "Garde une voie simple pour un usage local."),
        ("minecraft:minecart", "Wagon de service", "Prepare un wagon pour un chantier ou une mine."),
        ("minecraft:powered_rail", "Pente maitrisee", "Ajoute de l'aide dans une pente ou un depart."),
        ("minecraft:chain", "Detail de quai", "Habille une zone de rail sans gener la circulation."),
    ],
    "dimensions": [
        ("minecraft:obsidian", "Cadre de retour", "Garde de quoi securiser un portail."),
        ("minecraft:flint_and_steel", "Rallumer la sortie", "Emporte de quoi reparer un retour interdimensionnel."),
        ("minecraft:gold_ingot", "Parler avec l'or", "Prepare de l'or avant une zone piglin."),
        ("minecraft:ender_pearl", "Sortie d'urgence", "Garde une perle pour les mauvais pas."),
        ("minecraft:blaze_rod", "Chaleur utile", "Ramene une ressource chaude pour la suite technique."),
        ("minecraft:sculk", "Fragment sombre", "Ramene un souvenir des profondeurs."),
        ("minecraft:prismarine_shard", "Trace marine", "Ramene une ressource d'un lieu aquatique."),
        ("minecraft:end_stone", "Pierre de fin", "Ramene un bloc qui prouve le voyage."),
        ("minecraft:chorus_fruit", "Fruit instable", "Rapporte une ressource de l'End."),
        ("minecraft:glowstone", "Lumiere lointaine", "Ramene une lumiere venue d'ailleurs."),
    ],
    "life": [
        ("minecraft:writable_book", "Journal de bord", "Note un souvenir de session ou de lieu."),
        ("minecraft:music_disc_13", "Moment musical", "Garde un disque pour un espace social."),
        ("minecraft:flower_pot", "Petit cadeau", "Offre un detail decoratif a un autre lieu."),
        ("minecraft:spyglass", "Photo mentale", "Observe un moment avant de le transformer en souvenir."),
        ("minecraft:name_tag", "Nom propre", "Nomme quelque chose qui a deja une histoire."),
        ("minecraft:painting", "Memoire murale", "Expose un souvenir dans un lieu commun."),
        ("minecraft:book", "Archive simple", "Range une note dans une bibliotheque ou mairie."),
        ("minecraft:firework_rocket", "Celebration courte", "Prepare une petite celebration sans gaspiller."),
        ("minecraft:note_block", "Son du lieu", "Ajoute un son identifiable a un batiment."),
        ("minecraft:clock", "Jour compte", "Marque un moment important de la progression."),
    ],
    "mastery": [
        ("minecraft:nether_star", "Trophee central", "Expose un trophee rare dans un lieu digne de lui."),
        ("minecraft:beacon", "Signal d'heritage", "Prepare un signal durable pour un projet final."),
        ("minecraft:dragon_egg", "Memoire du dragon", "Garde le souvenir du dragon dans un lieu public."),
        ("minecraft:elytra", "Ailes rangees", "Prepare une zone de depart pour le vol."),
        ("minecraft:conduit", "Maitrise marine", "Cree un point d'appui aquatique avance."),
        ("minecraft:totem_of_undying", "Seconde chance", "Garde un objet de secours pour les sorties risquées."),
        ("minecraft:netherite_ingot", "Materiau durable", "Transforme une ressource rare en projet durable."),
        ("minecraft:enchanted_golden_apple", "Reserve mythique", "Stocke un objet rare sans l'oublier."),
        ("minecraft:beacon", "Place finale", "Relie un projet final a un vrai lieu."),
        ("minecraft:lodestone", "Monde ancre", "Ancre un lieu important pour les prochains joueurs."),
    ],
}

TIP_TEXT = {
    "home": "Un foyer progresse mieux quand chaque piece a une raison d'exister.",
    "food": "La cuisine devient puissante quand stockage, preparation et service restent proches.",
    "create": "Une ligne Create doit rester lisible avant d'etre acceleree.",
    "exploration": "Un bon retour vaut autant qu'une belle decouverte.",
    "community": "Les lieux publics fonctionnent mieux avec des noms, prix et acces clairs.",
    "industry": "Un systeme industriel sain sait s'arreter avant de deborder.",
    "rail": "Les rails servent surtout a rendre les lieux deja utiles plus proches.",
    "dimensions": "Chaque dimension merite un retour visible et quelques ressources de secours.",
    "life": "Les souvenirs rendent un serveur plus vivant que les simples coffres pleins.",
    "mastery": "Une maitrise devrait laisser une trace visible dans le monde.",
}


def slugify(value):
    value = unicodedata.normalize("NFKD", value).encode("ascii", "ignore").decode("ascii")
    value = re.sub(r"[^a-z0-9]+", "_", value.lower()).strip("_")
    return value or "quete"


def write_json(path, payload):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def reward_for(category, index):
    if category in {"community", "food", "rail", "industry"} and index % 2 == 0:
        return [{"type": "questlog:item", "item": "numismatic-overhaul:bronze_coin", "count": 4 + (index % 4) * 2}]
    if category in {"mastery", "dimensions"} and index % 5 == 0:
        return [{"type": "questlog:item", "item": "numismatic-overhaul:silver_coin", "count": 1}]
    return []


def advancement_payload(category, title, description, item):
    return {
        "parent": f"cmh:{category}/root",
        "display": {
            "icon": {"item": item},
            "title": {"text": title},
            "description": {"text": description},
            "frame": "task",
            "show_toast": True,
            "announce_to_chat": False,
            "hidden": False,
        },
        "criteria": {
            "obtain_item": {
                "trigger": "minecraft:inventory_changed",
                "conditions": {"items": [{"items": [item]}]},
            }
        },
        "requirements": [["obtain_item"]],
    }


def quest_payload(category, slug, title, description, item, prev, index):
    use_advancement = index % 2 == 0
    objective = (
        {
            "type": "questlog:advancement",
            "advancement": f"cmh:{category}/expansion/{slug}",
            "name": title,
        }
        if use_advancement
        else {
            "type": "questlog:item_obtain",
            "item": item,
            "required_amount": 1,
            "name": title,
        }
    )
    return {
        "title": title,
        "description": description,
        "description_completed": f"{title} — accompli.",
        "icon": {"item": item},
        "chapter": f"cmh:{CHAPTERS[category]}",
        "include_in_main": True,
        "requirements": [{"type": "questlog:quest_complete", "quest": prev}],
        "objectives": [objective],
        "rewards": reward_for(category, index),
        "hidden": False,
        "hide_when_completed": False,
        "toast_on_unlock": True,
        "toast_on_complete": True,
        "show_popup_on_unlock": False,
    }


def next_tip_number():
    numbers = []
    for path in TIP_ROOT.glob("cmh_*.json"):
        match = re.search(r"cmh_(\d+)\.json$", path.name)
        if match:
            numbers.append(int(match.group(1)))
    return max(numbers, default=0) + 1


def update_lang(entries):
    text = LANG.read_text(encoding="utf-8-sig")
    data = json.loads(text)
    data.update(entries)
    LANG.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    created = []
    tip_entries = {}
    tip_no = next_tip_number()
    for category, items in ITEMS.items():
        previous = ANCHORS[category]
        for cycle in range(2):
            for local_index, (item, base_title, base_description) in enumerate(items, start=1):
                global_index = cycle * len(items) + local_index
                suffix = "I" if cycle == 0 else "II"
                title = f"{base_title} {suffix}"
                slug = f"expansion_{slugify(base_title)}_{cycle + 1}"
                description = (
                    f"{base_description} Cette quete ajoute une etape optionnelle mais utile "
                    f"pour approfondir le chapitre {category}."
                )
                quest = quest_payload(category, slug, title, description, item, previous, global_index)
                quest_path = QUEST_ROOT / category / f"{slug}.json"
                write_json(quest_path, quest)
                if global_index % 2 == 0:
                    write_json(ADV_ROOT / category / "expansion" / f"{slug}.json", advancement_payload(category, title, base_description, item))
                if global_index in {1, 11}:
                    key = f"cmh_tips.tip.{tip_no:03d}"
                    write_json(
                        TIP_ROOT / f"cmh_{tip_no:03d}.json",
                        {
                            "title": {"text": "Astuce", "color": "gold", "bold": True},
                            "tip": {"translate": key},
                            "cycleTime": 12000,
                        },
                    )
                    tip_entries[key] = TIP_TEXT[category]
                    tip_no += 1
                previous = f"cmh:{category}/{slug}"
                created.append(str(quest_path.relative_to(PACK)))
    update_lang(tip_entries)
    print(f"Created {len(created)} quests, {sum(1 for _ in ADV_ROOT.glob('*/expansion/*.json'))} expansion advancements, {len(tip_entries)} tips")


if __name__ == "__main__":
    main()
