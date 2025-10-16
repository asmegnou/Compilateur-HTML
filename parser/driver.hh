#ifndef DRIVER_H
#define DRIVER_H

#include <string>

#include "contexte.hh"
#include "block.hh"
class Driver {
private:
    Contexte variablesInt;

    std::map<std::string, TypeVar> _variables;
    Page _page;  
    std::map<std::string, std::map<std::string, std::string>> _styles;
    std::vector<std::shared_ptr<block>> _p;
    std::vector<std::shared_ptr<block>> _i;
    std::vector<std::shared_ptr<block>> _t;
public:
    Driver();
    ~Driver();
        //gestion de context (cas des calcul arithmétique )
        const   Contexte& getContexte() const;
        double  getVariableInt(const std::string& name) const;
        void    setVariableInt(const std::string& name, double value);
        
        // Gestion des variables pour le programme
        void setVariable(const std::string& name, const TypeVar& value);
        TypeVar getVariable(const std::string& name) const;
        bool variableExiste(const std::string& name) const;

        // Gestion des attributs des blocs via une variable
        void setAttribute(std::shared_ptr<block> b, const std::string& key, const std::string& value);
    
    
    // Gestion des blocs
    void ajouterBlock(std::shared_ptr<block> b);
    void setPropriete(const std::string& key, const std::string& value);
    void genererHTML() const;
    
    // Gestion des styles
    void ajouterStyle(const std::string& blocType, const std::map<std::string, std::string>& attributs);
    bool aStyle(const std::string& blocType) const ;
    std::map<std::string, std::string> getStyle(const std::string& blocType) const;
    void appliquerStylePage( const std::map<std::string, std::string>& attributs);
       
     // Ajout des types de blocs
    void ajoutImage(std::shared_ptr<block> i);
    void ajoutTitre(std::shared_ptr<block> t);
    void ajoutParagraphe(std::shared_ptr<block> p);
    std::shared_ptr<block> getBlockBySelector(const std::string& type, size_t index);
   
   //une methode pour debug :
    void afficherVariables() const {
    std::cout << "Variables stockées :" << std::endl;
    for (const auto& pair : _variables) {
        std::cout << pair.first << " = " << pair.second.toString() << std::endl;
    }
}

};

#endif
