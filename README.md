# Script Maintenance Windows (v3.7 "Expert Insight")

Ce script batch fournit un panneau de maintenance pour Windows. Il regroupe des actions préventives, de diagnostic et de réparation, avec journalisation automatique dans `Maintenance_Log.txt`.

## Prérequis
- Exécuter en **administrateur** (le script se relance automatiquement en elevation si besoin).
- Connexion Internet recommandée pour les mises à jour Windows et Winget.
- Winget installé (pour la mise à jour des applications).
- Le module PowerShell `PSWindowsUpdate` sera installé pour gérer Windows Update.

## Fichiers générés
- `Maintenance_Log.txt` : journal complet de la session et résumé final.

## Fonctionnement général
- Encodage : `chcp 65001` pour l’UTF‑8.
- Le script vérifie les droits admin via `fsutil dirty query`.
- Toutes les actions écrivent un rapport `[REPORT]` dans le log.
- En fin de session, un résumé des 10 derniers rapports est ajouté et ouvert dans le Bloc‑notes.

## Menu principal
- `A` : Auto‑pilote (lance plusieurs étapes en chaîne)
- `0` : Créer un point de restauration
- `1` : Santé des disques (S.M.A.R.T.)
- `2` : Santé de la batterie (laptop)
- `3` : Windows Update (OS + pilotes)
- `4` : Analyse antivirus Windows Defender
- `5` : Réparation image Windows (DISM)
- `6` : Vérification fichiers système (SFC)
- `7` : Planifier correction disque (CHKDSK)
- `8` : Redémarrer l’Explorateur Windows
- `9` : Mise à jour des applications (Winget)
- `10` : Nettoyage fichiers temporaires
- `Q` : Quitter et afficher le résumé

## Détails des actions
- **Point de restauration** : `Checkpoint-Computer` avec description `Maintenance_Dominic_<DATE>`.
- **S.M.A.R.T.** : `Get-PhysicalDisk` pour l’état de santé des disques.
- **Batterie** : calcule la santé en % via `Win32_Battery`.
- **Windows Update** : installe `PSWindowsUpdate`, puis applique toutes les mises à jour disponibles.
- **Defender** : propose un type de scan (rapide / complet / personnalisé) et exécute `MpCmdRun.exe`.
- **DISM** : `dism /Online /Cleanup-Image /RestoreHealth`.
- **SFC** : `sfc /scannow`.
- **CHKDSK** : planifie une correction au prochain redémarrage.
- **Explorateur** : redémarre `explorer.exe`.
- **Winget** : `winget upgrade --all` avec acceptation des accords.
- **Nettoyage** : suppression du contenu de `%TEMP%` et `C:\Windows\Temp`.

## Auto‑pilote
L’auto‑pilote enchaîne les étapes suivantes :
1. Point de restauration
2. S.M.A.R.T.
3. Batterie
4. Windows Update
5. Defender (scan rapide)
6. DISM
7. SFC
8. Winget
9. Nettoyage

## Notes importantes
- Le scan CHKDSK est **planifié** et s’exécute au prochain redémarrage.
- Le module `PSWindowsUpdate` est installé dans le profil utilisateur courant.
- Le script ne redémarre pas automatiquement la machine.

## Exécution
Double‑cliquez sur `2026 - Script Maintenance Windows.bat` puis choisissez une option du menu.