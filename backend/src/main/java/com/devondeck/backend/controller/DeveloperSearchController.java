package com.devondeck.backend.controller;

import com.devondeck.backend.dto.DeveloperSearchResultResponse;
import com.devondeck.backend.service.DeveloperSearchService;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/organisation/recherche")
public class DeveloperSearchController {

    private final DeveloperSearchService developerSearchService;

    public DeveloperSearchController(DeveloperSearchService developerSearchService) {
        this.developerSearchService = developerSearchService;
    }

    @GetMapping("/developpeurs")
    public List<DeveloperSearchResultResponse> searchDevelopers(
            @RequestParam(value = "skills", required = false) String skills,
            @RequestParam(value = "q", required = false) String query,
            @RequestParam(value = "experienceLevel", required = false) String experienceLevel,
            @RequestParam(value = "availability", required = false) String availability,
            @RequestParam(value = "matchMode", defaultValue = "ALL") String matchMode,
            Authentication authentication) {
        return developerSearchService.searchDevelopers(
                skills, query, experienceLevel, availability, matchMode, authentication.getName());
    }

    @GetMapping("/competences")
    public List<String> getAvailableSkillSuggestions(Authentication authentication) {
        return developerSearchService.getAvailableSkillSuggestions(authentication.getName());
    }
}
