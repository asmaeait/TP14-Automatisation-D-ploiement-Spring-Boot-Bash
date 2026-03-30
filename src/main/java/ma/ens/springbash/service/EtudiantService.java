package ma.ens.springbash.service;

import lombok.RequiredArgsConstructor;
import ma.ens.springbash.model.Etudiant;
import ma.ens.springbash.repository.EtudiantRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

/**
 * Couche service : contient la logique métier.
 * Sépare le contrôleur des accès base de données.
 */
@Service
@RequiredArgsConstructor  // injection par constructeur (Lombok)
public class EtudiantService {

    private final EtudiantRepository repository;

    /** Retourne tous les étudiants */
    public List<Etudiant> listerTous() {
        return repository.findAll();
    }

    /** Retourne un étudiant par son ID */
    public Optional<Etudiant> trouverParId(Long id) {
        return repository.findById(id);
    }

    /** Enregistre ou met à jour un étudiant */
    public Etudiant sauvegarder(Etudiant etudiant) {
        return repository.save(etudiant);
    }

    /** Supprime un étudiant par son ID */
    public void supprimer(Long id) {
        repository.deleteById(id);
    }

    /** Filtre les étudiants par filière */
    public List<Etudiant> rechercherParFiliere(String filiere) {
        return repository.findByFiliere(filiere);
    }
}