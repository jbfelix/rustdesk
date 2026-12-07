#!/bin/bash
# Runner GitHub Actions auto-hébergé pour le job macOS Apple Silicon de SOS (fork jbfelix/rustdesk).
# À lancer sur le Mac Studio, depuis un compte ADMINISTRATEUR (sudo), dans Terminal :
#   bash installer-runner-mac.sh
# Idempotent : relançable. Le jeton d'inscription (GitHub › Settings › Actions › Runners › New self-hosted
# runner, valable 1 h) est demandé en saisie masquée ; il n'est ni affiché ni stocké.
# Retour arrière : bash installer-runner-mac.sh --retirer
set -euo pipefail

DEPOT="https://github.com/jbfelix/rustdesk"
COMPTE="ghrunner"
MAISON="/Users/$COMPTE"
DOSSIER="$MAISON/actions-runner"
NOM="mac-studio-sos"
ETIQUETTES="sos"
PLIST="/Library/LaunchDaemons/be.jbfelix.ghrunner.plist"
BREW="/opt/homebrew/bin/brew"

etape() { printf '\n\033[1m== %s\033[0m\n' "$*"; }
stop()  { printf '\033[31mERREUR : %s\033[0m\n' "$*" >&2; exit 1; }

if [ "${1:-}" = "--retirer" ]; then
  etape "Retrait du runner"
  sudo launchctl bootout system "$PLIST" 2>/dev/null || true
  sudo rm -f "$PLIST"
  if [ -x "$DOSSIER/config.sh" ]; then
    read -r -s -p "Jeton de RETRAIT (GitHub › Runners › $NOM › Remove) : " T; echo
    sudo -u "$COMPTE" -H bash -c "cd '$DOSSIER' && ./config.sh remove --token '$T'" || true
  fi
  echo "Compte $COMPTE conservé. Pour le supprimer : sudo sysadminctl -deleteUser $COMPTE"
  exit 0
fi

etape "Contrôles"
[ "$(uname -m)" = arm64 ] || stop "ce Mac n'est pas Apple Silicon"
sudo -v
# Le build Flutter macOS exige Xcode complet : les Command Line Tools seuls ne suffisent pas.
XCODE=$(ls -d /Applications/Xcode*.app 2>/dev/null | head -1 || true)
[ -n "$XCODE" ] || stop "Xcode complet absent (seulement les Command Line Tools) : installer Xcode depuis l'App Store, l'ouvrir une fois, puis relancer"
case "$(xcode-select -p)" in
  "$XCODE"/*) ;;
  *) echo "Sélection de $XCODE comme outils de développement actifs"; sudo xcode-select -s "$XCODE/Contents/Developer" ;;
esac
xcodebuild -version | head -1
sudo xcodebuild -license accept 2>/dev/null || true
sudo xcodebuild -runFirstLaunch 2>/dev/null || true
[ -x "$BREW" ] || stop "Homebrew absent dans /opt/homebrew (https://brew.sh), puis relancer"
# NASM 2.16 de nasm.us (exigé par le workflow, pas de version 2.x dans Homebrew) n'existe qu'en i386/x86_64 :
# Rosetta est nécessaire, comme sur les runners arm64 de GitHub.
if /usr/bin/pgrep -q oahd; then echo "Rosetta présente"; else sudo softwareupdate --install-rosetta --agree-to-license; fi

etape "Certificats intermédiaires Apple (chaîne de signature Developer ID)"
# Sans eux, codesign échoue : « unable to build chain to self-signed root » / errSecInternalComponent.
for c in DeveloperIDG2CA DeveloperIDCA AppleWWDRCAG3; do
  curl -fsSL "https://www.apple.com/certificateauthority/$c.cer" -o "/tmp/$c.cer"
  sudo security add-certificates -k /Library/Keychains/System.keychain "/tmp/$c.cer" 2>/dev/null || echo "$c déjà présent"
done

etape "Compte macOS dédié « $COMPTE » (standard, masqué de l'écran de connexion)"
if id "$COMPTE" >/dev/null 2>&1; then
  echo "déjà présent"
else
  echo "Choisis un mot de passe pour $COMPTE (non utilisé au quotidien ; à garder dans le gestionnaire) :"
  sudo sysadminctl -addUser "$COMPTE" -fullName "GitHub runner SOS" -shell /bin/zsh -home "$MAISON" -password -
  sudo createhomedir -c -u "$COMPTE" >/dev/null
  sudo dscl . create "/Users/$COMPTE" IsHidden 1
fi

etape "Outils Homebrew (installés par l'admin, en lecture seule pour $COMPTE)"
export HOMEBREW_NO_AUTO_UPDATE=1
"$BREW" install llvm create-dmg pkg-config cmake ninja autoconf automake libtool wget cocoapods

etape "Rust (rustup) pour $COMPTE"
if sudo -u "$COMPTE" -H test -x "$MAISON/.cargo/bin/rustup"; then
  echo "déjà présent"
else
  sudo -u "$COMPTE" -H bash -c 'curl -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain none --no-modify-path'
fi

etape "Logiciel du runner GitHub"
REL=$(curl -fsSL https://api.github.com/repos/actions/runner/releases/latest)
V=$(printf '%s' "$REL" | python3 -c 'import json,sys;print(json.load(sys.stdin)["tag_name"].lstrip("v"))')
SHA=$(printf '%s' "$REL" | python3 -c 'import json,sys,re;b=json.load(sys.stdin)["body"];print(re.search(r"BEGIN SHA osx-arm64 -->([0-9a-f]{64})",b).group(1))')
ARCHIVE="actions-runner-osx-arm64-$V.tar.gz"
if sudo -u "$COMPTE" -H test -x "$DOSSIER/config.sh"; then
  echo "déjà installé (mise à jour automatique par le runner lui-même)"
else
  sudo -u "$COMPTE" -H bash -c "mkdir -p '$DOSSIER' && cd '$DOSSIER' && curl -fsSLO 'https://github.com/actions/runner/releases/download/v$V/$ARCHIVE' && echo '$SHA  $ARCHIVE' | shasum -a 256 -c - && tar xzf '$ARCHIVE' && rm '$ARCHIVE'"
fi

etape "Inscription auprès de $DEPOT"
if sudo -u "$COMPTE" -H test -f "$DOSSIER/.runner"; then
  echo "déjà inscrit"
else
  echo "Ouvre $DEPOT/settings/actions/runners/new (macOS, ARM64) et copie le jeton de la ligne « ./config.sh --token »."
  read -r -s -p "Jeton d'inscription : " T; echo
  sudo -u "$COMPTE" -H bash -c "cd '$DOSSIER' && ./config.sh --unattended --replace --url '$DEPOT' --token '$T' --name '$NOM' --labels '$ETIQUETTES' --work _work"
  unset T
fi

etape "Service système (LaunchDaemon, tourne sans session ouverte)"
sudo tee "$PLIST" >/dev/null <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>be.jbfelix.ghrunner</string>
  <key>UserName</key><string>$COMPTE</string>
  <key>SessionCreate</key><true/>
  <key>WorkingDirectory</key><string>$DOSSIER</string>
  <key>ProgramArguments</key><array><string>$DOSSIER/run.sh</string></array>
  <key>EnvironmentVariables</key><dict>
    <key>HOME</key><string>$MAISON</string>
    <key>PATH</key><string>$MAISON/.cargo/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
    <key>HOMEBREW_NO_AUTO_UPDATE</key><string>1</string>
    <key>LANG</key><string>en_US.UTF-8</string>
  </dict>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardOutPath</key><string>$MAISON/Library/Logs/ghrunner.log</string>
  <key>StandardErrorPath</key><string>$MAISON/Library/Logs/ghrunner.log</string>
</dict></plist>
PL
sudo -u "$COMPTE" -H mkdir -p "$MAISON/Library/Logs"
sudo chown root:wheel "$PLIST" && sudo chmod 644 "$PLIST"
sudo launchctl bootout system "$PLIST" 2>/dev/null || true
sudo launchctl bootstrap system "$PLIST"
sleep 5
sudo launchctl print system/be.jbfelix.ghrunner | grep -E "state =|pid =" || true
sudo tail -n 5 "$MAISON/Library/Logs/ghrunner.log" || true

etape "Veille"
pmset -g | grep -E "^ *sleep " || true
echo "Si « sleep » n'est pas 0, le Mac peut s'endormir pendant un build : sudo pmset -c sleep 0 (sur secteur)."

etape "Terminé — le runner doit apparaître « Idle » sur $DEPOT/settings/actions/runners"
