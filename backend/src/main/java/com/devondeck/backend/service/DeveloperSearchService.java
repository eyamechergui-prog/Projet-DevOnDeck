package com.devondeck.backend.service;

import com.devondeck.backend.dto.DeveloperSearchResultResponse;
import com.devondeck.backend.entity.DeveloperProfile;
import com.devondeck.backend.entity.DeveloperSkill;
import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.DeveloperProfileRepository;
import com.devondeck.backend.repository.DeveloperSkillRepository;
import com.devondeck.backend.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;

@Service
@Transactional(readOnly = true)
public class DeveloperSearchService {

    private final UserRepository userRepository;
    private final DeveloperProfileRepository developerProfileRepository;
    private final DeveloperSkillRepository developerSkillRepository;

    public DeveloperSearchService(
            UserRepository userRepository,
            DeveloperProfileRepository developerProfileRepository,
            DeveloperSkillRepository developerSkillRepository) {
        this.userRepository = userRepository;
        this.developerProfileRepository = developerProfileRepository;
        this.developerSkillRepository = developerSkillRepository;
    }

    public List<DeveloperSearchResultResponse> searchDevelopers(
            String skillsParam,
            String query,
            String experienceLevel,
            String availability,
            String matchMode,
            String organisationEmail) {

        requireOrganisation(organisationEmail);

        List<String> requestedSkills = parseRequestedSkills(skillsParam);
        boolean matchAny = "ANY".equalsIgnoreCase(matchMode);
        String normalizedQuery = normalize(query);
        String normalizedExperience = normalize(experienceLevel);
        String normalizedAvailability = normalize(availability);

        List<DeveloperSearchResultResponse> results = new ArrayList<>();

        for (User developer : userRepository.findAll()) {
            if (developer.getRole() != Role.DEVELOPPEUR) {
                continue;
            }

            DeveloperProfile profile = developerProfileRepository.findByUserId(developer.getId()).orElse(null);
            Map<String, String> competenceMap = collectDeveloperCompetences(developer.getId(), profile);

            String devExperience = orEmpty(profile != null ? profile.getExperienceLevel() : null);
            String devAvailability = orEmpty(profile != null ? profile.getAvailability() : null);

            if (!normalizedExperience.isEmpty() && !normalize(devExperience).equals(normalizedExperience)) {
                continue;
            }

            if (!normalizedAvailability.isEmpty() && !normalize(devAvailability).equals(normalizedAvailability)) {
                continue;
            }

            List<String> matchedCompetences = new ArrayList<>();
            if (!requestedSkills.isEmpty()) {
                for (String req : requestedSkills) {
                    String display = competenceMap.get(req);
                    if (display != null) {
                        matchedCompetences.add(display);
                    }
                }
                if (matchAny) {
                    if (matchedCompetences.isEmpty()) {
                        continue;
                    }
                } else if (matchedCompetences.size() < requestedSkills.size()) {
                    continue;
                }
            }

            String title = orEmpty(profile != null ? profile.getTitle() : null);
            String location = orEmpty(profile != null ? profile.getLocation() : null);
            String country = orEmpty(profile != null ? profile.getCountry() : null);
            String bio = orEmpty(profile != null ? profile.getBio() : null);

            if (!normalizedQuery.isEmpty() && !matchesQuery(
                    normalizedQuery,
                    developer,
                    title,
                    location,
                    country,
                    bio,
                    competenceMap.keySet())) {
                continue;
            }

            results.add(new DeveloperSearchResultResponse(
                    developer.getId(),
                    developer.getFirstName(),
                    developer.getLastName(),
                    developer.getEmail(),
                    title,
                    location,
                    country,
                    devExperience,
                    profile != null ? profile.getYearsOfExperience() : null,
                    devAvailability,
                    bio,
                    orEmpty(profile != null ? profile.getGithubUrl() : null),
                    orEmpty(profile != null ? profile.getLinkedinUrl() : null),
                    orEmpty(profile != null ? profile.getPortfolioUrl() : null),
                    new ArrayList<>(competenceMap.values()),
                    matchedCompetences
            ));
        }

        results.sort(Comparator
                .comparingInt((DeveloperSearchResultResponse r) -> r.getMatchedCompetences().size()).reversed()
                .thenComparing(r -> r.getLastName(), String.CASE_INSENSITIVE_ORDER)
                .thenComparing(r -> r.getFirstName(), String.CASE_INSENSITIVE_ORDER));

        return results;
    }

    public List<String> getAvailableSkillSuggestions(String organisationEmail) {
        requireOrganisation(organisationEmail);

        Map<String, String> distinct = new TreeMap<>();
        for (User developer : userRepository.findAll()) {
            if (developer.getRole() != Role.DEVELOPPEUR) {
                continue;
            }
            DeveloperProfile profile = developerProfileRepository.findByUserId(developer.getId()).orElse(null);
            Map<String, String> devCompetences = collectDeveloperCompetences(developer.getId(), profile);
            for (Map.Entry<String, String> entry : devCompetences.entrySet()) {
                distinct.putIfAbsent(entry.getKey(), entry.getValue());
            }
        }
        return new ArrayList<>(distinct.values());
    }

    private void requireOrganisation(String email) {
        User organisation = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED, "Organisation introuvable"));

        if (organisation.getRole() != Role.ORGANISATION) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN, "Accès réservé aux organisations");
        }
    }

    private Map<String, String> collectDeveloperCompetences(
            Long developerId,
            DeveloperProfile profile) {

        Map<String, String> competenceMap = new LinkedHashMap<>();
        if (profile != null && profile.getLanguages() != null) {
            for (String lang : profile.getLanguages()) {
                addCompetence(competenceMap, lang);
            }
        }
        for (DeveloperSkill skill : developerSkillRepository.findByUserIdOrderByNameAsc(developerId)) {
            addCompetence(competenceMap, skill.getName());
        }
        return competenceMap;
    }

    private String orEmpty(String value) {
        return value != null ? value : "";
    }

    private void addCompetence(Map<String, String> target, String raw) {
        if (raw == null) {
            return;
        }
        String trimmed = raw.trim();
        if (!trimmed.isEmpty()) {
            target.putIfAbsent(trimmed.toLowerCase(Locale.ROOT), trimmed);
        }
    }

    private List<String> parseRequestedSkills(String skillsParam) {
        List<String> parsed = new ArrayList<>();
        if (skillsParam == null || skillsParam.isBlank()) {
            return parsed;
        }
        for (String part : skillsParam.split(",")) {
            String normalized = normalize(part);
            if (!normalized.isEmpty() && !parsed.contains(normalized)) {
                parsed.add(normalized);
            }
        }
        return parsed;
    }

    private boolean matchesQuery(
            String query,
            User developer,
            String title,
            String location,
            String country,
            String bio,
            Set<String> competenceKeys) {

        if (normalize(developer.getFirstName()).contains(query)
                || normalize(developer.getLastName()).contains(query)
                || normalize(developer.getFirstName() + " " + developer.getLastName()).contains(query)
                || normalize(title).contains(query)
                || normalize(location).contains(query)
                || normalize(country).contains(query)
                || normalize(bio).contains(query)) {
            return true;
        }
        return competenceKeys.stream().anyMatch(key -> key.contains(query));
    }

    private String normalize(String value) {
        return value == null ? "" : value.trim().toLowerCase(Locale.ROOT);
    }
}
