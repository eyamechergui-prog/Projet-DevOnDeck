package com.devondeck.backend;

import com.devondeck.backend.entity.DeveloperProfile;
import com.devondeck.backend.entity.DeveloperSkill;
import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.CandidatureRepository;
import com.devondeck.backend.repository.DeveloperProfileRepository;
import com.devondeck.backend.repository.DeveloperSkillRepository;
import com.devondeck.backend.repository.OffreRepository;
import com.devondeck.backend.repository.UserRepository;
import com.devondeck.backend.security.JwtService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;

import java.util.List;

import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@ActiveProfiles("test")
class DeveloperSearchTests {

    @Autowired
    private WebApplicationContext context;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private DeveloperProfileRepository developerProfileRepository;

    @Autowired
    private DeveloperSkillRepository developerSkillRepository;

    @Autowired
    private CandidatureRepository candidatureRepository;

    @Autowired
    private OffreRepository offreRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private JwtService jwtService;

    private MockMvc mockMvc;
    private String orgToken;
    private String devToken;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders
                .webAppContextSetup(context)
                .apply(springSecurity())
                .build();

        candidatureRepository.deleteAll();
        developerSkillRepository.deleteAll();
        developerProfileRepository.deleteAll();
        offreRepository.deleteAll();
        userRepository.deleteAll();

        User org = userRepository.save(new User(
                "Amira", "Recruteur", "org@devondeck.tn",
                passwordEncoder.encode("Password123!"), Role.ORGANISATION));

        User devFull = userRepository.save(new User(
                "Yasmine", "Khelifi", "yasmine@dev.tn",
                passwordEncoder.encode("Password123!"), Role.DEVELOPPEUR));
        DeveloperProfile p1 = new DeveloperProfile(devFull);
        p1.setTitle("Développeuse Full-Stack");
        p1.setExperienceLevel("Confirmé (2 - 5 ans)");
        p1.setAvailability("Immédiate");
        p1.setLocation("Tunis");
        p1.setLanguages(List.of("Java"));
        developerProfileRepository.save(p1);
        developerSkillRepository.saveAll(List.of(
                new DeveloperSkill(devFull, "React"),
                new DeveloperSkill(devFull, "Spring Boot")
        ));

        User devJs = userRepository.save(new User(
                "Karim", "Mansour", "karim@dev.tn",
                passwordEncoder.encode("Password123!"), Role.DEVELOPPEUR));
        DeveloperProfile p2 = new DeveloperProfile(devJs);
        p2.setTitle("Développeur Frontend");
        p2.setExperienceLevel("Junior (0 - 2 ans)");
        p2.setAvailability("Sous 1 mois");
        p2.setLanguages(List.of("JavaScript"));
        developerProfileRepository.save(p2);
        developerSkillRepository.save(new DeveloperSkill(devJs, "React"));

        orgToken = jwtService.generateToken(org.getEmail(), Role.ORGANISATION.name());
        devToken = jwtService.generateToken(devFull.getEmail(), Role.DEVELOPPEUR.name());
    }

    @Test
    void searchDevelopers_filterByAllSkills_matchesExactCompetencesOnly() throws Exception {
        mockMvc.perform(get("/api/organisation/recherche/developpeurs")
                        .param("skills", "java, react")
                        .param("matchMode", "ALL")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].firstName").value("Yasmine"))
                .andExpect(jsonPath("$[0].matchedCompetences.length()").value(2));
    }

    @Test
    void searchDevelopers_filterByAnySkills_returnsAllMatchingSortedByMatchCount() throws Exception {
        mockMvc.perform(get("/api/organisation/recherche/developpeurs")
                        .param("skills", "Java, React")
                        .param("matchMode", "ANY")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].firstName").value("Yasmine"))
                .andExpect(jsonPath("$[0].matchedCompetences.length()").value(2))
                .andExpect(jsonPath("$[1].firstName").value("Karim"))
                .andExpect(jsonPath("$[1].matchedCompetences.length()").value(1));
    }

    @Test
    void searchDevelopers_combinesKeywordAndExperienceLevelFilters() throws Exception {
        mockMvc.perform(get("/api/organisation/recherche/developpeurs")
                        .param("q", "Frontend")
                        .param("experienceLevel", "Junior (0 - 2 ans)")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].firstName").value("Karim"));
    }

    @Test
    void getSkillSuggestions_returnsSortedDistinctCompetences() throws Exception {
        mockMvc.perform(get("/api/organisation/recherche/competences")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(4));
    }

    @Test
    void searchDevelopers_withDeveloperToken_returnsForbidden() throws Exception {
        mockMvc.perform(get("/api/organisation/recherche/developpeurs")
                        .header("Authorization", "Bearer " + devToken))
                .andExpect(status().isForbidden());
    }
}
