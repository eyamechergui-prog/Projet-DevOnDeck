package com.devondeck.backend.service;

import com.devondeck.backend.dto.CandidatureOrganisationResponse;
import com.devondeck.backend.entity.Candidature;
import com.devondeck.backend.entity.DeveloperProfile;
import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.CandidatureRepository;
import com.devondeck.backend.repository.DeveloperProfileRepository;
import com.devondeck.backend.repository.DeveloperSkillRepository;
import com.devondeck.backend.repository.OffreRepository;
import com.devondeck.backend.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

// Candidatures reçues : l'organisation consulte les candidatures envoyées par
// les développeurs sur ses propres offres.
@Service
@Transactional(readOnly = true)
public class CandidatureOrganisationService {

    private final CandidatureRepository candidatureRepository;
    private final OffreRepository offreRepository;
    private final UserRepository userRepository;
    private final DeveloperProfileRepository developerProfileRepository;
    private final DeveloperSkillRepository developerSkillRepository;

    public CandidatureOrganisationService(
            CandidatureRepository candidatureRepository,
            OffreRepository offreRepository,
            UserRepository userRepository,
            DeveloperProfileRepository developerProfileRepository,
            DeveloperSkillRepository developerSkillRepository) {
        this.candidatureRepository = candidatureRepository;
        this.offreRepository = offreRepository;
        this.userRepository = userRepository;
        this.developerProfileRepository = developerProfileRepository;
        this.developerSkillRepository = developerSkillRepository;
    }

    // Toutes les candidatures reçues par l'organisation connectée.
    public List<CandidatureOrganisationResponse> getCandidaturesRecues(
            String emailOrganisation) {

        User organisation = trouverOrganisation(emailOrganisation);

        return candidatureRepository.findByOrganisationId(organisation.getId())
                .stream()
                .map(this::toResponse)
                .toList();
    }

    // Candidatures reçues pour une offre précise de l'organisation connectée.
    public List<CandidatureOrganisationResponse> getCandidaturesOffre(
            Long offreId,
            String emailOrganisation) {

        User organisation = trouverOrganisation(emailOrganisation);

        offreRepository.findByIdAndOrganisationId(offreId, organisation.getId())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "Offre introuvable"));

        return candidatureRepository
                .findByOffreIdAndOrganisationId(offreId, organisation.getId())
                .stream()
                .map(this::toResponse)
                .toList();
    }

    private User trouverOrganisation(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED, "Organisation introuvable"));

        if (user.getRole() != Role.ORGANISATION) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN, "Accès réservé aux organisations");
        }
        return user;
    }

    private CandidatureOrganisationResponse toResponse(Candidature candidature) {
        User developpeur = candidature.getDeveloppeur();
        DeveloperProfile profile = developerProfileRepository
                .findByUserId(developpeur.getId())
                .orElse(null);

        List<String> languages = profile != null && profile.getLanguages() != null
                ? new ArrayList<>(profile.getLanguages())
                : List.of();

        List<String> skills = developerSkillRepository
                .findByUserIdOrderByNameAsc(developpeur.getId())
                .stream()
                .map(skill -> skill.getName())
                .toList();

        List<String> competences = mergeDistinct(languages, skills);

        return new CandidatureOrganisationResponse(
                candidature.getId(),
                candidature.getOffre().getId(),
                candidature.getOffre().getTitre(),
                developpeur.getId(),
                developpeur.getFirstName(),
                developpeur.getLastName(),
                developpeur.getEmail(),
                orEmpty(profile != null ? profile.getTitle() : null),
                orEmpty(profile != null ? profile.getAvailability() : null),
                orEmpty(profile != null ? profile.getLocation() : null),
                orEmpty(profile != null ? profile.getCountry() : null),
                orEmpty(profile != null ? profile.getExperienceLevel() : null),
                profile != null ? profile.getYearsOfExperience() : null,
                orEmpty(profile != null ? profile.getBio() : null),
                competences,
                candidature.getDatePostulation(),
                candidature.getStatut()
        );
    }

    private String orEmpty(String value) {
        return value != null ? value : "";
    }

    private List<String> mergeDistinct(List<String> languages, List<String> skills) {
        Map<String, String> merged = new LinkedHashMap<>();
        for (String item : languages) {
            addIfValid(merged, item);
        }
        for (String item : skills) {
            addIfValid(merged, item);
        }
        return new ArrayList<>(merged.values());
    }

    private void addIfValid(Map<String, String> target, String value) {
        if (value == null) {
            return;
        }
        String trimmed = value.trim();
        if (!trimmed.isEmpty()) {
            target.putIfAbsent(trimmed.toLowerCase(Locale.ROOT), trimmed);
        }
    }
}
