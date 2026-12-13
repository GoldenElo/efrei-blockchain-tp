// Licence du code source (ligne obligatoire, sans effet sur le fonctionnement).
// SPDX-License-Identifier: MIT
// Versions du compilateur Solidity acceptées : 0.8.20 ou plus récente dans la série 0.8.
pragma solidity ^0.8.20;

// Commentaires pédagogiques : chaque ligne de code est précédée de son explication (//).
// Les lignes qui commencent par // sont ignorées par le compilateur.
// TP2 — Registre fictif pour Remix VM. Aucune connexion à un système industriel.
// Début du contrat : tout ce qui est entre les accolades lui appartient.
contract RegistreHabilitations {
    // Variable d'état de type address (une adresse de compte).
    // public : lisible de l'extérieur. immutable : ne peut plus changer une fois fixée.
    address public immutable administrateur;
    // Table qui associe à chaque adresse une valeur vrai / faux (bool).
    // private : pas de bouton de lecture automatique pour cette table.
    mapping(address => bool) private habilitations;

    // Déclaration d'un événement : le modèle d'une trace écrite dans le reçu d'une transaction.
    event HabilitationCreee(address indexed beneficiaire, address indexed auteur);
    // Déclaration d'un second événement, sur le même modèle.
    event HabilitationRevoquee(address indexed beneficiaire, address indexed auteur);

    // constructor : code exécuté une seule fois, au déploiement du contrat.
    constructor() {
        // msg.sender = l'adresse du compte qui appelle. Que contient-elle au moment du déploiement ?
        administrateur = msg.sender;
    // Fin du constructeur.
    }

    // modifier : une vérification écrite une fois, que l'on ajoute à une fonction par son nom.
    modifier seulementAdmin() {
        // require(condition, message) : si la condition est fausse, tout est annulé et le message s'affiche.
        require(msg.sender == administrateur, "Administrateur requis");
        // _; marque l'endroit où s'exécute le corps de la fonction qui utilise ce modifier.
        _;
    // Fin du modifier.
    }

    // Fonction d'écriture (bouton orange dans Remix). external : appelable de l'extérieur.
    // Repérez le mot placé après external : que se passe-t-il avant le corps de la fonction ?
    function creer(address beneficiaire) external seulementAdmin {
        // Contrôle : l'adresse fournie ne doit pas être l'adresse nulle 0x000...0.
        require(beneficiaire != address(0), "Adresse nulle");
        // Contrôle : le ! signifie « non ». Que vérifie cette ligne avant d'écrire ?
        require(!habilitations[beneficiaire], "Deja active");
        // Écriture dans la table : la valeur associée à cette adresse passe à true.
        habilitations[beneficiaire] = true;
        // emit : écrit l'événement dans le reçu de la transaction.
        emit HabilitationCreee(beneficiaire, msg.sender);
    // Fin de la fonction creer.
    }

    // Seconde fonction d'écriture. Comparez son en-tête à celui de creer.
    function revoquer(address beneficiaire) external seulementAdmin {
        // Contrôle avant l'écriture, avec son message d'erreur.
        require(habilitations[beneficiaire], "Aucune habilitation active");
        // Écriture dans la table : la valeur associée à cette adresse passe à false.
        habilitations[beneficiaire] = false;
        // Écrit le second événement dans le reçu.
        emit HabilitationRevoquee(beneficiaire, msg.sender);
    // Fin de la fonction revoquer.
    }

    // view : fonction de lecture seule (bouton bleu, Call). returns (bool) : elle renvoie vrai ou faux.
    function consulter(address beneficiaire) external view returns (bool) {
        // Renvoie la valeur enregistrée pour cette adresse.
        return habilitations[beneficiaire];
    // Fin de la fonction consulter.
    }
// Fin du contrat.
}
