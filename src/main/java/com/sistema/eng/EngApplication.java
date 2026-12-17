package com.sistema.eng;

import com.sistema.eng.model.Usuario;
import com.sistema.eng.repository.UsuarioRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.security.crypto.password.PasswordEncoder;

@SpringBootApplication
public class EngApplication { // mantenha o nome exato da sua classe

    public static void main(String[] args) {
        SpringApplication.run(EngApplication.class, args);
    }

    @Bean
    CommandLineRunner criarAdminInicial(UsuarioRepository usuarioRepository, PasswordEncoder passwordEncoder) {
        return args -> {
            String emailAdmin = "admin@enguniformes.com";
            if (!usuarioRepository.existsByEmail(emailAdmin)) {
                Usuario admin = new Usuario(
                        "Administrador ENG",
                        emailAdmin,
                        passwordEncoder.encode("admin123"),
                        "ADMIN"
                );
                admin.setAtivo(true);
                usuarioRepository.save(admin);
                System.out.println("Conta ADMIN criada com sucesso: " + emailAdmin);
            }
        };
    }
}