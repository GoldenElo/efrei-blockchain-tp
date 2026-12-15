#!/bin/bash
# Installation figée du réseau de test officiel Hyperledger Fabric.
# Exécutée une seule fois, à la création du Codespace (onCreateCommand).
# Optimisée pour la durée : clone limité à une seule version, téléchargements en parallèle.
set -euo pipefail
FABRIC_VERSION=2.5.16
CA_VERSION=1.5.17
SAMPLES_REV=5789681b4f4d24e58fa40f19a69f5496892374b6   # fabric-samples main du 18-09-2026
journal="$HOME/installation.log"
cd "$HOME"
debut=$SECONDS
etape() { printf '[%3ds] %s\n' "$((SECONDS - debut))" "$*" | tee -a "$journal"; }

# 1. Outils système : seulement s'ils manquent (évite un apt-get update de 30 à 60 s).
if ! command -v jq >/dev/null || ! command -v python3 >/dev/null; then
  etape 'Installation de jq et python3'
  sudo apt-get update -qq && sudo apt-get install -y -qq jq python3 >/dev/null
fi

# 2. Exemples Fabric : uniquement la version figée, sans l'historique (quelques Mo au lieu de plusieurs centaines).
if [[ ! -f fabric-samples/test-network/network.sh ]]; then
  etape 'Téléchargement de fabric-samples (version figée)'
  rm -rf fabric-samples && mkdir fabric-samples
  git -C fabric-samples init -q
  git -C fabric-samples remote add origin https://github.com/hyperledger/fabric-samples.git
  git -C fabric-samples fetch -q --depth 1 origin "$SAMPLES_REV"
  git -C fabric-samples checkout -q FETCH_HEAD
fi

curl -fsSL -o install-fabric.sh https://raw.githubusercontent.com/hyperledger/fabric/main/scripts/install-fabric.sh

# 3. En parallèle : programmes Fabric, dépendances Go du contrat, images Docker.
etape 'Programmes Fabric et dépendances Go (en parallèle)'
bash install-fabric.sh --fabric-version "$FABRIC_VERSION" --ca-version "$CA_VERSION" binary >>"$journal" 2>&1 &
pid_binaires=$!
(cd fabric-samples/asset-transfer-basic/chaincode-go && go mod download) >>"$journal" 2>&1 &
pid_go=$!

etape 'Attente du moteur Docker'
for _ in $(seq 1 60); do docker info >/dev/null 2>&1 && break; sleep 2; done
if docker info >/dev/null 2>&1; then
  etape 'Images Docker Fabric (5 téléchargements simultanés)'
  # Préchargement parallèle ; install-fabric.sh les retrouve ensuite en cache et pose les étiquettes attendues.
  pids_images=()
  for image in fabric-peer:$FABRIC_VERSION fabric-orderer:$FABRIC_VERSION fabric-ccenv:$FABRIC_VERSION \
               fabric-baseos:$FABRIC_VERSION fabric-ca:$CA_VERSION; do
    docker pull -q "ghcr.io/hyperledger/$image" >>"$journal" 2>&1 &
    pids_images+=("$!")
  done
  # Attendre seulement les images : un « wait » général ferait perdre le résultat des programmes et de Go.
  for pid in "${pids_images[@]}"; do wait "$pid" || true; done
  bash install-fabric.sh --fabric-version "$FABRIC_VERSION" --ca-version "$CA_VERSION" docker >>"$journal" 2>&1
else
  etape 'Docker indisponible : les images seront téléchargées au lancement.'
fi

wait "$pid_binaires" || { etape 'ÉCHEC des programmes Fabric (voir ~/installation.log)'; exit 1; }
wait "$pid_go" || etape 'Dépendances Go non préchargées : elles le seront au lancement.'

echo "Fabric $FABRIC_VERSION · CA $CA_VERSION · fabric-samples $SAMPLES_REV" > "$HOME/.efrei-fabric-version"
etape 'Installation terminée.'
