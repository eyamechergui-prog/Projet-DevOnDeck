package com.devondeck.backend.entity;

import jakarta.persistence.*;

import java.time.LocalDateTime;

// US-17 / US-35 : message envoyé par une organisation à un développeur.
// Table "messages" (créée automatiquement par ddl-auto=update).
@Entity
@Table(
        name = "messages",
        indexes = {
                @Index(name = "idx_message_recipient", columnList = "recipient_id, sentAt"),
                @Index(name = "idx_message_sender", columnList = "sender_id, sentAt")
        }
)
public class Message {

    public static final int MAX_CONTENT_LENGTH = 2000;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // l'organisation qui écrit
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "sender_id", nullable = false)
    private User sender;

    // le développeur qui reçoit
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "recipient_id", nullable = false)
    private User recipient;

    @Column(nullable = false, length = MAX_CONTENT_LENGTH)
    private String content;

    @Column(nullable = false)
    private LocalDateTime sentAt;

    // null tant que le développeur n'a pas ouvert le message
    private LocalDateTime readAt;

    public Message() {
    }

    public Message(User sender, User recipient, String content) {
        this.sender = sender;
        this.recipient = recipient;
        this.content = content;
        this.sentAt = LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public User getSender() {
        return sender;
    }

    public User getRecipient() {
        return recipient;
    }

    public String getContent() {
        return content;
    }

    public LocalDateTime getSentAt() {
        return sentAt;
    }

    public LocalDateTime getReadAt() {
        return readAt;
    }

    public void markAsRead() {
        if (readAt == null) {
            readAt = LocalDateTime.now();
        }
    }
}
