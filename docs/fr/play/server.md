---
sidebar:
  order: 80
---

# Héberger un serveur

Cette page s'adresse aux joueurs qui hébergent Create Me a Home sur leur propre serveur. Le pack serveur de chaque version se trouve sur sa [release GitHub](https://github.com/Create-me-a-Home/CMH-Modpack/releases) : téléchargez `Create-Me-a-Home-<version>-server.zip`. Les joueurs installent le pack depuis Modrinth, dans la même version que le serveur.

## Ce qu'il vous faut

- **Java.** Java 17 ou plus récent.
- **Minecraft et Fabric.** Minecraft 1.20.1 avec Fabric Loader 0.20.1. Le lanceur de serveur Fabric est dans le zip.
- **Mémoire.** Allouez 6 Go au serveur pour un petit groupe, et 8 Go ou plus pour un groupe plus grand.
- **Port.** Le port par défaut est `25565`. Pour les joueurs hors de votre réseau, autorisez le port TCP `25565` dans le pare-feu du serveur et redirigez-le vers le serveur sur votre box ou votre routeur.

## Le contenu du pack serveur

- **Mods et réglages.** `mods/`, `config/`, `defaultconfigs/` et `kubejs/`, avec le `server.properties` du pack.
- **Lanceur.** Le jar du lanceur de serveur Fabric, `fabric-server-mc.1.20.1-loader…jar`. Son nom change d'une version à l'autre.
- **Datapack.** Paxi charge le datapack Trek depuis `config/paxi/datapacks/`.
- **Les mods d'Ember.** `DOWNLOAD-EMBER-MODS.txt` les remplace, voir plus bas.

Les mods réservés au client, les packs de ressources et les shaders ne sont pas dans le zip. Il ne contient ni script de démarrage ni `eula.txt`.

Ember's Atlas, Ember's Questing, Ember's Teams and Claims et Ember's Restrictions Lib n'y sont pas non plus : leur licence interdit de les inclure dans un pack serveur. Vous les téléchargez vous-même avant le premier démarrage.

## Premier démarrage

1. Décompressez le pack serveur dans un dossier vide.
2. Ouvrez `DOWNLOAD-EMBER-MODS.txt` et lancez ses commandes `curl` dans un terminal ouvert dans le dossier du serveur. Elles enregistrent les quatre jars dans `mods/`. Curl est fourni avec Windows 10 et plus récent, macOS et Linux. Sous Windows, utilisez l'invite de commandes, ou tapez `curl.exe` au lieu de `curl` dans PowerShell.
3. Dans le même terminal, démarrez le serveur. Remplacez `<launcher.jar>` par le nom complet du jar du lanceur de serveur Fabric :

   ```text
   java -Xmx6G -jar <launcher.jar> nogui
   ```

   Augmentez `-Xmx` pour un groupe plus grand. Au premier démarrage, le lanceur télécharge le serveur Minecraft : il lui faut donc internet.
4. Le serveur s'arrête et vous demande d'accepter le CLUF de Minecraft (EULA). Mettez `eula=true` dans `eula.txt`, puis redémarrez le serveur.
5. Dans la console du serveur, tapez `op <nom>` pour chaque administrateur. Pour un serveur privé, tapez `whitelist on`, puis `whitelist add <nom>` pour chaque joueur.

:::caution
S'il manque un des mods d'Ember, le serveur prévient dans son journal au démarrage, et les joueurs sont déconnectés peu après leur arrivée. Cette connexion efface les données d'Ember's Questing enregistrées dans le fichier du joueur. Sauvegardez le monde avant de démarrer le serveur sans ces mods.
:::

<!-- screenshot: server-01 | server console after the first full start | the "Done" line and no Ember warning | console window, last lines visible -->

## Les réglages du serveur

Le `server.properties` du pack règle une distance d'affichage de 14 chunks et une distance de simulation de 6, le mode survie, la difficulté normale et le mode en ligne. Modifiez-les dans ce fichier pendant que le serveur est arrêté.

## Mettre à jour

1. Sauvegardez le monde.
2. Lisez le changelog de la nouvelle version, en particulier sa section « Upgrading from … », pour les changements dont votre monde a besoin.
3. Décompressez le nouveau pack serveur dans un nouveau dossier, et relancez les commandes de son `DOWNLOAD-EMBER-MODS.txt` : les mods d'Ember peuvent changer d'une version à l'autre.
4. Copiez uniquement votre dossier `world/` sauvegardé dans le nouveau dossier. Remettez ensuite vos administrateurs, votre liste blanche et vos propres réglages de `server.properties`.
5. Mettez à jour le serveur et le pack de chaque joueur en même temps.

Les réglages de `defaultconfigs/` s'appliquent à la création d'un monde. Quand un monde existant a besoin d'un changement dans `world/serverconfig/`, le changelog le précise.

## Jouer ensemble

- **Les terrains.** Avec Ember's Teams and Claims, chaque joueur peut revendiquer 16 chunks par défaut. Voir [Argent et commerce](economy.md) pour l'échange de chunks.
- **Super Duper Grabber.** Il ne fonctionne qu'en solo : il fait planter les serveurs dédiés au démarrage, il n'y est donc pas installé.

Pour d'autres questions, voir la [FAQ](faq.md).
