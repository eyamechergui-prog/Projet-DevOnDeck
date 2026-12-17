
package com.devondeck.backend.dto;

public record MatchingResponse(
        Long developerId,
        String firstName,
        String lastName,
        String title,
        Long offreId,
        String titreOffre,
        Double score
) {
}
