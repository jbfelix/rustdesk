# Runner macOS Apple Silicon auto-hébergé (Mac Studio)

Pourquoi : les runners macOS arm64 hébergés par GitHub annulent nos jobs faute de capacité
(« job was not acquired by Runner of type hosted », runs #50, #53–#55). Décision JB du 7/12/2026 :
runner sur le Mac Studio, compte macOS dédié `ghrunner`, dépôt laissé public avec verrous.

- Installation : `bash installer-runner-mac.sh` sur le Mac Studio, depuis un compte admin. Retrait : `--retirer`.
- Workflow : entrée `mac-arm-runner` de flutter-nightly.yml (défaut `self-hosted` ; `hosted` = repli GitHub).
  Seul le job `aarch64-apple-darwin` l'utilise (étiquettes self-hosted, macOS, ARM64, sos). Les appelants
  autres que nightly gardent `hosted` (défaut de flutter-build.yml).
- Différences gérées dans le job : Homebrew en lecture seule (installe seulement ce qui manque), NASM sans sudo
  (RUNNER_TEMP), correctif create-dmg ignoré si non inscriptible, trousseau `rustdesk` supprimé avant et après.
- Verrous (dépôt public) : runner jamais ciblé par un workflow `pull_request` ; Settings › Actions › General ›
  « Require approval for all external contributors » ; le Mac doit être allumé et éveillé pendant un build.
- Journal du service : `/Users/ghrunner/Library/Logs/ghrunner.log`. État : `sudo launchctl print system/be.jbfelix.ghrunner`.
