package com.devondeck.backend.service;

import com.devondeck.backend.dto.DeveloperRegisterRequest;
import com.devondeck.backend.dto.LoginRequest;
import com.devondeck.backend.dto.LoginResponse;
import com.devondeck.backend.dto.OrganizationRegisterRequest;
import com.devondeck.backend.dto.RegisterRequest;
import com.devondeck.backend.entity.DeveloperProfile;
import com.devondeck.backend.entity.DeveloperSkill;
import com.devondeck.backend.entity.OrganizationProfile;
import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.DeveloperProfileRepository;
import com.devondeck.backend.repository.DeveloperSkillRepository;
import com.devondeck.backend.repository.OrganizationProfileRepository;
import com.devondeck.backend.repository.UserRepository;
import com.devondeck.backend.security.JwtService;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.net.URI;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Service
public class AuthService {

    private final AuthenticationManager authenticationManager;
    private final UserRepository userRepository;
    private final OrganizationProfileRepository organizationProfileRepository;
    private final DeveloperProfileRepository developerProfileRepository;
    private final DeveloperSkillRepository developerSkillRepository;
    private final FileStorageService fileStorageService;
    private final JwtService jwtService;
    private final PasswordEncoder passwordEncoder;

    public AuthService(
            AuthenticationManager authenticationManager,
            UserRepository userRepository,
            OrganizationProfileRepository organizationProfileRepository,
            DeveloperProfileRepository developerProfileRepository,
            DeveloperSkillRepository developerSkillRepository,
            FileStorageService fileStorageService,
            JwtService jwtService,
            PasswordEncoder passwordEncoder) {

        this.authenticationManager = authenticationManager;
        this.userRepository = userRepository;
        this.organizationProfileRepository = organizationProfileRepository;
        this.developerProfileRepository = developerProfileRepository;
        this.developerSkillRepository = developerSkillRepository;
        this.fileStorageService = fileStorageService;
        this.jwtService = jwtService;
        this.passwordEncoder = passwordEncoder;
    }

    public void register(RegisterRequest request) {
        String email = normalizeAndCheckEmail(request.getEmail());

        User user = new User(
                request.getFirstName().trim(),
                request.getLastName().trim(),
                email,
                passwordEncoder.encode(request.getPassword()),
                request.getRole()
        );

        userRepository.save(user);
    }

    @Transactional
    public Map<String, Object> registerOrganization(OrganizationRegisterRequest request) {
        String email = normalizeAndCheckEmail(request.getEmail());
        validatePasswordsMatch(request.getPassword(), request.getConfirmPassword());
        String website = validateOptionalUrl(request.getWebsite(), "Le site web");

        String logoPath = fileStorageService.storeImage(request.getLogo(), "logos");

        String contactFullName = request.getContactFullName().trim();
        String organizationName = request.getOrganizationName().trim();
        String[] nameParts = splitFullName(contactFullName, organizationName);

        User user = userRepository.save(new User(
                nameParts[0],
                nameParts[1],
                email,
                passwordEncoder.encode(request.getPassword()),
                Role.ORGANISATION
        ));

        OrganizationProfile profile = new OrganizationProfile(user);
        profile.setContactFullName(contactFullName);
        profile.setContactRole(trimToNull(request.getContactRole()));
        profile.setOrganizationName(organizationName);
        profile.setWebsite(website);
        profile.setPhone(request.getPhone().trim());
        profile.setAddress(request.getAddress().trim());
        profile.setCountry(request.getCountry().trim());
        profile.setCity(request.getCity().trim());
        profile.setLogoPath(logoPath);
        profile.setDescription(request.getDescription().trim());
        profile.setUniqueIdentifier(request.getUniqueIdentifier().trim());
        profile.setSector(request.getSector().trim());
        profile.setCompanySize(trimToNull(request.getCompanySize()));
        profile.setAcceptTerms(request.isAcceptTerms());

        organizationProfileRepository.save(profile);

        return Map.of(
                "message", "Compte organisation créé avec succès !",
                "email", user.getEmail(),
                "role", user.getRole().name()
        );
    }

    @Transactional
    public Map<String, Object> registerDeveloper(DeveloperRegisterRequest request) {
        String email = normalizeAndCheckEmail(request.getEmail());
        validatePasswordsMatch(request.getPassword(), request.getConfirmPassword());

        String githubUrl = validateOptionalUrl(request.getGithubUrl(), "Le lien GitHub");
        String linkedinUrl = validateOptionalUrl(request.getLinkedinUrl(), "Le lien LinkedIn");
        String portfolioUrl = validateOptionalUrl(request.getPortfolioUrl(), "Le lien Portfolio");
        List<String> parsedSkills = parseSkills(request.getSkills());

        String avatarPath = fileStorageService.storeImage(request.getAvatar(), "avatars");
        String resumePath = fileStorageService.storeResume(request.getResumeFile(), "resumes");

        User user = userRepository.save(new User(
                request.getFirstName().trim(),
                request.getLastName().trim(),
                email,
                passwordEncoder.encode(request.getPassword()),
                Role.DEVELOPPEUR
        ));

        DeveloperProfile profile = new DeveloperProfile(user);
        profile.setPhone(request.getPhone().trim());
        profile.setCountry(request.getCountry().trim());
        profile.setLocation(request.getLocation().trim());
        profile.setAvatarPath(avatarPath);
        profile.setTitle(request.getHeadline().trim());
        profile.setExperienceLevel(request.getExperienceLevel().trim());
        profile.setYearsOfExperience(request.getYearsOfExperience());
        profile.setGithubUrl(githubUrl);
        profile.setLinkedinUrl(linkedinUrl);
        profile.setPortfolioUrl(portfolioUrl);
        profile.setResumePath(resumePath);
        profile.setAvailability(trimToNull(request.getAvailability()));
        profile.setBio(trimToNull(request.getBio()));
        profile.setAcceptTerms(request.isAcceptTerms());

        developerProfileRepository.save(profile);

        List<DeveloperSkill> skillEntities = new ArrayList<>();
        for (String skillName : parsedSkills) {
            skillEntities.add(new DeveloperSkill(user, skillName));
        }
        developerSkillRepository.saveAll(skillEntities);

        return Map.of(
                "message", "Compte développeur créé avec succès !",
                "email", user.getEmail(),
                "role", user.getRole().name()
        );
    }

    public LoginResponse login(LoginRequest request) {

        String email = request.getEmail()
                .trim()
                .toLowerCase(Locale.ROOT);

        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        email,
                        request.getPassword()
                )
        );

        var user = userRepository.findByEmail(email)
                .orElseThrow();

        String token = jwtService.generateToken(
                user.getEmail(),
                user.getRole().name()
        );

        return new LoginResponse(
                token,
                user.getEmail(),
                user.getRole().name()
        );
    }

    private String normalizeAndCheckEmail(String rawEmail) {
        String email = rawEmail.trim().toLowerCase(Locale.ROOT);
        if (userRepository.existsByEmail(email)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Cet email est déjà utilisé.");
        }
        return email;
    }

    private void validatePasswordsMatch(String password, String confirmPassword) {
        if (!password.equals(confirmPassword)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Les mots de passe ne correspondent pas.");
        }
    }

    private String validateOptionalUrl(String rawUrl, String label) {
        String trimmed = trimToNull(rawUrl);
        if (trimmed == null) {
            return null;
        }
        try {
            URI uri = URI.create(trimmed);
            String scheme = uri.getScheme() == null ? "" : uri.getScheme().toLowerCase(Locale.ROOT);
            if ((!scheme.equals("http") && !scheme.equals("https")) || uri.getHost() == null) {
                throw new IllegalArgumentException();
            }
            return trimmed;
        } catch (IllegalArgumentException ex) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, label + " doit être une URL valide (http:// ou https://).");
        }
    }

    private List<String> parseSkills(String rawSkills) {
        String[] parts = rawSkills.split(",");
        List<String> result = new ArrayList<>();
        Set<String> seen = new HashSet<>();

        for (String part : parts) {
            String trimmed = part.trim();
            if (trimmed.isEmpty()) {
                continue;
            }
            if (trimmed.length() > 40) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Chaque compétence ne doit pas dépasser 40 caractères.");
            }
            if (seen.add(trimmed.toLowerCase(Locale.ROOT))) {
                result.add(trimmed);
            }
        }

        if (result.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Ajoutez au moins une compétence technique.");
        }
        if (result.size() > 30) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Maximum 30 compétences autorisées.");
        }
        return result;
    }

    private String[] splitFullName(String fullName, String fallbackLastName) {
        String[] parts = fullName.split("\\s+", 2);
        String firstName = parts[0];
        String lastName = parts.length > 1 && !parts[1].isBlank() ? parts[1] : fallbackLastName;
        return new String[]{firstName, lastName};
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
