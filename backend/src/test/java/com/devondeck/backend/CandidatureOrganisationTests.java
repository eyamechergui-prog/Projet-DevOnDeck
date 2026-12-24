package com.devondeck.backend;

import com.devondeck.backend.entity.Candidature;
import com.devondeck.backend.entity.DeveloperProfile;
import com.devondeck.backend.entity.DeveloperSkill;
import com.devondeck.backend.entity.Offre;
import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.CandidatureRepository;
import com.devondeck.backend.repository.DeveloperProfileRepository;
import com.devondeck.backend.repository.DeveloperSkillRepository;
import com.devondeck.backend.repository.OffreRepository;
import com.devondeck.backend.repository.UserRepository;
import com.devondeck.backend.security.JwtService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;

import java.time.LocalDate;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@ActiveProfiles("test")
class CandidatureOrganisationTests {

    @Autowired private WebApplicationContext context;
    @Autowired private UserRepository userRepository;
    @Autowired private OffreRepository offreRepository;
    @Autowired private CandidatureRepository candidatureRepository;
    @Autowired private DeveloperProfileRepository developerProfileRepository;
    @Autowired private DeveloperSkillRepository developerSkillRepository;
    @Autowired private PasswordEncoder passwordEncoder;
    @Autowired private JwtService jwtService;

    private MockMvc mockMvc;
    private User org;
    private User otherOrg;
    private User dev1;
    private User dev2;
    private Offre offreOrg;
    private Offre offreOtherOrg;
    private String orgToken;
    private String otherOrgToken;
    private String dev1Token;
    private String dev2Token;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders
                .webAppContextSetup(context)
                .apply(springSecurity())
                .build();

        clean();

        org = save("Amira", "Recruteur", "org@devondeck.tn", Role.ORGANISATION);
        otherOrg = save("Sana", "Autre", "org2@devondeck.tn", Role.ORGANISATION);
        dev1 = save("Oussema", "Rouahi", "oussema@dev.tn", Role.DEVELOPPEUR);
        dev2 = save("Sami", "Ben Ali", "sami@dev.tn", Role.DEVELOPPEUR);

        DeveloperProfile p1 = new DeveloperProfile(dev1);
        p1.setTitle("Développeur Full-Stack");
        p1.setAvailability("Immédiate");
        p1.setLocation("Tunis");
        p1.setCountry("Tunisie");
        p1.setExperienceLevel("Confirmé (2 - 5 ans)");
        p1.setYearsOfExperience(3);
        p1.setBio("Passionné par les applications web.");
        p1.setLanguages(List.of("Java", "TypeScript"));
        developerProfileRepository.save(p1);
        developerSkillRepository.saveAll(List.of(
                new DeveloperSkill(dev1, "React"),
                new DeveloperSkill(dev1, "Spring Boot")
        ));

        DeveloperProfile p2 = new DeveloperProfile(dev2);
        p2.setTitle("Développeur Frontend");
        p2.setAvailability("Sous 1 mois");
        developerProfileRepository.save(p2);

        offreOrg = new Offre();
        offreOrg.setTitre("Développeur Full-Stack");
        offreOrg.setDescription("Rejoignez notre équipe produit.");
        offreOrg.setCompetences(List.of("Java", "React"));
        offreOrg.setDatePublication(LocalDate.now());
        offreOrg.setOrganisation(org);
        offreRepository.save(offreOrg);

        offreOtherOrg = new Offre();
        offreOtherOrg.setTitre("Alternance Frontend");
        offreOtherOrg.setDescription("Une autre offre.");
        offreOtherOrg.setCompetences(List.of("React"));
        offreOtherOrg.setDatePublication(LocalDate.now());
        offreOtherOrg.setOrganisation(otherOrg);
        offreRepository.save(offreOtherOrg);

        orgToken = jwtService.generateToken(org.getEmail(), Role.ORGANISATION.name());
        otherOrgToken = jwtService.generateToken(otherOrg.getEmail(), Role.ORGANISATION.name());
        dev1Token = jwtService.generateToken(dev1.getEmail(), Role.DEVELOPPEUR.name());
        dev2Token = jwtService.generateToken(dev2.getEmail(), Role.DEVELOPPEUR.name());
    }

    @AfterEach
    void tearDown() {
        clean();
    }

    private void clean() {
        candidatureRepository.deleteAll();
        developerSkillRepository.deleteAll();
        developerProfileRepository.deleteAll();
        offreRepository.deleteAll();
        userRepository.deleteAll();
    }

    private User save(String first, String last, String email, Role role) {
        return userRepository.save(new User(first, last, email,
                passwordEncoder.encode("Password123!"), role));
    }

    @Test
    void developerApplies_organisationSeesCandidature() throws Exception {
        mockMvc.perform(post("/api/developpeur/offres/" + offreOrg.getId() + "/candidatures")
                        .header("Authorization", "Bearer " + dev1Token))
                .andExpect(status().isCreated());

        assertThat(candidatureRepository.count()).isEqualTo(1);

        mockMvc.perform(get("/api/organisation/candidatures")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].id").isNumber())
                .andExpect(jsonPath("$[0].offreId").value(offreOrg.getId()))
                .andExpect(jsonPath("$[0].offreTitre").value("Développeur Full-Stack"))
                .andExpect(jsonPath("$[0].developerId").value(dev1.getId()))
                .andExpect(jsonPath("$[0].firstName").value("Oussema"))
                .andExpect(jsonPath("$[0].lastName").value("Rouahi"))
                .andExpect(jsonPath("$[0].email").value("oussema@dev.tn"))
                .andExpect(jsonPath("$[0].title").value("Développeur Full-Stack"))
                .andExpect(jsonPath("$[0].availability").value("Immédiate"))
                .andExpect(jsonPath("$[0].competences.length()").value(4))
                .andExpect(jsonPath("$[0].statut").value("EN_ATTENTE"))
                .andExpect(jsonPath("$[0].datePostulation").isNotEmpty());

        mockMvc.perform(get("/api/organisation/offres/" + offreOrg.getId() + "/candidatures")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].developerId").value(dev1.getId()));
    }

    @Test
    void organisationOnlySeesCandidaturesForItsOwnOffers() throws Exception {
        mockMvc.perform(post("/api/developpeur/offres/" + offreOrg.getId() + "/candidatures")
                        .header("Authorization", "Bearer " + dev1Token))
                .andExpect(status().isCreated());

        mockMvc.perform(post("/api/developpeur/offres/" + offreOtherOrg.getId() + "/candidatures")
                        .header("Authorization", "Bearer " + dev2Token))
                .andExpect(status().isCreated());

        mockMvc.perform(get("/api/organisation/candidatures")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].developerId").value(dev1.getId()));

        mockMvc.perform(get("/api/organisation/candidatures")
                        .header("Authorization", "Bearer " + otherOrgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].developerId").value(dev2.getId()));

        // Une offre d'une autre organisation reste introuvable (404).
        mockMvc.perform(get("/api/organisation/offres/" + offreOtherOrg.getId() + "/candidatures")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isNotFound());

        mockMvc.perform(get("/api/organisation/candidatures")
                        .header("Authorization", "Bearer " + dev1Token))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/organisation/candidatures"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void candidaturesAreSortedMostRecentFirst() throws Exception {
        candidatureRepository.save(new Candidature(dev1, offreOrg));
        candidatureRepository.save(new Candidature(dev2, offreOrg));

        mockMvc.perform(get("/api/organisation/candidatures")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].developerId").value(dev2.getId()))
                .andExpect(jsonPath("$[1].developerId").value(dev1.getId()));
    }
}
