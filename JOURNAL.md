# Journal

## 2026-09-17
- Fait : fork jbfelix/rustdesk ; run #3 amont (préconfiguré par secrets) vert mais client
  standard — les secrets ne sont plus lus en 1.5.0.
- Décidé : gravure par sed sur hbb_common au build ; nom SOS ; icône piste B (SOS + morse) ;
  signature ad hoc dans le workflow ; pas de RustDesk Pro.
- Écarté : hébergement mutualisé/Node Infomaniak (ports bruts impossibles) ; fork séparé de
  hbb_common (le sed suffit).
- Décidé aussi : mot de passe préréglé par secret GitHub, mode permanent forcé, client des proches
  en entrant seulement ; liste blanche IP écartée par défaut (IP publique non garantie stable).
- Reste ouvert : premier build de la branche sos ; réduire la matrice aux cibles utiles
  (macOS arm64, Windows x64) ; intégrer service + mot de passe permanent au déploiement.
- Soir : client proches validé sur le Mac Studio (icône, nom, préréglage, connexion OK). Correctifs :
  import log via hbb_common ; glob du renommage dmg ; préréglage entrant réservé aux proches,
  l'opérateur reçoit la phrase en mot de passe sortant par défaut. Champs Réseau vides = normal
  (surcharge « serveur personnalisé », les valeurs gravées s'appliquent).

## 2026-09-18
- Run #7 opérateur vert (macOS) ; jobs Linux/Android/Win32 rouges, hors périmètre (matrice à réduire).
- Décidé : signature Developer ID + notarisation (JB a l'Apple Developer Program) ; branche signée du
  workflow adaptée à SOS.app, artefact signé publié. Secrets à créer par JB (voir notes de projet).
- Interface épurée : compte, carnet en ligne, groupe et cartes d'aide retirés ; mises à jour
  amont désactivées ; réglages serveur masqués chez les proches.
- Mises à jour automatiques depuis les releases du fork (étiquettes `1.5.0-n`), entrée `version`
  du workflow ; installeur Windows auto-extractible publié. Reste : premier test réel d'une montée
  de version (1.5.0-1 → 1.5.0-2) sur le Studio et sur un Windows.
- Décidé : un seul serveur hbbs pour famille et Actibel, sur le VPS Cloud node ; noms sos.jbfelix.be /
  sos.actibel.be ; le VPS Lite sera résilié (garantie 30 jours). Build 1.5.0-2 = premier avec sos.jbfelix.be.

## 2026-09-22
- Release 1.5.0-1 proches en ligne (signée, notarisée) mais pré-version + assets amont : MAJ auto
  inopérante. Corrigé : prerelease conditionné partout. Cron master en échec chaque nuit → sos → master.
- Décidé : plus de mot de passe préréglé (le client proches sera en téléchargement public sur
  sos.jbfelix.be / sos.actibel.be, un secret gravé y serait lisible). Modèle QuickSupport, mot de
  passe permanent par poste posé par l'opérateur à la première session. Secret SOS_PRESET_PASSWORD
  à supprimer du dépôt GitHub.
- Opérateur 1.5.0-1 (run #16) lancé pour le MacBook. Reste : page de téléchargement nginx sur node.
- 1.5.0-2 proches publiée (latest OK). Bug : hide-help-cards cachait les cartes de permissions macOS →
  démon jamais installé sur le Studio (script installer-service-sos.sh en contournement). Corrigé :
  hide-help-cards retiré, hide-powered-by-me à la place, vérification manuelle des MAJ réactivée,
  matrice réduite à Mac + Windows.
- Démon macOS : sos::apply() n'y tournait pas (service.rs a son propre main) → allow-auto-update non posé,
  + refus « custom client » dans check_update_as_root. Corrigé ; 1.5.0-3 est donc la première version
  dont le démon Mac se met à jour seul — le Studio en 1.5.0-1/-2 doit être monté à la main une dernière fois.

## 2026-09-22 (suite) — 1.5.0-3, À propos
- Fait : release 1.5.0-3 (proches) publiée avec le correctif démon ; opérateur 1.5.0-3 lancé (run #20).
  Studio réinstallé en 1.5.0-3 à la main.
- Constaté : À propos affichait 1.5.0 (version amont) et aucune option de mise à jour : l'amont
  masque tout pour un custom client, et l'ID/clé gravés font de SOS un custom client.
- Fait : patch sos-apropos-maj (voir notes de projet) → étiquette affichée, bouton « Vérifier les mises
  à jour », options réactivées, noms d'assets sos-… dans la MAJ manuelle, lien et mention retirés.
- Reste ouvert : preuve de la MAJ auto Mac (1.5.0-4 après ce patch), Windows non testé,
  sos.actibel.be, page de téléchargement.
- Constaté (MAJ auto Studio 1.5.0-3 → 1.5.0-4) : détection, téléchargement et extraction OK, puis refus
  « staged bundle version mismatch » : le bundle porte la version amont 1.5.0. Correctif workflow :
  CFBundleShortVersionString = étiquette. Nécessite 1.5.0-5 ; 1.5.0-4 restera à installer à la main.
- Prouvé : MAJ auto macOS 1.5.0-3 → 1.5.0-5 sur le Studio (démon, plist gravé).
- Incident : « Mettre à jour » depuis l'opérateur du MacBook a installé le client des proches
  (la release n'a qu'un dmg). Correctif : `sos::update_source()` → MAJ auto et bouton coupés hors
  proches. Réinstallation manuelle de l'opérateur 1.5.0-5.
- Run #24 (opérateur 1.5.0-5) : job macOS x86_64 rouge sur « Install vcpkg dependencies » (aléa
  runner ; vert au run #23 sur le même commit). Sans impact (pas de Mac Intel).

## 2026-09-23
- Fait : renommage des livrables en sos-client-… (release) / sos-operator-… (artefacts), env SOS_KIND ;
  updater aligné ; alias ancien nom publié en release pour la transition (à retirer après 1.5.0-6).

## 2026-09-24 — purge des références d'outils dans le dépôt

- **Fait** : notes d'agent (CLAUDE.md, .claude/) sorties de git (gardées sur disque, exclusion globale `~/.config/git/ignore` + `.git/info/exclude`) ; mentions retirées des textes ; historique réécrit (auteurs, trailers de co-auteur et de session) et poussé en force, commit de tête `[skip ci]`. Sauvegarde : `~/Claude/Projects/_sauvegardes-purge-20260924/`.
- **Gardé à dessein** : chemins `~/Claude/Projects/…` (nom réel du dossier), listes de robots bloqués (ClaudeBot…), noms de personnes.
- **Reste ouvert** : phase 2 — la fonction « Pour Claude » du paquet remarques (interface, API `?claude=1`, champ `pourClaude`, auteur « Claude » dans les données, comptes `claude…` exclus des stats) à renommer « agent » avec migration des données, dans le paquet puis chez tous les hôtes.

## 2026-09-28 — bug d'installation à neuf Windows (exe non renommé)
- **Constaté (JB, Windows)** : le client opérateur (`operator.exe`, artefact seul) comme le client
  proches s'installent avec le binaire encore nommé `rustdesk.exe` sur disque, alors que le
  registre/les raccourcis attendent `SOS.exe` (gravé via `get_app_name()`) → le programme ne
  retrouve pas `sos.exe` après installation.
- **Cause** : `install_me()` (`src/platform/windows.rs`) copie le dossier source (XCOPY,
  `copy_exe_cmd`) mais n'appelait jamais `rename_exe_cmd`, contrairement à `update_me()` qui
  enchaîne les deux. Le binaire flutter Windows n'est jamais rebaptisé au build (seul macOS a
  `PRODUCT_NAME=SOS`), donc rien ne corrige le nom à l'installation à neuf — bug latent amont
  pour tout client personnalisé (custom client / APP_NAME), pas spécifique à SOS.
- **Fait** : ajout de `{rename_exe}` / `rename_exe_cmd(&src_exe, &path)?` dans le bloc `cmds` de
  `install_me`, en symétrie avec `update_me` (commit aa15593, branche sos). `src_exe` et `path`
  étaient déjà dans la portée de la fonction.
- **Fait** : commit aa15593 poussé par JB sur `origin/sos`. Runs de test lancés (étiquette
  `nightly`, sans effet sur la release ni la MAJ auto) : #28 proches et #29 opérateur, sur
  `sos@aa15593`, via Chrome (JB connecté).
- **Reste ouvert** : attendre l'issue des runs #28/#29, puis installer à neuf sous Windows
  (les deux rôles) pour vérifier que le binaire est bien posé en `SOS.exe` (plus `rustdesk.exe`)
  et que raccourcis/registre/service le retrouvent. Correctif non encore validé en pratique.
- Runs #28 (proches) et #29 (opérateur), nightly sur aa15593 : Windows x86_64 VERT dans les deux
  → artefacts `sos-client-windows-x86_64-installeur` (#28, id 10962501593) et
  `sos-operator-windows-x86_64-installeur` (#29, id 10962443222) disponibles pour le test d'install à neuf.
- **Rouge 1 (macOS, les deux archs, les deux runs)** : étape « Codesign app and create signed dmg »,
  notarytool → `HTTP 401 Invalid credentials … app-specific password`. Les secrets APPLE_ID /
  APPLE_APP_PASSWORD sont refusés par Apple ; c'était vert le 23/9 (#26/#27). Sans rapport avec le
  correctif Windows. À faire par JB : régénérer un mot de passe d'app (account.apple.com → Connexion
  et sécurité → Mots de passe d'app), mettre à jour le secret APPLE_APP_PASSWORD du fork ; vérifier
  aussi le profil notarytool « rops » du Mac (StockAAV…) s'il partage le même mot de passe d'app.
- **Rouge 2 (Windows ARM64, les deux runs)** : étape amont « Publish Release » (softprops) qui envoie
  `rustdesk-1.5.0-aarch64.{exe,msi}` sur la release `nightly` → 404 / 422 (collision entre jobs/runs
  sur les mêmes noms d'assets). Les artefacts SOS étaient déjà déposés avant cette étape : rien de
  perdu. C'est la pollution de release notée le 22/9. Corrigé : les 3 étapes amont « Publish Release »
  (sbom, windows, windows-sciter) passent en `if: false` — seules les étapes « SOS — Publish … »
  publient. Pré-version `nightly` polluée créée sur le fork : à supprimer à la main.

## 2026-09-28 (après-midi) — volet Actibel / Intune
- **Décidé (JB)** : MSI SOS déployé par Intune en app Win32 ; ID = nom de machine et mot de passe permanent
  PAR POSTE posés par script post-install ; annuaire = mini point d'inscription HTTPS sur le VPS node
  (sos.actibel.be) + page opérateurs (option b) ; build Actibel sans MAJ auto (montées par MSI/Intune).
- **Constaté** : le workflow produisait déjà un MSI mais avec `--app-name RustDesk` (produit et service
  nommés RustDesk), envoyé seulement par l'étape amont « Publish Release » coupée ce matin. preprocess.py
  brande tout par `--app-name` et attend `<app-name>.exe` dans la source.
- **Fait** : étape « SOS — Build msi » + artefact `-msi` (voir CLAUDE.md, section Build) ; étapes MSI amont
  retirées. Artefact seulement, pas publié en release (le MSI est un livrable Intune, pas public).
- **Reste ouvert** : entrée de workflow « serveur » (sos.actibel.be) + MAJ auto coupée pour ce build ;
  annuaire (projet Node — règle backtibel-agent → Synology à confirmer par JB) ; script Intune ; test réel.
- **Fait** : entrée `sos-serveur` (défaut sos.jbfelix.be) gravée par le sed ; `sos.actibel.be` → édition
  `actibel` (SOS_ROLE/SOS_KIND, `sos::EDITION`), artefacts `sos-actibel-…`, updater coupé par `is_actibel()`.

## 2026-09-28 — clôture
**Fait** : correctif install à neuf Windows (aa15593) validé par une install MSI (SOS.exe posé, service OK, prise
en main OK) ; étapes amont « Publish Release » coupées (7f519ed) ; MSI SOS (3e95790) ; édition Actibel via
`sos-serveur` (94d7109). Détail du volet Actibel : `~/Claude/Projects/sos-actibel/JOURNAL.md`.
**Constaté** : un opérateur antérieur à 672e80e se met encore à jour seul vers la release proches — réinstaller
l'opérateur 1.5.0-6 (run #27) ; sur le MacBook il n'y a pas de démon, c'est l'app qui se mettait à jour.
**Ouvert** : notarisation macOS (mot de passe d'app Apple à régénérer, secret APPLE_APP_PASSWORD) ; supprimer la
pré-version `nightly` polluée et le secret SOS_PRESET_PASSWORD ; retirer les alias « ancien nom » après 1.5.0-6.
- **17:20** : notarisation macOS RÉPARÉE — run #31 (opérateur nightly, c676fcc) : « Codesign app and create
  signed dmg » vert sur aarch64 avec le secret APPLE_APP_PASSWORD régénéré par JB (le profil notarytool « rops »
  du Mac, lui, n'avait jamais cessé de marcher : c'était bien le secret GitHub, pas le compte Apple).
  Nettoyage fait : release + tag `nightly` supprimés, secret SOS_PRESET_PASSWORD supprimé.

## 2026-09-29 (18:00) — mise à jour automatique de l'opérateur
**Décidé (JB)** : l'opérateur se met à jour tout seul comme le client. Depuis 1.5.0-6 la release publie les deux
éditions (`sos-<tag>-…` et `sos-client-<tag>-…`) : `release_file_prefix()` choisit selon l'édition, `update_source()`
n'exclut plus que l'édition Actibel (Intune maître). Non compilé ici (pas de cargo) : le prochain run le prouvera ;
**à tester sur le MacBook de JB** (mise à jour root macOS jamais vue tourner) et sur un poste opérateur Windows.
- **18:30** : release 1.5.0-8 en cours — runs #34 (client) et #35 (opérateur) sur `sos` @1030033. Piège : le run #33
  lancé depuis le formulaire GitHub était parti sur `master` (23d83f4) et avait créé une release/tag 1.5.0-8 vides →
  annulé, release et tag supprimés. Désormais lancer par `gh workflow run flutter-nightly.yml --ref sos …`
  (`gh repo set-default jbfelix/rustdesk` fait). Preuve attendue : 8 assets, opérateur 1.5.0-8 installé à la main
  puis auto-mise à jour au run suivant (Mac surtout).
- **19:35 — INCIDENT (mon erreur)** : « sos-<tag>-… » dans les releases n'a jamais été l'opérateur : c'est l'alias
  ancien nom du **client** (étape de transition ≤ 1.5.0-5), et l'opérateur n'était pas publié du tout
  (`if: SOS_ROLE == 'proches'`). Conséquences : page Apps ayant listé 4 clients comme « Opérateur », JB a installé
  un client sur son Mac ; `release_file_prefix()` → "sos" aurait fait télécharger un client à l'auto-mise à jour
  (le bug du 22/9, reconstruit). Corrigé : préfixe opérateur = `sos-operator`, publication client ET opérateur
  (jamais actibel), alias retiré. À produire : release **1.5.0-9** (2 runs) ; opérateur à réinstaller depuis
  `sos-operator-1.5.0-9-…`. Windows : même chose (1.5.0-6 opérateur venait d'un artefact, jamais de la release).
- **20:55** : release 1.5.0-9 complète (8 assets, `sos-operator-…` + `sos-client-…`). Rouge à côté : « Flutter Tag
  Build » (amont) se déclenche sur tout tag `x.y.z-n` et rebâtit avec les entrées par défaut → échec codesign macOS,
  risque d'écrasement des assets. Déclencheur sur tag retiré (workflow_dispatch seul).

## 2026-09-30 — Android
**Fait** : job `build-rustdesk-android` réactivé (arm64 seul), gravure SOS (serveur/clé/nom + sos.rs) ajoutée au job,
étape « nom, identifiant et icône Android » : label SOS / « SOS saisie », `applicationId be.actibel.sos` (le nom de
paquet RustDesk est pris sur Play ; le namespace Kotlin reste com.carriez.flutter_hbb, rien d'autre n'y fait référence),
icônes `res/icon.png` redimensionnées (ImageMagick du runner), icône adaptative XML retirée. APK signé par les secrets
ANDROID_SIGNING_KEY / ANDROID_ALIAS / ANDROID_KEY_STORE_PASSWORD / ANDROID_KEY_PASSWORD (sinon le job échoue :
jamais d'APK non signé), nommé `sos-<kind>-<tag>-aarch64.apk`, publié en release (client/opérateur) ou artefact
(actibel). Édition client sur mobile = `isIncomingOnly` → pas d'onglet « Connexion », partage d'écran seul (vérifié
dans flutter/lib/mobile/pages/home_page.dart). **Non compilé ici** : premier run à surveiller (vcpkg android, NDK r28c).
**Ouvert** : clé de signature (JB), runs 1.5.0-10, test sur appareil ; la clé .jks est à garder précieusement (perdue =
impossible de mettre à jour les apps installées).
- **15:10** : runs 38-40 rouges au job Android : `convert` absent des runners ubuntu-24.04 (exit 127). Icônes SOS
  générées ici (48→192 px depuis res/icon.png) et **versionnées** dans mipmap-*/ic_launcher.png ; icône adaptative XML
  (mipmap-anydpi-v26) retirée du dépôt. L'étape du workflow ne fait plus que vérifier. Relance 1.5.0-10.

## 2026-10-01 — Android : l'édition client se comportait en opérateur
**Constaté (JB)** : sur le Galaxy d'Olivier, l'APK Actibel (entrant seul) montre l'interface opérateur.
**Cause** : `sos::apply()` n'est appelé que dans `core_main` et `service.rs` ; sur Android/iOS l'app démarre par
`flutter_ffi::initialize()` (main_init) → aucun réglage SOS appliqué (conn-type, vérification, masquages).
**Fait** : `crate::sos::apply()` ajouté dans `initialize()` après le chargement du client custom (idempotent sur
desktop). À rebâtir : 1.5.0-11 (actibel d'abord, puis client + opérateur pour les APK de la release).
- **13:30** : Play géré refuse la mise à jour de l'app privée (« Cannot update a published APK ») : versionCode figé à
  68 (`pubspec 1.5.0+68`) sur tous nos builds. Workflow : `--build-number` dérivé de l'étiquette (1.5.0-12 →
  1050012, croissant ; nightly → 1) et `--build-name` = étiquette. Rebâtir 1.5.0-12 (3 runs).

## 2026-10-01 — plus d'opérateur Android
- Décidé (JB) : un téléphone ne prend jamais la main. Job `build-rustdesk-android` conditionné à `sos-incoming-only || sos-serveur == sos.actibel.be` ; les releases ne publient plus `sos-operator-*.apk`.

## 2026-10-26 — Android client : démarrage au boot par défaut
- Décidé (JB) : l'édition client Android démarre seule au boot, sans réglage sur l'appareil (tablettes iiyama d'ActiSigns).
- Fait : flutter-build.yml, étape « SOS — nom, identifiant et icône Android » : si SOS_KIND=client, défaut de KEY_START_ON_BOOT_OPT passé à true (BootReceiver.kt + MainActivity.kt), contrôlé par grep. Édition Actibel inchangée.
- Prérequis restants sur l'appareil (ADB, admin ActiSigns) : SYSTEM_ALERT_WINDOW, exclusion batterie, PROJECT_MEDIA (supprime le dialogue de capture), service d'accessibilité.
- Piège : `am force-stop be.actibel.sos` retire SOS des services d'accessibilité activés (constaté sur 3 tablettes) — le réactiver ensuite.
- Ouvert : pas encore de build. Une release client republie aussi les postes Windows/macOS (MAJ auto) : à lancer par JB.

## 2026-10-26 (16:30) — build 1.5.0-13 bloqué côté GitHub
- Fait (accord JB) : workflow flutter-nightly.yml réactivé (`gh workflow enable`, il était « disabled_manually »).
- Constaté : tout déclenchement (nightly, ci) renvoie HTTP 422 « Actions has been disabled for this repository » alors que l'API des permissions dit `enabled: true, allowed_actions: all` (dépôt public, fork de rustdesk/rustdesk). Blocage au niveau GitHub, pas dans les réglages : voir le bandeau sur https://github.com/jbfelix/rustdesk/actions.
- Ouvert : lancer 1.5.0-13 (client, sos.jbfelix.be) dès que GitHub Actions est rétabli. Les 4 tablettes Popart ont déjà l'option cochée à la main, rien d'urgent.

## 2026-10-26 (16:40) — dépôt public : risques revus
- Constaté : aucun secret dans le code ni l'historique (clés de signature dans les Secrets GitHub). Serveur relais : hbbs et hbbr tournent avec `-k _` (ps sur le VPS node, en marche depuis 6 j 18 h) → seules les applications portant la clé du serveur peuvent l'utiliser, même avec l'opérateur téléchargé depuis les releases.
- Recommandé : rester public (décision de JB en attente). Passage en privé possible plus tard : servir d'abord les mises à jour depuis notre serveur (les clients lisent les releases GitHub sans authentification), puis runner sur le Mac (minutes macOS payantes en privé), AGPL → source à fournir aux utilisateurs.
- GitHub avait suspendu les workflows du fork (« scale of GitHub Actions usage ») ; réactivés par JB le 26/10. Build 1.5.0-13 client lancé (run 40350074976).

## 31/10/2026 — retrait du runner macOS 14 par GitHub (2/11/2026)
- Fait : flutter-build.yml (branche sos), job aarch64-apple-darwin `macos-14` → `macos-15` (ee7c8e1). Job x86_64 déjà sur macos-15-intel, job iOS sur macos-latest.
- Décidé : macos-15 épinglé plutôt que macos-latest (= macos-26, Xcode plus récent, risque de casser la chaîne Flutter/Rust).
- Écarté : passer la branche par défaut sur sos (le nightly tournerait alors sur le vrai code et publierait sur le dépôt public). Le nightly reste disabled_manually ; master garde macos-14 sans conséquence.
- Laissé tel quel : playground.yml (macos-14 seulement en commentaire, jobs encore sur macos-13 retiré, lancement manuel uniquement).
- Reste ouvert : constater le premier build macOS arm64 vert sur macos-15.

## 2026-12-07 — release 1.5.0-13 incomplète, relance en 1.5.0-14
- Constaté (JB : page Téléchargements de l'annuaire mélange 12 et 13, Intune plus ancien) : la release 1.5.0-13 (run #50, 26/10) ne contient que le client Windows x64/ARM, Mac Intel et APK. Job `aarch64-apple-darwin` annulé (runner macos-14 en retrait), builds Opérateur et Actibel jamais lancés. `releases/latest` = 1.5.0-13 → les clients Mac Apple Silicon cherchent un dmg absent (MAJ auto bloquée, non vérifié sur poste). Intune : dernière version déployée 1.5.0-7 (édition Actibel sans MAJ auto, artefacts non déposés depuis).
- Constaté : GitHub avait de nouveau suspendu les workflows du fork (« scale of GitHub Actions usage ») — 2e fois après le 26/10. Réactivés (accord JB) via Chrome, puis flutter-nightly.yml activé (pas de cron sur master).
- Fait : runs #51 Client (47787927383), #52 Opérateur (47788098329), #53 Actibel sos.actibel.be (47788200570), étiquette 1.5.0-14, branche sos 056100e (premier build arm64 sur macos-15).
- Rollback : repasser la release 1.5.0-14 en pré-version → latest redevient 1.5.0-13.
- Reste : vérifier les 8 assets client/opérateur, l'import dans l'annuaire, redésactiver flutter-nightly.yml, MSI Actibel 1.5.0.14 → annuaire + app Intune (detection.ps1 du dépôt sos-actibel encore à 1.5.0.0). Piste : runner macOS auto-hébergé sur le Mac pour sortir des suspensions.
- **10:26 — tout sur sos.actibel.be (décision JB)** : sos.jbfelix.be n'est plus utilisé. Or le workflow déduisait l'édition actibel de `sos-serveur == sos.actibel.be`. #51/#52 (gravés sos.jbfelix.be) annulés ; commit dfc9bcc : entrée `sos-edition` (client|operator|actibel), serveur indépendant, défaut sos.actibel.be. Relancés : #54 Client (47790153028) et #55 Opérateur (47790315549), 1.5.0-14, sos.actibel.be, sur dfc9bcc. #53 Actibel (ancien workflow, sos.actibel.be) conservé.
- Attention : le parc installé a sos.jbfelix.be (ou remote.jbfelix.be) gravé, même serveur, même clé → garder ces DNS tant que les postes ne sont pas passés en 1.5.0-14 par MAJ auto (opérateurs et clients Mac Apple Silicon bloqués en 1.5.0-12 compris).
- **11:50 — runner Mac Studio** : runs #53–#55 finis, tout sauf aarch64-apple-darwin (annulé : « job was not acquired by Runner of type hosted », capacité macOS arm64 de GitHub ; probablement aussi la cause de #50). Tentative 2 hébergée lancée puis annulée. Décision JB : runner auto-hébergé sur le Mac Studio, compte `ghrunner`, dépôt public + verrous (commits 1f89099, 39dde45 ; « Require approval for all external contributors » posé et vérifié). Pièges à l'installation : Homebrew absent, puis Xcode non sélectionné (seulement les CLT) → script corrigé. Runner `mac-studio-sos` Idle à 11:47. Relance 1.5.0-14 Client #56 (job arm64 pris par mac-studio-sos) et Opérateur #57, mac-arm-runner=self-hosted ; les assets existants de la release sont remplacés (action-gh-release v1 supprime puis renvoie).
- Règle JB : le Mac Studio peut servir de runner à tous les projets → consigné dans les notes globales.
- **Après-midi — arm64 sur le Mac Studio, cinq pièges levés un par un** (runs #56–#64) :
  1. NASM 2.16 de nasm.us n'existe qu'en i386/x86_64 → Rosetta installée sur le Studio (ajoutée au script du runner).
  2. Xcode 27 du Studio refuse une cible < macOS 12 (Pods 10.13/10.14) → étape « cible macOS 12 », runner auto-hébergé seulement : **le dmg arm64 exige désormais macOS 12** (décision JB ; dmg Intel inchangés, 10.14, construits chez GitHub).
  3. SDK Flutter persistant sur le Studio → correctif Flutter appliqué seulement s'il ne l'est pas déjà.
  4. Trousseau de signature : mot de passe aléatoire de l'action d'import → `keychain-password` explicite ; puis « unable to build chain to self-signed root » / errSecInternalComponent → certificats intermédiaires Apple (DeveloperIDG2CA, DeveloperIDCA, AppleWWDRCAG3) dans le trousseau Système du Studio + étape liste de recherche / partition / sans verrouillage auto.
  5. create-dmg : l'AppleScript Finder échoue sans session graphique (-10810) → `--skip-jenkins` sur le runner auto-hébergé (dmg sans mise en page de fenêtre, cosmétique).
  Résultat : #63 Client et #64 Opérateur (8796482) — signature + notarisation OK, `sos-client-1.5.0-14-aarch64.dmg` et `sos-operator-1.5.0-14-aarch64.dmg` publiés ; release 1.5.0-14 complète.
- Historique : commits du matin réécrits sans trailers de co-auteur/session (règle « jamais citer l'agent ») et poussés en force (sauvegarde locale `sauvegarde-avant-purge-20261207`).
- Constaté : GitHub désactive seul flutter-nightly.yml (« disabled manually », mais aucun événement disable dans le journal de sécurité du compte) — bridage du fork. Piste écartée pour l'instant (JB) : quitter le réseau de forks (Settings › Danger Zone › Leave fork network, possible : public, 81 Mo, 0 fork) — vérifier d'abord sur un fork jetable que releases et secrets survivent.
- Reste ouvert : MSI Actibel 1.5.0.14 (artefact du run #53) → annuaire + app Intune (`detection.ps1` de sos-actibel encore à 1.5.0.0) ; constater la MAJ auto 1.5.0-12 → 1.5.0-14 sur un Mac Apple Silicon (client et opérateur) ; garder les DNS sos.jbfelix.be / remote.jbfelix.be tant que le parc n'est pas en 1.5.0-14.

