package com.devondeck.backend.controller;

import com.devondeck.backend.dto.CandidatureOrganisationResponse;
import com.devondeck.backend.service.CandidatureOrganisationService;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

// Les routes /api/organisation/** sont réservées au rôle ORGANISATION
// (voir SecurityConfig). Les erreurs sont renvoyées en JSON {"message": "..."}.
@RestController
@RequestMapping("/api/organisation")
public class CandidatureOrganisationController {

    private final CandidatureOrganisationService candidatureOrganisationService;

    public CandidatureOrganisationController(
            CandidatureOrganisationService candidatureOrganisationService) {
        this.candidatureOrganisationService = candidatureOrganisationService;
    }

    // GET /api/organisation/candidatures : toutes les candidatures reçues.
    @GetMapping("/candidatures")
    public List<CandidatureOrganisationResponse> getCandidaturesRecues(
            Authentication authentication) {
        return candidatureOrganisationService
                .getCandidaturesRecues(authentication.getName());
    }

    // GET /api/organisation/offres/{offreId}/candidatures : candidatures
    // reçues pour une offre précise de l'organisation connectée.
    @GetMapping("/offres/{offreId}/candidatures")
    public List<CandidatureOrganisationResponse> getCandidaturesOffre(
            @PathVariable Long offreId,
            Authentication authentication) {
        return candidatureOrganisationService
                .getCandidaturesOffre(offreId, authentication.getName());
    }
}
