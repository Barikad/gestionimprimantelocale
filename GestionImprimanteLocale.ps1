# Script PowerShell pour créer une imprimante locale
# Nécessite des privilèges administrateur

# ==============================================
# VALEURS PAR DÉFAUT - Modifiez selon vos besoins
# ==============================================
$DEFAULT_PRINTER_NAME = "Mon_Imprimante_Locale"
$DEFAULT_IP_ADDRESS = "192.168.1.100"
$DEFAULT_USB_PORT = "USB001"
$DEFAULT_DRIVER_NAME = "Generic / Text Only"
$DEFAULT_LOCATION = "Bureau"
$DEFAULT_COMMENT = "Imprimante créée par script PowerShell"
$DEFAULT_SHARE_NAME = "ImprimantePartagee"

# Vérifier les privilèges administrateur
function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Fonction pour afficher les messages avec couleurs
function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

# Fonction pour collecter les informations de l'utilisateur
function Get-PrinterConfiguration {
    Write-ColorOutput "=== Configuration de l'imprimante ===" "Cyan"
    Write-Host ""
    
    # Nom de l'imprimante
    $PrinterNameInput = Read-Host "Nom de l'imprimante [$DEFAULT_PRINTER_NAME]"
    $PrinterName = if ([string]::IsNullOrEmpty($PrinterNameInput)) { $DEFAULT_PRINTER_NAME } else { $PrinterNameInput }
    
    # Type de port
    Write-ColorOutput "`nType de connexion :" "Yellow"
    Write-ColorOutput "1. Port TCP/IP (Imprimante réseau)" "White"
    Write-ColorOutput "2. Port USB local" "White"
    
    do {
        $portChoice = Read-Host "Choisissez le type (1 ou 2)"
    } while ($portChoice -ne "1" -and $portChoice -ne "2")
    
    # Configuration du port selon le choix
    if ($portChoice -eq "1") {
        # Port TCP/IP
        Write-ColorOutput "`nVous pouvez utiliser soit une adresse IP soit un nom DNS/hostname" "Gray"
        $hostInput = Read-Host "Adresse IP ou nom DNS de l'imprimante [$DEFAULT_IP_ADDRESS]"
        $hostAddress = if ([string]::IsNullOrEmpty($hostInput)) { $DEFAULT_IP_ADDRESS } else { $hostInput }
        
        # Validation : IP ou nom DNS
        $isValidIP = $hostAddress -match '^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}
    } else {
        # Port USB
        $usbInput = Read-Host "Nom du port USB [$DEFAULT_USB_PORT]"
        $PortName = if ([string]::IsNullOrEmpty($usbInput)) { $DEFAULT_USB_PORT } else { $usbInput }
        $PortType = "USB"
        $PortAddress = $PortName
    }
    
    # Driver d'impression
    Write-ColorOutput "`nDrivers disponibles sur le système :" "Yellow"
    $availableDrivers = Get-PrinterDriver | Select-Object -ExpandProperty Name
    if ($availableDrivers.Count -gt 0) {
        for ($i = 0; $i -lt [Math]::Min($availableDrivers.Count, 10); $i++) {
            Write-ColorOutput "  $($i+1). $($availableDrivers[$i])" "Gray"
        }
        if ($availableDrivers.Count -gt 10) {
            Write-ColorOutput "  ... et $($availableDrivers.Count - 10) autres" "Gray"
        }
    }
    
    $driverInput = Read-Host "`nNom du driver [$DEFAULT_DRIVER_NAME]"
    $DriverName = if ([string]::IsNullOrEmpty($driverInput)) { $DEFAULT_DRIVER_NAME } else { $driverInput }
    
    # Emplacement
    $locationInput = Read-Host "Emplacement de l'imprimante [$DEFAULT_LOCATION]"
    $Location = if ([string]::IsNullOrEmpty($locationInput)) { $DEFAULT_LOCATION } else { $locationInput }
    
    # Commentaire
    $commentInput = Read-Host "Commentaire/Description [$DEFAULT_COMMENT]"
    $Comment = if ([string]::IsNullOrEmpty($commentInput)) { $DEFAULT_COMMENT } else { $commentInput }
    
    # Retourner la configuration
    return @{
        PrinterName = $PrinterName
        PortName = $PortName
        PortAddress = $PortAddress
        PortType = $PortType
        DriverName = $DriverName
        Location = $Location
        Comment = $Comment
    }
}

# Fonction principale
function New-LocalPrinter {
    # Collecter la configuration auprès de l'utilisateur
    $config = Get-PrinterConfiguration
    
    Write-ColorOutput "`n=== Script de création d'imprimante locale ===" "Cyan"
    Write-ColorOutput "Configuration choisie :" "Yellow"
    Write-ColorOutput "  - Nom de l'imprimante: $($config.PrinterName)" "Gray"
    Write-ColorOutput "  - Type de port: $($config.PortType)" "Gray"
    Write-ColorOutput "  - Port/Adresse: $($config.PortAddress)" "Gray"
    Write-ColorOutput "  - Driver: $($config.DriverName)" "Gray"
    Write-ColorOutput "  - Emplacement: $($config.Location)" "Gray"
    Write-ColorOutput "  - Commentaire: $($config.Comment)" "Gray"
    Write-Host ""
    
    # Confirmation avant création
    $confirm = Read-Host "Confirmer la création de l'imprimante? (O/N)"
    if ($confirm -ne "O" -and $confirm -ne "o") {
        Write-ColorOutput "Création annulée." "Yellow"
        return
    }

    # Vérification des privilèges
    if (-not (Test-Administrator)) {
        Write-ColorOutput "ERREUR: Ce script nécessite des privilèges administrateur." "Red"
        Write-ColorOutput "Relancez PowerShell en tant qu'administrateur." "Red"
        return
    }

    try {
        # Étape 1: Vérifier si l'imprimante existe déjà
        Write-ColorOutput "Étape 1: Vérification de l'existence de l'imprimante..." "Yellow"
        $existingPrinter = Get-Printer -Name $config.PrinterName -ErrorAction SilentlyContinue
        if ($existingPrinter) {
            Write-ColorOutput "L'imprimante '$($config.PrinterName)' existe déjà." "Red"
            $response = Read-Host "Voulez-vous la supprimer et la recréer? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                Remove-Printer -Name $config.PrinterName -Confirm:$false
                Write-ColorOutput "Imprimante supprimée." "Green"
            } else {
                Write-ColorOutput "Opération annulée." "Yellow"
                return
            }
        }

        # Étape 2: Créer le port d'impression
        Write-ColorOutput "Étape 2: Création du port d'impression..." "Yellow"
        
        if ($config.PortType -eq "TCP/IP") {
            # Port TCP/IP pour imprimante réseau
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress -PortNumber 9100 -Protocol Raw
                    Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé avec l'adresse $($config.PortAddress)." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port TCP/IP: $($_.Exception.Message)" "Red"
                    # Essayer avec le port standard
                    try {
                        Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress
                        Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé (mode standard)." "Green"
                    } catch {
                        Write-ColorOutput "Impossible de créer le port TCP/IP." "Red"
                        return
                    }
                }
            } else {
                Write-ColorOutput "Le port TCP/IP '$($config.PortName)' existe déjà." "Green"
            }
        } else {
            # Port USB local
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName
                    Write-ColorOutput "Port USB '$($config.PortName)' créé." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port USB: $($_.Exception.Message)" "Red"
                    Write-ColorOutput "Note: Certains ports USB sont créés automatiquement par le système." "Yellow"
                }
            } else {
                Write-ColorOutput "Le port USB '$($config.PortName)' existe déjà." "Green"
            }
        }

        # Étape 3: Vérifier la disponibilité du driver
        Write-ColorOutput "Étape 3: Vérification du driver d'impression..." "Yellow"
        $availableDriver = Get-PrinterDriver -Name $config.DriverName -ErrorAction SilentlyContinue
        if (-not $availableDriver) {
            Write-ColorOutput "Le driver '$($config.DriverName)' n'est pas installé." "Red"
            Write-ColorOutput "Drivers disponibles sur le système :" "Yellow"
            Get-PrinterDriver | Select-Object Name | Format-Table -AutoSize
            
            # Proposer d'utiliser un driver générique
            $response = Read-Host "Voulez-vous utiliser le driver 'Generic / Text Only'? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                $config.DriverName = "Generic / Text Only"
            } else {
                Write-ColorOutput "Veuillez installer le driver approprié avant de relancer le script." "Red"
                return
            }
        } else {
            Write-ColorOutput "Driver '$($config.DriverName)' trouvé." "Green"
        }

        # Étape 4: Créer l'imprimante
        Write-ColorOutput "Étape 4: Création de l'imprimante..." "Yellow"
        
        $printerParams = @{
            Name = $config.PrinterName
            DriverName = $config.DriverName
            PortName = $config.PortName
        }
        
        # Ajouter les paramètres optionnels s'ils sont fournis
        if ($config.Location) { $printerParams.Location = $config.Location }
        if ($config.Comment) { $printerParams.Comment = $config.Comment }
        
        Add-Printer @printerParams
        Write-ColorOutput "Imprimante '$($config.PrinterName)' créée avec succès!" "Green"

        # Étape 5: Configurer l'imprimante (optionnel)
        Write-ColorOutput "Étape 5: Configuration de l'imprimante..." "Yellow"
        
        # Définir comme imprimante par défaut (optionnel)
        $setDefault = Read-Host "Définir comme imprimante par défaut? (O/N)"
        if ($setDefault -eq "O" -or $setDefault -eq "o") {
            Set-Printer -Name $config.PrinterName -Default
            Write-ColorOutput "Imprimante définie comme imprimante par défaut." "Green"
        }

        # Partager l'imprimante (optionnel)
        $shareResponse = Read-Host "Partager l'imprimante sur le réseau? (O/N)"
        if ($shareResponse -eq "O" -or $shareResponse -eq "o") {
            $shareNameInput = Read-Host "Nom de partage [$DEFAULT_SHARE_NAME]"
            $shareName = if ([string]::IsNullOrEmpty($shareNameInput)) { $DEFAULT_SHARE_NAME } else { $shareNameInput }
            
            Set-Printer -Name $config.PrinterName -Shared $true -ShareName $shareName
            Write-ColorOutput "Imprimante partagée sous le nom '$shareName'." "Green"
        }

        # Étape 6: Afficher les informations de l'imprimante créée
        Write-ColorOutput "`n=== Imprimante créée avec succès ===" "Green"
        $createdPrinter = Get-Printer -Name $config.PrinterName
        Write-ColorOutput "Détails de l'imprimante :" "Yellow"
        Write-ColorOutput "  Nom: $($createdPrinter.Name)" "White"
        Write-ColorOutput "  Driver: $($createdPrinter.DriverName)" "White"
        Write-ColorOutput "  Port: $($createdPrinter.PortName)" "White"
        Write-ColorOutput "  Type de connexion: $($config.PortType)" "White"
        if ($config.PortType -eq "TCP/IP") {
            $addressType = if ($config.PortAddress -match '^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}
        Write-ColorOutput "  Statut: $($createdPrinter.PrinterStatus)" "White"
        Write-ColorOutput "  Partagée: $($createdPrinter.Shared)" "White"
        if ($createdPrinter.Location) { Write-ColorOutput "  Emplacement: $($createdPrinter.Location)" "White" }
        if ($createdPrinter.Comment) { Write-ColorOutput "  Commentaire: $($createdPrinter.Comment)" "White" }

        # Test d'impression (optionnel)
        $testPrint = Read-Host "`nEffectuer un test d'impression? (O/N)"
        if ($testPrint -eq "O" -or $testPrint -eq "o") {
            Write-ColorOutput "Envoi d'une page de test..." "Yellow"
            try {
                $testResult = Start-Process -FilePath "rundll32" -ArgumentList "printui.dll,PrintUIEntry /k /n `"$($config.PrinterName)`"" -Wait -PassThru
                if ($testResult.ExitCode -eq 0) {
                    Write-ColorOutput "Page de test envoyée avec succès!" "Green"
                } else {
                    Write-ColorOutput "Erreur lors de l'envoi de la page de test." "Red"
                }
            } catch {
                Write-ColorOutput "Impossible d'envoyer la page de test: $($_.Exception.Message)" "Red"
            }
        }

    } catch {
        Write-ColorOutput "ERREUR: $($_.Exception.Message)" "Red"
        Write-ColorOutput "Détails: $($_.Exception.InnerException)" "Red"
    }
}

# Fonction pour lister les imprimantes existantes
function Show-ExistingPrinters {
    Write-ColorOutput "`n=== Imprimantes actuellement installées ===" "Cyan"
    $printers = Get-Printer
    if ($printers) {
        $printers | Select-Object Name, DriverName, PortName, Shared, PrinterStatus | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucune imprimante installée." "Yellow"
    }
}

# Fonction pour lister les drivers disponibles
function Show-AvailableDrivers {
    Write-ColorOutput "`n=== Drivers d'impression disponibles ===" "Cyan"
    $drivers = Get-PrinterDriver
    if ($drivers) {
        $drivers | Select-Object Name, Manufacturer, PrinterEnvironment | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucun driver trouvé." "Yellow"
    }
}

# Menu principal
function Show-Menu {
    Write-ColorOutput "`n=== MENU PRINCIPAL ===" "Cyan"
    Write-ColorOutput "1. Créer une nouvelle imprimante" "White"
    Write-ColorOutput "2. Afficher les imprimantes existantes" "White"
    Write-ColorOutput "3. Afficher les drivers disponibles" "White"
    Write-ColorOutput "4. Supprimer une imprimante" "White"
    Write-ColorOutput "5. Quitter" "White"
    Write-Host ""
}

# Boucle principale du menu
Write-ColorOutput "=== GESTIONNAIRE D'IMPRIMANTES POWERSHELL ===" "Cyan"
Write-ColorOutput "Script de création et gestion d'imprimantes locales" "Gray"
Write-Host ""

do {
    Show-Menu
    $choice = Read-Host "Votre choix (1-5)"
    
    switch ($choice) {
        "1" { 
            New-LocalPrinter 
        }
        "2" { 
            Show-ExistingPrinters 
        }
        "3" { 
            Show-AvailableDrivers 
        }
        "4" {
            $printerToDelete = Read-Host "Nom de l'imprimante à supprimer"
            try {
                Remove-Printer -Name $printerToDelete -Confirm:$true
                Write-ColorOutput "Imprimante supprimée." "Green"
            } catch {
                Write-ColorOutput "Erreur: $($_.Exception.Message)" "Red"
            }
        }
        "5" { 
            Write-ColorOutput "Au revoir!" "Green"
            break 
        }
        default { 
            Write-ColorOutput "Choix invalide. Veuillez sélectionner 1-5." "Red" 
        }
    }
    
    if ($choice -ne "5") {
        Read-Host "`nAppuyez sur Entrée pour continuer..."
        Clear-Host
    }
} while ($choice -ne "5")

# Exemples d'utilisation :
# Ce script fonctionne maintenant en mode entièrement interactif
# Lancez simplement : .\GestionImprimanteLocale.ps1
        $isValidDNS = $hostAddress -match '^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)*
    } else {
        # Port USB
        $usbInput = Read-Host "Nom du port USB [$DEFAULT_USB_PORT]"
        $PortName = if ([string]::IsNullOrEmpty($usbInput)) { $DEFAULT_USB_PORT } else { $usbInput }
        $PortType = "USB"
        $PortAddress = $PortName
    }
    
    # Driver d'impression
    Write-ColorOutput "`nDrivers disponibles sur le système :" "Yellow"
    $availableDrivers = Get-PrinterDriver | Select-Object -ExpandProperty Name
    if ($availableDrivers.Count -gt 0) {
        for ($i = 0; $i -lt [Math]::Min($availableDrivers.Count, 10); $i++) {
            Write-ColorOutput "  $($i+1). $($availableDrivers[$i])" "Gray"
        }
        if ($availableDrivers.Count -gt 10) {
            Write-ColorOutput "  ... et $($availableDrivers.Count - 10) autres" "Gray"
        }
    }
    
    $driverInput = Read-Host "`nNom du driver [$DEFAULT_DRIVER_NAME]"
    $DriverName = if ([string]::IsNullOrEmpty($driverInput)) { $DEFAULT_DRIVER_NAME } else { $driverInput }
    
    # Emplacement
    $locationInput = Read-Host "Emplacement de l'imprimante [$DEFAULT_LOCATION]"
    $Location = if ([string]::IsNullOrEmpty($locationInput)) { $DEFAULT_LOCATION } else { $locationInput }
    
    # Commentaire
    $commentInput = Read-Host "Commentaire/Description [$DEFAULT_COMMENT]"
    $Comment = if ([string]::IsNullOrEmpty($commentInput)) { $DEFAULT_COMMENT } else { $commentInput }
    
    # Retourner la configuration
    return @{
        PrinterName = $PrinterName
        PortName = $PortName
        PortAddress = $PortAddress
        PortType = $PortType
        DriverName = $DriverName
        Location = $Location
        Comment = $Comment
    }
}

# Fonction principale
function New-LocalPrinter {
    # Collecter la configuration auprès de l'utilisateur
    $config = Get-PrinterConfiguration
    
    Write-ColorOutput "`n=== Script de création d'imprimante locale ===" "Cyan"
    Write-ColorOutput "Configuration choisie :" "Yellow"
    Write-ColorOutput "  - Nom de l'imprimante: $($config.PrinterName)" "Gray"
    Write-ColorOutput "  - Type de port: $($config.PortType)" "Gray"
    Write-ColorOutput "  - Port/Adresse: $($config.PortAddress)" "Gray"
    Write-ColorOutput "  - Driver: $($config.DriverName)" "Gray"
    Write-ColorOutput "  - Emplacement: $($config.Location)" "Gray"
    Write-ColorOutput "  - Commentaire: $($config.Comment)" "Gray"
    Write-Host ""
    
    # Confirmation avant création
    $confirm = Read-Host "Confirmer la création de l'imprimante? (O/N)"
    if ($confirm -ne "O" -and $confirm -ne "o") {
        Write-ColorOutput "Création annulée." "Yellow"
        return
    }

    # Vérification des privilèges
    if (-not (Test-Administrator)) {
        Write-ColorOutput "ERREUR: Ce script nécessite des privilèges administrateur." "Red"
        Write-ColorOutput "Relancez PowerShell en tant qu'administrateur." "Red"
        return
    }

    try {
        # Étape 1: Vérifier si l'imprimante existe déjà
        Write-ColorOutput "Étape 1: Vérification de l'existence de l'imprimante..." "Yellow"
        $existingPrinter = Get-Printer -Name $config.PrinterName -ErrorAction SilentlyContinue
        if ($existingPrinter) {
            Write-ColorOutput "L'imprimante '$($config.PrinterName)' existe déjà." "Red"
            $response = Read-Host "Voulez-vous la supprimer et la recréer? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                Remove-Printer -Name $config.PrinterName -Confirm:$false
                Write-ColorOutput "Imprimante supprimée." "Green"
            } else {
                Write-ColorOutput "Opération annulée." "Yellow"
                return
            }
        }

        # Étape 2: Créer le port d'impression
        Write-ColorOutput "Étape 2: Création du port d'impression..." "Yellow"
        
        if ($config.PortType -eq "TCP/IP") {
            # Port TCP/IP pour imprimante réseau
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress -PortNumber 9100 -Protocol Raw
                    Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé avec l'adresse $($config.PortAddress)." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port TCP/IP: $($_.Exception.Message)" "Red"
                    # Essayer avec le port standard
                    try {
                        Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress
                        Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé (mode standard)." "Green"
                    } catch {
                        Write-ColorOutput "Impossible de créer le port TCP/IP." "Red"
                        return
                    }
                }
            } else {
                Write-ColorOutput "Le port TCP/IP '$($config.PortName)' existe déjà." "Green"
            }
        } else {
            # Port USB local
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName
                    Write-ColorOutput "Port USB '$($config.PortName)' créé." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port USB: $($_.Exception.Message)" "Red"
                    Write-ColorOutput "Note: Certains ports USB sont créés automatiquement par le système." "Yellow"
                }
            } else {
                Write-ColorOutput "Le port USB '$($config.PortName)' existe déjà." "Green"
            }
        }

        # Étape 3: Vérifier la disponibilité du driver
        Write-ColorOutput "Étape 3: Vérification du driver d'impression..." "Yellow"
        $availableDriver = Get-PrinterDriver -Name $config.DriverName -ErrorAction SilentlyContinue
        if (-not $availableDriver) {
            Write-ColorOutput "Le driver '$($config.DriverName)' n'est pas installé." "Red"
            Write-ColorOutput "Drivers disponibles sur le système :" "Yellow"
            Get-PrinterDriver | Select-Object Name | Format-Table -AutoSize
            
            # Proposer d'utiliser un driver générique
            $response = Read-Host "Voulez-vous utiliser le driver 'Generic / Text Only'? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                $config.DriverName = "Generic / Text Only"
            } else {
                Write-ColorOutput "Veuillez installer le driver approprié avant de relancer le script." "Red"
                return
            }
        } else {
            Write-ColorOutput "Driver '$($config.DriverName)' trouvé." "Green"
        }

        # Étape 4: Créer l'imprimante
        Write-ColorOutput "Étape 4: Création de l'imprimante..." "Yellow"
        
        $printerParams = @{
            Name = $config.PrinterName
            DriverName = $config.DriverName
            PortName = $config.PortName
        }
        
        # Ajouter les paramètres optionnels s'ils sont fournis
        if ($config.Location) { $printerParams.Location = $config.Location }
        if ($config.Comment) { $printerParams.Comment = $config.Comment }
        
        Add-Printer @printerParams
        Write-ColorOutput "Imprimante '$($config.PrinterName)' créée avec succès!" "Green"

        # Étape 5: Configurer l'imprimante (optionnel)
        Write-ColorOutput "Étape 5: Configuration de l'imprimante..." "Yellow"
        
        # Définir comme imprimante par défaut (optionnel)
        $setDefault = Read-Host "Définir comme imprimante par défaut? (O/N)"
        if ($setDefault -eq "O" -or $setDefault -eq "o") {
            Set-Printer -Name $config.PrinterName -Default
            Write-ColorOutput "Imprimante définie comme imprimante par défaut." "Green"
        }

        # Partager l'imprimante (optionnel)
        $shareResponse = Read-Host "Partager l'imprimante sur le réseau? (O/N)"
        if ($shareResponse -eq "O" -or $shareResponse -eq "o") {
            $shareNameInput = Read-Host "Nom de partage [$DEFAULT_SHARE_NAME]"
            $shareName = if ([string]::IsNullOrEmpty($shareNameInput)) { $DEFAULT_SHARE_NAME } else { $shareNameInput }
            
            Set-Printer -Name $config.PrinterName -Shared $true -ShareName $shareName
            Write-ColorOutput "Imprimante partagée sous le nom '$shareName'." "Green"
        }

        # Étape 6: Afficher les informations de l'imprimante créée
        Write-ColorOutput "`n=== Imprimante créée avec succès ===" "Green"
        $createdPrinter = Get-Printer -Name $config.PrinterName
        Write-ColorOutput "Détails de l'imprimante :" "Yellow"
        Write-ColorOutput "  Nom: $($createdPrinter.Name)" "White"
        Write-ColorOutput "  Driver: $($createdPrinter.DriverName)" "White"
        Write-ColorOutput "  Port: $($createdPrinter.PortName)" "White"
        Write-ColorOutput "  Type de connexion: $($config.PortType)" "White"
        if ($config.PortType -eq "TCP/IP") {
            Write-ColorOutput "  Adresse IP: $($config.PortAddress)" "White"
        }
        Write-ColorOutput "  Statut: $($createdPrinter.PrinterStatus)" "White"
        Write-ColorOutput "  Partagée: $($createdPrinter.Shared)" "White"
        if ($createdPrinter.Location) { Write-ColorOutput "  Emplacement: $($createdPrinter.Location)" "White" }
        if ($createdPrinter.Comment) { Write-ColorOutput "  Commentaire: $($createdPrinter.Comment)" "White" }

        # Test d'impression (optionnel)
        $testPrint = Read-Host "`nEffectuer un test d'impression? (O/N)"
        if ($testPrint -eq "O" -or $testPrint -eq "o") {
            Write-ColorOutput "Envoi d'une page de test..." "Yellow"
            try {
                $testResult = Start-Process -FilePath "rundll32" -ArgumentList "printui.dll,PrintUIEntry /k /n `"$($config.PrinterName)`"" -Wait -PassThru
                if ($testResult.ExitCode -eq 0) {
                    Write-ColorOutput "Page de test envoyée avec succès!" "Green"
                } else {
                    Write-ColorOutput "Erreur lors de l'envoi de la page de test." "Red"
                }
            } catch {
                Write-ColorOutput "Impossible d'envoyer la page de test: $($_.Exception.Message)" "Red"
            }
        }

    } catch {
        Write-ColorOutput "ERREUR: $($_.Exception.Message)" "Red"
        Write-ColorOutput "Détails: $($_.Exception.InnerException)" "Red"
    }
}

# Fonction pour lister les imprimantes existantes
function Show-ExistingPrinters {
    Write-ColorOutput "`n=== Imprimantes actuellement installées ===" "Cyan"
    $printers = Get-Printer
    if ($printers) {
        $printers | Select-Object Name, DriverName, PortName, Shared, PrinterStatus | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucune imprimante installée." "Yellow"
    }
}

# Fonction pour lister les drivers disponibles
function Show-AvailableDrivers {
    Write-ColorOutput "`n=== Drivers d'impression disponibles ===" "Cyan"
    $drivers = Get-PrinterDriver
    if ($drivers) {
        $drivers | Select-Object Name, Manufacturer, PrinterEnvironment | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucun driver trouvé." "Yellow"
    }
}

# Menu principal
function Show-Menu {
    Write-ColorOutput "`n=== MENU PRINCIPAL ===" "Cyan"
    Write-ColorOutput "1. Créer une nouvelle imprimante" "White"
    Write-ColorOutput "2. Afficher les imprimantes existantes" "White"
    Write-ColorOutput "3. Afficher les drivers disponibles" "White"
    Write-ColorOutput "4. Supprimer une imprimante" "White"
    Write-ColorOutput "5. Quitter" "White"
    Write-Host ""
}

# Boucle principale du menu
Write-ColorOutput "=== GESTIONNAIRE D'IMPRIMANTES POWERSHELL ===" "Cyan"
Write-ColorOutput "Script de création et gestion d'imprimantes locales" "Gray"
Write-Host ""

do {
    Show-Menu
    $choice = Read-Host "Votre choix (1-5)"
    
    switch ($choice) {
        "1" { 
            New-LocalPrinter 
        }
        "2" { 
            Show-ExistingPrinters 
        }
        "3" { 
            Show-AvailableDrivers 
        }
        "4" {
            $printerToDelete = Read-Host "Nom de l'imprimante à supprimer"
            try {
                Remove-Printer -Name $printerToDelete -Confirm:$true
                Write-ColorOutput "Imprimante supprimée." "Green"
            } catch {
                Write-ColorOutput "Erreur: $($_.Exception.Message)" "Red"
            }
        }
        "5" { 
            Write-ColorOutput "Au revoir!" "Green"
            break 
        }
        default { 
            Write-ColorOutput "Choix invalide. Veuillez sélectionner 1-5." "Red" 
        }
    }
    
    if ($choice -ne "5") {
        Read-Host "`nAppuyez sur Entrée pour continuer..."
        Clear-Host
    }
} while ($choice -ne "5")

# Exemples d'utilisation :
# Ce script fonctionne maintenant en mode entièrement interactif
# Lancez simplement : .\GestionImprimanteLocale.ps1
        
        if ($isValidIP -or $isValidDNS) {
            if ($isValidIP) {
                $PortName = "IP_$hostAddress"
                Write-ColorOutput "Adresse IP détectée: $hostAddress" "Green"
            } else {
                $PortName = "DNS_$hostAddress"
                Write-ColorOutput "Nom DNS détecté: $hostAddress" "Green"
                
                # Optionnel: tenter de résoudre le DNS pour vérification
                try {
                    $resolvedIP = [System.Net.Dns]::GetHostAddresses($hostAddress) | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1
                    if ($resolvedIP) {
                        Write-ColorOutput "DNS résolu vers l'IP: $($resolvedIP.IPAddressToString)" "Gray"
                    }
                } catch {
                    Write-ColorOutput "Attention: Impossible de résoudre le nom DNS. Vérifiez que l'adresse est correcte." "Yellow"
                }
            }
            $PortAddress = $hostAddress
            $PortType = "TCP/IP"
        } else {
            Write-ColorOutput "Adresse invalide (ni IP ni DNS valide). Utilisation de l'adresse par défaut." "Yellow"
            $PortAddress = $DEFAULT_IP_ADDRESS
            $PortName = "IP_$DEFAULT_IP_ADDRESS"
            $PortType = "TCP/IP"
        }
    } else {
        # Port USB
        $usbInput = Read-Host "Nom du port USB [$DEFAULT_USB_PORT]"
        $PortName = if ([string]::IsNullOrEmpty($usbInput)) { $DEFAULT_USB_PORT } else { $usbInput }
        $PortType = "USB"
        $PortAddress = $PortName
    }
    
    # Driver d'impression
    Write-ColorOutput "`nDrivers disponibles sur le système :" "Yellow"
    $availableDrivers = Get-PrinterDriver | Select-Object -ExpandProperty Name
    if ($availableDrivers.Count -gt 0) {
        for ($i = 0; $i -lt [Math]::Min($availableDrivers.Count, 10); $i++) {
            Write-ColorOutput "  $($i+1). $($availableDrivers[$i])" "Gray"
        }
        if ($availableDrivers.Count -gt 10) {
            Write-ColorOutput "  ... et $($availableDrivers.Count - 10) autres" "Gray"
        }
    }
    
    $driverInput = Read-Host "`nNom du driver [$DEFAULT_DRIVER_NAME]"
    $DriverName = if ([string]::IsNullOrEmpty($driverInput)) { $DEFAULT_DRIVER_NAME } else { $driverInput }
    
    # Emplacement
    $locationInput = Read-Host "Emplacement de l'imprimante [$DEFAULT_LOCATION]"
    $Location = if ([string]::IsNullOrEmpty($locationInput)) { $DEFAULT_LOCATION } else { $locationInput }
    
    # Commentaire
    $commentInput = Read-Host "Commentaire/Description [$DEFAULT_COMMENT]"
    $Comment = if ([string]::IsNullOrEmpty($commentInput)) { $DEFAULT_COMMENT } else { $commentInput }
    
    # Retourner la configuration
    return @{
        PrinterName = $PrinterName
        PortName = $PortName
        PortAddress = $PortAddress
        PortType = $PortType
        DriverName = $DriverName
        Location = $Location
        Comment = $Comment
    }
}

# Fonction principale
function New-LocalPrinter {
    # Collecter la configuration auprès de l'utilisateur
    $config = Get-PrinterConfiguration
    
    Write-ColorOutput "`n=== Script de création d'imprimante locale ===" "Cyan"
    Write-ColorOutput "Configuration choisie :" "Yellow"
    Write-ColorOutput "  - Nom de l'imprimante: $($config.PrinterName)" "Gray"
    Write-ColorOutput "  - Type de port: $($config.PortType)" "Gray"
    Write-ColorOutput "  - Port/Adresse: $($config.PortAddress)" "Gray"
    Write-ColorOutput "  - Driver: $($config.DriverName)" "Gray"
    Write-ColorOutput "  - Emplacement: $($config.Location)" "Gray"
    Write-ColorOutput "  - Commentaire: $($config.Comment)" "Gray"
    Write-Host ""
    
    # Confirmation avant création
    $confirm = Read-Host "Confirmer la création de l'imprimante? (O/N)"
    if ($confirm -ne "O" -and $confirm -ne "o") {
        Write-ColorOutput "Création annulée." "Yellow"
        return
    }

    # Vérification des privilèges
    if (-not (Test-Administrator)) {
        Write-ColorOutput "ERREUR: Ce script nécessite des privilèges administrateur." "Red"
        Write-ColorOutput "Relancez PowerShell en tant qu'administrateur." "Red"
        return
    }

    try {
        # Étape 1: Vérifier si l'imprimante existe déjà
        Write-ColorOutput "Étape 1: Vérification de l'existence de l'imprimante..." "Yellow"
        $existingPrinter = Get-Printer -Name $config.PrinterName -ErrorAction SilentlyContinue
        if ($existingPrinter) {
            Write-ColorOutput "L'imprimante '$($config.PrinterName)' existe déjà." "Red"
            $response = Read-Host "Voulez-vous la supprimer et la recréer? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                Remove-Printer -Name $config.PrinterName -Confirm:$false
                Write-ColorOutput "Imprimante supprimée." "Green"
            } else {
                Write-ColorOutput "Opération annulée." "Yellow"
                return
            }
        }

        # Étape 2: Créer le port d'impression
        Write-ColorOutput "Étape 2: Création du port d'impression..." "Yellow"
        
        if ($config.PortType -eq "TCP/IP") {
            # Port TCP/IP pour imprimante réseau
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress -PortNumber 9100 -Protocol Raw
                    Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé avec l'adresse $($config.PortAddress)." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port TCP/IP: $($_.Exception.Message)" "Red"
                    # Essayer avec le port standard
                    try {
                        Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress
                        Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé (mode standard)." "Green"
                    } catch {
                        Write-ColorOutput "Impossible de créer le port TCP/IP." "Red"
                        return
                    }
                }
            } else {
                Write-ColorOutput "Le port TCP/IP '$($config.PortName)' existe déjà." "Green"
            }
        } else {
            # Port USB local
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName
                    Write-ColorOutput "Port USB '$($config.PortName)' créé." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port USB: $($_.Exception.Message)" "Red"
                    Write-ColorOutput "Note: Certains ports USB sont créés automatiquement par le système." "Yellow"
                }
            } else {
                Write-ColorOutput "Le port USB '$($config.PortName)' existe déjà." "Green"
            }
        }

        # Étape 3: Vérifier la disponibilité du driver
        Write-ColorOutput "Étape 3: Vérification du driver d'impression..." "Yellow"
        $availableDriver = Get-PrinterDriver -Name $config.DriverName -ErrorAction SilentlyContinue
        if (-not $availableDriver) {
            Write-ColorOutput "Le driver '$($config.DriverName)' n'est pas installé." "Red"
            Write-ColorOutput "Drivers disponibles sur le système :" "Yellow"
            Get-PrinterDriver | Select-Object Name | Format-Table -AutoSize
            
            # Proposer d'utiliser un driver générique
            $response = Read-Host "Voulez-vous utiliser le driver 'Generic / Text Only'? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                $config.DriverName = "Generic / Text Only"
            } else {
                Write-ColorOutput "Veuillez installer le driver approprié avant de relancer le script." "Red"
                return
            }
        } else {
            Write-ColorOutput "Driver '$($config.DriverName)' trouvé." "Green"
        }

        # Étape 4: Créer l'imprimante
        Write-ColorOutput "Étape 4: Création de l'imprimante..." "Yellow"
        
        $printerParams = @{
            Name = $config.PrinterName
            DriverName = $config.DriverName
            PortName = $config.PortName
        }
        
        # Ajouter les paramètres optionnels s'ils sont fournis
        if ($config.Location) { $printerParams.Location = $config.Location }
        if ($config.Comment) { $printerParams.Comment = $config.Comment }
        
        Add-Printer @printerParams
        Write-ColorOutput "Imprimante '$($config.PrinterName)' créée avec succès!" "Green"

        # Étape 5: Configurer l'imprimante (optionnel)
        Write-ColorOutput "Étape 5: Configuration de l'imprimante..." "Yellow"
        
        # Définir comme imprimante par défaut (optionnel)
        $setDefault = Read-Host "Définir comme imprimante par défaut? (O/N)"
        if ($setDefault -eq "O" -or $setDefault -eq "o") {
            Set-Printer -Name $config.PrinterName -Default
            Write-ColorOutput "Imprimante définie comme imprimante par défaut." "Green"
        }

        # Partager l'imprimante (optionnel)
        $shareResponse = Read-Host "Partager l'imprimante sur le réseau? (O/N)"
        if ($shareResponse -eq "O" -or $shareResponse -eq "o") {
            $shareNameInput = Read-Host "Nom de partage [$DEFAULT_SHARE_NAME]"
            $shareName = if ([string]::IsNullOrEmpty($shareNameInput)) { $DEFAULT_SHARE_NAME } else { $shareNameInput }
            
            Set-Printer -Name $config.PrinterName -Shared $true -ShareName $shareName
            Write-ColorOutput "Imprimante partagée sous le nom '$shareName'." "Green"
        }

        # Étape 6: Afficher les informations de l'imprimante créée
        Write-ColorOutput "`n=== Imprimante créée avec succès ===" "Green"
        $createdPrinter = Get-Printer -Name $config.PrinterName
        Write-ColorOutput "Détails de l'imprimante :" "Yellow"
        Write-ColorOutput "  Nom: $($createdPrinter.Name)" "White"
        Write-ColorOutput "  Driver: $($createdPrinter.DriverName)" "White"
        Write-ColorOutput "  Port: $($createdPrinter.PortName)" "White"
        Write-ColorOutput "  Type de connexion: $($config.PortType)" "White"
        if ($config.PortType -eq "TCP/IP") {
            Write-ColorOutput "  Adresse IP: $($config.PortAddress)" "White"
        }
        Write-ColorOutput "  Statut: $($createdPrinter.PrinterStatus)" "White"
        Write-ColorOutput "  Partagée: $($createdPrinter.Shared)" "White"
        if ($createdPrinter.Location) { Write-ColorOutput "  Emplacement: $($createdPrinter.Location)" "White" }
        if ($createdPrinter.Comment) { Write-ColorOutput "  Commentaire: $($createdPrinter.Comment)" "White" }

        # Test d'impression (optionnel)
        $testPrint = Read-Host "`nEffectuer un test d'impression? (O/N)"
        if ($testPrint -eq "O" -or $testPrint -eq "o") {
            Write-ColorOutput "Envoi d'une page de test..." "Yellow"
            try {
                $testResult = Start-Process -FilePath "rundll32" -ArgumentList "printui.dll,PrintUIEntry /k /n `"$($config.PrinterName)`"" -Wait -PassThru
                if ($testResult.ExitCode -eq 0) {
                    Write-ColorOutput "Page de test envoyée avec succès!" "Green"
                } else {
                    Write-ColorOutput "Erreur lors de l'envoi de la page de test." "Red"
                }
            } catch {
                Write-ColorOutput "Impossible d'envoyer la page de test: $($_.Exception.Message)" "Red"
            }
        }

    } catch {
        Write-ColorOutput "ERREUR: $($_.Exception.Message)" "Red"
        Write-ColorOutput "Détails: $($_.Exception.InnerException)" "Red"
    }
}

# Fonction pour lister les imprimantes existantes
function Show-ExistingPrinters {
    Write-ColorOutput "`n=== Imprimantes actuellement installées ===" "Cyan"
    $printers = Get-Printer
    if ($printers) {
        $printers | Select-Object Name, DriverName, PortName, Shared, PrinterStatus | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucune imprimante installée." "Yellow"
    }
}

# Fonction pour lister les drivers disponibles
function Show-AvailableDrivers {
    Write-ColorOutput "`n=== Drivers d'impression disponibles ===" "Cyan"
    $drivers = Get-PrinterDriver
    if ($drivers) {
        $drivers | Select-Object Name, Manufacturer, PrinterEnvironment | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucun driver trouvé." "Yellow"
    }
}

# Menu principal
function Show-Menu {
    Write-ColorOutput "`n=== MENU PRINCIPAL ===" "Cyan"
    Write-ColorOutput "1. Créer une nouvelle imprimante" "White"
    Write-ColorOutput "2. Afficher les imprimantes existantes" "White"
    Write-ColorOutput "3. Afficher les drivers disponibles" "White"
    Write-ColorOutput "4. Supprimer une imprimante" "White"
    Write-ColorOutput "5. Quitter" "White"
    Write-Host ""
}

# Boucle principale du menu
Write-ColorOutput "=== GESTIONNAIRE D'IMPRIMANTES POWERSHELL ===" "Cyan"
Write-ColorOutput "Script de création et gestion d'imprimantes locales" "Gray"
Write-Host ""

do {
    Show-Menu
    $choice = Read-Host "Votre choix (1-5)"
    
    switch ($choice) {
        "1" { 
            New-LocalPrinter 
        }
        "2" { 
            Show-ExistingPrinters 
        }
        "3" { 
            Show-AvailableDrivers 
        }
        "4" {
            $printerToDelete = Read-Host "Nom de l'imprimante à supprimer"
            try {
                Remove-Printer -Name $printerToDelete -Confirm:$true
                Write-ColorOutput "Imprimante supprimée." "Green"
            } catch {
                Write-ColorOutput "Erreur: $($_.Exception.Message)" "Red"
            }
        }
        "5" { 
            Write-ColorOutput "Au revoir!" "Green"
            break 
        }
        default { 
            Write-ColorOutput "Choix invalide. Veuillez sélectionner 1-5." "Red" 
        }
    }
    
    if ($choice -ne "5") {
        Read-Host "`nAppuyez sur Entrée pour continuer..."
        Clear-Host
    }
} while ($choice -ne "5")

# Exemples d'utilisation :
# Ce script fonctionne maintenant en mode entièrement interactif
# Lancez simplement : .\GestionImprimanteLocale.ps1) { "Adresse IP" } else { "Nom DNS" }
            Write-ColorOutput "  $addressType: $($config.PortAddress)" "White"
        }
        Write-ColorOutput "  Statut: $($createdPrinter.PrinterStatus)" "White"
        Write-ColorOutput "  Partagée: $($createdPrinter.Shared)" "White"
        if ($createdPrinter.Location) { Write-ColorOutput "  Emplacement: $($createdPrinter.Location)" "White" }
        if ($createdPrinter.Comment) { Write-ColorOutput "  Commentaire: $($createdPrinter.Comment)" "White" }

        # Test d'impression (optionnel)
        $testPrint = Read-Host "`nEffectuer un test d'impression? (O/N)"
        if ($testPrint -eq "O" -or $testPrint -eq "o") {
            Write-ColorOutput "Envoi d'une page de test..." "Yellow"
            try {
                $testResult = Start-Process -FilePath "rundll32" -ArgumentList "printui.dll,PrintUIEntry /k /n `"$($config.PrinterName)`"" -Wait -PassThru
                if ($testResult.ExitCode -eq 0) {
                    Write-ColorOutput "Page de test envoyée avec succès!" "Green"
                } else {
                    Write-ColorOutput "Erreur lors de l'envoi de la page de test." "Red"
                }
            } catch {
                Write-ColorOutput "Impossible d'envoyer la page de test: $($_.Exception.Message)" "Red"
            }
        }

    } catch {
        Write-ColorOutput "ERREUR: $($_.Exception.Message)" "Red"
        Write-ColorOutput "Détails: $($_.Exception.InnerException)" "Red"
    }
}

# Fonction pour lister les imprimantes existantes
function Show-ExistingPrinters {
    Write-ColorOutput "`n=== Imprimantes actuellement installées ===" "Cyan"
    $printers = Get-Printer
    if ($printers) {
        $printers | Select-Object Name, DriverName, PortName, Shared, PrinterStatus | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucune imprimante installée." "Yellow"
    }
}

# Fonction pour lister les drivers disponibles
function Show-AvailableDrivers {
    Write-ColorOutput "`n=== Drivers d'impression disponibles ===" "Cyan"
    $drivers = Get-PrinterDriver
    if ($drivers) {
        $drivers | Select-Object Name, Manufacturer, PrinterEnvironment | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucun driver trouvé." "Yellow"
    }
}

# Menu principal
function Show-Menu {
    Write-ColorOutput "`n=== MENU PRINCIPAL ===" "Cyan"
    Write-ColorOutput "1. Créer une nouvelle imprimante" "White"
    Write-ColorOutput "2. Afficher les imprimantes existantes" "White"
    Write-ColorOutput "3. Afficher les drivers disponibles" "White"
    Write-ColorOutput "4. Supprimer une imprimante" "White"
    Write-ColorOutput "5. Quitter" "White"
    Write-Host ""
}

# Boucle principale du menu
Write-ColorOutput "=== GESTIONNAIRE D'IMPRIMANTES POWERSHELL ===" "Cyan"
Write-ColorOutput "Script de création et gestion d'imprimantes locales" "Gray"
Write-Host ""

do {
    Show-Menu
    $choice = Read-Host "Votre choix (1-5)"
    
    switch ($choice) {
        "1" { 
            New-LocalPrinter 
        }
        "2" { 
            Show-ExistingPrinters 
        }
        "3" { 
            Show-AvailableDrivers 
        }
        "4" {
            $printerToDelete = Read-Host "Nom de l'imprimante à supprimer"
            try {
                Remove-Printer -Name $printerToDelete -Confirm:$true
                Write-ColorOutput "Imprimante supprimée." "Green"
            } catch {
                Write-ColorOutput "Erreur: $($_.Exception.Message)" "Red"
            }
        }
        "5" { 
            Write-ColorOutput "Au revoir!" "Green"
            break 
        }
        default { 
            Write-ColorOutput "Choix invalide. Veuillez sélectionner 1-5." "Red" 
        }
    }
    
    if ($choice -ne "5") {
        Read-Host "`nAppuyez sur Entrée pour continuer..."
        Clear-Host
    }
} while ($choice -ne "5")

# Exemples d'utilisation :
# Ce script fonctionne maintenant en mode entièrement interactif
# Lancez simplement : .\GestionImprimanteLocale.ps1
        $isValidDNS = $hostAddress -match '^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)*
    } else {
        # Port USB
        $usbInput = Read-Host "Nom du port USB [$DEFAULT_USB_PORT]"
        $PortName = if ([string]::IsNullOrEmpty($usbInput)) { $DEFAULT_USB_PORT } else { $usbInput }
        $PortType = "USB"
        $PortAddress = $PortName
    }
    
    # Driver d'impression
    Write-ColorOutput "`nDrivers disponibles sur le système :" "Yellow"
    $availableDrivers = Get-PrinterDriver | Select-Object -ExpandProperty Name
    if ($availableDrivers.Count -gt 0) {
        for ($i = 0; $i -lt [Math]::Min($availableDrivers.Count, 10); $i++) {
            Write-ColorOutput "  $($i+1). $($availableDrivers[$i])" "Gray"
        }
        if ($availableDrivers.Count -gt 10) {
            Write-ColorOutput "  ... et $($availableDrivers.Count - 10) autres" "Gray"
        }
    }
    
    $driverInput = Read-Host "`nNom du driver [$DEFAULT_DRIVER_NAME]"
    $DriverName = if ([string]::IsNullOrEmpty($driverInput)) { $DEFAULT_DRIVER_NAME } else { $driverInput }
    
    # Emplacement
    $locationInput = Read-Host "Emplacement de l'imprimante [$DEFAULT_LOCATION]"
    $Location = if ([string]::IsNullOrEmpty($locationInput)) { $DEFAULT_LOCATION } else { $locationInput }
    
    # Commentaire
    $commentInput = Read-Host "Commentaire/Description [$DEFAULT_COMMENT]"
    $Comment = if ([string]::IsNullOrEmpty($commentInput)) { $DEFAULT_COMMENT } else { $commentInput }
    
    # Retourner la configuration
    return @{
        PrinterName = $PrinterName
        PortName = $PortName
        PortAddress = $PortAddress
        PortType = $PortType
        DriverName = $DriverName
        Location = $Location
        Comment = $Comment
    }
}

# Fonction principale
function New-LocalPrinter {
    # Collecter la configuration auprès de l'utilisateur
    $config = Get-PrinterConfiguration
    
    Write-ColorOutput "`n=== Script de création d'imprimante locale ===" "Cyan"
    Write-ColorOutput "Configuration choisie :" "Yellow"
    Write-ColorOutput "  - Nom de l'imprimante: $($config.PrinterName)" "Gray"
    Write-ColorOutput "  - Type de port: $($config.PortType)" "Gray"
    Write-ColorOutput "  - Port/Adresse: $($config.PortAddress)" "Gray"
    Write-ColorOutput "  - Driver: $($config.DriverName)" "Gray"
    Write-ColorOutput "  - Emplacement: $($config.Location)" "Gray"
    Write-ColorOutput "  - Commentaire: $($config.Comment)" "Gray"
    Write-Host ""
    
    # Confirmation avant création
    $confirm = Read-Host "Confirmer la création de l'imprimante? (O/N)"
    if ($confirm -ne "O" -and $confirm -ne "o") {
        Write-ColorOutput "Création annulée." "Yellow"
        return
    }

    # Vérification des privilèges
    if (-not (Test-Administrator)) {
        Write-ColorOutput "ERREUR: Ce script nécessite des privilèges administrateur." "Red"
        Write-ColorOutput "Relancez PowerShell en tant qu'administrateur." "Red"
        return
    }

    try {
        # Étape 1: Vérifier si l'imprimante existe déjà
        Write-ColorOutput "Étape 1: Vérification de l'existence de l'imprimante..." "Yellow"
        $existingPrinter = Get-Printer -Name $config.PrinterName -ErrorAction SilentlyContinue
        if ($existingPrinter) {
            Write-ColorOutput "L'imprimante '$($config.PrinterName)' existe déjà." "Red"
            $response = Read-Host "Voulez-vous la supprimer et la recréer? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                Remove-Printer -Name $config.PrinterName -Confirm:$false
                Write-ColorOutput "Imprimante supprimée." "Green"
            } else {
                Write-ColorOutput "Opération annulée." "Yellow"
                return
            }
        }

        # Étape 2: Créer le port d'impression
        Write-ColorOutput "Étape 2: Création du port d'impression..." "Yellow"
        
        if ($config.PortType -eq "TCP/IP") {
            # Port TCP/IP pour imprimante réseau
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress -PortNumber 9100 -Protocol Raw
                    Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé avec l'adresse $($config.PortAddress)." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port TCP/IP: $($_.Exception.Message)" "Red"
                    # Essayer avec le port standard
                    try {
                        Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress
                        Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé (mode standard)." "Green"
                    } catch {
                        Write-ColorOutput "Impossible de créer le port TCP/IP." "Red"
                        return
                    }
                }
            } else {
                Write-ColorOutput "Le port TCP/IP '$($config.PortName)' existe déjà." "Green"
            }
        } else {
            # Port USB local
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName
                    Write-ColorOutput "Port USB '$($config.PortName)' créé." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port USB: $($_.Exception.Message)" "Red"
                    Write-ColorOutput "Note: Certains ports USB sont créés automatiquement par le système." "Yellow"
                }
            } else {
                Write-ColorOutput "Le port USB '$($config.PortName)' existe déjà." "Green"
            }
        }

        # Étape 3: Vérifier la disponibilité du driver
        Write-ColorOutput "Étape 3: Vérification du driver d'impression..." "Yellow"
        $availableDriver = Get-PrinterDriver -Name $config.DriverName -ErrorAction SilentlyContinue
        if (-not $availableDriver) {
            Write-ColorOutput "Le driver '$($config.DriverName)' n'est pas installé." "Red"
            Write-ColorOutput "Drivers disponibles sur le système :" "Yellow"
            Get-PrinterDriver | Select-Object Name | Format-Table -AutoSize
            
            # Proposer d'utiliser un driver générique
            $response = Read-Host "Voulez-vous utiliser le driver 'Generic / Text Only'? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                $config.DriverName = "Generic / Text Only"
            } else {
                Write-ColorOutput "Veuillez installer le driver approprié avant de relancer le script." "Red"
                return
            }
        } else {
            Write-ColorOutput "Driver '$($config.DriverName)' trouvé." "Green"
        }

        # Étape 4: Créer l'imprimante
        Write-ColorOutput "Étape 4: Création de l'imprimante..." "Yellow"
        
        $printerParams = @{
            Name = $config.PrinterName
            DriverName = $config.DriverName
            PortName = $config.PortName
        }
        
        # Ajouter les paramètres optionnels s'ils sont fournis
        if ($config.Location) { $printerParams.Location = $config.Location }
        if ($config.Comment) { $printerParams.Comment = $config.Comment }
        
        Add-Printer @printerParams
        Write-ColorOutput "Imprimante '$($config.PrinterName)' créée avec succès!" "Green"

        # Étape 5: Configurer l'imprimante (optionnel)
        Write-ColorOutput "Étape 5: Configuration de l'imprimante..." "Yellow"
        
        # Définir comme imprimante par défaut (optionnel)
        $setDefault = Read-Host "Définir comme imprimante par défaut? (O/N)"
        if ($setDefault -eq "O" -or $setDefault -eq "o") {
            Set-Printer -Name $config.PrinterName -Default
            Write-ColorOutput "Imprimante définie comme imprimante par défaut." "Green"
        }

        # Partager l'imprimante (optionnel)
        $shareResponse = Read-Host "Partager l'imprimante sur le réseau? (O/N)"
        if ($shareResponse -eq "O" -or $shareResponse -eq "o") {
            $shareNameInput = Read-Host "Nom de partage [$DEFAULT_SHARE_NAME]"
            $shareName = if ([string]::IsNullOrEmpty($shareNameInput)) { $DEFAULT_SHARE_NAME } else { $shareNameInput }
            
            Set-Printer -Name $config.PrinterName -Shared $true -ShareName $shareName
            Write-ColorOutput "Imprimante partagée sous le nom '$shareName'." "Green"
        }

        # Étape 6: Afficher les informations de l'imprimante créée
        Write-ColorOutput "`n=== Imprimante créée avec succès ===" "Green"
        $createdPrinter = Get-Printer -Name $config.PrinterName
        Write-ColorOutput "Détails de l'imprimante :" "Yellow"
        Write-ColorOutput "  Nom: $($createdPrinter.Name)" "White"
        Write-ColorOutput "  Driver: $($createdPrinter.DriverName)" "White"
        Write-ColorOutput "  Port: $($createdPrinter.PortName)" "White"
        Write-ColorOutput "  Type de connexion: $($config.PortType)" "White"
        if ($config.PortType -eq "TCP/IP") {
            Write-ColorOutput "  Adresse IP: $($config.PortAddress)" "White"
        }
        Write-ColorOutput "  Statut: $($createdPrinter.PrinterStatus)" "White"
        Write-ColorOutput "  Partagée: $($createdPrinter.Shared)" "White"
        if ($createdPrinter.Location) { Write-ColorOutput "  Emplacement: $($createdPrinter.Location)" "White" }
        if ($createdPrinter.Comment) { Write-ColorOutput "  Commentaire: $($createdPrinter.Comment)" "White" }

        # Test d'impression (optionnel)
        $testPrint = Read-Host "`nEffectuer un test d'impression? (O/N)"
        if ($testPrint -eq "O" -or $testPrint -eq "o") {
            Write-ColorOutput "Envoi d'une page de test..." "Yellow"
            try {
                $testResult = Start-Process -FilePath "rundll32" -ArgumentList "printui.dll,PrintUIEntry /k /n `"$($config.PrinterName)`"" -Wait -PassThru
                if ($testResult.ExitCode -eq 0) {
                    Write-ColorOutput "Page de test envoyée avec succès!" "Green"
                } else {
                    Write-ColorOutput "Erreur lors de l'envoi de la page de test." "Red"
                }
            } catch {
                Write-ColorOutput "Impossible d'envoyer la page de test: $($_.Exception.Message)" "Red"
            }
        }

    } catch {
        Write-ColorOutput "ERREUR: $($_.Exception.Message)" "Red"
        Write-ColorOutput "Détails: $($_.Exception.InnerException)" "Red"
    }
}

# Fonction pour lister les imprimantes existantes
function Show-ExistingPrinters {
    Write-ColorOutput "`n=== Imprimantes actuellement installées ===" "Cyan"
    $printers = Get-Printer
    if ($printers) {
        $printers | Select-Object Name, DriverName, PortName, Shared, PrinterStatus | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucune imprimante installée." "Yellow"
    }
}

# Fonction pour lister les drivers disponibles
function Show-AvailableDrivers {
    Write-ColorOutput "`n=== Drivers d'impression disponibles ===" "Cyan"
    $drivers = Get-PrinterDriver
    if ($drivers) {
        $drivers | Select-Object Name, Manufacturer, PrinterEnvironment | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucun driver trouvé." "Yellow"
    }
}

# Menu principal
function Show-Menu {
    Write-ColorOutput "`n=== MENU PRINCIPAL ===" "Cyan"
    Write-ColorOutput "1. Créer une nouvelle imprimante" "White"
    Write-ColorOutput "2. Afficher les imprimantes existantes" "White"
    Write-ColorOutput "3. Afficher les drivers disponibles" "White"
    Write-ColorOutput "4. Supprimer une imprimante" "White"
    Write-ColorOutput "5. Quitter" "White"
    Write-Host ""
}

# Boucle principale du menu
Write-ColorOutput "=== GESTIONNAIRE D'IMPRIMANTES POWERSHELL ===" "Cyan"
Write-ColorOutput "Script de création et gestion d'imprimantes locales" "Gray"
Write-Host ""

do {
    Show-Menu
    $choice = Read-Host "Votre choix (1-5)"
    
    switch ($choice) {
        "1" { 
            New-LocalPrinter 
        }
        "2" { 
            Show-ExistingPrinters 
        }
        "3" { 
            Show-AvailableDrivers 
        }
        "4" {
            $printerToDelete = Read-Host "Nom de l'imprimante à supprimer"
            try {
                Remove-Printer -Name $printerToDelete -Confirm:$true
                Write-ColorOutput "Imprimante supprimée." "Green"
            } catch {
                Write-ColorOutput "Erreur: $($_.Exception.Message)" "Red"
            }
        }
        "5" { 
            Write-ColorOutput "Au revoir!" "Green"
            break 
        }
        default { 
            Write-ColorOutput "Choix invalide. Veuillez sélectionner 1-5." "Red" 
        }
    }
    
    if ($choice -ne "5") {
        Read-Host "`nAppuyez sur Entrée pour continuer..."
        Clear-Host
    }
} while ($choice -ne "5")

# Exemples d'utilisation :
# Ce script fonctionne maintenant en mode entièrement interactif
# Lancez simplement : .\GestionImprimanteLocale.ps1
        
        if ($isValidIP -or $isValidDNS) {
            if ($isValidIP) {
                $PortName = "IP_$hostAddress"
                Write-ColorOutput "Adresse IP détectée: $hostAddress" "Green"
            } else {
                $PortName = "DNS_$hostAddress"
                Write-ColorOutput "Nom DNS détecté: $hostAddress" "Green"
                
                # Optionnel: tenter de résoudre le DNS pour vérification
                try {
                    $resolvedIP = [System.Net.Dns]::GetHostAddresses($hostAddress) | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1
                    if ($resolvedIP) {
                        Write-ColorOutput "DNS résolu vers l'IP: $($resolvedIP.IPAddressToString)" "Gray"
                    }
                } catch {
                    Write-ColorOutput "Attention: Impossible de résoudre le nom DNS. Vérifiez que l'adresse est correcte." "Yellow"
                }
            }
            $PortAddress = $hostAddress
            $PortType = "TCP/IP"
        } else {
            Write-ColorOutput "Adresse invalide (ni IP ni DNS valide). Utilisation de l'adresse par défaut." "Yellow"
            $PortAddress = $DEFAULT_IP_ADDRESS
            $PortName = "IP_$DEFAULT_IP_ADDRESS"
            $PortType = "TCP/IP"
        }
    } else {
        # Port USB
        $usbInput = Read-Host "Nom du port USB [$DEFAULT_USB_PORT]"
        $PortName = if ([string]::IsNullOrEmpty($usbInput)) { $DEFAULT_USB_PORT } else { $usbInput }
        $PortType = "USB"
        $PortAddress = $PortName
    }
    
    # Driver d'impression
    Write-ColorOutput "`nDrivers disponibles sur le système :" "Yellow"
    $availableDrivers = Get-PrinterDriver | Select-Object -ExpandProperty Name
    if ($availableDrivers.Count -gt 0) {
        for ($i = 0; $i -lt [Math]::Min($availableDrivers.Count, 10); $i++) {
            Write-ColorOutput "  $($i+1). $($availableDrivers[$i])" "Gray"
        }
        if ($availableDrivers.Count -gt 10) {
            Write-ColorOutput "  ... et $($availableDrivers.Count - 10) autres" "Gray"
        }
    }
    
    $driverInput = Read-Host "`nNom du driver [$DEFAULT_DRIVER_NAME]"
    $DriverName = if ([string]::IsNullOrEmpty($driverInput)) { $DEFAULT_DRIVER_NAME } else { $driverInput }
    
    # Emplacement
    $locationInput = Read-Host "Emplacement de l'imprimante [$DEFAULT_LOCATION]"
    $Location = if ([string]::IsNullOrEmpty($locationInput)) { $DEFAULT_LOCATION } else { $locationInput }
    
    # Commentaire
    $commentInput = Read-Host "Commentaire/Description [$DEFAULT_COMMENT]"
    $Comment = if ([string]::IsNullOrEmpty($commentInput)) { $DEFAULT_COMMENT } else { $commentInput }
    
    # Retourner la configuration
    return @{
        PrinterName = $PrinterName
        PortName = $PortName
        PortAddress = $PortAddress
        PortType = $PortType
        DriverName = $DriverName
        Location = $Location
        Comment = $Comment
    }
}

# Fonction principale
function New-LocalPrinter {
    # Collecter la configuration auprès de l'utilisateur
    $config = Get-PrinterConfiguration
    
    Write-ColorOutput "`n=== Script de création d'imprimante locale ===" "Cyan"
    Write-ColorOutput "Configuration choisie :" "Yellow"
    Write-ColorOutput "  - Nom de l'imprimante: $($config.PrinterName)" "Gray"
    Write-ColorOutput "  - Type de port: $($config.PortType)" "Gray"
    Write-ColorOutput "  - Port/Adresse: $($config.PortAddress)" "Gray"
    Write-ColorOutput "  - Driver: $($config.DriverName)" "Gray"
    Write-ColorOutput "  - Emplacement: $($config.Location)" "Gray"
    Write-ColorOutput "  - Commentaire: $($config.Comment)" "Gray"
    Write-Host ""
    
    # Confirmation avant création
    $confirm = Read-Host "Confirmer la création de l'imprimante? (O/N)"
    if ($confirm -ne "O" -and $confirm -ne "o") {
        Write-ColorOutput "Création annulée." "Yellow"
        return
    }

    # Vérification des privilèges
    if (-not (Test-Administrator)) {
        Write-ColorOutput "ERREUR: Ce script nécessite des privilèges administrateur." "Red"
        Write-ColorOutput "Relancez PowerShell en tant qu'administrateur." "Red"
        return
    }

    try {
        # Étape 1: Vérifier si l'imprimante existe déjà
        Write-ColorOutput "Étape 1: Vérification de l'existence de l'imprimante..." "Yellow"
        $existingPrinter = Get-Printer -Name $config.PrinterName -ErrorAction SilentlyContinue
        if ($existingPrinter) {
            Write-ColorOutput "L'imprimante '$($config.PrinterName)' existe déjà." "Red"
            $response = Read-Host "Voulez-vous la supprimer et la recréer? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                Remove-Printer -Name $config.PrinterName -Confirm:$false
                Write-ColorOutput "Imprimante supprimée." "Green"
            } else {
                Write-ColorOutput "Opération annulée." "Yellow"
                return
            }
        }

        # Étape 2: Créer le port d'impression
        Write-ColorOutput "Étape 2: Création du port d'impression..." "Yellow"
        
        if ($config.PortType -eq "TCP/IP") {
            # Port TCP/IP pour imprimante réseau
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress -PortNumber 9100 -Protocol Raw
                    Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé avec l'adresse $($config.PortAddress)." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port TCP/IP: $($_.Exception.Message)" "Red"
                    # Essayer avec le port standard
                    try {
                        Add-PrinterPort -Name $config.PortName -PrinterHostAddress $config.PortAddress
                        Write-ColorOutput "Port TCP/IP '$($config.PortName)' créé (mode standard)." "Green"
                    } catch {
                        Write-ColorOutput "Impossible de créer le port TCP/IP." "Red"
                        return
                    }
                }
            } else {
                Write-ColorOutput "Le port TCP/IP '$($config.PortName)' existe déjà." "Green"
            }
        } else {
            # Port USB local
            $existingPort = Get-PrinterPort -Name $config.PortName -ErrorAction SilentlyContinue
            if (-not $existingPort) {
                try {
                    Add-PrinterPort -Name $config.PortName
                    Write-ColorOutput "Port USB '$($config.PortName)' créé." "Green"
                } catch {
                    Write-ColorOutput "Erreur lors de la création du port USB: $($_.Exception.Message)" "Red"
                    Write-ColorOutput "Note: Certains ports USB sont créés automatiquement par le système." "Yellow"
                }
            } else {
                Write-ColorOutput "Le port USB '$($config.PortName)' existe déjà." "Green"
            }
        }

        # Étape 3: Vérifier la disponibilité du driver
        Write-ColorOutput "Étape 3: Vérification du driver d'impression..." "Yellow"
        $availableDriver = Get-PrinterDriver -Name $config.DriverName -ErrorAction SilentlyContinue
        if (-not $availableDriver) {
            Write-ColorOutput "Le driver '$($config.DriverName)' n'est pas installé." "Red"
            Write-ColorOutput "Drivers disponibles sur le système :" "Yellow"
            Get-PrinterDriver | Select-Object Name | Format-Table -AutoSize
            
            # Proposer d'utiliser un driver générique
            $response = Read-Host "Voulez-vous utiliser le driver 'Generic / Text Only'? (O/N)"
            if ($response -eq "O" -or $response -eq "o") {
                $config.DriverName = "Generic / Text Only"
            } else {
                Write-ColorOutput "Veuillez installer le driver approprié avant de relancer le script." "Red"
                return
            }
        } else {
            Write-ColorOutput "Driver '$($config.DriverName)' trouvé." "Green"
        }

        # Étape 4: Créer l'imprimante
        Write-ColorOutput "Étape 4: Création de l'imprimante..." "Yellow"
        
        $printerParams = @{
            Name = $config.PrinterName
            DriverName = $config.DriverName
            PortName = $config.PortName
        }
        
        # Ajouter les paramètres optionnels s'ils sont fournis
        if ($config.Location) { $printerParams.Location = $config.Location }
        if ($config.Comment) { $printerParams.Comment = $config.Comment }
        
        Add-Printer @printerParams
        Write-ColorOutput "Imprimante '$($config.PrinterName)' créée avec succès!" "Green"

        # Étape 5: Configurer l'imprimante (optionnel)
        Write-ColorOutput "Étape 5: Configuration de l'imprimante..." "Yellow"
        
        # Définir comme imprimante par défaut (optionnel)
        $setDefault = Read-Host "Définir comme imprimante par défaut? (O/N)"
        if ($setDefault -eq "O" -or $setDefault -eq "o") {
            Set-Printer -Name $config.PrinterName -Default
            Write-ColorOutput "Imprimante définie comme imprimante par défaut." "Green"
        }

        # Partager l'imprimante (optionnel)
        $shareResponse = Read-Host "Partager l'imprimante sur le réseau? (O/N)"
        if ($shareResponse -eq "O" -or $shareResponse -eq "o") {
            $shareNameInput = Read-Host "Nom de partage [$DEFAULT_SHARE_NAME]"
            $shareName = if ([string]::IsNullOrEmpty($shareNameInput)) { $DEFAULT_SHARE_NAME } else { $shareNameInput }
            
            Set-Printer -Name $config.PrinterName -Shared $true -ShareName $shareName
            Write-ColorOutput "Imprimante partagée sous le nom '$shareName'." "Green"
        }

        # Étape 6: Afficher les informations de l'imprimante créée
        Write-ColorOutput "`n=== Imprimante créée avec succès ===" "Green"
        $createdPrinter = Get-Printer -Name $config.PrinterName
        Write-ColorOutput "Détails de l'imprimante :" "Yellow"
        Write-ColorOutput "  Nom: $($createdPrinter.Name)" "White"
        Write-ColorOutput "  Driver: $($createdPrinter.DriverName)" "White"
        Write-ColorOutput "  Port: $($createdPrinter.PortName)" "White"
        Write-ColorOutput "  Type de connexion: $($config.PortType)" "White"
        if ($config.PortType -eq "TCP/IP") {
            Write-ColorOutput "  Adresse IP: $($config.PortAddress)" "White"
        }
        Write-ColorOutput "  Statut: $($createdPrinter.PrinterStatus)" "White"
        Write-ColorOutput "  Partagée: $($createdPrinter.Shared)" "White"
        if ($createdPrinter.Location) { Write-ColorOutput "  Emplacement: $($createdPrinter.Location)" "White" }
        if ($createdPrinter.Comment) { Write-ColorOutput "  Commentaire: $($createdPrinter.Comment)" "White" }

        # Test d'impression (optionnel)
        $testPrint = Read-Host "`nEffectuer un test d'impression? (O/N)"
        if ($testPrint -eq "O" -or $testPrint -eq "o") {
            Write-ColorOutput "Envoi d'une page de test..." "Yellow"
            try {
                $testResult = Start-Process -FilePath "rundll32" -ArgumentList "printui.dll,PrintUIEntry /k /n `"$($config.PrinterName)`"" -Wait -PassThru
                if ($testResult.ExitCode -eq 0) {
                    Write-ColorOutput "Page de test envoyée avec succès!" "Green"
                } else {
                    Write-ColorOutput "Erreur lors de l'envoi de la page de test." "Red"
                }
            } catch {
                Write-ColorOutput "Impossible d'envoyer la page de test: $($_.Exception.Message)" "Red"
            }
        }

    } catch {
        Write-ColorOutput "ERREUR: $($_.Exception.Message)" "Red"
        Write-ColorOutput "Détails: $($_.Exception.InnerException)" "Red"
    }
}

# Fonction pour lister les imprimantes existantes
function Show-ExistingPrinters {
    Write-ColorOutput "`n=== Imprimantes actuellement installées ===" "Cyan"
    $printers = Get-Printer
    if ($printers) {
        $printers | Select-Object Name, DriverName, PortName, Shared, PrinterStatus | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucune imprimante installée." "Yellow"
    }
}

# Fonction pour lister les drivers disponibles
function Show-AvailableDrivers {
    Write-ColorOutput "`n=== Drivers d'impression disponibles ===" "Cyan"
    $drivers = Get-PrinterDriver
    if ($drivers) {
        $drivers | Select-Object Name, Manufacturer, PrinterEnvironment | Format-Table -AutoSize
    } else {
        Write-ColorOutput "Aucun driver trouvé." "Yellow"
    }
}

# Menu principal
function Show-Menu {
    Write-ColorOutput "`n=== MENU PRINCIPAL ===" "Cyan"
    Write-ColorOutput "1. Créer une nouvelle imprimante" "White"
    Write-ColorOutput "2. Afficher les imprimantes existantes" "White"
    Write-ColorOutput "3. Afficher les drivers disponibles" "White"
    Write-ColorOutput "4. Supprimer une imprimante" "White"
    Write-ColorOutput "5. Quitter" "White"
    Write-Host ""
}

# Boucle principale du menu
Write-ColorOutput "=== GESTIONNAIRE D'IMPRIMANTES POWERSHELL ===" "Cyan"
Write-ColorOutput "Script de création et gestion d'imprimantes locales" "Gray"
Write-Host ""

do {
    Show-Menu
    $choice = Read-Host "Votre choix (1-5)"
    
    switch ($choice) {
        "1" { 
            New-LocalPrinter 
        }
        "2" { 
            Show-ExistingPrinters 
        }
        "3" { 
            Show-AvailableDrivers 
        }
        "4" {
            $printerToDelete = Read-Host "Nom de l'imprimante à supprimer"
            try {
                Remove-Printer -Name $printerToDelete -Confirm:$true
                Write-ColorOutput "Imprimante supprimée." "Green"
            } catch {
                Write-ColorOutput "Erreur: $($_.Exception.Message)" "Red"
            }
        }
        "5" { 
            Write-ColorOutput "Au revoir!" "Green"
            break 
        }
        default { 
            Write-ColorOutput "Choix invalide. Veuillez sélectionner 1-5." "Red" 
        }
    }
    
    if ($choice -ne "5") {
        Read-Host "`nAppuyez sur Entrée pour continuer..."
        Clear-Host
    }
} while ($choice -ne "5")

# Exemples d'utilisation :
# Ce script fonctionne maintenant en mode entièrement interactif
# Lancez simplement : .\GestionImprimanteLocale.ps1