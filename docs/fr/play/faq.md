---
sidebar:
  order: 30
---

# Questions fréquentes

Ces réponses concernent la bêta 1.2, sur Minecraft 1.20.1 avec Fabric. Pour un premier tour du pack, voir [Bien débuter](getting-started.md).

## Installer et mettre à jour

### Comment installer le pack ?

Depuis Modrinth, avec un lanceur qui installe les packs Modrinth, comme la Modrinth App. [Bien débuter](getting-started.md) liste ce qu'il vous faut.

### Que faire avant de mettre à jour un monde ?

Faites une sauvegarde du monde et lisez le changelog pour repérer les mods retirés ou remplacés. Mettez à jour le client et le serveur ensemble, et prenez une nouvelle instance quand vous changez de version majeure.

## Mémoire et performances

### Combien de mémoire allouer ?

Le pack tourne avec 6 Go, la valeur par défaut de la Modrinth App ; 8 Go sont conseillés avec les shaders. Ce sont les quantités allouées au jeu : l'ordinateur a besoin de plus pour son système et ses autres programmes.

### Puis-je désactiver les shaders ?

Oui. Les shaders sont activés par défaut : **F7** les active ou les désactive, et **F6** choisit un pack de shaders. Voir [Clavier et commandes](keyboard.md).

### Suis-je protégé pendant le chargement du monde ?

Oui. Loading Protection vous protège pendant 30 secondes après votre arrivée dans un monde, pour qu'un ordinateur plus lent finisse de charger avant que les monstres ne vous atteignent.

## Jouer sur un serveur

### Quelle version faut-il pour rejoindre un serveur ?

La même version du pack que le serveur. Côté serveur, allouez 6 Go pour un petit groupe, 8 Go ou plus pour un groupe plus grand.

### Où trouver les mods d'Ember pour un serveur ?

Les mods d'Ember ne sont pas dans l'archive du serveur, car leur licence l'interdit. Avant le premier démarrage, téléchargez-les avec les commandes de `DOWNLOAD-EMBER-MODS.txt`, à la racine de l'archive.

### Et s'il manque un des mods d'Ember sur le serveur ?

Le serveur le signale dans ses logs au démarrage, et les joueurs sont déconnectés peu après leur arrivée tant que les mods ne sont pas installés.

:::caution
Cette connexion efface les données d'Ember's Questing enregistrées dans le fichier du joueur. Sauvegardez le monde avant de démarrer le serveur sans ces mods.
:::

## Quêtes et progression

### Où sont mes quêtes ?

Dans le Livre de quêtes : appuyez sur **K**, ou utilisez le bouton en forme de livre dans l'inventaire. [Bien débuter](getting-started.md) explique l'organisation des chapitres.

### Pourquoi dois-je cocher certains objectifs moi-même ?

Le jeu valide seul les objectifs qu'il peut vérifier, comme fabriquer un objet, poser un bloc ou atteindre un lieu. Il ne peut pas vérifier les autres, plus de la moitié, et vous les cochez donc vous-même dans le livre.

### Ma progression de la 1.1 est-elle conservée ?

Oui. À la première connexion de chaque joueur, les quêtes qu'il avait terminées en 1.1 sont terminées dans le Livre de quêtes, et les objectifs en cours gardent leur compte.

## Construire ensemble

### Comment protéger mes constructions ?

Avec Ember's Teams and Claims : créez une équipe, revendiquez des chunks et choisissez qui peut y construire. Chaque joueur peut revendiquer 16 chunks par défaut.

### Quelle monnaie pour les terrains ?

Les pièces d'argent de Numismatic Overhaul, la monnaie du pack : les chunks se vendent et se louent contre elles plutôt que contre des émeraudes. Vos premières quêtes rapportent déjà des pièces de bronze, voir [Bien débuter](getting-started.md).

### Comment servir un plat sur une table ?

Environ 115 plats finis peuvent être servis. Accroupi, faites un clic droit avec le plat pour le poser comme un repas en 3D, puis un clic droit pour le manger sur place. Accroupi, la main vide, vous le reprenez. Les petites portions, comme les biscuits, les parts ou les sandwichs, s'empilent jusqu'à 4 sur une assiette.

## Le monde et les problèmes connus

### Ma carte de la 1.1 sera-t-elle conservée ?

Gardez les dossiers de carte de la 1.1 jusqu'à ce que tout le monde ait joué une fois : le changelog de la 1.2 les nomme. Vos points de passage sont importés au premier lancement et, sur un serveur, la carte explorée l'est la première fois que vous entrez dans chaque dimension. En solo, seuls les points de passage suivent : la carte se remplit à nouveau au fil de l'exploration.

### Pourquoi le nouveau terrain ne ressemble-t-il pas à mon ancien monde ?

La génération du monde mise à jour (biomes, arbres, rivières, villages, structures) ne s'applique qu'aux nouveaux chunks : des frontières peuvent apparaître entre l'ancien et le nouveau terrain.

### Pourquoi un arbuste en acajou a-t-il une texture manquante ?

C'est un problème connu de l'arbuste en acajou d'Every Compat issu d'Oh The Biomes We've Gone.

### Puis-je utiliser le Super Duper Grabber sur un serveur ?

Non, il ne fonctionne qu'en solo : il fait planter les serveurs dédiés au démarrage, donc il n'y est pas installé.
