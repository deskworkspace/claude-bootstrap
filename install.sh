#!/bin/bash
# Instalador de un solo comando para un Mac nuevo:
#   curl -fsSL https://raw.githubusercontent.com/deskworkspace/claude-bootstrap/main/install.sh | bash
# Instala VS Code + extensión Claude Code + GitHub CLI, te pide iniciar sesión en GitHub,
# descarga la configuración PRIVADA (deskworkspace/claude-config) y ejecuta su setup-mac.sh.
# Este archivo es público y no contiene ningún secreto. No usa sudo.
set -euo pipefail

ARCH="$(uname -m)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
export PATH="$HOME/.pixi/bin:$HOME/.local/node/bin:$HOME/.local/bin:$PATH"
mkdir -p "$HOME/.local/bin"
paso() { printf '\n\033[1m▶ %s\033[0m\n' "$1"; }
ok()   { printf '  ✓ %s\n' "$1"; }

[ "$(uname -s)" = Darwin ] || { echo "Este instalador es para macOS."; exit 1; }

# ── 1. VS Code ──────────────────────────────────────────────────────────────
paso "VS Code"
APP=""
for d in "/Applications/Visual Studio Code.app" "$HOME/Applications/Visual Studio Code.app"; do [ -d "$d" ] && APP="$d"; done
if [ -z "$APP" ]; then
  curl -fsSL "https://update.code.visualstudio.com/latest/darwin-universal/stable" -o "$TMP/vscode.zip"
  mkdir -p "$HOME/Applications"
  ditto -x -k "$TMP/vscode.zip" "$HOME/Applications/"
  APP="$HOME/Applications/Visual Studio Code.app"
  codesign --verify --deep --strict "$APP" >/dev/null 2>&1 && ok "instalado en ~/Applications (firma de Microsoft verificada)" || { echo "  La firma de VS Code no es válida; abortando."; exit 1; }
else
  ok "ya instalado"
fi
CODE="$APP/Contents/Resources/app/bin/code"
"$CODE" --install-extension anthropic.claude-code --force >/dev/null 2>&1 && ok "extensión Claude Code instalada" || echo "  ! no se pudo instalar la extensión; instálala desde VS Code (busca 'Claude Code')."

# ── 2. GitHub CLI ───────────────────────────────────────────────────────────
paso "GitHub CLI"
if ! command -v gh >/dev/null 2>&1; then
  GA=$([ "$ARCH" = arm64 ] && echo arm64 || echo amd64)
  TAG=$(curl -fsSL https://api.github.com/repos/cli/cli/releases/latest | grep -m1 '"tag_name"' | cut -d'"' -f4); V=${TAG#v}
  curl -fsSL "https://github.com/cli/cli/releases/download/$TAG/gh_${V}_macOS_${GA}.zip" -o "$TMP/gh.zip"
  curl -fsSL "https://github.com/cli/cli/releases/download/$TAG/gh_${V}_checksums.txt" -o "$TMP/gh.sums"
  (cd "$TMP" && grep " gh_${V}_macOS_${GA}.zip\$" gh.sums | sed "s| gh_${V}_macOS_${GA}.zip| gh.zip|" | shasum -a 256 -c - >/dev/null)
  (cd "$TMP" && unzip -q gh.zip && cp "gh_${V}_macOS_${GA}/bin/gh" "$HOME/.local/bin/gh")
fi
ok "$(gh --version | head -1)"

# ── 3. Iniciar sesión en GitHub (cuenta deskworkspace) ──────────────────────
paso "GitHub: inicia sesión con la cuenta deskworkspace"
if ! gh auth status >/dev/null 2>&1; then
  echo "  Se abrirá el navegador. Comprueba que estás como deskworkspace, pega el código y autoriza."
  gh auth login --hostname github.com --git-protocol https --web < /dev/tty
fi
ok "sesión: $(gh api user --jq .login)"

# ── 4. Descargar la configuración privada y ejecutar el instalador ──────────
paso "Descargando deskworkspace/claude-config"
gh api repos/deskworkspace/claude-config/tarball > "$TMP/cfg.tgz"
mkdir -p "$TMP/cfg" && tar -xzf "$TMP/cfg.tgz" -C "$TMP/cfg" --strip-components=1
ok "descargada"
bash "$TMP/cfg/setup-mac.sh" < /dev/tty

# ── 5. Copia de trabajo de claude-config (para que se sincronice sola) ──────
DEST="$HOME/Documents/Proyectos IA/claude-config"
if [ ! -d "$DEST/.git" ] && command -v git >/dev/null 2>&1; then
  mkdir -p "$HOME/Documents/Proyectos IA"
  gh repo clone deskworkspace/claude-config "$DEST" >/dev/null 2>&1 && ok "claude-config en $DEST"
fi

paso "Listo"
echo "  Abre VS Code, inicia sesión en Claude Code con tu cuenta de Claude y escribe /mcp para autorizar figma."
echo "  Recomendado: en VS Code, Cuenta (abajo a la izquierda) → Backup and Sync Settings → GitHub."
