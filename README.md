> [!NOTE]
> Ceci est la version interne de l'outil. Une version publique, anonymisée et maintenue sous licence AGPLv3 est disponible sur [ce dépôt GitLab](https://gitlab.villejuif.fr/depots-public/public-gestionimprimantelocale).

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg?style=for-the-badge&logo=powershell&logoColor=white)](https://docs.microsoft.com/powershell/)
[![Windows](https://img.shields.io/badge/Platform-Windows-lightgrey.svg?style=for-the-badge&logo=windows&logoColor=white)](https://www.microsoft.com/windows)

# GestionImprimanteLocale.ps1

## 📋 Description
**GestionImprimanteLocale.ps1** est un script PowerShell interactif conçu pour simplifier la création, la configuration et la gestion d'imprimantes locales sous Windows. Il offre une interface utilisateur conviviale avec des valeurs par défaut personnalisables pour automatiser le déploiement d'imprimantes.

## ✨ Fonctionnalités
-   **Création, suppression et affichage** des imprimantes.
-   Support des ports **TCP/IP** et **USB**.
-   Configuration avancée (drivers, partage, imprimante par défaut).
-   Interface de menu interactive et colorée.
-   **Test d'impression** après création.

## 🔧 Prérequis
-   Windows 10/11 ou Windows Server 2016+.
-   PowerShell 5.0 ou supérieur.
-   **Privilèges administrateur** pour exécuter le script.

## 🚀 Utilisation
1.  Ouvrez une console PowerShell **en tant qu'administrateur**.
2.  Naviguez jusqu'au répertoire du script.
3.  Exécutez la commande :
    ```powershell
    .\GestionImprimanteLocale.ps1
    ```
4.  Suivez les instructions du menu.

### Interface du menu principal
```
=== MENU PRINCIPAL ===
1. Créer une nouvelle imprimante
2. Afficher les imprimantes existantes
3. Afficher les drivers disponibles
4. Supprimer une imprimante
5. Quitter
```

## 📖 Guide d'utilisation détaillé
Le script vous guidera à travers les étapes suivantes pour la création :

#### **Étape 1 : Nom de l'imprimante**
```
Nom de l'imprimante [Mon_Imprimante_Locale]: HP_LaserJet_Bureau
```

#### **Étape 2 : Type de connexion (TCP/IP ou USB)**
```
Type de connexion :
1. Port TCP/IP (Imprimante réseau)
2. Port USB local
Choisissez le type (1 ou 2): 1
```

#### **Étape 3 : Sélection du driver**
```
Drivers disponibles sur le système :
  1. Generic / Text Only
  2. HP LaserJet P1005
  3. Canon LBP2900
  ...
Nom du driver [Generic / Text Only]: HP LaserJet P1005
```

#### **Étape 4 : Confirmation et options**
```
Confirmer la création de l'imprimante? (O/N): O
Définir comme imprimante par défaut? (O/N): O
Partager l'imprimante sur le réseau? (O/N): O
Nom de partage [ImprimantePartagee]: HP_Partagee
Effectuer un test d'impression? (O/N): O
```

## ⚙️ Configuration
Les valeurs par défaut (nom de l'imprimante, IP, etc.) peuvent être modifiées directement au début du fichier de script pour s'adapter à votre environnement.
