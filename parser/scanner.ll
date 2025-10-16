%{

#include "scanner.hh"
#include <cstdlib>

#define YY_NO_UNISTD_H

using token = yy::Parser::token;

#undef  YY_DECL
#define YY_DECL int Scanner::yylex( yy::Parser::semantic_type * const lval, yy::Parser::location_type *loc )

/* update location on matching */
#define YY_USER_ACTION loc->step(); loc->columns(yyleng);

%}

%option c++
%option yyclass="Scanner"
%option noyywrap

%%
%{
    yylval = lval;
%}

fin return token::END;

    /* ======================== */
    /*  OPÉRATEURS ET SYMBOLES */
    /* ======================== */

"+" return '+';
"*" return '*';
"-" return '-';
"/" return '/';
"=" return '=';
"{"         {  return '{'; }
"}"         {  return '}'; }
"("         {  return '('; }
")"         { return ')'; }
"["         { return '['; }
"]"         {   return ']'; }
","         { return ',' ; }
    
"SI"    {return token::SI;}
"SINON" {return token::SINON;}
"FINSI" {return token::FINSI;}
"=="    {return token::EGAL;}
"POUR"  {return token::POUR;}
"FINI"  {return token::FINI;}


"!"[T]{1,9} {
    yylval->build<std::string>(yytext);
    return token::TITRE;
}

"!P" {
    return token::PARAGRAPHE;
}

"!I" {
    return token::IMAGE;
}

"@STYLE"   {
    return token::STYLE;
}
"page" {
    return token::PAGE_STYLE;
}
"titre"[1-9]    {
    yylval->build<std::string>(yytext);
    return token::TITRE_STYLE;
}
"paragraphe"    {

    return token::PARAGRAPHE_STYLE;
}
[ \t]*"hauteur"[ \t]*:[ \t]*[0-9]+("px")? {
    yylval->build<std::string>(yytext);
    return token::HAUTEUR;
}

[ \t]*"largeur"[ \t]*:[ \t]*[0-9]+("px")? {
    yylval->build<std::string>(yytext);
    return token::LARGEUR;
}

(rgb\([0-9]{1,3},[ \t]*[0-9]{1,3},[ \t]*[0-9]{1,3}\))|(#([0-9A-Fa-f]{6}))   {
    yylval->build<std::string>(yytext);
    return token::COULEUR;
}

[ \t]*"couleurTexte"[ \t]*:[ \t]*(rgb\([0-9]{1,3},[ \t]*[0-9]{1,3},[ \t]*[0-9]{1,3}\))|[ \t]*"couleurTexte"[ \t]*:[ \t]*(#([0-9A-Fa-f]{6})) {
    yylval->build<std::string>(yytext);
    return token::COULEURTEXT;
}

[ \t]*"couleurFond"[ \t]*:[ \t]*(rgb\([0-9]{1,3},[ \t]*[0-9]{1,3},[ \t]*[0-9]{1,3}\))|[ \t]*"couleurFond"[ \t]*:[ \t]*(#([0-9A-Fa-f]{6})) {
    yylval->build<std::string>(yytext);
    return token::COULEURFOND;
}

[ \t]*"opacité"[ \t]*:[ \t]*(0|([1-9][0-9]?)|100)("%")? {
    yylval->build<std::string>(yytext);
    return token::OPACITE;
}

 
"@DEFINE"   {
    return token::DEFINE_PROPERTY;
}

"@TITREPAGE"    {
    return token::TITREPAGE;
}

"encodage"|"langue"   {
    yylval->build<std::string>(yytext);    
    return token::ENCODE_LANGUE;
}

"icone" {
    yylval->build<std::string>(yytext);    
    return token::ICONE;
}

"css"   {    
    yylval->build<std::string>(yytext);    
    return token::CSS;
}


^%%(.)*  {
    yylval->build<std::string>(yytext);    
    return token::COMMENTAIRE_LIGNE;
}

"%%%"([^%]|%[^%]|%%[^%])*"%%%" {
    yylval->build<std::string>(yytext);    

    return token::COMMENTAIRE_MULTILIGNE;
}
    /*pour les \' on vas faire une fonction cpp qui nettoie les chaine*/

"'"([^']|"\\'")*"'"  {
    yylval->build<std::string>(yytext);    
    return token::TEXT;
}
 
".couleurFond" {
    return token::COULEURFOND;
}

".couleurTexte" {
    return token::COULEURTEXT;
}

".hauteur"  {
    return token::HAUTEUR;
}

".largeur" {
    return token::LARGEUR;
}

".opacity" {
    return token::OPACITE;
}

".style" {
    return token::STYLE;
}


[a-zA-Z_][a-zA-Z0-9_]*  {
    yylval->build<std::string>(yytext);
    return token::NOM_VAR;
}

"["[ \t]*[0-9]+[ \t]*"]" {
    // Extraire le nombre entre crochets
    std::string token(yytext);
    token.erase(token.find('['), 1); // Supprimer '['
    token.erase(token.find(']'), 1); // Supprimer ']'
    yylval->build<int>(std::atoi(token.c_str()));
    return token::NUMBER;
}

[+]?[0-9]+      {
    yylval->build<int>(std::atoi(YYText()));
    return token::NUMBER;
}

"\n"          {
    loc->lines();
    return token::NL;
}
^[ \t\r]*\n    { /* Ligne vide, on l'ignore */ }



%%
