
package com.devondeck.backend.service;

import com.devondeck.backend.entity.DeveloperSkill;
import com.devondeck.backend.entity.Offre;
import com.devondeck.backend.repository.DeveloperProfileRepository;
import com.devondeck.backend.repository.DeveloperSkillRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@Service
@Transactional(readOnly = true)
public class MatchingService {

    private final DeveloperProfileRepository profileRepository;
    private final DeveloperSkillRepository skillRepository;

    public MatchingService(
            DeveloperProfileRepository profileRepository,
            DeveloperSkillRepository skillRepository) {

        this.profileRepository = profileRepository;
        this.skillRepository = skillRepository;
    }

    private String normalize(String competence) {
        return competence == null
                ? ""
                : competence.trim().toLowerCase(Locale.ROOT);
    }

    public Set<String> getDeveloperCompetences(Long developerId) {

        Set<String> competences = new HashSet<>();

        profileRepository.findByUserId(developerId)
                .ifPresent(profile -> {
                    for (String language : profile.getLanguages()) {
                        competences.add(normalize(language));
                    }
                });

        List<DeveloperSkill> skills =
                skillRepository.findByUserIdOrderByNameAsc(developerId);

        for (DeveloperSkill skill : skills) {
            competences.add(normalize(skill.getName()));
        }

        competences.remove("");

        return competences;
    }

    public Double calculateMatching(Long developerId, Offre offre) {

        Set<String> developerCompetences =
                getDeveloperCompetences(developerId);

        Set<String> requiredCompetences = new HashSet<>();

        if (offre.getCompetences() != null) {
            for (String competence : offre.getCompetences()) {
                requiredCompetences.add(normalize(competence));
            }
        }

        requiredCompetences.remove("");

        if (requiredCompetences.isEmpty()) {
            return null;
        }

        long matchedCompetences = requiredCompetences.stream()
                .filter(developerCompetences::contains)
                .count();

        double score = matchedCompetences * 100.0
                / requiredCompetences.size();

        return Math.round(score * 100.0) / 100.0;
    }
}
