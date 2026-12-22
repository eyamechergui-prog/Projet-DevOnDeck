package com.devondeck.backend;

import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.OrganizationProfileRepository;
import com.devondeck.backend.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@ActiveProfiles("test")
class OrganizationProfileTests {

    private static final Path TEMP_UPLOAD_DIR;

    static {
        try {
            TEMP_UPLOAD_DIR = Files.createTempDirectory("devondeck-org-profile-test");
        } catch (IOException e) {
            throw new RuntimeException(e);
        }
    }

    @DynamicPropertySource
    static void overrideUploadDir(DynamicPropertyRegistry registry) {
        registry.add("app.upload.dir", () -> TEMP_UPLOAD_DIR.toAbsolutePath().toString());
    }

    @Autowired
    private WebApplicationContext context;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private OrganizationProfileRepository organizationProfileRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders
                .webAppContextSetup(context)
                .apply(springSecurity())
                .build();

        organizationProfileRepository.deleteAll();
        userRepository.deleteAll();
    }

    @Test
    void organizationProfile_loadsRegistrationDataAndCanBeUpdated() throws Exception {
        registerOrganization();
        String token = login("rh@devondeck.tn", "Password123!");

        mockMvc.perform(get("/api/organisation/me/profile")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value("rh@devondeck.tn"))
                .andExpect(jsonPath("$.contactFullName").value("Amira Ben Salah"))
                .andExpect(jsonPath("$.organizationName").value("DevOnDeck Tech"))
                .andExpect(jsonPath("$.phone").value("+216 71 123 456"))
                .andExpect(jsonPath("$.city").value("Tunis"))
                .andExpect(jsonPath("$.sector").value("Developpement logiciel / IT"));

        MockMultipartFile logo = new MockMultipartFile(
                "logo",
                "new-logo.png",
                "image/png",
                "new-fake-png-content".getBytes()
        );

        mockMvc.perform(multipart(HttpMethod.PUT, "/api/organisation/me/profile")
                        .file(logo)
                        .header("Authorization", "Bearer " + token)
                        .param("contactFullName", "Amira Ben Salah")
                        .param("contactRole", "Directrice RH")
                        .param("organizationName", "DevOnDeck Tech Plus")
                        .param("website", "https://devondeck.tn")
                        .param("phone", "+216 71 999 888")
                        .param("address", "Rue du Lac 2")
                        .param("country", "Tunisie")
                        .param("city", "Sousse")
                        .param("description", "Nouvelle description de l'organisation.")
                        .param("uniqueIdentifier", "1234567/A/M/000")
                        .param("sector", "Developpement logiciel / IT")
                        .param("companySize", "51 - 200 employes"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.organizationName").value("DevOnDeck Tech Plus"))
                .andExpect(jsonPath("$.city").value("Sousse"))
                .andExpect(jsonPath("$.phone").value("+216 71 999 888"))
                .andExpect(jsonPath("$.logoUrl").value(org.hamcrest.Matchers.startsWith("/uploads/logos/")));

        User user = userRepository.findByEmail("rh@devondeck.tn").orElseThrow();
        var profile = organizationProfileRepository.findByUserId(user.getId()).orElseThrow();
        assertThat(profile.getOrganizationName()).isEqualTo("DevOnDeck Tech Plus");
        assertThat(profile.getCity()).isEqualTo("Sousse");
        assertThat(profile.getLogoPath()).startsWith("logos/");
        assertThat(Files.exists(TEMP_UPLOAD_DIR.resolve(profile.getLogoPath()))).isTrue();

        mockMvc.perform(get("/api/organisation/me/profile")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.organizationName").value("DevOnDeck Tech Plus"))
                .andExpect(jsonPath("$.city").value("Sousse"));
    }

    @Test
    void organizationProfile_rejectsInvalidUpdateAndAllowsPasswordChange() throws Exception {
        registerOrganization();
        String token = login("rh@devondeck.tn", "Password123!");

        mockMvc.perform(multipart(HttpMethod.PUT, "/api/organisation/me/profile")
                        .header("Authorization", "Bearer " + token)
                        .param("contactFullName", "Amira Ben Salah")
                        .param("organizationName", "")
                        .param("phone", "+216 71 123 456")
                        .param("address", "Les Berges du Lac 2")
                        .param("country", "Tunisie")
                        .param("city", "Tunis")
                        .param("description", "Description")
                        .param("uniqueIdentifier", "1234567/A/M/000")
                        .param("sector", "Developpement logiciel / IT"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Le nom de l'organisation est obligatoire."));

        mockMvc.perform(put("/api/organisation/me/profile/password")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "currentPassword": "WrongPassword",
                                  "newPassword": "NewPassword123!",
                                  "confirmPassword": "NewPassword123!"
                                }
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Le mot de passe actuel est incorrect."));

        mockMvc.perform(put("/api/organisation/me/profile/password")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "currentPassword": "Password123!",
                                  "newPassword": "NewPassword123!",
                                  "confirmPassword": "NewPassword123!"
                                }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").value("Mot de passe mis à jour avec succès."));

        User user = userRepository.findByEmail("rh@devondeck.tn").orElseThrow();
        assertThat(passwordEncoder.matches("NewPassword123!", user.getPassword())).isTrue();
        assertThat(login("rh@devondeck.tn", "NewPassword123!")).isNotBlank();
    }

    private void registerOrganization() throws Exception {
        mockMvc.perform(multipart("/api/auth/register/organization")
                        .param("email", "rh@devondeck.tn")
                        .param("contactFullName", "Amira Ben Salah")
                        .param("contactRole", "HR Manager")
                        .param("password", "Password123!")
                        .param("confirmPassword", "Password123!")
                        .param("organizationName", "DevOnDeck Tech")
                        .param("website", "https://devondeck.tn")
                        .param("phone", "+216 71 123 456")
                        .param("address", "Les Berges du Lac 2")
                        .param("country", "Tunisie")
                        .param("city", "Tunis")
                        .param("description", "Entreprise technologique.")
                        .param("uniqueIdentifier", "1234567/A/M/000")
                        .param("sector", "Developpement logiciel / IT")
                        .param("companySize", "11 - 50 employes")
                        .param("acceptTerms", "true"))
                .andExpect(status().isCreated());
    }

    private String login(String email, String password) throws Exception {
        String body = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"" + email + "\",\"password\":\"" + password + "\"}"))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
        return body.replaceAll(".*\"token\"\\s*:\\s*\"([^\"]+)\".*", "$1");
    }
}
