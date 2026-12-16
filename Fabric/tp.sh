#!/bin/bash
# EFREI · Jour 2 · TP Fabric dans GitHub Codespaces.
# Réseau de test officiel : 2 organisations, 1 service d'ordre, canal mychannel, contrat basic.
set -eo pipefail
racine="$HOME/fabric-samples"
canal=mychannel
cc=basic
erreur() { printf '\nARRÊT — %s\n' "$*" >&2; exit 1; }
usage() {
  cat <<'TXT'
Usage :
  bash tp.sh lancer                         démarre le réseau et déploie le contrat (automatique à l'ouverture)
  bash tp.sh etat                           avancement du lancement et conteneurs du réseau
  bash tp.sh creer ID                       crée l'actif ID, propriétaire Org1
  bash tp.sh lire ID [1|2]                  lit l'actif depuis le pair d'Org1 (défaut) ou d'Org2
  bash tp.sh transferer ID PROPRIETAIRE     change le propriétaire de l'actif
  bash tp.sh liste                          affiche tous les actifs du registre
  bash tp.sh arreter                        arrête le réseau et efface ses données
Exemple : bash tp.sh creer EG-101
TXT
}
case "${1:-aide}" in aide|-h|--help) usage; exit 0 ;; esac
journal_lancement="$HOME/lancement.log"   # sortie du lancement automatique
verrou="$HOME/.efrei-lancement.pid"        # présent pendant un lancement
pret="$HOME/.efrei-reseau-pret"            # présent quand le contrat est déployé
# Le numéro de processus seul ne suffit pas : après un redémarrage, il peut désigner un autre programme.
lancement_en_cours() { [[ -s "$verrou" ]] && tr '\0' ' ' 2>/dev/null <"/proc/$(cat "$verrou")/cmdline" | grep -q 'tp.sh lancer'; }
if [[ "$1" == auto ]]; then
  # Appelé à chaque démarrage du Codespace (postStartCommand) : lance le réseau en arrière-plan.
  # Rappelé à l'ouverture de l'éditeur (postAttachCommand), par sécurité : sans effet si le réseau est prêt ou démarre.
  lancement_en_cours && exit 0
  if [[ -f "$pret" ]] && docker ps --format '{{.Names}}' 2>/dev/null | grep -x 'peer0.org1.example.com' >/dev/null; then exit 0; fi
  rm -f "$verrou"
  setsid nohup bash "$(realpath "$0")" lancer >"$journal_lancement" 2>&1 < /dev/null &
  # Ne pas rendre la main avant que le lancement soit détaché, sinon Codespaces l'interrompt aussitôt.
  for _ in $(seq 1 20); do lancement_en_cours && break; sleep 0.5; done
  lancement_en_cours || { echo "Le lancement automatique n'a pas démarré. Lancer : bash tp.sh lancer"; exit 0; }
  sleep 1
  echo "Lancement automatique du réseau en cours (2 à 4 min). Suivi : bash tp.sh etat"
  exit 0
fi
verifier_id() { [[ "$1" =~ ^[A-Za-z0-9-]{2,20}$ ]] || erreur "Valeur attendue : lettres, chiffres ou tirets (ex. EG-101). Reçu : '$1'"; }
[[ -f "$racine/test-network/network.sh" ]] || erreur "Fabric n'est pas installé. Lancer : bash .devcontainer/installer.sh"
cd "$racine/test-network"
export TEST_NETWORK_HOME="$PWD" FABRIC_CFG_PATH="$racine/config" PATH="$racine/bin:$PATH"
reseau_actif() { docker ps --format '{{.Names}}' 2>/dev/null | grep -x 'peer0.org1.example.com' >/dev/null; }
exiger_reseau() {
  if lancement_en_cours; then erreur "Le réseau démarre encore. Patientez puis vérifiez : bash tp.sh etat"; fi
  reseau_actif && [[ -f "$pret" ]] || erreur "Le réseau n'est pas démarré. Lancer d'abord : bash tp.sh lancer"
}
organisation() {
  unset OVERRIDE_ORG
  # shellcheck disable=SC1091
  source scripts/envVar.sh >/dev/null
  setGlobals "$1" >/dev/null
}
montrer() { printf '\n\033[1;34m$ %s\033[0m\n' "$*"; }
invoquer() {
  organisation 1
  montrer "peer chaincode invoke -C $canal -n $cc -c '$1'  (endossement par Org1 et Org2)"
  peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com \
    --tls --cafile "$ORDERER_CA" -C "$canal" -n "$cc" \
    --peerAddresses localhost:7051 --tlsRootCertFiles "$PEER0_ORG1_CA" \
    --peerAddresses localhost:9051 --tlsRootCertFiles "$PEER0_ORG2_CA" \
    --waitForEvent --waitForEventTimeout 60s -c "$1"
}
interroger() {
  organisation "$1"
  montrer "peer chaincode query -C $canal -n $cc -c '$2'  (lecture par le pair d'Org$1)"
  local resultat
  resultat=$(peer chaincode query -C "$canal" -n "$cc" -c "$2") || exit 1
  # Registre vide : le contrat renvoie une réponse vide (ou null), qui n'est pas du JSON affichable.
  if [[ -z "${resultat//[[:space:]]/}" || "$resultat" == null ]]; then
    echo 'Aucun actif dans le registre. Créer le premier : bash tp.sh creer EG-101'; return 0
  fi
  python3 -m json.tool <<<"$resultat"
}
case "${1:-}" in
  lancer)
    if lancement_en_cours && [[ "$(cat "$verrou")" != "$$" ]]; then
      echo 'Un lancement est déjà en cours. Suivi : bash tp.sh etat'; exit 0; fi
    if reseau_actif && [[ -f "$pret" ]]; then echo 'Le réseau est déjà démarré.'; exit 0; fi
    echo $$ > "$verrou"; trap 'rm -f "$verrou"' EXIT
    rm -f "$pret"
    # Au redémarrage du Codespace, Docker met parfois plusieurs dizaines de secondes à répondre.
    echo 'Attente de Docker'
    for _ in $(seq 1 90); do docker info >/dev/null 2>&1 && break; sleep 2; done
    docker info >/dev/null 2>&1 || erreur 'Docker ne répond pas. Réessayer dans une minute : bash tp.sh lancer'
    # Toujours effacer l'ancien réseau (conteneurs et registre) : sinon, « channel already exists ».
    echo "Nettoyage de l'ancien réseau"
    ./network.sh down >/dev/null 2>&1 || true
    ./network.sh up createChannel -c "$canal"
    ./network.sh deployCC -c "$canal" -ccn "$cc" -ccp ../asset-transfer-basic/chaincode-go -ccl go
    touch "$pret"
    printf '\nRéseau prêt. Étape suivante : bash tp.sh creer EG-1xx\n' ;;
  etat)
    if lancement_en_cours; then
      printf 'Lancement en cours… dernière ligne : %s\n\n' "$(grep -v '^$' "$journal_lancement" 2>/dev/null | tail -1)"
    elif [[ -f "$pret" ]] && reseau_actif; then echo 'Réseau prêt.'; echo
    else echo "Réseau arrêté. Démarrer : bash tp.sh lancer"; echo; fi
    docker ps --format '{{.Names}}  ({{.Status}})' | sed -E 's/-[0-9a-f]{64}//' ;;
  creer)
    [[ -n "${2:-}" ]] || erreur 'Indiquer un identifiant : bash tp.sh creer EG-101'
    verifier_id "$2"; exiger_reseau
    invoquer "{\"function\":\"CreateAsset\",\"Args\":[\"$2\",\"blue\",\"5\",\"Org1\",\"100\"]}"
    printf '\nTransaction validée. Étape suivante : bash tp.sh lire %s\n' "$2" ;;
  lire)
    [[ -n "${2:-}" ]] || erreur 'Indiquer un identifiant : bash tp.sh lire EG-101'
    verifier_id "$2"; exiger_reseau
    org=${3:-1}; [[ "$org" == 1 || "$org" == 2 ]] || erreur 'Organisation 1 ou 2.'
    interroger "$org" "{\"function\":\"ReadAsset\",\"Args\":[\"$2\"]}" ;;
  transferer)
    [[ -n "${2:-}" && -n "${3:-}" ]] || erreur 'Usage : bash tp.sh transferer EG-101 Org2'
    verifier_id "$2"; verifier_id "$3"; exiger_reseau
    invoquer "{\"function\":\"TransferAsset\",\"Args\":[\"$2\",\"$3\"]}"
    printf '\nTransaction validée. Relire depuis Org2 : bash tp.sh lire %s 2\n' "$2" ;;
  liste)
    exiger_reseau
    interroger 1 '{"function":"GetAllAssets","Args":[]}' ;;
  arreter)
    rm -f "$pret"; ./network.sh down ;;
  *) usage; exit 2 ;;
esac
