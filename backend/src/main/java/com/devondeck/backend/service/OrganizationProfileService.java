package com.devondeck.backend.service;

import com.devondeck.backend.dto.OrganizationProfileResponse;
import com.devondeck.backend.dto.OrganizationProfileUpdateRequest;
import com.devondeck.backend.dto.PasswordChangeRequest;
import com.devondeck.backend.entity.OrganizationProfile;
import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.OrganizationProfileRepository;
import com.devondeck.backend.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.net.URI;
import java.util.Locale;

@Service
public class OrganizationProfileService {

    private final OrganizationProfileRepository organizationProfileRepository;
    private final UserRepository userRepository;
    private final FileStorageService fileStorageService;
    private final PasswordEncoder passwordEncoder;

    public OrganizationProfileService(
            OrganizationProfileRepository organizationProfileRepository,
            UserRepository userRepository,
            FileStorageService fileStorageService,
            PasswordEncoder passwordEncoder) {
        this.organizationProfileRepository = organizationProfileRepository;
        this.userRepository = userRepository;
        this.fileStorageService = fileStorageService;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional(readOnly = true)
    public OrganizationProfileResponse getProfile(Jwt jwt) {
        User user = getAuthenticatedOrganization(jwt);

        return organizationProfileRepository.findByUserId(user.getId())
                .map(this::toResponse)
                .orElseGet(() -> toResponse(user, null));
    }

    @Transactional
    public OrganizationProfileResponse updateProfile(
            Jwt jwt,
            OrganizationProfileUpdateRequest request) {

        if (request == null) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Les données du profil sont obligatoires."
            );
        }

        User user = getAuthenticatedOrganization(jwt);
        OrganizationProfile profile = organizationProfileRepository
                .findByUserId(user.getId())
                .orElseGet(() -> new OrganizationProfile(user));

        String contactFullName = validateRequired(
                "Le nom et prénom du responsable",
                request.getContactFullName(),
                120
        );
        String organizationName = validateRequired(
                "Le nom de l'organisation",
                request.getOrganizationName(),
                150
        );

        profile.setContactFullName(contactFullName);
        profile.setContactRole(validateOptional(
                "La fonction du contact",
                request.getContactRole(),
                100
        ));
        profile.setOrganizationName(organizationName);
        profile.setWebsite(validateOptionalUrl(request.getWebsite()));
        profile.setPhone(validateRequired(
                "Le numéro de téléphone",
                request.getPhone(),
                30
        ));
        profile.setAddress(validateRequired(
                "L'adresse",
                request.getAddress(),
                255
        ));
        profile.setCountry(validateRequired(
                "Le pays",
                request.getCountry(),
                80
        ));
        profile.setCity(validateRequired(
                "La ville / le gouvernorat",
                request.getCity(),
                100
        ));
        profile.setDescription(validateRequired(
                "La description de l'organisation",
                request.getDescription(),
                3000
        ));
        profile.setUniqueIdentifier(validateRequired(
                "L'identifiant unique (RC / RNE / MF)",
                request.getUniqueIdentifier(),
                80
        ));
        profile.setSector(validateRequired(
                "Le secteur d'activité",
                request.getSector(),
                100
        ));
        profile.setCompanySize(validateOptional(
                "La taille de l'organisation",
                request.getCompanySize(),
                60
        ));

        MultipartFile logo = request.getLogo();
        if (logo != null && !logo.isEmpty()) {
            profile.setLogoPath(fileStorageService.storeImage(logo, "logos"));
        }

        if (profile.getLogoPath() == null) {
            profile.setLogoPath(null);
        }

        String[] nameParts = splitFullName(contactFullName, organizationName);
        user.setFirstName(nameParts[0]);
        user.setLastName(nameParts[1]);
        userRepository.save(user);

        OrganizationProfile saved = organizationProfileRepository.save(profile);
        return toResponse(saved);
    }

    @Transactional
    public void changePassword(Jwt jwt, PasswordChangeRequest request) {
        if (request == null) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Les données du mot de passe sont obligatoires."
            );
        }

        User user = getAuthenticatedOrganization(jwt);
        String currentPassword = request.getCurrentPassword() == null
                ? ""
                : request.getCurrentPassword();
        String newPassword = request.getNewPassword() == null
                ? ""
                : request.getNewPassword();
        String confirmPassword = request.getConfirmPassword() == null
                ? ""
                : request.getConfirmPassword();

        if (!passwordEncoder.matches(currentPassword, user.getPassword())) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Le mot de passe actuel est incorrect."
            );
        }
        if (newPassword.length() < 8) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Le nouveau mot de passe doit contenir au moins 8 caractères."
            );
        }
        if (!newPassword.equals(confirmPassword)) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Les nouveaux mots de passe ne correspondent pas."
            );
        }

        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);
    }

    private User getAuthenticatedOrganization(Jwt jwt) {
        if (jwt == null || jwt.getSubject() == null) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED,
                    "Authentification requise."
            );
        }

        User user = userRepository.findByEmail(jwt.getSubject())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED,
                        "Utilisateur non authentifié."
                ));

        if (user.getRole() != Role.ORGANISATION) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "Accès réservé aux organisations."
            );
        }

        return user;
    }

    private String validateRequired(String label, String value, int maxLength) {
        String trimmed = value == null ? "" : value.trim();
        if (trimmed.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    label + " est obligatoire."
            );
        }
        if (trimmed.length() > maxLength) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    label + " ne doit pas dépasser " + maxLength + " caractères."
            );
        }
        return trimmed;
    }

    private String validateOptional(String label, String value, int maxLength) {
        String trimmed = value == null ? "" : value.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        if (trimmed.length() > maxLength) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    label + " ne doit pas dépasser " + maxLength + " caractères."
            );
        }
        return trimmed;
    }

    private String validateOptionalUrl(String rawUrl) {
        String trimmed = rawUrl == null ? "" : rawUrl.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        if (trimmed.length() > 255) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Le site web ne doit pas dépasser 255 caractères."
            );
        }
        try {
            URI uri = URI.create(trimmed);
            String scheme = uri.getScheme() == null
                    ? ""
                    : uri.getScheme().toLowerCase(Locale.ROOT);
            if ((!scheme.equals("http") && !scheme.equals("https"))
                    || uri.getHost() == null) {
                throw new IllegalArgumentException();
            }
            return trimmed;
        } catch (IllegalArgumentException exception) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Le site web doit être une URL valide (http:// ou https://)."
            );
        }
    }

    private String[] splitFullName(String fullName, String fallbackLastName) {
        String[] parts = fullName.split("\\s+", 2);
        String firstName = parts[0];
        String lastName = parts.length > 1 && !parts[1].isBlank()
                ? parts[1]
                : fallbackLastName;
        return new String[]{firstName, lastName};
    }

    private OrganizationProfileResponse toResponse(OrganizationProfile profile) {
        return toResponse(profile.getUser(), profile);
    }

    private OrganizationProfileResponse toResponse(User user, OrganizationProfile profile) {
        String email = user.getEmail();
        if (profile == null) {
            String fullName = ((user.getFirstName() == null ? "" : user.getFirstName()) + " "
                    + (user.getLastName() == null ? "" : user.getLastName())).trim();
            return new OrganizationProfileResponse(
                    null,
                    email,
                    fullName,
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    null,
                    "",
                    "",
                    "",
                    ""
            );
        }

        String logoUrl = profile.getLogoPath() == null
                ? null
                : "/uploads/" + profile.getLogoPath();

        return new OrganizationProfileResponse(
                profile.getId(),
                email,
                nullToEmpty(profile.getContactFullName()),
                nullToEmpty(profile.getContactRole()),
                nullToEmpty(profile.getOrganizationName()),
                nullToEmpty(profile.getWebsite()),
                nullToEmpty(profile.getPhone()),
                nullToEmpty(profile.getAddress()),
                nullToEmpty(profile.getCountry()),
                nullToEmpty(profile.getCity()),
                logoUrl,
                nullToEmpty(profile.getDescription()),
                nullToEmpty(profile.getUniqueIdentifier()),
                nullToEmpty(profile.getSector()),
                nullToEmpty(profile.getCompanySize())
        );
    }

    private String nullToEmpty(String value) {
        return value == null ? "" : value;
    }
}
