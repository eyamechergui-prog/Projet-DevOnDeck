package com.devondeck.backend;

import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.DeveloperProfileRepository;
import com.devondeck.backend.repository.DeveloperSkillRepository;
import com.devondeck.backend.repository.OrganizationProfileRepository;
import com.devondeck.backend.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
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
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@ActiveProfiles("test")
class AuthRegistrationTests {

    private static final Path TEMP_UPLOAD_DIR;

    static {
        try {
            TEMP_UPLOAD_DIR = Files.createTempDirectory("devondeck-upload-test");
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
    private DeveloperProfileRepository developerProfileRepository;

    @Autowired
    private DeveloperSkillRepository developerSkillRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders
                .webAppContextSetup(context)
                .apply(springSecurity())
                .build();

        developerSkillRepository.deleteAll();
        developerProfileRepository.deleteAll();
        organizationProfileRepository.deleteAll();
        userRepository.deleteAll();
    }

    @Test
    void registerOrganization_withValidMultipartData_persistsUserProfileAndLogo() throws Exception {
        MockMultipartFile logo = new MockMultipartFile(
                "logo",
                "logo.png",
                "image/png",
                "fake-png-content".getBytes()
        );

        mockMvc.perform(multipart("/api/auth/register/organization")
                        .file(logo)
                        .param("email", "hr@devondeck.tn")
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
                        .param("description", "Entreprise technologique spécialisée en recrutement.")
                        .param("uniqueIdentifier", "1234567/A/M/000")
                        .param("sector", "Développement logiciel / IT")
                        .param("companySize", "11 - 50 employés")
                        .param("acceptTerms", "true"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.role").value("ORGANISATION"))
                .andExpect(jsonPath("$.email").value("hr@devondeck.tn"));

        User savedUser = userRepository.findByEmail("hr@devondeck.tn").orElseThrow();
        assertThat(savedUser.getRole()).isEqualTo(Role.ORGANISATION);
        assertThat(passwordEncoder.matches("Password123!", savedUser.getPassword())).isTrue();

        var orgProfile = organizationProfileRepository.findByUserId(savedUser.getId()).orElseThrow();
        assertThat(orgProfile.getOrganizationName()).isEqualTo("DevOnDeck Tech");
        assertThat(orgProfile.getUniqueIdentifier()).isEqualTo("1234567/A/M/000");
        assertThat(orgProfile.getLogoPath()).startsWith("logos/");
        assertThat(Files.exists(TEMP_UPLOAD_DIR.resolve(orgProfile.getLogoPath()))).isTrue();

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"hr@devondeck.tn\",\"password\":\"Password123!\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andExpect(jsonPath("$.role").value("ORGANISATION"));
    }

    @Test
    void registerDeveloper_withValidMultipartData_persistsUserProfileSkillsAndFiles() throws Exception {
        MockMultipartFile avatar = new MockMultipartFile(
                "avatar",
                "avatar.jpg",
                "image/jpeg",
                "fake-jpg-content".getBytes()
        );
        MockMultipartFile resume = new MockMultipartFile(
                "resumeFile",
                "cv.pdf",
                "application/pdf",
                "%PDF-1.4 fake pdf".getBytes()
        );

        mockMvc.perform(multipart("/api/auth/register/developer")
                        .file(avatar)
                        .file(resume)
                        .param("email", "oussema@dev.tn")
                        .param("firstName", "Oussema")
                        .param("lastName", "Rouahi")
                        .param("password", "SecretPass123!")
                        .param("confirmPassword", "SecretPass123!")
                        .param("phone", "+216 22 000 111")
                        .param("country", "Tunisie")
                        .param("location", "Tunis")
                        .param("headline", "Full-Stack Developer")
                        .param("experienceLevel", "Confirmé (2 - 5 ans)")
                        .param("yearsOfExperience", "3")
                        .param("skills", "React, Java, Spring Boot, java")
                        .param("githubUrl", "https://github.com/oussema")
                        .param("linkedinUrl", "https://linkedin.com/in/oussema")
                        .param("portfolioUrl", "https://oussema.dev")
                        .param("availability", "Immédiate")
                        .param("bio", "Développeur passionné.")
                        .param("acceptTerms", "true"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.role").value("DEVELOPPEUR"))
                .andExpect(jsonPath("$.email").value("oussema@dev.tn"));

        User savedUser = userRepository.findByEmail("oussema@dev.tn").orElseThrow();
        assertThat(savedUser.getRole()).isEqualTo(Role.DEVELOPPEUR);
        assertThat(passwordEncoder.matches("SecretPass123!", savedUser.getPassword())).isTrue();

        var devProfile = developerProfileRepository.findByUserId(savedUser.getId()).orElseThrow();
        assertThat(devProfile.getTitle()).isEqualTo("Full-Stack Developer");
        assertThat(devProfile.getYearsOfExperience()).isEqualTo(3);
        assertThat(devProfile.getAvatarPath()).startsWith("avatars/");
        assertThat(devProfile.getResumePath()).startsWith("resumes/");
        assertThat(Files.exists(TEMP_UPLOAD_DIR.resolve(devProfile.getAvatarPath()))).isTrue();
        assertThat(Files.exists(TEMP_UPLOAD_DIR.resolve(devProfile.getResumePath()))).isTrue();

        var savedSkills = developerSkillRepository.findByUserIdOrderByNameAsc(savedUser.getId());
        assertThat(savedSkills).extracting("name").containsExactlyInAnyOrder("Java", "React", "Spring Boot");

        String loginBody = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"oussema@dev.tn\",\"password\":\"SecretPass123!\"}"))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
        String token = loginBody.replaceAll(".*\"token\"\\s*:\\s*\"([^\"]+)\".*", "$1");

        mockMvc.perform(get("/api/developpeur/me/profile")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.firstName").value("Oussema"))
                .andExpect(jsonPath("$.lastName").value("Rouahi"))
                .andExpect(jsonPath("$.title").value("Full-Stack Developer"))
                .andExpect(jsonPath("$.location").value("Tunis"));
    }

    @Test
    void registerDeveloper_rejectsInvalidFileExtensionAndTermsNotAccepted() throws Exception {
        MockMultipartFile badResume = new MockMultipartFile(
                "resumeFile",
                "virus.exe",
                "application/octet-stream",
                "bad".getBytes()
        );

        mockMvc.perform(multipart("/api/auth/register/developer")
                        .file(badResume)
                        .param("email", "bad@dev.tn")
                        .param("firstName", "Test")
                        .param("lastName", "User")
                        .param("password", "SecretPass123!")
                        .param("confirmPassword", "SecretPass123!")
                        .param("phone", "12345678")
                        .param("country", "Tunisie")
                        .param("location", "Tunis")
                        .param("headline", "Dev")
                        .param("experienceLevel", "Junior (0 - 2 ans)")
                        .param("skills", "Java")
                        .param("acceptTerms", "false"))
                .andExpect(status().isBadRequest());
    }
}
