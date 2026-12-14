
package com.devondeck.backend.controller;

import com.devondeck.backend.dto.MatchingResponse;
import com.devondeck.backend.entity.Offre;
import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.DeveloperProfileRepository;
import com.devondeck.backend.repository.OffreRepository;
import com.devondeck.backend.repository.UserRepository;
import com.devondeck.backend.service.MatchingService;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.Comparator;
import java.util.List;

@RestController
@RequestMapping("/api/organisation/offres")
public class MatchingController {

    private final MatchingService matchingService;
    private final UserRepository userRepository;
    private final OffreRepository offreRepository;
    private final DeveloperProfileRepository profileRepository;

    public MatchingController(
            MatchingService matchingService,
            UserRepository userRepository,
            OffreRepository offreRepository,
            DeveloperProfileRepository profileRepository) {

        this.matchingService = matchingService;
        this.userRepository = userRepository;
        this.offreRepository = offreRepository;
        this.profileRepository = profileRepository;
    }

    @GetMapping("/{offreId}/matching")
    public List<MatchingResponse> getMatching(
            @PathVariable("offreId") Long offreId,
            Authentication authentication) {

        User organisation = userRepository
                .findByEmail(authentication.getName())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED,
                        "Organisation introuvable"
                ));

        if (organisation.getRole() != Role.ORGANISATION) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "Accès interdit"
            );
        }

        Offre offre = offreRepository
                .findByIdAndOrganisationId(
                        offreId,
                        organisation.getId()
                )
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Offre introuvable"
                ));

        List<User> developers =
                userRepository.findByRole(Role.DEVELOPPEUR);

        return developers.stream()
                .map(developer -> {

                    String title = profileRepository
                            .findByUserId(developer.getId())
                            .map(profile -> profile.getTitle())
                            .orElse("");

                    Double score = matchingService
                            .calculateMatching(
                                    developer.getId(),
                                    offre
                            );

                    return new MatchingResponse(
                            developer.getId(),
                            developer.getFirstName(),
                            developer.getLastName(),
                            title,
                            offre.getId(),
                            offre.getTitre(),
                            score
                    );
                })
                .sorted(Comparator.comparing(
                        MatchingResponse::score,
                        Comparator.nullsLast(
                                Comparator.reverseOrder()
                        )
                ))
                .toList();
    }
}
