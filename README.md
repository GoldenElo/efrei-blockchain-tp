# Efrei · Module 4 Technologie blockchain · Fichiers des TP

Fichiers pédagogiques du Jour 2 (18 décembre 2026). Tous les contrats sont **fictifs**, sans valeur : les contrats Solidity tournent dans **Remix VM**, le TP Fabric dans un **GitHub Codespace**. Aucun portefeuille ni aucune clé personnelle ne sont nécessaires.

## Tout télécharger

Ce dépôt contient **tout ce qu'il faut pour la journée** : livrets de TP, cahier, support du cours et contrats.

- Sans outil : bouton vert **Code** puis **Download ZIP**, puis décompressez l'archive.
- Avec Git : `git clone https://github.com/GoldenElo/efrei-blockchain-tp.git`

| Moment | Consignes avec captures | Réponses |
|---|---|---|
| Matin · TP2 à TP4 (Remix) | [`Documents/Livret_TP2_TP4.pdf`](Documents/Livret_TP2_TP4.pdf) (ou la version Word `.docx`) | dans le livret |
| Après-midi · TP Fabric (Codespace) | [`Fabric/Livret_TP_Fabric.docx`](Fabric/Livret_TP_Fabric.docx) (Word, à compléter) ou [`.pdf`](Fabric/Livret_TP_Fabric.pdf) | dans le livret Word, ou en page 1 du [cahier](Documents/Cahier_Jour2.pdf) |
| Après-midi · cas EnergiaGrid | consignes en cours | [`Documents/Cahier_Jour2.pdf`](Documents/Cahier_Jour2.pdf), page 2 |
| Fin de journée · QCM (12 min) | [`Documents/QCM_Jour2.docx`](Documents/QCM_Jour2.docx) (Word, cases à cocher) ou [`.pdf`](Documents/QCM_Jour2.pdf) | dans le QCM Word, ou sur une feuille, une lettre par question |

Le support du cours est dans [`Documents/Support_Jour2_sans_corriges.pdf`](Documents/Support_Jour2_sans_corriges.pdf). Le cahier ne sert que l'après-midi : le matin, tout se fait dans le livret TP2-TP4. Le dossier du projet fil rouge, *Projet_Fil_Rouge_TrustCyberChain*, est sur Moodle.

## Ouvrir l'environnement Fabric (TP Hyperledger)

Bouton vert **Code** → onglet **Codespaces** → **⋯** → **New with options**, machine **4-core**, puis **Create codespace**. À faire **le matin, à la pause de 10 h 20** : l'installation prend une dizaine de minutes. Il faut un compte GitHub (gratuit). Rien à installer ni à cloner. Suivez ensuite le [livret du TP Fabric](Fabric/Livret_TP_Fabric.pdf) ou sa version courte [`Fabric/README.md`](Fabric/README.md).

## Contenu

| Dossier | TP | Fichiers |
|---|---|---|
| `Documents/` | Toute la journée | livret TP2-TP4 (PDF et Word), cahier, support du cours, QCM final (Word et PDF) |
| `Contrats/` | TP2 · registre d'habilitations | `TP2_Registre_Habilitations.sol` |
| `Contrats/` | TP3 · jeton ERC-20 fictif | `TP3_Token_Efrei.sol` |
| `Contrats/` | TP4 · contrôle d'accès | fichier n° 1 `TP4_Registre_Vulnerable.sol`, puis fichier n° 2 `TP4_Registre_Corrige.sol` |
| `Fabric/` | TP Hyperledger Fabric | `Livret_TP_Fabric.docx` (consignes avec captures, à compléter), `Livret_TP_Fabric.pdf` (même livret, sans zones de réponse), `README.md` (version courte) et `tp.sh` (commandes du TP) |
| `Fabric/Contrat/` | TP Hyperledger Fabric | `smartcontract.go`, le contrat déployé, commenté ligne par ligne |
| `.devcontainer/` | TP Hyperledger Fabric | installation automatique du Codespace (à ne pas modifier) |

Chaque ligne de code, Solidity comme Go, est précédée d'un commentaire (`//`) qui l'explique. Les consignes et les questions sont dans le livret de TP distribué en cours.

Le réseau Fabric est le réseau de test officiel Hyperledger Fabric 2.5.16 (identités de test uniquement).

Code pédagogique, non audité, sous licence MIT (voir l'en-tête de chaque fichier).
