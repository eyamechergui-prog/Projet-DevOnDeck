package com.devondeck.backend.controller;

import com.devondeck.backend.dto.MessageResponse;
import com.devondeck.backend.service.MessageService;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

// US-17 / US-35 : côté développeur. /api/developpeur/** est réservé au rôle
// DEVELOPPEUR par SecurityConfig.
@RestController
@RequestMapping("/api/developpeur/messages")
public class DeveloperMessageController {

    private final MessageService messageService;

    public DeveloperMessageController(MessageService messageService) {
        this.messageService = messageService;
    }

    // GET /api/developpeur/messages
    @GetMapping
    public List<MessageResponse> getInbox(Authentication authentication) {
        return messageService.getInbox(authentication.getName());
    }

    // GET /api/developpeur/messages/unread-count  -> {"count": 2}
    @GetMapping("/unread-count")
    public Map<String, Long> getUnreadCount(Authentication authentication) {
        return Map.of("count", messageService.countUnread(authentication.getName()));
    }

    // PUT /api/developpeur/messages/{id}/read
    @PutMapping("/{id}/read")
    public MessageResponse markAsRead(
            @PathVariable("id") Long id,
            Authentication authentication) {
        return messageService.markAsRead(id, authentication.getName());
    }
}
