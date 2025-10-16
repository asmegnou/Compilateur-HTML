# Projet : Parser et Scanner pour un Langage de Description de Pages HTML

## Description
Ce projet implémente un compilateur pour un langage spécifique permettant de décrire une page HTML de manière simplifiée. Il est composé de deux parties principales : un **scanner** qui analyse le texte en entrée et un **parser** qui interprète les tokens extraits pour générer la structure d'une page HTML.

## 1. Scanner (Lexeur)
Le scanner est responsable de la lecture du texte et de la transformation des séquences de caractères en **tokens** exploitables par le parser.

### Fonctionnalités du scanner
- Détection des titres (`!T`, `!TT`, `!TTT`, etc.).
- Reconnaissance des paragraphes (`!P`).
- Détection des images (`!I`).
- Gestion des commentaires (`%% ligne %%` et `%%% bloc %%%`).
- Prise en charge des définitions de propriétés globales (`@DEFINE`, `@TITRE`, `css`, `icone`, `langue`, `encodage`).

### Exemple d'entrée pour le scanner
```plaintext
@DEFINE langue 'fr'
@TITRE 'Ma super page'
!T 'Bienvenue'
!P 'Ceci est un paragraphe.'
!I 'image.jpg'
```

Le scanner convertit cette entrée en une séquence de tokens qui seront ensuite analysés par le parser.

## 2. Parser (Analyseur syntaxique)
Le parser structure les tokens extraits par le scanner et génère la page correspondante.

### Règles principales du parser
- **Définition des paramètres de la page** :
  - `@DEFINE encodage 'UTF-8'` → Définit l'encodage.
  - `@DEFINE langue 'fr'` → Définit la langue de la page.
  - `@DEFINE css 'styles.css'` → Associe une feuille de style.
  - `@DEFINE icone 'favicon.ico'` → Associe une icône de page.
  - `@TITRE 'Titre de la page'` → Définit le titre de la page HTML.
- **Gestion des blocs de contenu** :
  - `!T 'Titre principal'` → Converti en `<h1>Titre principal</h1>`
  - `!P 'Un paragraphe'` → Converti en `<p>Un paragraphe</p>`
  - `!I 'image.jpg'` → Converti en `<img src='image.jpg' />`
- **Gestion des commentaires** :
  - `%% Ceci est un commentaire %%` → Ignoré par le parser.
  - `%%% Ceci est un commentaire multi-ligne %%%` → Ignoré par le parser.
- **Gestion des attributs** :
  - !T[LARGEUR:100px, COULEURTEXT:#000] 'Titre'
  - !P[OPACITE:0.8] 'Paragraphe'
  - !I[HAUTEUR:200px, LARGEUR:300px] 'image.jpg'
  - Chaque bloc peut maintenant posséder des attributs qui seront ajoutés à ses balises HTML.
  ### Exemple de sortie HTML générée
Pour l'entrée suivante :

```
@DEFINE langue 'fr'
@TITRE 'Ma page'
!T[LARGEUR:100px, COULEURTEXT:#000] 'Bienvenue'
!P[OPACITE:0.8] 'Ceci est un test'
!I[HAUTEUR:200px, LARGEUR:300px] 'image.jpg'
```


Le compilateur produira :

```html
<!DOCTYPE html>
<html lang="fr">
<head>
    <title>Ma page</title>
</head>
<body>
    <h1 style="width:100px; color:#000;">Bienvenue</h1>
    <p style="opacity:0.8;">Ceci est un test</p>
    <img src='image.jpg' style="height:200px; width:300px;" />
</body>
</html>
```
- **Conception des Règles pour page_param** :

  - La règle page_param a été conçue pour permettre une    extension future, notamment pour vérifier la validité   des fichiers CSS et des URL d'images. Voici les choix de conception :

```plaintext
page_param:
    DEFINE_PROPERTY '(' ENCODE_LANGUE ')' '{' TEXT '}'
    {
        driver.setPropriete($3, $6); // $3 = ENCODE_LANGUE, $6 = TEXT
    }
    | DEFINE_PROPERTY '(' CSS ')' '{' TEXT '}'
    {
        driver.setPropriete($3, $6); 
    }
    | DEFINE_PROPERTY '(' ICONE ')' '{' TEXT '}'
    {
        driver.setPropriete($3, $6); 
    }
    | TITREPAGE TEXT
    {
        driver.setPropriete("titre", $2); 
    }
    | page_param NL
    {
        $$ = $1; // Ignore les retours à la ligne
    }
;
```
  - **Justification des Choix**

    ####  Séparation des Cas :

        - Chaque cas (ENCODE_LANGUE, CSS, ICONE, TITREPAGE) est traité séparément pour permettre une gestion spécifique des propriétés.

        - Cela facilite l'ajout de vérifications supplémentaires pour chaque type de propriété.

    ####  Vérifications Futures :

        - CSS : Le texte fourni pour CSS pourrait être vérifié pour s'assurer qu'il s'agit d'un fichier CSS valide (par exemple, en vérifiant l'extension .css ou en validant le contenu du fichier).

        - ICONE : Le texte fourni pour ICONE pourrait être vérifié pour s'assurer qu'il s'agit d'une URL valide pointant vers une image (par exemple, en vérifiant l'extension .png, .jpg, etc.).

        - ENCODE_LANGUE et TITREPAGE : Aucune vérification supplémentaire n'est nécessaire pour ces propriétés, car elles ne dépendent pas de fichiers externes ou d'URL.

    #### Extensibilité :

        - La structure actuelle permet d'ajouter facilement des vérifications supplémentaires sans modifier la grammaire de manière significative.

        - Par exemple, une fonction verifierCSS ou verifierIcone pourrait être ajoutée dans le driver pour valider les propriétés avant de les appliquer

### Exemple de sortie HTML générée
Pour l'entrée suivante :
```plaintext
@DEFINE langue 'fr'
@TITRE 'Ma page'
!T 'Bienvenue'
!P 'Ceci est un test'
!I 'image.jpg'
```

Le compilateur produira :
```html
<!DOCTYPE html>
<html lang="fr">
<head>
    <title>Ma page</title>
</head>
<body>
    <h1>Bienvenue</h1>
    <p>Ceci est un test</p>
    <img src='image.jpg' />
</body>
</html>
```

## 3. Structure de données
# Structure UML et Organisation du Code

## Introduction
Ce projet en C++ implémente un système de génération de pages HTML en utilisant une hiérarchie de classes basée sur l'héritage. Chaque élément de la page HTML (titres, paragraphes, images, commentaires) est représenté par une classe dérivée de la classe de base `block`. Une classe `Page` est utilisée pour organiser et afficher tous les éléments sous forme de page HTML complète.

## Diagramme UML
![UML générer avec l'ia chatuml ](chatuml-diagram.png)
## Description des Classes

### 1. `block`
La classe de base abstraite pour tous les éléments HTML. Elle contient :
- `_attributs` : Un `std::map` stockant les attributs CSS associés au bloc.
- `setAttribut()` : Permet de définir des attributs pour le bloc.
- `genererAttributs()` : Génère une chaîne de style CSS à partir des attributs.
- `display()` : Méthode virtuelle pure qui doit être implémentée par les classes dérivées.

### 2. `titre`
- Représente un titre HTML (`<h1>` à `<h6>`).
- `display()` affiche le texte avec le niveau spécifié.

### 3. `paragraphe`
- Représente un paragraphe HTML (`<p>`).
- `display()` affiche le texte entouré de balises `<p>`.

### 4. `image`
- Représente une image HTML (`<img>`).
- `display()` affiche une balise `<img>` avec la source et les styles.

### 5. `commentaire`
- Représente un commentaire HTML (`<!-- ... -->`).
- `display()` affiche un texte en tant que commentaire HTML.

### 6. `Page`
- Contient plusieurs `block` et génère une page HTML complète.
- `setPropriete()` permet de définir les métadonnées de la page (titre, encodage, icône, CSS).
- `ajouterBlock()` ajoute des blocs à la page.
- `display()` génère et affiche l'ensemble de la page HTML.

## Compilation et Exécution


### Fichier utils
Un fichier utils a été ajouté pour inclure des fonctions d'aide permettant de gérer les transformations et la validation des données.

#### Fonctions disponibles :
- nettoyer(const std::string& str): Nettoie une chaîne de caractères.
- trimRight(const std::string &str): Supprime les espaces à droite.
- convertToHTMLCommentaire(const std::string &text): Convertit du texte en commentaire HTML.
- trim(const std::string& str): Supprime les espaces inutiles.
- splitStringByColon(const std::string &input): Sépare une chaîne en fonction des :.
- rgbValide(int r, int g, int b): Vérifie si un code RGB est valide.
- couleurFormat(std::string rgb): Vérifie si une couleur est dans un format correct.

L'ajout du fichier utils permet une meilleure modularité et réutilisation du code pour la gestion des attributs et des transformations de texte.
## 4. Fonctionnement
1. Le **scanner** lit le fichier et convertit le texte en tokens.
2. Le **parser** analyse ces tokens et construit la structure de la page HTML.
3. Le **driver** orchestre l'exécution et stocke les informations nécessaires pour générer le fichier final.

## 5. Compilation et Exécution
### Compilation
```sh
   cmake ..
   make

### Exécution
  ./projet fichier_source.txt
```

---
Ce projet fournit une base solide pour un compilateur de génération de HTML à partir d'une syntaxe simplifiée. 🚀

