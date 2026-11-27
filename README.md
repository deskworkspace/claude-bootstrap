# claude-bootstrap

Instalador de un comando para dejar un ordenador nuevo con VS Code y Claude Code configurados como el de P.

## Mac (app Terminal)
```bash
curl -fsSL https://raw.githubusercontent.com/deskworkspace/claude-bootstrap/main/install.sh | bash
```

## Windows 10/11 (PowerShell)
```powershell
irm https://raw.githubusercontent.com/deskworkspace/claude-bootstrap/main/install.ps1 | iex
```
Abre **PowerShell** (menú Inicio → escribe PowerShell) y pégalo. Usa winget; puede pedir permiso de administrador para instalar Git y Node.

## En los dos casos Te pedirá dos cosas: autorizar GitHub (cuenta deskworkspace) en el navegador y, al final, iniciar sesión en Claude dentro de VS Code.

Este repositorio es público y **no contiene secretos**: solo descarga herramientas oficiales (VS Code, GitHub CLI) y, tras iniciar sesión, la configuración privada `deskworkspace/claude-config`.
