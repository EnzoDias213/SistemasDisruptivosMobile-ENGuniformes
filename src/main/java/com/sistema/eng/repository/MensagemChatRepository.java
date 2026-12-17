package com.sistema.eng.repository;

import com.sistema.eng.model.MensagemChat;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface MensagemChatRepository extends JpaRepository<MensagemChat, Long> {

    List<MensagemChat> findByIdOsOrderByDataEnvioAscIdAsc(Long idOs);

    @Query("""
            SELECT m FROM MensagemChat m
            WHERE (:usuarioId IS NULL OR m.idRemetente = :usuarioId OR m.idDestinatario = :usuarioId)
            ORDER BY m.dataEnvio ASC, m.id ASC
            """)
    List<MensagemChat> buscarConversa(@Param("usuarioId") Long usuarioId);
}