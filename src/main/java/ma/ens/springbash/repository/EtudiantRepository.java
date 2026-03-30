package ma.ens.springbash.repository;

import ma.ens.springbash.model.Etudiant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Repository JPA pour les opérations CRUD sur Etudiant.
 * Spring Data génère automatiquement les implémentations.
 */
@Repository
public interface EtudiantRepository extends JpaRepository<Etudiant, Long> {

    // Recherche par filière
    List<Etudiant> findByFiliere(String filiere);

    // Recherche par email
    Optional<Etudiant> findByEmail(String email);
}