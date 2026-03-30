package ma.ens.springbash.model;

import jakarta.persistence.*;
import lombok.*;

/**
 * Entité représentant un étudiant dans la base H2.
 * Utilise Lombok pour réduire le boilerplate.
 */
@Entity
@Table(name = "etudiants")
@Data                   // génère getters, setters, toString, equals, hashCode
@NoArgsConstructor      // constructeur sans argument (requis par JPA)
@AllArgsConstructor     // constructeur avec tous les champs
@Builder                // pattern builder pour créer des instances facilement
public class Etudiant {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String nom;

    @Column(nullable = false, length = 100)
    private String prenom;

    @Column(unique = true, nullable = false)
    private String email;

    @Column(nullable = false)
    private String filiere;

    @Column(name = "annee_inscription")
    private int anneeInscription;
}