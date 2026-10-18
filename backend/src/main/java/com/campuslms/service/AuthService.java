package com.campuslms.service;

import com.campuslms.dto.auth.CurrentUserResponse;
import com.campuslms.dto.auth.LoginRequest;
import com.campuslms.dto.auth.LoginResponse;
import com.campuslms.entity.LoginIdentifier;
import com.campuslms.entity.User;
import com.campuslms.repository.LoginIdentifierRepository;
import com.campuslms.repository.UserRepository;
import com.campuslms.security.JwtService;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.DisabledException;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final LoginIdentifierRepository loginIdentifierRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthService(
            UserRepository userRepository,
            LoginIdentifierRepository loginIdentifierRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService
    ) {
        this.userRepository = userRepository;
        this.loginIdentifierRepository = loginIdentifierRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @Transactional(readOnly = true)
    public LoginResponse login(LoginRequest request) {
        String identifier = request.getIdentifier().trim();
        String rawPassword = request.getPassword();

        // 1. Resolve user by login identifier (STUDENT_ID, EMPLOYEE_ID, COLLEGE_EMAIL)
        Optional<LoginIdentifier> loginIdOpt = loginIdentifierRepository
                .findByIdentifierValueIgnoreCaseWithUserAndRole(identifier);

        User user;
        if (loginIdOpt.isPresent()) {
            user = loginIdOpt.get().getUser();
        } else {
            // 2. Fallback: resolve user directly by email
            user = userRepository.findByEmailIgnoreCaseWithRole(identifier)
                    .orElse(null);
        }

        // Generic error: do not reveal whether the identifier exists or not
        if (user == null) {
            // Constant-time mitigation against timing attacks
            passwordEncoder.matches(rawPassword, "$2a$10$abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLM");
            throw new BadCredentialsException("Invalid identifier or password");
        }

        // Check if account is active
        if (user.getIsActive() == null || !user.getIsActive()) {
            throw new DisabledException("Account is deactivated. Contact administration.");
        }

        // Verify password hash
        if (!passwordEncoder.matches(rawPassword, user.getPasswordHash())) {
            throw new BadCredentialsException("Invalid identifier or password");
        }

        // Generate signed JWT
        String token = jwtService.generateToken(user, identifier);

        return new LoginResponse(
                token,
                "Bearer",
                jwtService.getExpirationSeconds(),
                user.getId(),
                user.getRole().getCode(),
                user.getEmail(),
                identifier
        );
    }

    @Transactional(readOnly = true)
    public CurrentUserResponse getCurrentUser(Long userId) {
        User user = userRepository.findByIdWithRole(userId)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));

        return new CurrentUserResponse(
                user.getId(),
                user.getEmail(),
                user.getRole().getCode(),
                user.getIsActive()
        );
    }
}
