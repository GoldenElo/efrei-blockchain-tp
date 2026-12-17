# Efrei · Module 4 Technologie blockchain · Fichiers des TP

Fichiers pédagogiques du Jour 2 (18 décembre 2026). Tous les contrats sont **fictifs**, sans valeur : les contrats Solidity tournent dans **Remix VM**, le TP Fabric dans un **GitHub Codespace**. Aucun portefeuille ni aucune clé personnelle ne sont nécessaires.

## Télécharger les contrats (TP2 à TP4)

Bouton vert **Code** puis **Download ZIP**, puis décompressez l'archive.

## Ouvrir l'environnement Fabric (TP Hyperledger)

Bouton vert **Code** → onglet **Codespaces** → **⋯** → **New with options**, machine **4-core**, puis **Create codespace**. À faire **le matin, à la pause de 10 h 20** : l'installation prend une dizaine de minutes. Il faut un compte GitHub (gratuit). Rien à installer ni à cloner. Suivez ensuite le [livret du TP Fabric](Fabric/Livret_TP_Fabric.pdf) ou sa version courte [`Fabric/README.md`](Fabric/README.md).

## Contenu

| Dossier | TP | Fichiers |
|---|---|---|
| `Contrats/` | TP2 · registre d'habilitations | `TP2_Registre_Habilitations.sol` |
| `Contrats/` | TP3 · jeton ERC-20 fictif | `TP3_Token_Efrei.sol` |
| `Contrats/` | TP4 · contrôle d'accès | fichier n° 1 `TP4_Registre_Vulnerable.sol`, puis fichier n° 2 `TP4_Registre_Corrige.sol` |
| `Fabric/` | TP Hyperledger Fabric | `Livret_TP_Fabric.pdf` (consignes avec captures), `README.md` (version courte) et `tp.sh` (commandes du TP) |
| `Fabric/Contrat/` | TP Hyperledger Fabric | `smartcontract.go`, le contrat déployé, commenté ligne par ligne |
| `.devcontainer/` | TP Hyperledger Fabric | installation automatique du Codespace (à ne pas modifier) |

Chaque ligne de code, Solidity comme Go, est précédée d'un commentaire (`//`) qui l'explique. Les consignes et les questions sont dans le livret de TP distribué en cours.

Le réseau Fabric est le réseau de test officiel Hyperledger Fabric 2.5.16 (identités de test uniquement).

Code pédagogique, non audité, sous licence MIT (voir l'en-tête de chaque fichier).
