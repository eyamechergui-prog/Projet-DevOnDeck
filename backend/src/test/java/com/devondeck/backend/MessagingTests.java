package com.devondeck.backend;

import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.CandidatureRepository;
import com.devondeck.backend.repository.DeveloperProfileRepository;
import com.devondeck.backend.repository.DeveloperSkillRepository;
import com.devondeck.backend.repository.MessageRepository;
import com.devondeck.backend.repository.OffreRepository;
import com.devondeck.backend.repository.UserRepository;
import com.devondeck.backend.security.JwtService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@ActiveProfiles("test")
class MessagingTests {

    @Autowired private WebApplicationContext context;
    @Autowired private UserRepository userRepository;
    @Autowired private DeveloperProfileRepository developerProfileRepository;
    @Autowired private DeveloperSkillRepository developerSkillRepository;
    @Autowired private CandidatureRepository candidatureRepository;
    @Autowired private OffreRepository offreRepository;
    @Autowired private MessageRepository messageRepository;
    @Autowired private PasswordEncoder passwordEncoder;
    @Autowired private JwtService jwtService;

    private MockMvc mockMvc;
    private User dev1;
    private User dev2;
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

        User org = save("Amira", "Recruteur", "org@devondeck.tn", Role.ORGANISATION);
        User otherOrg = save("Sana", "Autre", "org2@devondeck.tn", Role.ORGANISATION);
        dev1 = save("Oussema", "Rouahi", "oussema@dev.tn", Role.DEVELOPPEUR);
        dev2 = save("Sami", "Ben Ali", "sami@dev.tn", Role.DEVELOPPEUR);

        orgToken = jwtService.generateToken(org.getEmail(), Role.ORGANISATION.name());
        otherOrgToken = jwtService.generateToken(otherOrg.getEmail(), Role.ORGANISATION.name());
        dev1Token = jwtService.generateToken(dev1.getEmail(), Role.DEVELOPPEUR.name());
        dev2Token = jwtService.generateToken(dev2.getEmail(), Role.DEVELOPPEUR.name());
    }

    // les autres tests font userRepository.deleteAll() : on ne laisse pas de messages
    @AfterEach
    void tearDown() {
        clean();
    }

    private void clean() {
        messageRepository.deleteAll();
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

    private String body(Long recipientId, String content) {
        return "{\"recipientId\":" + recipientId + ",\"content\":\"" + content + "\"}";
    }

    @Test
    void organisationSendsMessage_developerReadsIt() throws Exception {
        mockMvc.perform(post("/api/organisation/messages")
                        .header("Authorization", "Bearer " + orgToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body(dev1.getId(), "Bonjour, votre profil nous intéresse.")))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.recipientId").value(dev1.getId()))
                .andExpect(jsonPath("$.read").value(false));

        assertThat(messageRepository.count()).isEqualTo(1);

        mockMvc.perform(get("/api/developpeur/messages")
                        .header("Authorization", "Bearer " + dev1Token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].content").value("Bonjour, votre profil nous intéresse."))
                .andExpect(jsonPath("$[0].senderName").value("Amira Recruteur"));

        mockMvc.perform(get("/api/developpeur/messages/unread-count")
                        .header("Authorization", "Bearer " + dev1Token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.count").value(1));
    }

    @Test
    void developerCannotSeeAnotherDevelopersMessages() throws Exception {
        mockMvc.perform(post("/api/organisation/messages")
                        .header("Authorization", "Bearer " + orgToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body(dev1.getId(), "Pour dev1 uniquement")))
                .andExpect(status().isCreated());

        mockMvc.perform(get("/api/developpeur/messages")
                        .header("Authorization", "Bearer " + dev2Token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));

        Long messageId = messageRepository.findAll().get(0).getId();
        mockMvc.perform(put("/api/developpeur/messages/" + messageId + "/read")
                        .header("Authorization", "Bearer " + dev2Token))
                .andExpect(status().isNotFound());
    }

    @Test
    void markAsRead_updatesUnreadCount() throws Exception {
        mockMvc.perform(post("/api/organisation/messages")
                .header("Authorization", "Bearer " + orgToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(body(dev1.getId(), "Salut"))).andExpect(status().isCreated());

        Long messageId = messageRepository.findAll().get(0).getId();

        mockMvc.perform(put("/api/developpeur/messages/" + messageId + "/read")
                        .header("Authorization", "Bearer " + dev1Token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.read").value(true));

        mockMvc.perform(get("/api/developpeur/messages/unread-count")
                        .header("Authorization", "Bearer " + dev1Token))
                .andExpect(jsonPath("$.count").value(0));
    }

    @Test
    void sentMessagesAreVisibleOnlyToTheirSender() throws Exception {
        mockMvc.perform(post("/api/organisation/messages")
                .header("Authorization", "Bearer " + orgToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(body(dev1.getId(), "Message A"))).andExpect(status().isCreated());

        mockMvc.perform(get("/api/organisation/messages")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].recipientName").value("Oussema Rouahi"));

        mockMvc.perform(get("/api/organisation/messages")
                        .header("Authorization", "Bearer " + otherOrgToken))
                .andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void invalidRequests_areRejected() throws Exception {
        mockMvc.perform(post("/api/organisation/messages")
                        .header("Authorization", "Bearer " + orgToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body(dev1.getId(), "   ")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Le message ne peut pas être vide"));

        mockMvc.perform(post("/api/organisation/messages")
                        .header("Authorization", "Bearer " + orgToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body(dev1.getId(), "a".repeat(2001))))
                .andExpect(status().isBadRequest());

        mockMvc.perform(post("/api/organisation/messages")
                        .header("Authorization", "Bearer " + orgToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body(999999L, "Bonjour")))
                .andExpect(status().isNotFound());

        // on ne peut pas écrire à une organisation
        User org2 = userRepository.findByEmail("org2@devondeck.tn").orElseThrow();
        mockMvc.perform(post("/api/organisation/messages")
                        .header("Authorization", "Bearer " + orgToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body(org2.getId(), "Bonjour")))
                .andExpect(status().isNotFound());

        assertThat(messageRepository.count()).isZero();
    }

    @Test
    void roleAndAuthenticationAreEnforced() throws Exception {
        mockMvc.perform(post("/api/organisation/messages")
                        .header("Authorization", "Bearer " + dev1Token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body(dev2.getId(), "Bonjour")))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/developpeur/messages")
                        .header("Authorization", "Bearer " + orgToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/developpeur/messages"))
                .andExpect(status().isUnauthorized());
    }
}
