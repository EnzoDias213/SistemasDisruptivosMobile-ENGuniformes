package com.sistema.eng.controller;

import com.sistema.eng.model.MensagemChat;
import com.sistema.eng.model.Usuario;
import com.sistema.eng.repository.MensagemChatRepository;
import com.sistema.eng.repository.UsuarioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/chat")
@CrossOrigin(origins = "*")
public class MensagemChatController {

    private final MensagemChatRepository mensagemChatRepository;
    private final UsuarioRepository usuarioRepository;

    public MensagemChatController(
            MensagemChatRepository mensagemChatRepository,
            UsuarioRepository usuarioRepository
    ) {
        this.mensagemChatRepository = mensagemChatRepository;
        this.usuarioRepository = usuarioRepository;
    }

    @GetMapping("/mensagens")
    public ResponseEntity<List<MensagemChat>> listarMensagens(
            @RequestParam(required = false) Long idOs,
            @RequestParam(required = false) Long usuarioId
    ) {
        if (idOs != null) {
            return ResponseEntity.ok(mensagemChatRepository.findByIdOsOrderByDataEnvioAscIdAsc(idOs));
        }
        if (usuarioId != null) {
            return ResponseEntity.ok(mensagemChatRepository.buscarConversa(usuarioId));
        }
        return ResponseEntity.ok(mensagemChatRepository.buscarConversa(null));
    }

    @PostMapping("/mensagens")
    public ResponseEntity<?> enviarMensagem(@RequestBody Map<String, Object> body) {
        Object remetenteObj = body.get("idRemetente");
        Object destinatarioObj = body.get("idDestinatario");
        Object osObj = body.get("idOs");
        String conteudo = body.get("conteudo") != null ? body.get("conteudo").toString().trim() : "";
        String perfilInformado = body.get("perfilRemetente") != null
                ? body.get("perfilRemetente").toString().trim().toUpperCase()
                : null;

        if (remetenteObj == null || conteudo.isEmpty()) {
            return ResponseEntity.badRequest().body("idRemetente e conteudo são obrigatórios.");
        }

        Long idRemetente;
        try {
            idRemetente = Long.valueOf(remetenteObj.toString());
        } catch (NumberFormatException e) {
            return ResponseEntity.badRequest().body("idRemetente inválido.");
        }

        Optional<Usuario> optUsuario = usuarioRepository.findById(idRemetente);
        if (optUsuario.isEmpty()) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Usuário remetente não encontrado.");
        }

        MensagemChat mensagem = new MensagemChat();
        mensagem.setIdRemetente(idRemetente);
        mensagem.setPerfilRemetente(
                (perfilInformado != null && !perfilInformado.isEmpty())
                        ? perfilInformado
                        : optUsuario.get().getPerfil()
        );
        mensagem.setConteudo(conteudo);

        if (destinatarioObj != null && !destinatarioObj.toString().isBlank()) {
            mensagem.setIdDestinatario(Long.valueOf(destinatarioObj.toString()));
        }
        if (osObj != null && !osObj.toString().isBlank()) {
            mensagem.setIdOs(Long.valueOf(osObj.toString()));
        }

        MensagemChat salva = mensagemChatRepository.save(mensagem);
        return ResponseEntity.status(HttpStatus.CREATED).body(salva);
    }

    @PatchMapping("/mensagens/{id}/lida")
    public ResponseEntity<?> marcarComoLida(@PathVariable Long id) {
        return mensagemChatRepository.findById(id)
                .map(msg -> {
                    msg.setLida(true);
                    return ResponseEntity.ok(mensagemChatRepository.save(msg));
                })
                .orElseGet(() -> ResponseEntity.notFound().build());
    }
}