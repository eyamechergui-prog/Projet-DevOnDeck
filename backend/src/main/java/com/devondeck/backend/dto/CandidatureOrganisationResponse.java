package com.devondeck.backend.dto;

import java.time.LocalDate;
import java.util.List;

// Candidature vue par l'organisation qui a publié l'offre.
// On expose le profil du développeur pour permettre à l'organisation de le
// consulter et de le contacter, sans jamais renvoyer son mot de passe.
public record CandidatureOrganisationResponse(
        Long id,
        Long offreId,
        String offreTitre,
        Long developerId,
        String firstName,
        String lastName,
        String email,
        String title,
        String availability,
        String location,
        String country,
        String experienceLevel,
        Integer yearsOfExperience,
        String bio,
        List<String> competences,
        LocalDate datePostulation,
        String statut
) {
}
