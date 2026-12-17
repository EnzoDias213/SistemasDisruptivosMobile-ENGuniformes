package com.sistema.eng.controller;

import com.sistema.eng.model.Cliente;
import com.sistema.eng.service.ClienteService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/clientes") // <--- CORRIGIDO: Adicionado o "/api" para coincidir com o Flutter
@CrossOrigin(origins = "*") // Garante que o Flutter Web consiga aceder sem bloqueios de CORS
public class ClienteController {

    @Autowired
    private ClienteService clienteService;

    // --- MÉTODO DE TESTE TEMPORÁRIO ---
    // GET: http://localhost:8080/api/clientes/ping
    @GetMapping("/ping")
    public String ping() {
        return "Controller de clientes carregado com sucesso!";
    }

    // GET: http://localhost:8080/api/clientes
    @GetMapping
    public List<Cliente> listarTodos() {
        // Retorna apenas a lista pura do banco de dados, sem alterar os nomes a cada leitura
        return clienteService.listarTodos(); 
    }

    // GET: http://localhost:8080/api/clientes/{id}
    @GetMapping("/{id}")
    public ResponseEntity<Cliente> buscarPorId(@PathVariable Long id) {
        return clienteService.buscarPorId(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // POST: http://localhost:8080/api/clientes
    @PostMapping
    public ResponseEntity<Cliente> salvarCliente(@RequestBody Cliente cliente) {
        Cliente novoCliente = clienteService.salvarCliente(cliente);
        return ResponseEntity.status(HttpStatus.CREATED).body(novoCliente);
    }

    // PUT: http://localhost:8080/api/clientes/{id}
    @PutMapping("/{id}")
    public ResponseEntity<Cliente> atualizarCliente(@PathVariable Long id, @RequestBody Cliente cliente) {
        try {
            Cliente atualizado = clienteService.atualizarCliente(id, cliente);
            return ResponseEntity.ok(atualizado);
        } catch (RuntimeException e) {
            return ResponseEntity.notFound().build();
        }
    }

    // DELETE: http://localhost:8080/api/clientes/{id}
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deletarCliente(@PathVariable Long id) {
        try {
            clienteService.deletarCliente(id);
            return ResponseEntity.noContent().build();
        } catch (RuntimeException e) {
            return ResponseEntity.notFound().build();
        }
    }
}