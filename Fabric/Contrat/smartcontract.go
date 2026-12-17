// Contrat « basic » (asset-transfer-basic) déployé sur le réseau du TP Fabric.
// Code source officiel Hyperledger : fabric-samples, version 5789681b, fichier
// asset-transfer-basic/chaincode-go/chaincode/smartcontract.go, licence Apache-2.0.
// Seuls les commentaires ont été traduits et complétés : les lignes de code sont identiques
// à celles du contrat qui tourne dans votre Codespace.
// Commentaires pédagogiques : chaque ligne de code est précédée de son explication (//).
// Les lignes qui commencent par // sont ignorées par Go, le langage du contrat.
// Sur Fabric, un contrat s'appelle aussi « chaincode ».

// Nom du paquet (groupe de fichiers Go) auquel appartient ce fichier.
package chaincode

// Bibliothèques utilisées par le contrat.
import (
	// Conversion entre un objet Go et du texte JSON (le format enregistré dans le registre).
	"encoding/json"
	// Mise en forme des messages, dont les messages d'erreur.
	"fmt"

	// Bibliothèque officielle de Fabric pour écrire des contrats en Go.
	"github.com/hyperledger/fabric-contract-api-go/v2/contractapi"
// Fin de la liste des bibliothèques.
)

// Déclaration du contrat. Chaque fonction rattachée à SmartContract pourra être appelée
// par une transaction (bash tp.sh creer, lire, transferer, liste).
type SmartContract struct {
	// Le contrat hérite des fonctions de base fournies par Fabric.
	contractapi.Contract
// Fin de la déclaration du contrat.
}

// Description d'un actif : les cinq champs que vous voyez avec bash tp.sh lire.
// Les champs sont rangés par ordre alphabétique, pour que tous les pairs produisent
// exactement le même texte JSON (sinon leurs résultats ne seraient pas identiques).
type Asset struct {
	// Valeur estimée de l'actif (nombre entier). Le texte entre ` ` donne le nom du champ en JSON.
	AppraisedValue int    `json:"AppraisedValue"`
	// Couleur (texte).
	Color          string `json:"Color"`
	// Identifiant unique de l'actif : la clé sous laquelle il est rangé dans le registre.
	ID             string `json:"ID"`
	// Propriétaire : un simple texte, par exemple « Org1 ».
	Owner          string `json:"Owner"`
	// Taille (nombre entier).
	Size           int    `json:"Size"`
// Fin de la description d'un actif.
}

// InitLedger : remplit le registre avec six actifs d'exemple.
// Le script du TP ne l'appelle pas : votre registre démarre vide.
func (s *SmartContract) InitLedger(ctx contractapi.TransactionContextInterface) error {
	// Liste des six actifs d'exemple.
	assets := []Asset{
		// Premier actif d'exemple.
		{ID: "asset1", Color: "blue", Size: 5, Owner: "Tomoko", AppraisedValue: 300},
		// Deuxième actif d'exemple.
		{ID: "asset2", Color: "red", Size: 5, Owner: "Brad", AppraisedValue: 400},
		// Troisième actif d'exemple.
		{ID: "asset3", Color: "green", Size: 10, Owner: "Jin Soo", AppraisedValue: 500},
		// Quatrième actif d'exemple.
		{ID: "asset4", Color: "yellow", Size: 10, Owner: "Max", AppraisedValue: 600},
		// Cinquième actif d'exemple.
		{ID: "asset5", Color: "black", Size: 15, Owner: "Adriana", AppraisedValue: 700},
		// Sixième actif d'exemple.
		{ID: "asset6", Color: "white", Size: 15, Owner: "Michel", AppraisedValue: 800},
	// Fin de la liste.
	}

	// Pour chaque actif de la liste…
	for _, asset := range assets {
		// … le convertir en texte JSON.
		assetJSON, err := json.Marshal(asset)
		// Si la conversion échoue…
		if err != nil {
			// … arrêter et renvoyer l'erreur.
			return err
		// Fin du test.
		}

		// Écrire l'actif dans le registre (« world state »), sous la clé asset.ID.
		err = ctx.GetStub().PutState(asset.ID, assetJSON)
		// Si l'écriture échoue…
		if err != nil {
			// … arrêter et renvoyer un message d'erreur.
			return fmt.Errorf("failed to put to world state. %w", err)
		// Fin du test.
		}
	// Fin de la boucle.
	}

	// nil signifie « aucune erreur ».
	return nil
// Fin de la fonction InitLedger.
}

// CreateAsset : crée un nouvel actif. Appelée par bash tp.sh creer.
// Paramètres : identifiant, couleur, taille, propriétaire, valeur.
func (s *SmartContract) CreateAsset(ctx contractapi.TransactionContextInterface, id string, color string, size int, owner string, appraisedValue int) error {
	// Demande à la fonction AssetExists (plus bas) si cet identifiant est déjà utilisé.
	exists, err := s.AssetExists(ctx, id)
	// Si la lecture du registre a échoué…
	if err != nil {
		// … arrêter et renvoyer l'erreur.
		return err
	// Fin du test.
	}
	// Contrôle : si l'identifiant existe déjà…
	if exists {
		// … refuser la création avec ce message. Où l'avez-vous vu pendant le TP ?
		return fmt.Errorf("the asset %s already exists", id)
	// Fin du test.
	}

	// Prépare le nouvel actif avec les valeurs reçues.
	asset := Asset{
		// Identifiant reçu.
		ID:             id,
		// Couleur reçue.
		Color:          color,
		// Taille reçue.
		Size:           size,
		// Propriétaire reçu. Qui choisit cette valeur ?
		Owner:          owner,
		// Valeur reçue.
		AppraisedValue: appraisedValue,
	// Fin de la préparation.
	}
	// Convertit l'actif en texte JSON.
	assetJSON, err := json.Marshal(asset)
	// Si la conversion échoue…
	if err != nil {
		// … arrêter et renvoyer l'erreur.
		return err
	// Fin du test.
	}

	// Écrit l'actif dans le registre sous la clé id, et renvoie le résultat de l'écriture.
	return ctx.GetStub().PutState(id, assetJSON)
// Fin de la fonction CreateAsset.
}

// ReadAsset : lit un actif. Appelée par bash tp.sh lire. Ne modifie rien.
func (s *SmartContract) ReadAsset(ctx contractapi.TransactionContextInterface, id string) (*Asset, error) {
	// Lit dans le registre la valeur rangée sous la clé id.
	assetJSON, err := ctx.GetStub().GetState(id)
	// Si la lecture échoue…
	if err != nil {
		// … renvoyer « pas d'actif » (nil) et un message d'erreur.
		return nil, fmt.Errorf("failed to read from world state: %w", err)
	// Fin du test.
	}
	// Si rien n'est rangé sous cette clé…
	if assetJSON == nil {
		// … l'actif n'existe pas : renvoyer ce message.
		return nil, fmt.Errorf("the asset %s does not exist", id)
	// Fin du test.
	}

	// Prépare un actif vide.
	var asset Asset
	// Le remplit à partir du texte JSON lu.
	err = json.Unmarshal(assetJSON, &asset)
	// Si la conversion échoue…
	if err != nil {
		// … renvoyer l'erreur.
		return nil, err
	// Fin du test.
	}

	// Renvoie l'actif lu et « aucune erreur ».
	return &asset, nil
// Fin de la fonction ReadAsset.
}

// UpdateAsset : remplace tous les champs d'un actif existant.
// Le script du TP ne l'appelle pas.
func (s *SmartContract) UpdateAsset(ctx contractapi.TransactionContextInterface, id string, color string, size int, owner string, appraisedValue int) error {
	// Vérifie si l'actif existe.
	exists, err := s.AssetExists(ctx, id)
	// Si la lecture du registre a échoué…
	if err != nil {
		// … renvoyer l'erreur.
		return err
	// Fin du test.
	}
	// Contrôle : si l'actif n'existe pas…
	if !exists {
		// … refuser la modification.
		return fmt.Errorf("the asset %s does not exist", id)
	// Fin du test.
	}

	// Prépare la nouvelle version de l'actif, qui remplacera entièrement l'ancienne.
	asset := Asset{
		// Identifiant inchangé.
		ID:             id,
		// Nouvelle couleur.
		Color:          color,
		// Nouvelle taille.
		Size:           size,
		// Nouveau propriétaire.
		Owner:          owner,
		// Nouvelle valeur.
		AppraisedValue: appraisedValue,
	// Fin de la préparation.
	}
	// Convertit l'actif en texte JSON.
	assetJSON, err := json.Marshal(asset)
	// Si la conversion échoue…
	if err != nil {
		// … renvoyer l'erreur.
		return err
	// Fin du test.
	}

	// Écrit la nouvelle version dans le registre.
	return ctx.GetStub().PutState(id, assetJSON)
// Fin de la fonction UpdateAsset.
}

// DeleteAsset : supprime un actif de l'état courant. Le script du TP ne l'appelle pas.
// L'historique des transactions, lui, garde la trace de la suppression.
func (s *SmartContract) DeleteAsset(ctx contractapi.TransactionContextInterface, id string) error {
	// Vérifie si l'actif existe.
	exists, err := s.AssetExists(ctx, id)
	// Si la lecture du registre a échoué…
	if err != nil {
		// … renvoyer l'erreur.
		return err
	// Fin du test.
	}
	// Contrôle : si l'actif n'existe pas…
	if !exists {
		// … refuser la suppression.
		return fmt.Errorf("the asset %s does not exist", id)
	// Fin du test.
	}

	// Supprime la clé id de l'état courant.
	return ctx.GetStub().DelState(id)
// Fin de la fonction DeleteAsset.
}

// AssetExists : répond vrai si un actif est rangé sous cet identifiant.
// Utilisée par CreateAsset, UpdateAsset et DeleteAsset.
func (s *SmartContract) AssetExists(ctx contractapi.TransactionContextInterface, id string) (bool, error) {
	// Lit la valeur rangée sous la clé id.
	assetJSON, err := ctx.GetStub().GetState(id)
	// Si la lecture échoue…
	if err != nil {
		// … renvoyer « faux » et un message d'erreur.
		return false, fmt.Errorf("failed to read from world state: %w", err)
	// Fin du test.
	}

	// Vrai si une valeur a été trouvée, faux sinon.
	return assetJSON != nil, nil
// Fin de la fonction AssetExists.
}

// TransferAsset : change le propriétaire d'un actif. Appelée par bash tp.sh transferer.
// Renvoie l'ancien propriétaire : c'est le « payload » affiché après le transfert.
// Comparez avec definirAcces du TP4 : qui a le droit d'appeler cette fonction ?
func (s *SmartContract) TransferAsset(ctx contractapi.TransactionContextInterface, id string, newOwner string) (string, error) {
	// Lit l'actif avec la fonction ReadAsset.
	asset, err := s.ReadAsset(ctx, id)
	// Si l'actif n'a pas pu être lu (par exemple s'il n'existe pas)…
	if err != nil {
		// … renvoyer l'erreur.
		return "", err
	// Fin du test.
	}

	// Garde en mémoire l'ancien propriétaire.
	oldOwner := asset.Owner
	// Remplace le propriétaire par la valeur reçue. Quels contrôles ont eu lieu avant cette ligne ?
	asset.Owner = newOwner

	// Convertit l'actif modifié en texte JSON.
	assetJSON, err := json.Marshal(asset)
	// Si la conversion échoue…
	if err != nil {
		// … renvoyer l'erreur.
		return "", err
	// Fin du test.
	}

	// Écrit l'actif modifié dans le registre.
	err = ctx.GetStub().PutState(id, assetJSON)
	// Si l'écriture échoue…
	if err != nil {
		// … renvoyer l'erreur.
		return "", err
	// Fin du test.
	}

	// Renvoie l'ancien propriétaire et « aucune erreur ».
	return oldOwner, nil
// Fin de la fonction TransferAsset.
}

// GetAllAssets : renvoie tous les actifs du registre. Appelée par bash tp.sh liste.
func (s *SmartContract) GetAllAssets(ctx contractapi.TransactionContextInterface) ([]*Asset, error) {
	// Demande toutes les clés du contrat : une plage sans début ("") ni fin ("").
	// Le résultat est un « itérateur » que l'on parcourt actif par actif.
	resultsIterator, err := ctx.GetStub().GetStateByRange("", "")
	// Si la lecture échoue…
	if err != nil {
		// … renvoyer l'erreur.
		return nil, err
	// Fin du test.
	}
	// Fermera l'itérateur à la fin de la fonction.
	defer resultsIterator.Close()

	// Prépare une liste vide d'actifs.
	var assets []*Asset
	// Tant qu'il reste un actif à lire…
	for resultsIterator.HasNext() {
		// … lire le suivant.
		queryResponse, err := resultsIterator.Next()
		// Si la lecture échoue…
		if err != nil {
			// … renvoyer l'erreur.
			return nil, err
		// Fin du test.
		}

		// Prépare un actif vide.
		var asset Asset
		// Le remplit à partir du texte JSON lu.
		err = json.Unmarshal(queryResponse.GetValue(), &asset)
		// Si la conversion échoue…
		if err != nil {
			// … renvoyer l'erreur.
			return nil, err
		// Fin du test.
		}
		// Ajoute l'actif à la liste.
		assets = append(assets, &asset)
	// Fin de la boucle.
	}

	// Renvoie la liste (vide si le registre est vide) et « aucune erreur ».
	return assets, nil
// Fin de la fonction GetAllAssets.
}
