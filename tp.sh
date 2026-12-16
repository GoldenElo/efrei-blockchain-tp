#!/bin/bash
# Raccourci : permet de taper « bash tp.sh … » depuis la racine du dépôt comme depuis le dossier Fabric.
exec bash "$(dirname "$(realpath "$0")")/Fabric/tp.sh" "$@"
