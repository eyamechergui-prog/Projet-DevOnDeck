package com.devondeck.backend.dto;

import java.time.LocalDateTime;

// Message vu par l'un des deux participants.
// "senderName" / "recipientName" : nom d'organisation ou nom du développeur.
public record MessageResponse(
        Long id,
        Long senderId,
        String senderName,
        Long recipientId,
        String recipientName,
        String content,
        LocalDateTime sentAt,
        boolean read
) {
}
