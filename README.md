[![License: AGPL v3](https://img.shields.io/badge/License-AGPLv3-blue.svg?style=for-the-badge)](https://www.gnu.org/licenses/agpl-3.0)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg?style=for-the-badge&logo=powershell&logoColor=white)](https://docs.microsoft.com/powershell/)
[![Windows](https://img.shields.io/badge/Platform-Windows-lightgrey.svg?style=for-the-badge&logo=windows&logoColor=white)](https://www.microsoft.com/windows)

[English Version below](#english-version)

# Gestionnaire d'Imprimantes Locales

## Objectif
Ce script PowerShell fournit une interface en ligne de commande interactive pour simplifier la création, la gestion et la suppression d'imprimantes locales sur un poste de travail Windows.

## Installation
Aucune installation n'est requise. Il suffit de lancer le script principal dans une console PowerShell.
```bash
git clone https://gitlab.villejuif.fr/depots-public/public-gestionimprimantelocale.git
cd public-gestionimprimantelocale
```

## Fonctionnement
Le script est entièrement piloté par un menu. Il guide l'utilisateur à travers les différentes étapes de configuration d'une imprimante, de la création du port (TCP/IP ou USB) à l'assignation d'un pilote, en passant par les options de partage et de test.

### Options du Menu Principal
1.  **Créer une nouvelle imprimante :** Lance un assistant qui demande toutes les informations nécessaires.
2.  **Afficher les imprimantes existantes :** Liste toutes les imprimantes actuellement installées.
3.  **Afficher les drivers disponibles :** Liste tous les pilotes d'imprimante installés.
4.  **Supprimer une imprimante :** Permet de sélectionner une imprimante à supprimer.
5.  **Quitter :** Ferme le script.

## Mode d'emploi
1.  Ouvrez une console PowerShell **en tant qu'administrateur**.
2.  Exécutez la commande suivante :
    ```powershell
    .\GestionImprimanteLocale.ps1
    ```
3.  Suivez les instructions affichées dans le menu.

## Licence
Ce projet est sous licence AGPLv3. Voir le fichier [LICENSE](LICENSE) pour plus de détails.

---
<a name="english-version"></a>

# Local Printer Manager (English Version)

## Objective
This PowerShell script provides an interactive command-line interface to simplify the creation, management, and deletion of local printers on a Windows workstation.

## Installation
No installation is required. Simply run the main script in a PowerShell console.
```bash
git clone https://gitlab.villejuif.fr/depots-public/public-gestionimprimantelocale.git
cd public-gestionimprimantelocale
```

## How It Works
The script is entirely menu-driven. It guides the user through the various steps of configuring a printer, from creating the port (TCP/IP or USB) to assigning a driver, including sharing and testing options.

### Main Menu Options
1.  **Create a new printer:** Launches a wizard that asks for all necessary information.
2.  **List existing printers:** Lists all currently installed printers.
3.  **List available drivers:** Lists all installed printer drivers.
4.  **Delete a printer:** Allows you to select a printer to delete.
5.  **Exit:** Closes the script.

## Usage
1.  Open a PowerShell console **as an administrator**.
2.  Run the following command:
    ```powershell
    .\GestionImprimanteLocale.ps1
    ```
3.  Follow the instructions displayed in the menu.

## License
This project is licensed under the AGPLv3 License. See the [LICENSE](LICENSE) file for details.