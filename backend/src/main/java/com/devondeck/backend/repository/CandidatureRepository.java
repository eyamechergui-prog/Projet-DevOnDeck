package com.devondeck.backend.repository;

import com.devondeck.backend.entity.Candidature;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface CandidatureRepository extends JpaRepository<Candidature, Long> {

    // true si ce développeur a déjà postulé à cette offre
    boolean existsByDeveloppeurIdAndOffreId(Long developpeurId, Long offreId);

    // les ids des offres auxquelles ce développeur a déjà postulé
    @Query("select c.offre.id from Candidature c where c.developpeur.id = :developpeurId")
    List<Long> findOffreIdsByDeveloppeurId(@Param("developpeurId") Long developpeurId);

    // supprime toutes les candidatures d'une offre (utilisé par US-11)
    void deleteByOffreId(Long offreId);

    // candidatures reçues par une organisation, toutes offres confondues
    @Query("select c from Candidature c "
            + "join fetch c.developpeur "
            + "join fetch c.offre o "
            + "where o.organisation.id = :organisationId "
            + "order by c.datePostulation desc, c.id desc")
    List<Candidature> findByOrganisationId(@Param("organisationId") Long organisationId);

    // candidatures reçues par une organisation pour une offre précise
    @Query("select c from Candidature c "
            + "join fetch c.developpeur "
            + "join fetch c.offre o "
            + "where o.id = :offreId and o.organisation.id = :organisationId "
            + "order by c.datePostulation desc, c.id desc")
    List<Candidature> findByOffreIdAndOrganisationId(
            @Param("offreId") Long offreId,
            @Param("organisationId") Long organisationId);
}
