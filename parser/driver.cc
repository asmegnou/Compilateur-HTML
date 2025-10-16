#include "driver.hh"
#include <iostream>

Driver::Driver() {}
Driver::~Driver() {}

void Driver::ajouterBlock(std::shared_ptr<block> b) {
        _page.ajouterBlock(b);
    }

void Driver::setPropriete(const std::string& key, const std::string& value) {
        _page.setPropriete(key, value);
}

void Driver::genererHTML() const {
        _page.display();
    }

void Driver::ajouterStyle(const std::string& blocType, const std::map<std::string, std::string>& attributs) {
        _styles[blocType] = attributs;
}

bool Driver::aStyle(const std::string& blocType) const {
        return _styles.find(blocType) != _styles.end();
}

std::map<std::string, std::string> Driver::getStyle(const std::string& blocType) const {
        return _styles.at(blocType);
}
void Driver::appliquerStylePage( const std::map<std::string, std::string>& attributs) {
        _page.setAttribut(attributs);
    }

std::shared_ptr<block> Driver::getBlockBySelector(const std::string& type, size_t index) {
    // Recherche du bloc en fonction du type et de l'indice
    if (type == "image") {
        if ( index < _i.size()) {
            return _i[index];  // Retourne le bloc image
        }
    } else if (type == "paragraphe") {
        if ( index < _p.size()) {
            return _p[index];  // Retourne le bloc paragraphe
        }
    } else if (type == "titre") {
        std::cout<<"ces un titre";
        if (index < _t.size()) {
            return _t[index];  // Retourne le bloc titre
        }
    }

    std::cerr << "Erreur : Bloc de type " << type << " avec indice " << index << " non trouvé !" << std::endl;
    return nullptr;  // Renvoie null si le bloc n'est pas trouvé
}

void Driver::ajoutImage(std::shared_ptr<block> i ){
    _i.push_back(i);
}
void Driver::ajoutTitre(std::shared_ptr<block> t){
    _t.push_back(t);
}
void Driver::ajoutParagraphe(std::shared_ptr<block> p){
    _p.push_back(p);
}


void Driver::setVariable(const std::string& name, const TypeVar& value) {
    _variables[name] = value;
}

// Récupérer une variable
TypeVar Driver::getVariable(const std::string& name) const {
    if (_variables.find(name) != _variables.end()) {
        return _variables.at(name);
    }
    throw std::runtime_error("Variable '" + name + "' non définie.");
}

// Vérifier si une variable existe
bool Driver::variableExiste(const std::string& name) const {
    return _variables.find(name) != _variables.end();
}

void Driver::setAttribute(std::shared_ptr<block> b, const std::string& key, const std::string& value) {

        std::map<std::string, std::string> attributes;
        attributes[key] = value;
        b->setAttribut(attributes); // Utilise it->second pour accéder à la valeur
        _page.ajouterBlock(b);

}





const Contexte& Driver::getContexte() const {
    return variablesInt;
}

double Driver::getVariableInt(const std::string & name) const {
    return variablesInt.get(name);
}

void Driver::setVariableInt(const std::string & name, double value) {
    variablesInt[name] = value;
}