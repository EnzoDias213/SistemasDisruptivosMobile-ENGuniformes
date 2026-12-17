package com.sistema.eng.service;

import com.sistema.eng.model.Atendente;
import com.sistema.eng.repository.AtendenteRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class AtendenteService {
    private final AtendenteRepository atendenteRepository;

    public AtendenteService(AtendenteRepository atendenteRepository) {
        this.atendenteRepository = atendenteRepository;
    }

    public List<Atendente> listarTodos() {
        return atendenteRepository.findAll();
    }

    public Optional<Atendente> buscarPorId(Long id) {
        return atendenteRepository.findById(id);
    }

    public Atendente salvar(Atendente atendente) {
        return atendenteRepository.save(atendente);
    }

    public void deletar(Long id) {
        atendenteRepository.deleteById(id);
    }
}