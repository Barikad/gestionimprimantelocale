> [!NOTE]
> Ceci est la version interne de l'outil. Une version publique, anonymisée et maintenue sous licence AGPLv3 est disponible sur [ce dépôt GitLab](https://gitlab.villejuif.fr/depots-public/public-gestionimprimantelocale).

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg?style=for-the-badge&logo=powershell&logoColor=white)](https://docs.microsoft.com/powershell/)
[![Windows](https://img.shields.io/badge/Platform-Windows-lightgrey.svg?style=for-the-badge&logo=windows&logoColor=white)](https://www.microsoft.com/windows)

# Gestionnaire d'Imprimantes Locales

## Objectif
Ce script PowerShell fournit une interface en ligne de commande interactive pour simplifier la création, la gestion et la suppression d'imprimantes locales sur un poste de travail Windows.

## Fonctionnement
Le script est entièrement piloté par un menu. Il guide l'utilisateur à travers les différentes étapes de configuration d'une imprimante, de la création du port (TCP/IP ou USB) à l'assignation d'un pilote, en passant par les options de partage et de test.

### Options du Menu Principal
1.  **Créer une nouvelle imprimante :** Lance un assistant qui demande toutes les informations nécessaires (nom, type de port, adresse IP/port USB, pilote, etc.).
2.  **Afficher les imprimantes existantes :** Liste toutes les imprimantes actuellement installées sur le système.
3.  **Afficher les drivers disponibles :** Liste tous les pilotes d'imprimante installés sur le système.
4.  **Supprimer une imprimante :** Affiche la liste des imprimantes et permet d'en sélectionner une à supprimer.
5.  **Quitter :** Ferme le script.

## Installation
Aucune installation n'est requise. Il suffit de lancer le script principal dans une console PowerShell.

## Mode d'emploi
1.  Ouvrez une console PowerShell **en tant qu'administrateur**.
2.  Naviguez jusqu'au répertoire du script.
3.  Exécutez la commande suivante :
    ```powershell
    .\GestionImprimanteLocale.ps1
    ```
4.  Suivez les instructions affichées dans le menu.

## Paramètres
Ce script ne prend aucun paramètre en ligne de commande. Toutes les configurations se font de manière interactive via le menu.
Les valeurs par défaut (nom de l'imprimante, IP, etc.) peuvent être modifiées directement au début du fichier de script.