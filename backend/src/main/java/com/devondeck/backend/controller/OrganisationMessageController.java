package com.devondeck.backend.controller;

import com.devondeck.backend.dto.MessageRequest;
import com.devondeck.backend.dto.MessageResponse;
import com.devondeck.backend.service.MessageService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

// US-17 / US-35 : côté organisation. /api/organisation/** est réservé au rôle
// ORGANISATION par SecurityConfig. Les erreurs sont renvoyées en JSON
// {"message": "..."} par DeveloperSkillExceptionHandler.
@RestController
@RequestMapping("/api/organisation/messages")
public class OrganisationMessageController {

    private final MessageService messageService;

    public OrganisationMessageController(MessageService messageService) {
        this.messageService = messageService;
    }

    // POST /api/organisation/messages  { "recipientId": 4, "content": "..." }
    @PostMapping
    public ResponseEntity<MessageResponse> send(
            @Valid @RequestBody MessageRequest request,
            Authentication authentication) {
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(messageService.send(request, authentication.getName()));
    }

    // GET /api/organisation/messages?developerId=4 (developerId facultatif)
    @GetMapping
    public List<MessageResponse> getSent(
            @RequestParam(value = "developerId", required = false) Long developerId,
            Authentication authentication) {
        return messageService.getSent(authentication.getName(), developerId);
    }
}
