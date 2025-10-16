#pragma once 

#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <map>
#include "../utils/utils.hh"


class block {
public:
    block()=default;
    virtual ~block() = default; // Destructeur virtuel par défaut
    virtual void display() const = 0; // Méthode purement virtuelle

    void setAttribut(std::map<std::string, std::string> attributs) {
        _attributs = attributs;
    }

protected:
    // Générer la liste des attributs sous forme de chaîne pour HTML
    std::string genererAttributs() const {
        std::string result = "";
        if (_attributs.size() > 0) {
            result = " style=\"";

            for (const auto &attr : _attributs) {
                std::string key = attr.first;
                std::string value = attr.second;
                std::string newkey = "";
                // Transformation des attributs spécifiques
                if (key == "largeur") {
                    newkey = "width";
                } else if (key == "hauteur") {
                    newkey = "height";
                } else if (key == "couleurTexte") {
                    newkey = "color";
                    if (value.find("rgb") != std::string::npos) {
                        if (!couleurFormat(value)) {
                            std::cout << "Erreur dans le format de couleur pour 'couleurTexte': " << value << std::endl;
                            exit(1);
                        }
                    }
                } else if (key == "couleurFond") {
                    newkey = "background-color";
                    if (value.find("rgb") != std::string::npos) {
                        if (!couleurFormat(value)) {
                            std::cout << "Erreur dans le format de couleur pour 'couleurFond': " << value << std::endl;
                            exit(1);
                        }
                    }
                } else if (key == "opacité") {
                    newkey = "opacity";
                }

                result += newkey + ":" + value + ";";
            }
            result += "\"";
        }
        return result;
    }

private:
    std::map<std::string, std::string> _attributs;

};


class titre : public block {
public:
    titre(const std::string &text, int level) 
        : _text(text), _level(level) {}

    void display() const override {
        std::cout << "<h" << _level <<genererAttributs() << ">" 
                  << nettoyer(_text) 
                  << "</h" << _level << ">" 
                  << std::endl;
    }
private:
    std::string _text;
    int _level;

};

class paragraphe : public block {
public:
    paragraphe(const std::string & text) : _text(text) {}
    void display() const override{
        std::cout<< "<p"<<genererAttributs()<<">" << nettoyer(_text) << "</p>" ;
    }

private:
    std::string _text;
};

class image : public block {
public:
    image(const std::string & src) : _src(src){}
    void display() const override{
        std::cout<< "<img src =" << _src << genererAttributs()<< " />" ;
    }

private:
std::string _src;
};


class commentaire : public block{
    public:
        commentaire(const std::string &ch) :_text(ch){}
        void display() const override{
            std::cout<<convertToHTMLCommentaire(_text);
        }

    private :
    std::string _text;
    
};



class Page : public block{
public:
    void setPropriete(const std::string &cle, const std::string &valeur) {
        _proprietes[cle] = valeur;
    }

    void setAttribut( const std::map<std::string, std::string>& attributs) {
        _attributs=attributs;
    }

    void ajouterBlock(std::shared_ptr<block> b) {
        _blocks.push_back(b);
    }
    std::vector<std::shared_ptr<block>> getBlocks(){ return _blocks;}

    void display() const {
        // Affichage du doctype et du début du HTML
        std::cout << "<!DOCTYPE html>\n<html";

        // Langue
        auto it = _proprietes.find("langue");
        if (it != _proprietes.end()) {
            std::cout << " lang=\"" << nettoyer (it->second) << "\"";
        }
        std::cout << ">\n<head>\n";

        // Métadonnées (titre, encodage, icône, CSS)
        if (_proprietes.count("encodage")) {
            std::cout << "<meta charset=\"" <<nettoyer( _proprietes.at("encodage")) << "\">\n";
        }

        if (_proprietes.count("titre")) {
            std::cout << "<title>" << nettoyer(_proprietes.at("titre")) << "</title>\n";
        }

        if (_proprietes.count("icone")) {
            std::cout << "<link rel=\"icon\" href=\"" << nettoyer( _proprietes.at("icone")) << "\">\n";
        }

        if (_proprietes.count("css")) {
            std::cout << "<link rel=\"stylesheet\" href=\"" << nettoyer(_proprietes.at("css")) << "\">\n";
        }
            // Ajout des styles de la page dans une balise <style>
        std::cout << "<style>\n";
        if(!_attributs.empty()){
        std::cout << "body {\n";
        genererAttributs();
        std::cout << "}\n";}
        std::cout << "</style>\n";

        std::cout << "</head>\n<body>\n";

        // Affichage des blocs
        for (const auto &b : _blocks) {
            b->display();
            std::cout << "\n"; // Ajouter une nouvelle ligne après chaque bloc
        }

        std::cout << "</body>\n</html>\n";
    }

protected :
 std::string genererAttributs() const  {
        std::string result="";
        if(_attributs.size()>0){
            result=" style=\"";
        

        for (const auto &attr : _attributs) {
            std::string key = attr.first;
            std::string value = attr.second;
            std::string newkey="";
            // Transformation des attributs spécifiques
            if (key == "largeur") {
                newkey = "width";
            } else if (key == "hauteur") {
            
                newkey = "height";
            } else if (key == "couleurTexte") {
                newkey = "color";
                if (value.find("rgb") != std::string::npos) {
                        if (!couleurFormat(value)) {
                            std::cout << "Erreur dans le format de couleur pour 'couleurFond': " << value << std::endl;
                            exit(1);
                        }
                }
            } else if (key == "couleurFond") {
                newkey = "background-color";
                if (value.find("rgb") != std::string::npos) {
                   if (!couleurFormat(value)) {
                    std::cout << "Erreur dans le format de couleur pour 'couleurFond': " << value << std::endl;
                    exit(1);
                   }
                }
            } else if (key == "opacité") {
                newkey = "opacity";
            }

            result += newkey + ":" + value + ";";
            }
            result+="\"";
         }
        return result;
    }

private:
    std::map<std::string, std::string> _proprietes;
    std::vector<std::shared_ptr<block>> _blocks;
    std::map<std::string, std::string> _attributs;  // Attributs de style (couleurFond, largeur, etc.)
};


class TypeVar {
public:
    enum class Type { INT, MAP, STRING, BLOCK, NONE };

private:
    Type type;
    int intValue;
    std::map<std::string, std::string> mapValue;
    std::string stringValue;
    std::shared_ptr<block> blockValue;

public:
    TypeVar() : type(Type::NONE) {}  // Valeur par défaut

    TypeVar(int val) : type(Type::INT), intValue(val) {}
    TypeVar(const std::map<std::string, std::string>& val) : type(Type::MAP), mapValue(val) {}
    TypeVar(const std::string& val) : type(Type::STRING), stringValue(val) {}
    TypeVar(std::shared_ptr<block> val) : type(Type::BLOCK), blockValue(val) {}

    Type getType() const { return type; }

    int getInt() const { return (type == Type::INT) ? intValue : 0; }
    std::map<std::string, std::string> getMap() const { return (type == Type::MAP) ? mapValue : std::map<std::string, std::string>(); }
    std::string getString() const { return (type == Type::STRING) ? stringValue : ""; }
    std::shared_ptr<block> getBlock() const { return (type == Type::BLOCK) ? blockValue : nullptr; }
    bool isBlock() const {return type == Type::BLOCK;    }

    std::shared_ptr<block> asBlock() const {
        if (isBlock()) {
            return blockValue;
        }
        return nullptr;
    }
    // Définir l'opérateur !=
    bool operator!=(const TypeVar& other) const {
        if (this->type != other.type) {
            return true;  // Si les types sont différents, les objets sont différents
        }
        
        switch (this->type) {
            case Type::INT:
                return this->intValue != other.intValue;
            case Type::MAP:
                return this->mapValue != other.mapValue;
            case Type::STRING:
                return this->stringValue != other.stringValue;
            case Type::BLOCK:
                return this->blockValue != other.blockValue;
            case Type::NONE:
                return false; // Aucun des deux n'est défini
        }
        return false; // Par défaut, objets égaux si les types sont les mêmes
    }
    // Méthode pour afficher la valeur sous forme de string
    std::string toString() const {
        switch (type) {
            case Type::INT:
                return std::to_string(intValue);
            case Type::MAP: {
                std::string result = "{ ";
                for (const auto& pair : mapValue) {
                    result += pair.first + ": " + pair.second + ", ";
                }
                result += "}";
                return result;
            }
            case Type::STRING:
                return "\"" + stringValue + "\"";
            case Type::BLOCK:
                return "Block Object"; // Peut être amélioré si block a une méthode toString()
            case Type::NONE:
                return "None";
        }
        return "Unknown";
    }

};
