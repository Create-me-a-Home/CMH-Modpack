# Publication CurseForge

`npm run cmh:build` produit trois archives depuis la meme source (`tools/release_exports.py`) :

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
