# EFREI · Module 4 · Jour 2 · TP Hyperledger Fabric

Vous manipulez un **réseau Fabric de test** : deux organisations (Org1 et Org2), chacune avec un pair, et un service d'ordre. Le contrat `basic` gère des actifs avec un propriétaire (`Owner`). Tout tourne dans votre Codespace : aucune installation sur votre ordinateur, aucun portefeuille, aucune donnée réelle.

## 0. Ouvrir l'environnement : à faire le matin, à la pause

L'installation prend une dizaine de minutes : lancez-la **le matin, à la pause de 10 h 20**, pour qu'elle soit finie à 14 h 10.

1. Sur la page du dépôt : **Code → Codespaces → ⋯ → New with options**, choisir **4-core**, puis **Create codespace**.
2. Laissez l'onglet ouvert pendant la pause. L'installation se fait seule.
3. Si l'éditeur demande **« Faites-vous confiance aux auteurs des fichiers de ce dossier ? »**, cliquez sur **Approuver le dossier et continuer** : sans cela, le terminal ne s'ouvre pas.
4. L'installation est finie quand le message de bienvenue « EFREI · Module 4 » s'affiche dans le terminal, en bas de l'écran.
5. Vous pouvez ensuite fermer l'onglet : le Codespace s'arrête de lui-même après 30 minutes d'inactivité et garde tout ce qui est installé.

**À 14 h 10**, rouvrez votre Codespace (**Code → Codespaces →** son nom). Le réseau Fabric **démarre tout seul** en 2 à 4 minutes. Pour suivre l'avancement :

```bash
bash tp.sh etat
```

Attendez « Réseau prêt. ». Combien de conteneurs ? Lesquels conservent le registre ?

Le réseau repart **à zéro** à chaque réouverture du Codespace : les actifs créés avant un arrêt sont effacés.

Si `etat` affiche « Réseau arrêté », lancez-le à la main : `bash tp.sh lancer`.

## 1. Créer un actif

Prendre l'identifiant donné à votre binôme (ex. `EG-101`).

```bash
bash tp.sh creer EG-101
```

La commande affichée part vers **les deux pairs** (endossement), puis vers le service d'ordre. Relevez le statut renvoyé.

## 2. Lire l'actif depuis Org1

```bash
bash tp.sh lire EG-101
```

Notez `ID` et `Owner`.

## 3. Transférer l'actif

```bash
bash tp.sh transferer EG-101 Org2
```

Question : à quel moment la transaction est-elle *proposée*, puis *validée* ?

## 4. Relire depuis Org2

```bash
bash tp.sh lire EG-101 2
```

Comparez avec la lecture de l'étape 2. Les deux organisations voient-elles le même état ?

## 5. Contrôles

- Relancez `bash tp.sh creer EG-101`. Que répond le contrat, et pourquoi ?
- `bash tp.sh liste` : quels actifs voyez-vous ? Pourquoi pas ceux des autres binômes ?
- À discuter : le changement de `Owner` prouve une écriture dans le registre. **Prouve-t-il qu'un accès SCADA a été accordé ?** Qui contrôle réellement la session industrielle ?

Reportez vos réponses en **page 4 du cahier**.

## En fin de séance

```bash
bash tp.sh arreter
```

Puis **arrêtez le Codespace** (menu Codespaces → Stop current codespace) pour ne pas consommer votre quota gratuit. Supprimez-le quand vous n'en avez plus besoin.

---
Réseau de test officiel Hyperledger Fabric 2.5.16 (`fabric-samples/test-network`, contrat `asset-transfer-basic`). Identités de test uniquement.
