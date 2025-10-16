    %skeleton "lalr1.cc"
%require "3.0"

%defines
%define api.parser.class { Parser }
%define api.value.type variant
%define parse.assert

%locations

%code requires{
    #include "contexte.hh"
    #include "expressionBinaire.hh"
    #include "expressionUnaire.hh"
    #include "constante.hh"
    #include "variable.hh"
    #include "block.hh"
    #include "../utils/utils.hh"

    class Scanner;
    class Driver;
}
%debug

%parse-param { Scanner &scanner }
%parse-param { Driver &driver }

%code{
    #include <iostream>
    #include <string>
    
    #include "scanner.hh"
    #include "driver.hh"

    #undef  yylex
    #define yylex scanner.yylex
}

%token                  NL
%token                  END
%token <int>            NUMBER


%type <int>   operation
%left '-' '+'
%left '*' '/'
%precedence  NEG

%token <std::string>                 TITRE
%token                               PARAGRAPHE
%token                               IMAGE
%token <std::string>                 TEXT

%type<std::shared_ptr<block>>        block
%type <std::vector<std::shared_ptr<block>>> document

%type <std::shared_ptr<block>>        page_param

%token DEFINE_PROPERTY
%token TITREPAGE
%token <std::string> CSS
%token <std::string> ICONE
%token <std::string> ENCODE_LANGUE

%token<std::string> COMMENTAIRE_LIGNE
%token<std::string> COMMENTAIRE_MULTILIGNE

%token <std::string>                 LARGEUR
%token <std::string>                 HAUTEUR
%token <std::string>                 COULEURFOND
%token <std::string>                 COULEURTEXT
%token <std::string>                 OPACITE


%type <std::map<std::string, std::string>> ATTRIBUTES
%type <std::map<std::string, std::string>> attributs
%type <std::pair<std::string, std::string>> attribut

%token STYLE 
%token PAGE_STYLE
%token PARAGRAPHE_STYLE
%token<std::string> TITRE_STYLE

%type <std::shared_ptr<block>> selecteur
%type<TypeVar> variable
%token <std::string> NOM_VAR        // Déclare le type pour NOM_VAR comme une chaîne de caractères
%token <std::string> COULEUR  


%token SI
%token SINON
%token FINSI
%token EGAL

%type <bool> condition


%token POUR
%token FINI

%left TITRE PARAGRAPHE IMAGE COMMENTAIRE_LIGNE COMMENTAIRE_MULTILIGNE DEFINE_PROPERTY
%right FINSI



%%

programme:
    instructions  END { YYACCEPT; }
;

instructions:
      instruction
    | instruction NL instructions
    | instruction NL
;


instruction:
     affectation
    |modification 
    |boucle
    |comparaison
    |document 
;


affectation :
    NOM_VAR '=' variable {
        driver.setVariable($1, $3);
        driver.afficherVariables();
    }
    |NOM_VAR '=' selecteur{

       std::cout << "Affectation de sélecteur : " << $1 << " = sélecteur" << std::endl;
        std::shared_ptr<block> bloc = $3;
        std::cout << "Bloc récupéré : " << bloc << std::endl; // Affiche l'adresse du bloc
        driver.setVariable($1, TypeVar(bloc));
        std::cout << "Variable définie avec succès." << std::endl;
        driver.afficherVariables();
    }
;

modification :
    selecteur COULEURFOND '=' variable {
        driver.setAttribute($1, "background-color", $4.toString());
    }
    | selecteur COULEURTEXT '=' variable {
        driver.setAttribute($1, "color", $4.toString());
    }
    | selecteur OPACITE '=' variable {
        driver.setAttribute($1, "opacity", $4.toString());

    }
    | selecteur HAUTEUR '=' variable {
        driver.setAttribute($1, "height", $4.toString() + "px");
    }
    | selecteur LARGEUR '=' variable {
        driver.setAttribute($1, "width", $4.toString() + "px");
    }
;

variable:
    NUMBER{
        $$=TypeVar($1);
    }
    |COULEUR{
        $$=TypeVar($1);
    }
    |ATTRIBUTES{
        $$=TypeVar($1);
    }
    
;

selecteur:
    TITRE operation {
       // $$ = driver.getBlockBySelector("titre", $2);
      
    }
    | PARAGRAPHE operation {
        //$$ = driver.getBlockBySelector("paragraphe", $2);
      
    }
    | IMAGE operation {
        //$$ = driver.getBlockBySelector("image", $2);
      
    }
;


operation:
    NUMBER{
        $$=$1;
        std::cout<<"nombre detecté";
    }
    | '[' NOM_VAR ']' {
        TypeVar val = driver.getVariable($2);  
        if (val.getType()==TypeVar::Type::INT) {
            $$ = val.getInt();
        } else {
            std::cerr << "Erreur : La variable " << $2 << " n'est pas un entier." << std::endl;
        }   
    }
    | '(' operation ')' {
        $$ = $2;
    }
    | operation '+' operation {
        $$ = $1 + $3;
    }
    | operation '-' operation {
        std::cout << "Soustraction: " << $1 << " - " << $3 << " = " << ($1 - $3) << std::endl;     
        $$ = $1 - $3;
    }
    | operation '*' operation {
        $$ = $1 * $3;
    }
    | operation '/' operation {
        $$ = $1 / $3;
    }
    | '-' operation %prec NEG {
        $$ = -$2;

    }
;


condition :
   selecteur COULEURFOND EGAL COULEUR {
    }
    | selecteur COULEURTEXT EGAL COULEUR {
    }
    | selecteur OPACITE EGAL NUMBER {
    }
    | selecteur HAUTEUR EGAL NUMBER {
    }
    | selecteur LARGEUR EGAL NUMBER {
    }
    

;
comparaison:
    SI condition ':' instructions FINSI{
        std::cout << "SI condition : " << $2 << std::endl;
         if ($2) {
        // EXECUTÉ INSTRUCTIONS
        }
    } 
    | SI condition ':' instructions SINON ':' instructions FINSI {
        std::cout << "SI condition : " << $2 << " SINON" << std::endl;
        if ($2) {
            // EXECUTÉ INSTRUCTIONS
        } else {
            // EXECUTÉ INSTRUCTIONS SINON
        }
    }
    | SI condition ':' instructions SINON ':' SI condition FINSI FINSI {
        std::cout << "Condition évaluée avec SI imbriqué" << std::endl;
        if ($2) {
            // Exécuter les instructions du bloc SI
        } else {
            // Exécuter la condition imbriquée 
        }
}; 


boucle  : 
    POUR NOM_VAR '[' NUMBER ',' NUMBER ']' NUMBER ':' instructions FINI { 
        std::string var = $2;
        /*int debut = $4;
        int fin = $6;
        int pas = $8;*/

    }



document :
    blocks{
        YYACCEPT;
    }
    | style_definitions  blocks {
        YYACCEPT;
    }
   ;

blocks :
      NL block 
    |block NL blocks
;

style_definitions:
      style_definition NL
    | style_definitions NL style_definition 
;

style_definition:
    STYLE '(' PAGE_STYLE ')'  ATTRIBUTES  {
        driver.appliquerStylePage( $5 );
    }
    |  STYLE '(' PARAGRAPHE_STYLE ')'  ATTRIBUTES  {
        driver.ajouterStyle("paragraphe", $5);
    }
    |  STYLE '(' TITRE_STYLE ')' ATTRIBUTES   {
        char last_char = $3[$3.length() - 1];
        int level = last_char - '0';  
        driver.ajouterStyle("titre" + std::to_string(level), $5);
    }
 
;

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
   
;

block :
    TITRE ATTRIBUTES TEXT{
        int level = $1.length() - 1;
        auto t = std::make_shared<titre>($3, level); // 1 pourrait être un niveau de titre
        t->setAttribut($2);
        if (driver.aStyle("titre" + std::to_string(level))) {
         t->setAttribut(driver.getStyle("titre" + std::to_string(level)));
        } else {
        }

        driver.ajouterBlock(t);
        driver.ajoutTitre(t);
    }
    |PARAGRAPHE ATTRIBUTES TEXT{
        auto p =std::make_shared<paragraphe>($3);
        p->setAttribut($2);
         if(driver.aStyle("paragraphe")){
            p->setAttribut(driver.getStyle("paragraphe")) ;//meme si on a deja defini des attributs pour cet element au prealable, la regle style vas s'appliquer
        }
        driver.ajouterBlock(p);
        driver.ajoutParagraphe(p);

    }
    |IMAGE ATTRIBUTES TEXT {
        auto i=std::make_shared<image>($3);
        i->setAttribut($2);
        driver.ajouterBlock(i);
        driver.ajoutImage(i);
    } 
    |COMMENTAIRE_LIGNE{
        auto cc=std::make_shared<commentaire>($1);
        driver.ajouterBlock(cc);
    }
    |COMMENTAIRE_MULTILIGNE{
        auto ccl=std::make_shared<commentaire>($1);
        driver.ajouterBlock(ccl);
    }
    |page_param {
        $$=$1;
    } 
   
 
;



ATTRIBUTES :
    '[' attributs ']' { 
        $$ = $2; // Attributs extraits sous forme de map
    }
    |{
        $$=std::map<std::string, std::string>(); 
    }
;


attributs :
    attribut  {
        $$ = std::map<std::string, std::string>{{$1.first, $1.second}};
    }
    | attribut ',' attributs {
        $$ = $3;
        $$[$1.first] = $1.second;
    }
    |   NL attribut NL attributs NL { //pour les attributs style 
        $$ = $4;
        $$[$2.first] = $2.second;
    }
;

attribut :
    LARGEUR {
        auto result = splitStringByColon($1);
        if (result.size() == 2) {
            $$ = std::make_pair(result[0], result[1]);
        } else {
            std::cerr << "Erreur dans la formatation de LARGEUR: " << $1 << std::endl;
        }
    }
    |HAUTEUR{

        auto result = splitStringByColon($1);
        if (result.size() == 2) {
            $$ = std::make_pair(result[0], result[1]);
        } else {
            std::cerr << "Erreur dans la formatation de HAUTEUR: " << $1 << std::endl;
        }
    }
    | COULEURFOND {
        auto result = splitStringByColon($1);
        if (result.size() == 2) {
            $$ = std::make_pair(result[0], result[1]);
        } else {
            std::cerr << "Erreur dans la formatation de COULEURFOND: " << $1 << std::endl;
        }
    }
    | COULEURTEXT{
         auto result = splitStringByColon($1);
        if (result.size() == 2) {
            $$ = std::make_pair(result[0], result[1]);
        } else {
            std::cerr << "Erreur dans la formatation de COULEURTEXT: " << $1 << std::endl;
        }
    }
    | OPACITE{
         auto result = splitStringByColon($1);
        if (result.size() == 2) {
            $$ = std::make_pair(result[0], result[1]);
        } else {
            std::cerr << "Erreur dans la formatation de LARGEUR: " << $1 << std::endl;
        }
    }
    
;

%%

void yy::Parser::error( const location_type &l, const std::string & err_msg) {
    std::cerr << "Erreur : " << l << ", " << err_msg << std::endl;
}
