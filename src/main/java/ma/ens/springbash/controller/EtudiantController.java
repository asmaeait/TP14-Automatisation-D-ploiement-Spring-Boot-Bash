package ma.ens.springbash.controller;

import lombok.RequiredArgsConstructor;
import ma.ens.springbash.model.Etudiant;
import ma.ens.springbash.service.EtudiantService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Contrôleur REST exposant les endpoints CRUD pour les étudiants.
 * Base URL : /api/etudiants
 */
@RestController
@RequestMapping("/etudiants")
@RequiredArgsConstructor
public class EtudiantController {

    private final EtudiantService service;

    /** GET /api/etudiants — liste tous les étudiants */
    @GetMapping
    public List<Etudiant> getAll() {
        return service.listerTous();
    }

    /** GET /api/etudiants/{id} — récupère un étudiant par ID */
    @GetMapping("/{id}")
    public ResponseEntity<Etudiant> getById(@PathVariable Long id) {
        return service.trouverParId(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    /** POST /api/etudiants — crée un nouvel étudiant */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Etudiant create(@RequestBody Etudiant etudiant) {
        return service.sauvegarder(etudiant);
    }

    /** PUT /api/etudiants/{id} — met à jour un étudiant existant */
    @PutMapping("/{id}")
    public ResponseEntity<Etudiant> update(@PathVariable Long id, @RequestBody Etudiant etudiant) {
        return service.trouverParId(id)
                .map(existing -> {
                    etudiant.setId(id);
                    return ResponseEntity.ok(service.sauvegarder(etudiant));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    /** DELETE /api/etudiants/{id} — supprime un étudiant */
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        service.supprimer(id);
    }

    /** GET /api/etudiants/filiere/{filiere} — filtre par filière */
    @GetMapping("/filiere/{filiere}")
    public List<Etudiant> getByFiliere(@PathVariable String filiere) {
        return service.rechercherParFiliere(filiere);
    }
}