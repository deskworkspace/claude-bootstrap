# Instalador de un solo comando para Windows 10/11. En PowerShell:
#   irm https://raw.githubusercontent.com/deskworkspace/claude-bootstrap/main/install.ps1 | iex
# Instala con winget: VS Code, Git for Windows, Node.js LTS y GitHub CLI; la extensión Claude Code;
# te pide iniciar sesión en GitHub; descarga la configuración PRIVADA (deskworkspace/claude-config)
# y ejecuta su setup-windows.ps1. Este archivo es público y no contiene ningún secreto.
$ErrorActionPreference = 'Continue'   # los errores importantes se comprueban a mano (throw)
function Paso($t) { Write-Host "`n> $t" -ForegroundColor Cyan }
function Ok($t)   { Write-Host "  [ok] $t" }
function Refrescar-Path { $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User') }

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  throw "Falta winget. Instala 'App Installer' desde Microsoft Store y vuelve a ejecutar este comando."
}

# 1. Programas (winget puede pedir permiso de administrador para Git y Node)
Paso 'Instalando programas con winget'
$paquetes = @(
  @{ id = 'Microsoft.VisualStudioCode'; cmd = 'code';  extra = @('--scope','user') },
  @{ id = 'Git.Git';                    cmd = 'git';   extra = @() },
  @{ id = 'OpenJS.NodeJS.LTS';          cmd = 'node';  extra = @() },
  @{ id = 'GitHub.cli';                 cmd = 'gh';    extra = @() }
)
foreach ($p in $paquetes) {
  Refrescar-Path
  if (Get-Command $p.cmd -ErrorAction SilentlyContinue) { Ok "$($p.id) ya instalado"; continue }
  & winget install --id $p.id -e --silent --accept-package-agreements --accept-source-agreements @($p.extra)
  if ($LASTEXITCODE -ne 0) { throw "No se pudo instalar $($p.id) (código $LASTEXITCODE)." }
  Ok "$($p.id) instalado"
}
Refrescar-Path

# 2. Extensión de Claude Code para VS Code
Paso 'Extensión Claude Code'
& code --install-extension anthropic.claude-code --force | Out-Null
Ok 'instalada'

# 3. GitHub (cuenta deskworkspace)
Paso 'GitHub: inicia sesión con la cuenta deskworkspace'
& gh auth status 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
  Write-Host '  Se abrirá el navegador. Comprueba que estás como deskworkspace, pega el código y autoriza.'
  & gh auth login --hostname github.com --git-protocol https --web
}
& gh auth setup-git | Out-Null
Ok "sesión: $(& gh api user --jq .login)"

# 4. Descargar la configuración privada y ejecutar su instalador
Paso 'Descargando deskworkspace/claude-config'
$dest = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Proyectos IA\claude-config'
if (-not (Test-Path (Join-Path $dest '.git'))) {
  New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
  & gh repo clone deskworkspace/claude-config $dest
  if ($LASTEXITCODE -ne 0) { throw 'No se pudo descargar claude-config.' }
} else { & git -C $dest pull --quiet }
Ok "en $dest"

& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dest 'setup-windows.ps1')

Paso 'Listo'
Write-Host '  Abre VS Code, inicia sesión en Claude Code con tu cuenta de Claude y escribe /mcp para autorizar figma.'
Write-Host '  Recomendado: en VS Code, Cuenta (abajo a la izquierda) -> Backup and Sync Settings -> GitHub.'
