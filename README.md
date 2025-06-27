# GestionImprimanteLocale.ps1

[![PowerShell](https://img.shields.io/badge/PowerShell-5.0%2B-blue.svg)](https://docs.microsoft.com/powershell/)
[![Windows](https://img.shields.io/badge/Platform-Windows-lightgrey.svg)](https://www.microsoft.com/windows)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## 📋 Description

**GestionImprimanteLocale.ps1** est un script PowerShell interactif conçu pour simplifier la création, la configuration et la gestion d'imprimantes locales sous Windows. Il offre une interface utilisateur conviviale avec des valeurs par défaut personnalisables pour automatiser le déploiement d'imprimantes dans un environnement professionnel.

## ✨ Fonctionnalités

### 🖨️ Gestion complète des imprimantes
- **Création d'imprimantes** avec configuration complète
- **Suppression d'imprimantes** existantes
- **Affichage des imprimantes** installées
- **Test d'impression** automatique

### 🔌 Support des connexions
- **Port TCP/IP** : Imprimantes réseau avec adresse IP
- **Port USB** : Imprimantes locales connectées en USB
- **Validation automatique** des adresses IP
- **Gestion intelligente des ports**

### 🛠️ Configuration avancée
- **Drivers d'impression** : Liste et sélection des drivers disponibles
- **Partage réseau** : Configuration du partage d'imprimantes
- **Imprimante par défaut** : Définition automatique
- **Métadonnées** : Emplacement, commentaires, etc.

### 🎨 Interface utilisateur
- **Menu interactif** avec navigation intuitive
- **Messages colorés** pour un meilleur feedback
- **Valeurs par défaut** configurables
- **Gestion d'erreurs** complète

## 🔧 Prérequis

- **Windows 10/11** ou Windows Server 2016+
- **PowerShell 5.0** ou supérieur
- **Privilèges administrateur** requis
- **Drivers d'imprimantes** installés (optionnel, driver générique disponible)

## 📦 Installation

1. **Recupérer le script :**

   1. *Cloner le repository :*
   ```bash
   git clone git@git.villejuif.fr:dsio_infra/scripts-utiles.git
   ```
   2. *télécharger le script :*
      Il est télélchargeable [depuis ce lien](https://gitlab.villejuif.fr/dsio_infra/scripts-utiles/-/raw/main/GestionImprimanteLocale/GestionImprimanteLocale.ps1?ref_type=heads&inline=false)

2. **Vérifier la politique d'exécution PowerShell :**
   ```powershell
   Get-ExecutionPolicy
   # Si nécessaire :
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

## 🚀 Utilisation

### Lancement du script

```powershell
.\GestionImprimanteLocale.ps1
```

> ⚠️ **Important** : Le script doit être exécuté avec des privilèges administrateur.

### Interface du menu principal

```
=== MENU PRINCIPAL ===
1. Créer une nouvelle imprimante
2. Afficher les imprimantes existantes
3. Afficher les drivers disponibles
4. Supprimer une imprimante
5. Quitter
```

## ⚙️ Configuration

### Valeurs par défaut

Modifiez ces valeurs au début du script selon vos besoins :

```powershell
$DEFAULT_PRINTER_NAME = "Mon_Imprimante_Locale"
$DEFAULT_IP_ADDRESS = "192.168.1.100"
$DEFAULT_USB_PORT = "USB001"
$DEFAULT_DRIVER_NAME = "Generic / Text Only"
$DEFAULT_LOCATION = "Bureau"
$DEFAULT_COMMENT = "Imprimante créée par script PowerShell"
$DEFAULT_SHARE_NAME = "ImprimantePartagee"
```

## 📖 Guide d'utilisation détaillé

### 1. Création d'une imprimante

Le script vous guidera à travers les étapes suivantes :

#### **Étape 1 : Nom de l'imprimante**
```
Nom de l'imprimante [Mon_Imprimante_Locale]: HP_LaserJet_Bureau
```

#### **Étape 2 : Type de connexion**
```
Type de connexion :
1. Port TCP/IP (Imprimante réseau)
2. Port USB local
Choisissez le type (1 ou 2): 1
```

#### **Étape 3 : Configuration du port**

**Pour TCP/IP :**
```
Adresse IP de l'imprimante [192.168.1.100]: 192.168.1.50
```

**Pour USB :**
```
Nom du port USB [USB001]: USB002
```

#### **Étape 4 : Sélection du driver**
```
Drivers disponibles sur le système :
  1. Generic / Text Only
  2. HP LaserJet P1005
  3. Canon LBP2900
  ...

Nom du driver [Generic / Text Only]: HP LaserJet P1005
```

#### **Étape 5 : Métadonnées**
```
Emplacement de l'imprimante [Bureau]: Salle de réunion
Commentaire/Description [Imprimante créée par script PowerShell]: Imprimante principale
```

#### **Étape 6 : Confirmation et options**
```
Confirmer la création de l'imprimante? (O/N): O
Définir comme imprimante par défaut? (O/N): O
Partager l'imprimante sur le réseau? (O/N): O
Nom de partage [ImprimantePartagee]: HP_Partagee
Effectuer un test d'impression? (O/N): O
```

### 2. Gestion des imprimantes existantes

#### **Affichage des imprimantes**
- Liste toutes les imprimantes installées
- Affiche les détails : nom, driver, port, statut de partage

#### **Suppression d'imprimantes**
- Suppression sécurisée avec confirmation
- Gestion d'erreurs complète

### 3. Gestion des drivers

#### Affichage des drivers disponibles
- Liste tous les drivers d'impression installés
- Facilite la sélection du bon driver lors de la création

## 🔍 Fonctionnalités détaillées

### Validation et sécurité
- **Vérification des privilèges** administrateur au démarrage
- **Validation des adresses IP** avec regex
- **Vérification de l'existence** des imprimantes avant création
- **Confirmation utilisateur** avant suppression
- **Gestion complète des erreurs** avec messages explicites

### Types de ports supportés
- **TCP/IP Standard** : Port 9100 (Raw)
- **TCP/IP Personnalisé** : Configuration flexible
- **Ports USB** : USB001, USB002, etc.
- **Détection automatique** des ports existants

### Configuration avancée des imprimantes
- **Métadonnées complètes** : nom, emplacement, commentaire
- **Partage réseau** avec nom personnalisable
- **Imprimante par défaut** configurable
- **Test d'impression** intégré

## 🛠️ Dépannage

### Problèmes courants

#### "Accès refusé"
```bash
# Solution : Lancer PowerShell en tant qu'administrateur
Clic droit -> "Exécuter en tant qu'administrateur"
```

#### "Driver non trouvé"
```bash
# Le script proposera automatiquement le driver générique
# Ou installez le driver approprié avant d'exécuter le script
```

#### "Port déjà utilisé"
```bash
# Le script détecte automatiquement les ports existants
# Aucune action requise
```

#### "Impossible de créer le port TCP/IP"
```bash
# Vérifiez :
# - L'adresse IP est correcte et accessible
# - L'imprimante est allumée et connectée au réseau
# - Aucun pare-feu ne bloque la connexion
```

### Logs et debug

Le script affiche des messages colorés pour indiquer l'état des opérations :
- **Vert** : Opération réussie
- **Rouge** : Erreur
- **Jaune** : Information ou étape en cours
- **Gris** : Détails de configuration

## 📊 Exemples d'utilisation

### Scenario 1 : Imprimante réseau
```
Nom : HP_LaserJet_RH
Type : TCP/IP
IP : 192.168.10.50
Driver : HP LaserJet P1005
Emplacement : Service RH
Partage : Oui (HP_RH)
```

### Scenario 2 : Imprimante USB locale
```
Nom : Canon_Reception
Type : USB
Port : USB001
Driver : Canon LBP2900
Emplacement : Réception
Partage : Non
```

### Scenario 3 : Imprimante générique
```
Nom : Imprimante_Test
Type : TCP/IP
IP : 192.168.1.200
Driver : Generic / Text Only
Test d'impression : Oui
```

## 🔄 Workflow GitLab CI/CD

### Exemple de pipeline `.gitlab-ci.yml`

```yaml
stages:
  - validate
  - deploy

validate-script:
  stage: validate
  script:
    - powershell.exe -Command "Get-Help .\GestionImprimanteLocale.ps1"
    - powershell.exe -ExecutionPolicy Bypass -Command ".\GestionImprimanteLocale.ps1 -WhatIf"
  only:
    - merge_requests

deploy-to-servers:
  stage: deploy
  script:
    - copy GestionImprimanteLocale.ps1 \\server\scripts\
  only:
    - main
```

## 📝 Changelog

### Version 1.0.0
- Interface interactive complète
- Support TCP/IP et USB
- Gestion des drivers
- Configuration des métadonnées
- Test d'impression intégré

## 🤝 Contribution

1. **Fork** le projet
2. **Créer** une branche pour votre fonctionnalité (`git checkout -b feature/nouvelle-fonctionnalite`)
3. **Commit** vos changements (`git commit -am 'Ajout nouvelle fonctionnalité'`)
4. **Push** vers la branche (`git push origin feature/nouvelle-fonctionnalite`)
5. **Créer** une Merge Request

## 👥 Auteurs

- **Joachim COQBLIN* - *Développement initial* - [Gitlab](https://gitlab.villejuif.fr/J-COQBLIN)

## 🙏 Remerciements

- Équipe IT pour les tests et retours
- Communauté PowerShell pour les bonnes pratiques
- Utilisateurs finaux pour leurs suggestions

## 📞 Support

Pour toute question ou problème :
- **Issues GitLab** : [Créer un ticket](https://gitlab.villejuif.fr/dsio_infra/scripts-utiles/-/issues)
- **Documentation** : [Wiki du projet](https://gitlab.com/votre-projet/gestion-imprimante-locale/-/wikis/home)

---

**Note** : Ce script a été testé sur Windows 10/11 et Windows Server 2019/2022. Pour d'autres versions, des ajustements peuvent être nécessaires.