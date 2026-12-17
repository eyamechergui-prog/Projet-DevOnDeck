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
class DeveloperDirectoryTests {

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

        User dev1 = userRepository.save(new User(
                "Oussema", "Rouahi", "oussema@dev.tn",
                passwordEncoder.encode("Password123!"), Role.DEVELOPPEUR));
        DeveloperProfile p1 = new DeveloperProfile(dev1);
        p1.setTitle("Développeur Full-Stack");
        p1.setLocation("Tunis");
        p1.setCountry("Tunisie");
        p1.setAvailability("Immédiate");
        p1.setExperienceLevel("Confirmé (2 - 5 ans)");
        p1.setYearsOfExperience(3);
        p1.setLanguages(List.of("Java", "TypeScript"));
        developerProfileRepository.save(p1);
        developerSkillRepository.saveAll(List.of(
                new DeveloperSkill(dev1, "React"),
                new DeveloperSkill(dev1, "Spring Boot")
        ));

        User dev2 = userRepository.save(new User(
                "Sami", "Ben Ali", "sami@dev.tn",
                passwordEncoder.encode("Password123!"), Role.DEVELOPPEUR));
        DeveloperProfile p2 = new DeveloperProfile(dev2);
        p2.setTitle("Développeur Frontend");
        p2.setAvailability("Sous 1 mois");
        developerProfileRepository.save(p2);

        User unavailableDev = userRepository.save(new User(
                "Ines", "Zidi", "ines@dev.tn",
                passwordEncoder.encode("Password123!"), Role.DEVELOPPEUR));
        DeveloperProfile p3 = new DeveloperProfile(unavailableDev);
        p3.setAvailability("Indisponible");
        developerProfileRepository.save(p3);

        orgToken = jwtService.generateToken(org.getEmail(), Role.ORGANISATION.name());
        devToken = jwtService.generateToken(dev1.getEmail(), Role.DEVELOPPEUR.name());
    }

    @Test
    void getAvailableDevelopers_returnsAvailableDevelopersSortedByAvailability() throws Exception {
        mockMvc.perform(get("/api/organisation/developpeurs")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].firstName").value("Oussema"))
                .andExpect(jsonPath("$[0].title").value("Développeur Full-Stack"))
                .andExpect(jsonPath("$[0].availability").value("Immédiate"))
                .andExpect(jsonPath("$[0].allCompetences.length()").value(4))
                .andExpect(jsonPath("$[1].firstName").value("Sami"));
    }

    @Test
    void getAvailableDevelopers_withDeveloperToken_returnsForbidden() throws Exception {
        mockMvc.perform(get("/api/organisation/developpeurs")
                        .header("Authorization", "Bearer " + devToken))
                .andExpect(status().isForbidden());
    }

    @Test
    void getAvailableDevelopers_withoutToken_returnsUnauthorized() throws Exception {
        mockMvc.perform(get("/api/organisation/developpeurs"))
                .andExpect(status().isUnauthorized());
    }
}
