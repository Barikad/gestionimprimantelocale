> [English version below](#english-version)

# GestionImprimanteLocale.ps1

[![License: AGPL v3](https://img.shields.io/badge/License-AGPLv3-blue.svg?style=for-the-badge)](https://www.gnu.org/licenses/agpl-3.0)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg?style=for-the-badge&logo=powershell&logoColor=white)](https://docs.microsoft.com/powershell/)
[![Windows](https://img.shields.io/badge/Platform-Windows-lightgrey.svg?style=for-the-badge&logo=windows&logoColor=white)](https://www.microsoft.com/windows)

Script PowerShell interactif pour simplifier la gestion d'imprimantes locales sous Windows.

## 🚀 Utilisation

Exécutez le script avec des privilèges administrateur :
```powershell
.\GestionImprimanteLocale.ps1
```
Le menu principal vous guidera :
```
=== MENU PRINCIPAL ===
1. Créer une nouvelle imprimante
2. Afficher les imprimantes existantes
3. Afficher les drivers disponibles
4. Supprimer une imprimante
5. Quitter
```

## Exemple de Création

Le script vous demandera interactivement toutes les informations nécessaires :
- **Nom de l'imprimante**
- **Type de connexion** (TCP/IP ou USB)
- **Adresse IP** ou port USB
- **Nom du driver** (avec une liste de sélection)
- **Options** (partage, imprimante par défaut, etc.)

## ⚖️ Licence

Ce script est distribué sous la licence [GNU Affero General Public License Version 3 (AGPLv3)](./LICENCE.md).

---
---

# English Version

# Manage-LocalPrinter.ps1

[![License: AGPL v3](https://img.shields.io/badge/License-AGPLv3-blue.svg?style=for-the-badge)](https://www.gnu.org/licenses/agpl-3.0)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg?style=for-the-badge&logo=powershell&logoColor=white)](https://docs.microsoft.com/powershell/)
[![Windows](https://img.shields.io/badge/Platform-Windows-lightgrey.svg?style=for-the-badge&logo=windows&logoColor=white)](https://www.microsoft.com/windows)

An interactive PowerShell script to simplify the management of local printers in Windows.

## 🚀 Usage

Run the script with administrator privileges:
```powershell
.\GestionImprimanteLocale.ps1
```
The main menu will guide you:
```
=== MAIN MENU ===
1. Create a new printer
2. List existing printers
3. List available drivers
4. Delete a printer
5. Exit
```

## Creation Example

The script will interactively ask for all necessary information:
- **Printer Name**
- **Connection Type** (TCP/IP or USB)
- **IP Address** or USB port
- **Driver Name** (with a selection list)
- **Options** (sharing, default printer, etc.)

## ⚖️ License

This script is distributed under the [GNU Affero General Public License Version 3 (AGPLv3)](./LICENSE.md).