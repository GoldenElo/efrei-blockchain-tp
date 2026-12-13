// Licence du code source (ligne obligatoire, sans effet sur le fonctionnement).
// SPDX-License-Identifier: MIT
// Versions du compilateur Solidity acceptées : 0.8.20 ou plus récente dans la série 0.8.
pragma solidity ^0.8.20;

// Commentaires pédagogiques : chaque ligne de code est précédée de son explication (//).
// Les lignes qui commencent par // sont ignorées par le compilateur.
// TP4 — Maquette volontairement incomplète. Remix VM uniquement.
// Ce booléen fictif ne donne accès à aucun équipement.
// Début du contrat RegistreVulnerable (fichier n° 1 du TP4).
contract RegistreVulnerable {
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

    // Fonction d'écriture : cible = l'adresse concernée, actif = true (accorder) ou false (retirer).
    // Lisez l'en-tête mot à mot et comparez-le à celui de l'autre fichier.
    function definirAcces(address cible, bool actif) external {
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
