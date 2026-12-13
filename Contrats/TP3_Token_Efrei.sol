// Licence du code source (ligne obligatoire, sans effet sur le fonctionnement).
// SPDX-License-Identifier: MIT
// Versions du compilateur Solidity acceptées : 0.8.20 ou plus récente dans la série 0.8.
pragma solidity ^0.8.20;

// Commentaires pédagogiques : chaque ligne de code est précédée de son explication (//).
// Les lignes qui commencent par // sont ignorées par le compilateur.
// TP3 — Jeton fictif sans valeur, pour Remix VM uniquement.
// Exemple autonome de l'interface ERC-20. Code pédagogique, non audité.
// Début du contrat TokenEfrei.
contract TokenEfrei {
    // Nom du jeton. constant : valeur fixée dans le code. public : bouton de lecture dans Remix.
    string public constant name = "Token Efrei";
    // Symbole court du jeton.
    string public constant symbol = "EFR";
    // Nombre de décimales affichées. Avec 0, une unité de jeton est indivisible.
    uint8 public constant decimals = 0;
    // Adresse du propriétaire. immutable : fixée une seule fois. Par qui ? Voir le constructeur.
    address public immutable owner;
    // Nombre total de jetons existants (l'offre totale). uint256 = nombre entier positif.
    uint256 public totalSupply;

    // Table : pour chaque adresse, son solde de jetons. public : bouton balanceOf dans Remix.
    mapping(address => uint256) public balanceOf;
    // Table à deux clés : combien un compte autorise un autre compte à dépenser pour lui.
    mapping(address => mapping(address => uint256)) public allowance;

    // Événement Transfer : sa forme (from, to, value) est celle de la norme ERC-20.
    event Transfer(address indexed from, address indexed to, uint256 value);
    // Événement Approval : trace d'une autorisation de dépense (partie « pour aller plus loin »).
    event Approval(address indexed owner, address indexed spender, uint256 value);

    // constructor : exécuté une seule fois, au déploiement.
    constructor() {
        // Le compte qui appelle (msg.sender) est enregistré dans owner.
        owner = msg.sender;
    // Fin du constructeur.
    }

    // Création réservée au compte qui a déployé le contrat.
    // Fonction d'écriture mint : to = destinataire, amount = quantité.
    function mint(address to, uint256 amount) external {
        // require : si la condition est fausse, tout est annulé avec ce message. Que compare-t-elle ?
        require(msg.sender == owner, "Proprietaire requis");
        // Contrôle : le destinataire ne doit pas être l'adresse nulle.
        require(to != address(0), "Adresse nulle");
        // += ajoute la quantité à la valeur existante. Quelle variable change ici ?
        totalSupply += amount;
        // Ajoute la quantité au solde du destinataire.
        balanceOf[to] += amount;
        // Écrit l'événement Transfer dans le reçu. address(0) = l'adresse nulle.
        emit Transfer(address(0), to, amount);
    // Fin de la fonction mint.
    }

    // Fonction d'écriture transfer : envoie des jetons depuis le compte qui appelle.
    function transfer(address to, uint256 amount) external returns (bool) {
        // Appelle la fonction interne _transfer, avec msg.sender comme expéditeur.
        _transfer(msg.sender, to, amount);
        // Renvoie true pour signaler la réussite (exigé par la norme ERC-20).
        return true;
    // Fin de la fonction transfer.
    }

    // Fonction interne (private) : appelable seulement depuis ce contrat, pas de bouton dans Remix.
    function _transfer(address from, address to, uint256 amount) private {
        // Contrôle : && signifie « et ». Aucune des deux adresses ne doit être nulle.
        require(from != address(0) && to != address(0), "Adresse nulle");
        // Contrôle du solde de l'expéditeur, avec son message d'erreur.
        require(balanceOf[from] >= amount, "Solde insuffisant");
        // -= retire la quantité au solde de l'expéditeur.
        balanceOf[from] -= amount;
        // += ajoute la quantité au solde du destinataire.
        balanceOf[to] += amount;
        // Écrit l'événement Transfer dans le reçu.
        emit Transfer(from, to, amount);
    // Fin de la fonction _transfer.
    }

    // Pour aller plus loin : déléguer une quantité limitée à un autre compte.
    // approve : autorise spender à dépenser au plus amount jetons pour le compte qui appelle.
    function approve(address spender, uint256 amount) external returns (bool) {
        // Contrôle : le compte autorisé ne doit pas être l'adresse nulle.
        require(spender != address(0), "Adresse nulle");
        // Enregistre le plafond autorisé.
        allowance[msg.sender][spender] = amount;
        // Écrit l'événement Approval dans le reçu.
        emit Approval(msg.sender, spender, amount);
        // Signale la réussite.
        return true;
    // Fin de la fonction approve.
    }

    // transferFrom : un compte autorisé dépense pour le compte de from, dans la limite du plafond.
    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        // Lit le plafond accordé par from au compte qui appelle.
        uint256 plafond = allowance[from][msg.sender];
        // Contrôle : le plafond doit couvrir la quantité demandée.
        require(plafond >= amount, "Plafond insuffisant");
        // Diminue le plafond restant.
        allowance[from][msg.sender] = plafond - amount;
        // Effectue le transfert avec la même fonction interne que transfer.
        _transfer(from, to, amount);
        // Signale la réussite.
        return true;
    // Fin de la fonction transferFrom.
    }
// Fin du contrat.
}
