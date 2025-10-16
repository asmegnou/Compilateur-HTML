#include "parser.hpp"
#include "scanner.hh"
#include "driver.hh"

#include <iostream>
#include <fstream>
#include <cstring>
#include <sys/stat.h>
#include <unistd.h>

int main(int argc, char* argv[]) {
    // Spécifier le sous-dossier 'resultata' dans le dossier du projet
    const std::string folderPath = "../resultat";  // Sous-dossier 'resultat' dans le projet

    // Vérifier si le sous-dossier existe
    if (access(folderPath.c_str(), F_OK) == -1) {
        std::cerr << "Le sous-dossier '" << folderPath << "' n'existe pas." << std::endl;
        return 1;
    }

    // Construire le chemin complet vers le fichier "resultata/result.html"
    std::string filePath = folderPath + "/result.html";

    // Ouvrir le fichier en mode écriture
    std::ofstream outFile(filePath);
    if (!outFile.is_open()) {
        std::cerr << "Erreur lors de l'ouverture du fichier '" << filePath << "'." << std::endl;
        return 1;
    }

    // Rediriger std::cout vers outFile
    std::streambuf* oldCoutBuf = std::cout.rdbuf();  // Sauvegarder l'ancien tampon
    std::cout.rdbuf(outFile.rdbuf());  // Rediriger cout vers le fichier

    // Initialiser le driver et scanner
    Driver* driver = new Driver;
    Scanner* scanner = new Scanner(std::cin, std::cout);
    yy::Parser* parser = new yy::Parser(*scanner, *driver);

    // Lancer le parsing
    parser->parse();

    // Après l'analyse, générer le HTML
    driver->genererHTML();

    // Restaurer le tampon d'origine de std::cout
    std::cout.rdbuf(oldCoutBuf);

    std::cout << "Le fichier " << filePath << " a été généré avec succès." << std::endl;
    return 0;
}
