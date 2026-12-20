package com.devondeck.backend.service;

import com.devondeck.backend.dto.MessageRequest;
import com.devondeck.backend.dto.MessageResponse;
import com.devondeck.backend.entity.Message;
import com.devondeck.backend.entity.Role;
import com.devondeck.backend.entity.User;
import com.devondeck.backend.repository.MessageRepository;
import com.devondeck.backend.repository.OrganizationProfileRepository;
import com.devondeck.backend.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

// US-17 (web) et US-35 (mobile) : une organisation écrit à un développeur,
// le développeur lit ses messages. Les deux applications utilisent ce service.
@Service
public class MessageService {

    private final MessageRepository messageRepository;
    private final UserRepository userRepository;
    private final OrganizationProfileRepository organizationProfileRepository;

    public MessageService(MessageRepository messageRepository,
                          UserRepository userRepository,
                          OrganizationProfileRepository organizationProfileRepository) {
        this.messageRepository = messageRepository;
        this.userRepository = userRepository;
        this.organizationProfileRepository = organizationProfileRepository;
    }

    // organisation -> développeur
    @Transactional
    public MessageResponse send(MessageRequest request, String organisationEmail) {
        User organisation = requireUser(organisationEmail, Role.ORGANISATION,
                "Accès réservé aux organisations");

        User developer = userRepository.findById(request.getRecipientId())
                .filter(user -> user.getRole() == Role.DEVELOPPEUR)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "Développeur introuvable"));

        String content = request.getContent() == null ? "" : request.getContent().trim();
        if (content.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST, "Le message ne peut pas être vide");
        }
        if (content.length() > Message.MAX_CONTENT_LENGTH) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST, "Le message ne doit pas dépasser 2000 caractères");
        }

        Message saved = messageRepository.save(new Message(organisation, developer, content));
        return toResponse(saved);
    }

    // messages envoyés par l'organisation (developerId facultatif pour filtrer)
    @Transactional(readOnly = true)
    public List<MessageResponse> getSent(String organisationEmail, Long developerId) {
        User organisation = requireUser(organisationEmail, Role.ORGANISATION,
                "Accès réservé aux organisations");

        List<Message> messages = developerId == null
                ? messageRepository.findSent(organisation.getId())
                : messageRepository.findSentTo(organisation.getId(), developerId);

        return messages.stream().map(this::toResponse).toList();
    }

    // boîte de réception du développeur
    @Transactional(readOnly = true)
    public List<MessageResponse> getInbox(String developerEmail) {
        User developer = requireUser(developerEmail, Role.DEVELOPPEUR,
                "Accès réservé aux développeurs");

        return messageRepository.findInbox(developer.getId()).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public long countUnread(String developerEmail) {
        User developer = requireUser(developerEmail, Role.DEVELOPPEUR,
                "Accès réservé aux développeurs");
        return messageRepository.countByRecipientIdAndReadAtIsNull(developer.getId());
    }

    // 404 si le message n'existe pas OU n'appartient pas à ce développeur
    // (on ne révèle pas l'existence des messages des autres)
    @Transactional
    public MessageResponse markAsRead(Long messageId, String developerEmail) {
        User developer = requireUser(developerEmail, Role.DEVELOPPEUR,
                "Accès réservé aux développeurs");

        Message message = messageRepository.findByIdAndRecipientId(messageId, developer.getId())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "Message introuvable"));

        message.markAsRead();
        return toResponse(message);
    }

    private User requireUser(String email, Role expectedRole, String forbiddenMessage) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED, "Utilisateur introuvable"));

        if (user.getRole() != expectedRole) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, forbiddenMessage);
        }
        return user;
    }

    private MessageResponse toResponse(Message message) {
        User sender = message.getSender();
        User recipient = message.getRecipient();
        return new MessageResponse(
                message.getId(),
                sender.getId(),
                displayName(sender),
                recipient.getId(),
                displayName(recipient),
                message.getContent(),
                message.getSentAt(),
                message.getReadAt() != null
        );
    }

    // organisation : nom de l'organisation ; développeur : prénom + nom
    private String displayName(User user) {
        if (user.getRole() == Role.ORGANISATION) {
            return organizationProfileRepository.findByUserId(user.getId())
                    .map(profile -> profile.getOrganizationName())
                    .orElseGet(() -> fullName(user));
        }
        return fullName(user);
    }

    private String fullName(User user) {
        return (user.getFirstName() + " " + user.getLastName()).trim();
    }
}
