# Cree le raccourci "404 Limit Not Found" (avec l'icone du jeu) dans le dossier du jeu.
# Un fichier .bat ne peut pas avoir d'icone a lui : c'est le raccourci qui sert de lanceur.
# A relancer si le dossier du jeu est deplace (le raccourci retient un chemin complet).
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$shell = New-Object -ComObject WScript.Shell
$lnk = $shell.CreateShortcut((Join-Path $here '404 Limit Not Found.lnk'))
$lnk.TargetPath       = Join-Path $here 'Lancer.bat'
$lnk.WorkingDirectory = $here
$lnk.IconLocation     = (Join-Path $here 'assets\icon.ico') + ',0'
$lnk.WindowStyle      = 7   # console reduite : pas de fenetre noire qui clignote
$lnk.Description      = '404: Limit Not Found - There is no limit to computing.'
$lnk.Save()
Write-Output "Raccourci cree : $($lnk.FullName)"
