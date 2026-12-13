// Licence du code source (ligne obligatoire, sans effet sur le fonctionnement).
// SPDX-License-Identifier: MIT
// Versions du compilateur Solidity acceptées : 0.8.20 ou plus récente dans la série 0.8.
pragma solidity ^0.8.20;

// Commentaires pédagogiques : chaque ligne de code est précédée de son explication (//).
// Les lignes qui commencent par // sont ignorées par le compilateur.
// TP4 — Variante à comparer dans Remix VM uniquement.
// Ce booléen fictif ne donne accès à aucun équipement.
// Début du contrat RegistreCorrige (fichier n° 2 du TP4).
contract RegistreCorrige {
    // Adresse de l'administrateur. public : bouton admin dans Remix. immutable : fixée une seule fois.
    address public immutable admin;
    // Table adresse -> vrai / faux. public : bouton acces dans Remix, qui prend une adresse.
    mapping(address => bool) public acces;
    // Événement écrit à chaque modification : la cible, la nouvelle valeur et l'auteur.
    event AccesModifie(address indexed cible, bool actif, address indexed auteur);

    // constructor : exécuté une seule fois, au déploiement.
    constructor() {
        // Le compte qui déploie (msg.sender) est enregistré dans admin.
        admin = msg.sender;
    // Fin du constructeur.
    }

    // modifier : une vérification écrite une fois, que l'on ajoute à une fonction par son nom.
    modifier seulementAdmin() {
        // require(condition, message) : si la condition est fausse, tout est annulé et le message s'affiche.
        require(msg.sender == admin, "Administrateur requis");
        // _; marque l'endroit où s'exécute le corps de la fonction qui utilise ce modifier.
        _;
    // Fin du modifier.
    }

    // Fonction d'écriture : cible = l'adresse concernée, actif = true (accorder) ou false (retirer).
    // Lisez l'en-tête mot à mot et comparez-le à celui de l'autre fichier.
    function definirAcces(address cible, bool actif) external seulementAdmin {
        // Contrôle : la cible ne doit pas être l'adresse nulle.
        require(cible != address(0), "Adresse nulle");
        // Écriture : la valeur de la cible devient actif.
        acces[cible] = actif;
        // Écrit l'événement dans le reçu. msg.sender = le compte qui a appelé.
        emit AccesModifie(cible, actif, msg.sender);
    // Fin de la fonction definirAcces.
    }
// Fin du contrat.
}
