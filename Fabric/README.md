# EFREI · Module 4 · Jour 2 · TP Hyperledger Fabric

Vous manipulez un **réseau Fabric de test** : deux organisations (Org1 et Org2), chacune avec un pair (un serveur qui garde une copie du registre), et un service d'ordre. Le contrat `basic` gère des **actifs** qui ont un propriétaire (`Owner`).

**Le livret du TP, avec des captures d'écran de chaque étape : [Livret_TP_Fabric.pdf](Livret_TP_Fabric.pdf)** (bouton de téléchargement en haut à droite du fichier). Ce README en est la version courte. Gardez l'un des deux ouvert à côté de votre Codespace.

**Ce qu'il vous faut** : un navigateur et un compte GitHub (gratuit, à créer sur https://github.com/signup). **Rien à installer ni à télécharger, aucune commande `git clone`** : GitHub crée pour vous une machine en ligne (un « Codespace »), y copie les fichiers et installe Fabric tout seul. Aucun portefeuille, aucune donnée réelle.

**Vos réponses** (questions Q1 à Q9) : complétez directement la **version Word du livret**, [Livret_TP_Fabric.docx](Livret_TP_Fabric.docx), ou la **page 1 du cahier** (`Documents/Cahier_Jour2.pdf`).

## 0. Ouvrir l'environnement : le matin, à la pause de 10 h 20

L'installation prend une dizaine de minutes : lancez-la **à la pause de 10 h 20**, pour qu'elle soit finie à 14 h 10.

1. Ouvrez la page d'accueil du dépôt (le dossier en ligne qui contient les fichiers du TP) : **https://github.com/GoldenElo/efrei-blockchain-tp**. Connectez-vous à votre compte GitHub.
2. Cliquez sur le **bouton vert « Code »**, au-dessus de la liste des fichiers, à droite. Attention : la page d'un fichier (par exemple ce README) a aussi un onglet « Code », qui affiche seulement le texte brut. Il faut le **bouton vert de la page d'accueil**.
3. Dans la fenêtre qui s'ouvre, cliquez sur l'onglet **Codespaces**, puis sur **⋯** (en haut à droite de la fenêtre, à côté du **+**), puis sur **New with options**.
4. À la ligne **Machine type**, choisissez **4-core**, puis cliquez sur **Create codespace**.
5. Un nouvel onglet s'ouvre. Laissez-le ouvert pendant la pause : l'installation se fait seule, il n'y a rien à taper.
6. Si une fenêtre demande **« Faites-vous confiance aux auteurs des fichiers de ce dossier ? »**, cliquez sur **Approuver le dossier et continuer** (sans cela, le terminal ne s'ouvre pas). Elle peut mettre quelques secondes à apparaître.
7. L'installation est finie quand le message de bienvenue **« EFREI · Module 4 »** s'affiche dans le **terminal**, la zone noire ou blanche en bas de l'écran.
8. Vous pouvez fermer l'onglet : le Codespace s'arrête seul après 30 minutes d'inactivité et garde tout ce qui est installé.

## 1. À 14 h 10 : rouvrir le Codespace et attendre le réseau

1. Rouvrez https://github.com/codespaces et cliquez sur le nom de votre Codespace (ou : bouton vert **Code → Codespaces →** son nom).
2. Le réseau Fabric **démarre tout seul** en 2 à 4 minutes.

**Toutes les commandes se tapent dans le terminal**, en bas de l'écran : cliquez juste après le `$`, tapez la commande, puis appuyez sur **Entrée**.

```bash
bash tp.sh etat
```

- « Lancement en cours… » : attendez 30 secondes et retapez la commande.
- « Réseau prêt. » : vous pouvez commencer. La liste des **conteneurs** (des petits serveurs isolés) s'affiche en dessous.
- « Réseau arrêté » : tapez `bash tp.sh lancer`.

**Q1.** Combien de conteneurs voyez-vous ? Lesquels gardent une copie du registre ?

Le réseau repart **à zéro** à chaque réouverture du Codespace : les actifs créés avant un arrêt sont effacés.

## 2. Créer un actif

Choisissez un **identifiant** pour votre actif : celui donné à votre binôme (ex. `EG-101`) ou le nom que vous voulez. Règles : lettres sans accent, chiffres et tirets uniquement, **sans espace**, 2 à 20 caractères (`Groupe-3` fonctionne, `Groupe 3` et `Équipe` sont refusés). Gardez le même identifiant jusqu'à la fin. Ci-dessous, remplacez `EG-101` par le vôtre.

```bash
bash tp.sh creer EG-101
```

La ligne bleue montre la commande Fabric réellement envoyée : la demande part vers **les deux pairs**, qui l'endossent (l'approuvent), puis vers le service d'ordre. Dans le résultat :

- `committed with status (VALID) at localhost:7051` : le pair d'**Org1** a enregistré la transaction ;
- `committed with status (VALID) at localhost:9051` : le pair d'**Org2** l'a enregistrée aussi ;
- `status:200` : le contrat a accepté la demande.

**Q2.** Relevez le statut renvoyé. Combien de pairs ont enregistré la transaction ?

## 3. Lire l'actif depuis Org1

```bash
bash tp.sh lire EG-101
```

Un bloc entre accolades `{ }` s'affiche : ce sont les champs de l'actif. Relevez les lignes `"ID"` et `"Owner"` dans le **tableau du cahier** (ligne « Après la création »).

## 4. Transférer l'actif à Org2

```bash
bash tp.sh transferer EG-101 Org2
```

À la fin, `payload:"Org1"` est la réponse du contrat : l'**ancien** propriétaire.

**Q3.** À quel moment la transaction est-elle *proposée*, puis *validée* ? Appuyez-vous sur ce qui s'affiche.

## 5. Relire depuis Org2

```bash
bash tp.sh lire EG-101 2
```

Le `2` demande la lecture au pair d'Org2. Relevez `ID` et `Owner` dans le tableau du cahier (ligne « Après le transfert »).

**Q4.** Les deux organisations voient-elles le même état ? Qu'est-ce qui a changé, qu'est-ce qui n'a pas changé ?

## 6. Contrôles

```bash
bash tp.sh creer EG-101
```

Une erreur est attendue : relevez son message dans le tableau du cahier (ligne « Deuxième création »).

**Q5.** Qu'est-ce qui est refusé, et pourquoi ? Rien n'a-t-il été écrit dans le registre ?

```bash
bash tp.sh liste
```

**Q6.** Quels actifs voyez-vous ? Chaque binôme a **son propre réseau Fabric**, dans son propre Codespace : que verriez-vous si toute la classe partageait le même réseau ?

## 7. Lire le code du contrat

Le code du contrat qui tourne sur votre réseau est dans **`Fabric/Contrat/smartcontract.go`**. Ouvrez-le dans l'explorateur de fichiers, à gauche de votre Codespace (dossier `Fabric`, puis `Contrat`), ou sur GitHub. Comme au TP4, chaque ligne de code est précédée d'un commentaire (`//`) qui l'explique. Le langage est le Go, mais vous n'avez rien à écrire : vous lisez.

Repérez les fonctions appelées par le script : `CreateAsset` (`creer`), `ReadAsset` (`lire`), `TransferAsset` (`transferer`) et `GetAllAssets` (`liste`).

**Q7.** Dans `CreateAsset`, quelle ligne produit le refus de l'étape 6 ? Qui choisit la valeur de `Owner` à la création ?

**Q8.** Dans `TransferAsset`, quels contrôles ont lieu avant que `Owner` change ? Le contrat vérifie-t-il qui demande le transfert ? Sur un réseau partagé, que pourrait faire un autre binôme avec votre actif ? Comparez avec `definirAcces` du TP4.

**Q9.** À discuter : le changement de `Owner` prouve une écriture dans le registre. **Prouve-t-il qu'un accès SCADA a été accordé ?** Qui contrôle réellement la session industrielle ?

## 8. En fin de séance

```bash
bash tp.sh arreter
```

Puis **arrêtez le Codespace** : cliquez sur le bouton bleu **Codespaces**, en bas à gauche, puis sur **Stop Current Codespace**. Sinon il consomme votre quota gratuit. Supprimez-le sur https://github.com/codespaces quand vous n'en avez plus besoin.

## En cas de problème

| Ce que vous voyez | Ce qu'il faut faire |
|---|---|
| Les consignes disparaissent quand vous cliquez sur « Code » | Vous êtes sur la page d'un fichier : revenez à la page d'accueil du dépôt, bouton vert. |
| Pas de terminal en bas de l'écran | Menu ☰ → **Terminal → New Terminal**. |
| `No such file or directory` | Tapez `cd /workspaces/efrei-blockchain-tp`, puis recommencez. |
| « Le réseau démarre encore » | Attendez, puis `bash tp.sh etat`. |
| « Le réseau n'est pas démarré » | `bash tp.sh lancer` (2 à 4 minutes). |
| « Valeur attendue : lettres, chiffres ou tirets » | Identifiant sans espace ni accent. |

---
Réseau de test officiel Hyperledger Fabric 2.5.16 (`fabric-samples/test-network`, contrat `asset-transfer-basic` en Go, licence Apache-2.0). Identités de test uniquement.
