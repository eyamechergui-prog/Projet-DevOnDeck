package com.devondeck.backend.repository;

import com.devondeck.backend.entity.Message;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface MessageRepository extends JpaRepository<Message, Long> {

    // boîte de réception d'un développeur (le plus récent d'abord)
    @Query("select m from Message m join fetch m.sender "
            + "where m.recipient.id = :recipientId order by m.sentAt desc, m.id desc")
    List<Message> findInbox(@Param("recipientId") Long recipientId);

    // messages envoyés par une organisation (le plus récent d'abord)
    @Query("select m from Message m join fetch m.recipient "
            + "where m.sender.id = :senderId order by m.sentAt desc, m.id desc")
    List<Message> findSent(@Param("senderId") Long senderId);

    // messages envoyés par une organisation à un développeur précis
    @Query("select m from Message m join fetch m.recipient "
            + "where m.sender.id = :senderId and m.recipient.id = :recipientId "
            + "order by m.sentAt desc, m.id desc")
    List<Message> findSentTo(@Param("senderId") Long senderId,
                             @Param("recipientId") Long recipientId);

    // un message n'est accessible que par son destinataire
    @Query("select m from Message m join fetch m.sender "
            + "where m.id = :id and m.recipient.id = :recipientId")
    Optional<Message> findByIdAndRecipientId(@Param("id") Long id,
                                             @Param("recipientId") Long recipientId);

    long countByRecipientIdAndReadAtIsNull(Long recipientId);
}
