package com.sistema.eng.controller;

import com.sistema.eng.model.Cliente;
import com.sistema.eng.model.Usuario;
import com.sistema.eng.repository.ClienteRepository;
import com.sistema.eng.repository.UsuarioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {

    private final UsuarioRepository usuarioRepository;
    private final ClienteRepository clienteRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthController(
            UsuarioRepository usuarioRepository,
            ClienteRepository clienteRepository,
            PasswordEncoder passwordEncoder
    ) {
        this.usuarioRepository = usuarioRepository;
        this.clienteRepository = clienteRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> body) {
        String email = body.get("email");
        String senha = body.get("senha");

        if (email == null || email.isBlank() || senha == null || senha.isBlank()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body("E-mail e senha são obrigatórios.");
        }

        Optional<Usuario> optUsuario = usuarioRepository.findByEmail(email.trim());
        if (optUsuario.isEmpty()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body("Conta não encontrada ou credenciais inválidas.");
        }

        Usuario usuario = optUsuario.get();
        if (!Boolean.TRUE.equals(usuario.getAtivo())) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body("Usuário inativo.");
        }

        if (!passwordEncoder.matches(senha, usuario.getSenha())) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body("Conta não encontrada ou credenciais inválidas.");
        }

        Map<String, Object> resposta = new HashMap<>();
        resposta.put("id", usuario.getId());
        resposta.put("nome", usuario.getNome());
        resposta.put("email", usuario.getEmail());
        resposta.put("perfil", usuario.getPerfil());

        // Se for cliente, tenta localizar o registro em tb_cliente pelo mesmo e-mail
        if ("CLIENTE".equalsIgnoreCase(usuario.getPerfil())) {
            clienteRepository.findAll().stream()
                    .filter(c -> c.getEmail() != null && c.getEmail().equalsIgnoreCase(usuario.getEmail()))
                    .findFirst()
                    .ifPresent(c -> resposta.put("clienteId", c.getId()));
        }

        return ResponseEntity.ok(resposta);
    }

    @PostMapping("/registrar")
    public ResponseEntity<?> registrar(@RequestBody Map<String, String> body) {
        String nome = body.get("nome");
        String email = body.get("email");
        String senha = body.get("senha");
        String cpf = body.get("cpf");
        String telefone = body.get("telefone");

        if (nome == null || nome.isBlank() || email == null || email.isBlank() || senha == null || senha.isBlank()) {
            return ResponseEntity.badRequest().body("Nome, e-mail e senha são obrigatórios.");
        }

        if (usuarioRepository.existsByEmail(email.trim())) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body("Já existe uma conta com este e-mail.");
        }

        Usuario novoUsuario = new Usuario(
                nome.trim(),
                email.trim(),
                passwordEncoder.encode(senha),
                "CLIENTE"
        );
        novoUsuario.setAtivo(true);
        Usuario salvo = usuarioRepository.save(novoUsuario);

        // Opcional: cria o cadastro em tb_cliente se CPF e telefone forem enviados
        if (cpf != null && !cpf.isBlank() && telefone != null && !telefone.isBlank()) {
            Cliente cliente = new Cliente();
            cliente.setNome(nome.trim());
            cliente.setEmail(email.trim());
            cliente.setCpf(cpf.trim());
            cliente.setTelefone(telefone.trim());
            clienteRepository.save(cliente);
        }

        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of(
                "id", salvo.getId(),
                "nome", salvo.getNome(),
                "email", salvo.getEmail(),
                "perfil", salvo.getPerfil()
        ));
    }
}