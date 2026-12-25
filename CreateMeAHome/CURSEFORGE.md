# Publication CurseForge

## En pause depuis le 2026-12-03

Le pack est publie sur Modrinth uniquement. Les exigences propres a CurseForge (fichier CurseForge
identique au fichier Modrinth, droits de redistribution dans les overrides) ne bloquent plus les choix
de mods.

Ce qui est coupe :

- `cmh-build.ps1` ne construit le zip CurseForge (et l'audit) qu'avec `-CurseForge`.
- `cmh-publish.ps1` publie sur Modrinth seul par defaut (`-Platforms Modrinth, CurseForge` pour les deux).
- `.github/workflows/build-packs.yml` : zip CurseForge retire de la Release, artefact en `if: false`.
- `.github/workflows/publish-packs.yml` : envoi CurseForge en `if: false`, secrets et zip CurseForge
  plus exiges (le commentaire de l'etape « Prepare release metadata » dit quoi remettre).

### Points d'attention pour la reprise

A traiter avant de reactiver, puis lancer `npm run cmh:curseforge:audit` et un build `-CurseForge` :

- **Immersive Interfaces** (Shrimpsnail) et **Immersive Interfaces - Mod Support Unofficial**
  (Bareneil) : ARR, introuvables sur CurseForge. Accord des auteurs necessaire pour les overrides,
  sinon les sortir de l'edition CurseForge. Absents de CREDITS.md tant qu'il n'y a pas d'accord.
- **Metafichiers ajoutes pendant la pause** : ils n'ont pas de `[update.curseforge]`. Chercher le projet
  (`packwiz curseforge add --addon-id <projet>` ou recherche), puis `tools/curseforge_realign.py`. Ce qui
  reste sans lien part dans les overrides et doit figurer dans CREDITS.md avec une licence qui le permet.
  Concernes au 2026-12-03 : Animated Items (CC BY-NC 4.0), Goose's Crops et Goose's Leaves (MIT), deja
  credites. Ajoutes le 2026-12-13 : Horsing Around (LGPL-3.0 sur Modrinth, MIT selon son README), Rustling
  Leaves (MIT, present sur CurseForge), Alex's Caves Continued (LGPL-3.0) et CodxLib (CC BY-NC-ND 4.0 :
  redistribution non modifiee avec credit, a confirmer) ; verifier que le fichier CurseForge est identique.

- **Mises a jour du 2026-12-24** (89 metafichiers, dont Aquamirae 7 et Streams Reflowing 3.0, loader 0.20.1) : les `[update.curseforge]` gardent l'ancien
  file-id. Lancer `tools/curseforge_realign.py` sur `mods/`, `resourcepacks/` et `shaderpacks/` avant la reprise.
  Chalk et EMIffect reviennent a leur derniere version Modrinth (2.2.4 et 2.1.6), plus recente que le fichier CurseForge.

## Fonctionnement (quand CurseForge est actif)

`npm run cmh:build -- -CurseForge` produit trois archives depuis la meme source (`tools/release_exports.py`) :

- `dist/Create-Me-a-Home-<version>-client.mrpack` : format Modrinth. Fichiers communs dans
  `overrides/`, ressources et shaders dans `client-overrides/`, `server.properties` et le launcher
  serveur Fabric dans `server-overrides/`. Chaque fichier telechargeable porte son `env` client/serveur.
- `dist/Create-Me-a-Home-<version>-server.zip` : exactement ce que le mrpack installe en mode serveur
  (fichiers `env.server` non `unsupported`, puis `overrides/`, puis `server-overrides/`). Le build
  verifie fichier par fichier (SHA-1) que le ZIP est identique a cette installation. Il ne contient ni
  monde, ni `eula.txt`, ni `ops.json` : l'hebergeur accepte l'EULA lui-meme.
- `dist/Create-Me-a-Home-<version>-curseforge.zip` : installation client du mrpack. Les fichiers
  references sur CurseForge (`mods/`, `resourcepacks/`, `shaderpacks/`) vont dans `manifest.json`, tout le
  reste dans `overrides/` (y compris le datapack Trek, que CurseForge ne sait pas placer dans
  `config/paxi/datapacks/`). Chaque reference est resolue via `packwiz curseforge import` (API CurseForge)
  et son SHA-1 compare au fichier Modrinth ; si les hashes different, les deux JAR sont compares en
  ignorant `META-INF/MANIFEST.MF` (horodatage de build), jars embarques compris. Toute autre difference
  bloque le build et supprime l'archive.
  Le build bloque aussi si un projet reference n'a plus aucun fichier disponible sur CurseForge
  (projet supprime ou masque) : packwiz resout encore ces identifiants, mais CurseForge les refuse.
  Le statut d'un fichier precis (par exemple « Rejected ») n'est pas visible sans l'API CurseForge :
  en cas de refus, chercher le fichier valide avec `packwiz curseforge add --addon-id <projet>`.

Pour obtenir le rapport sans lancer le build :

```powershell
npm run cmh:curseforge:audit
```

Ouvrir `dist/curseforge-audit.csv` : chaque ligne correspond a une metadonnee
Packwiz indexee pour le client, y compris les ressources, shaders et datapacks.
`orphelin_a_verifier` signale un fichier integre directement dans les overrides ; `reference_a_verifier`
signifie seulement que deux identifiants numeriques sont presents, et non que
leur exactitude, leur approbation ou leurs droits ont ete verifies.

Pour chaque element, rechercher sur CurseForge le projet et le fichier exact :
comparer la version du mod, Minecraft, le loader et si possible le hash du
fichier. Ajouter les identifiants verifies au fichier `.pw.toml` concerne :

```toml
[update.curseforge]
project-id = 123456
file-id = 1234567
```

Ne pas utiliser ces nombres d'exemple. Conserver les metadonnees Modrinth et
le telechargement existant ; verifier que les deux plateformes distribuent bien
la meme version. Les datapacks, ressources et shaders peuvent demander une
strategie specifique si CurseForge ne les accepte pas dans le manifeste.
Apres modification, lancer `packwiz refresh` depuis `CreateMeAHome`, puis
relancer l'audit. Le build effectue egalement ce refresh.

Les fichiers sans identifiants CurseForge sont inclus dans `overrides`, y compris
le JAR local indexe dans `mods`. L'audit controle leur presence et leur hash dans
le ZIP et refuse les JAR inattendus. Le ZIP reste une archive a verifier : les
mods presents sur CurseForge doivent normalement etre references dans le
manifeste ; les mods externes doivent etre approuves par CurseForge et respecter
ses conditions. L'audit ne valide ni les licences, ni les approbations, ni la compatibilite en
jeu : seule la correspondance des identifiants avec le contenu est verifiee.

Quand l'audit reussit, tester les deux exports dans leurs launchers, creer le
projet CurseForge avec son avatar, son resume et sa description, puis soumettre
le ZIP pour moderation. Ajouter l'archive serveur comme fichier additionnel du
client. La generation de fichiers ne publie rien automatiquement. CurseForge
indique actuellement que les packs doivent etre crees avec son application :
confirmer avec leur moderation l'acceptation du ZIP Packwiz, ou utiliser leur
application pour la soumission.

Documentation : https://packwiz.infra.link/tutorials/hosting/curseforge/ et
https://support.curseforge.com/support/solutions/articles/9000197908-exporting-a-modpack-for-curseforge-project-submission
