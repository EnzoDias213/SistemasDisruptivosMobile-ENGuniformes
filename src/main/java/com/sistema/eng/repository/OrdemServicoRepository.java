package com.sistema.eng.repository;

import com.sistema.eng.model.OrdemServico;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.time.LocalDateTime;

@Repository
public interface OrdemServicoRepository extends JpaRepository<OrdemServico, Long> {
    boolean existsByDataHoraAgendamento(LocalDateTime dataHoraAgendamento);
}