package com.sistema.eng.controller;

import com.mercadopago.MercadoPagoConfig;
import com.mercadopago.client.preference.PreferenceClient;
import com.mercadopago.client.preference.PreferenceItemRequest;
import com.mercadopago.client.preference.PreferenceRequest;
import com.mercadopago.resources.preference.Preference;
import com.sistema.eng.model.Cliente;
import com.sistema.eng.model.OrdemServico;
import com.sistema.eng.repository.OrdemServicoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.Collections;
import java.util.List;

@RestController
@RequestMapping("/api/ordens-servico")
@CrossOrigin(origins = "*")
public class OrdemServicoController {

    @Autowired
    private OrdemServicoRepository repository;

    @GetMapping
    public List<OrdemServico> listarTodas() {
        return repository.findAll();
    }

    // Criar Ordem com Bloqueio de Horário e Cliente Padrão
    @PostMapping
    public ResponseEntity<?> criarOrdem(@RequestBody OrdemServico novaOs) {
        if (novaOs.getDataHoraAgendamento() != null) {
            boolean horarioOcupado = repository.existsByDataHoraAgendamento(novaOs.getDataHoraAgendamento());
            if (horarioOcupado) {
                return ResponseEntity.status(HttpStatus.CONFLICT)
                        .body("Este horário já está reservado. Escolha outro slot.");
            }
        }

        // Atribui um cliente padrão caso nenhum venha na requisição para evitar erro no MySQL
        if (novaOs.getCliente() == null) {
            Cliente clientePadrao = new Cliente();
            clientePadrao.setId(1L);
            novaOs.setCliente(clientePadrao);
        }

        novaOs.setStatus("Pendente Pagamento");
        OrdemServico salva = repository.save(novaOs);
        return ResponseEntity.status(HttpStatus.CREATED).body(salva);
    }

    // Atualizar Ordem de Serviço por ID
    @PutMapping("/{id}")
    public ResponseEntity<?> atualizarOrdem(@PathVariable Long id, @RequestBody OrdemServico dadosAtualizados) {
        return repository.findById(id)
                .map(osExistente -> {
                    if (dadosAtualizados.getDataHoraAgendamento() != null
                            && !dadosAtualizados.getDataHoraAgendamento().equals(osExistente.getDataHoraAgendamento())
                            && repository.existsByDataHoraAgendamento(dadosAtualizados.getDataHoraAgendamento())) {
                        return ResponseEntity.status(HttpStatus.CONFLICT)
                                .body("Este horário já está reservado. Escolha outro slot.");
                    }

                    if (dadosAtualizados.getValor() != null) {
                        osExistente.setValor(dadosAtualizados.getValor());
                    }
                    if (dadosAtualizados.getStatus() != null) {
                        osExistente.setStatus(dadosAtualizados.getStatus());
                    }
                    if (dadosAtualizados.getDataHoraAgendamento() != null) {
                        osExistente.setDataHoraAgendamento(dadosAtualizados.getDataHoraAgendamento());
                    }
                    if (dadosAtualizados.getCliente() != null) {
                        osExistente.setCliente(dadosAtualizados.getCliente());
                    }

                    OrdemServico salva = repository.save(osExistente);
                    return ResponseEntity.ok(salva);
                })
                .orElseGet(() -> ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body("Ordem de serviço não encontrada."));
    }

    // Excluir Ordem de Serviço por ID
    @DeleteMapping("/{id}")
    public ResponseEntity<?> excluirOrdem(@PathVariable Long id) {
        if (!repository.existsById(id)) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Ordem de serviço não encontrada.");
        }
        try {
            repository.deleteById(id);
            return ResponseEntity.noContent().build();
        } catch (DataIntegrityViolationException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body("Não é possível excluir a OS pois existem registros vinculados a ela.");
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Erro ao excluir ordem de serviço: " + e.getMessage());
        }
    }

    @PostMapping("/pagamento/{id}")
    public ResponseEntity<?> criarPreferenciaPagamento(@PathVariable Long id) {
        try {
            OrdemServico os = repository.findById(id).orElse(null);
            if (os == null) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Ordem não encontrada.");
            }

            // Insira aqui o seu Access Token exato recém-criado
            MercadoPagoConfig.setAccessToken("APP_USR-2128045412926275-111717-6eb89e3c38024a8d09ca5c35c7022dc6-3856013822");

            BigDecimal valorUnitario = BigDecimal.valueOf(50.0);
            if (os.getValor() != null && os.getValor() > 0) {
                valorUnitario = BigDecimal.valueOf(os.getValor());
            }

            PreferenceItemRequest itemRequest = PreferenceItemRequest.builder()
                    .title("OS #" + os.getId() + " - ENG Uniformes")
                    .quantity(1)
                    .unitPrice(valorUnitario)
                    .currencyId("BRL")
                    .build();

            PreferenceRequest preferenceRequest = PreferenceRequest.builder()
                    .items(Collections.singletonList(itemRequest))
                    .build();

            PreferenceClient client = new PreferenceClient();
            Preference preference = client.create(preferenceRequest);

            return ResponseEntity.ok(Collections.singletonMap("initPoint", preference.getInitPoint()));

        } catch (com.mercadopago.exceptions.MPApiException apiEx) {
            // Imprime o erro exato retornado pelo servidor do Mercado Pago
            System.err.println("Erro API Mercado Pago: " + apiEx.getApiResponse().getContent());
            apiEx.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Erro API MP: " + apiEx.getApiResponse().getContent());
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Erro interno: " + e.getMessage());
        }
    }
}