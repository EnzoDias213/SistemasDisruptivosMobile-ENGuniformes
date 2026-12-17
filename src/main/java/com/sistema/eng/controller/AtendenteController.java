package com.sistema.eng.controller;

import com.sistema.eng.model.Atendente;
import com.sistema.eng.service.AtendenteService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/atendentes")
@CrossOrigin(origins = "*")
public class AtendenteController {

    private final AtendenteService atendenteService;

    public AtendenteController(AtendenteService atendenteService) {
        this.atendenteService = atendenteService;
    }

    @GetMapping
    public ResponseEntity<List<Atendente>> listarTodos() {
        return ResponseEntity.ok(atendenteService.listarTodos());
    }

    @PostMapping
    public ResponseEntity<Atendente> criar(@RequestBody Atendente atendente) {
        Atendente novo = atendenteService.salvar(atendente);
        return ResponseEntity.status(HttpStatus.CREATED).body(novo);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deletar(@PathVariable Long id) {
        atendenteService.deletar(id);
        return ResponseEntity.noContent().build();
    }
}