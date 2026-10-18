package com.campuslms.security;

import com.campuslms.entity.Role;
import com.campuslms.entity.User;
import io.jsonwebtoken.Claims;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

class JwtServiceTest {

    private JwtService jwtService;
    // 256-bit test secret
    private static final String VALID_TEST_SECRET = "abcdefghijklmnopqrstuvwxyz0123456789ABCDEF!@#$%^&*()_+";

    @BeforeEach
    void setUp() {
        jwtService = new JwtService();
        ReflectionTestUtils.setField(jwtService, "secret", VALID_TEST_SECRET);
        ReflectionTestUtils.setField(jwtService, "expirationSeconds", 3600L);
        jwtService.init();
    }

    @Test
    @DisplayName("Should generate and successfully validate token with correct claims")
    void shouldGenerateAndValidateToken() {
        Role role = new Role("STUDENT", "Student", "Enrolled student");
        User user = new User();
        user.setId(42L);
        user.setEmail("student42@campus.edu");
        user.setRole(role);

        String token = jwtService.generateToken(user, "STU-0042");

        assertNotNull(token);
        assertFalse(token.isBlank());

        Optional<Claims> claimsOpt = jwtService.parseAndValidateToken(token);
        assertTrue(claimsOpt.isPresent());

        Claims claims = claimsOpt.get();
        assertEquals("42", claims.getSubject());
        assertEquals("STUDENT", claims.get("role"));
        assertEquals("student42@campus.edu", claims.get("email"));
        assertEquals("STU-0042", claims.get("identifier"));
    }

    @Test
    @DisplayName("Should reject tampered token with altered signature")
    void shouldRejectTamperedToken() {
        Role role = new Role("TEACHER", "Teacher", "Faculty member");
        User user = new User();
        user.setId(10L);
        user.setEmail("teacher@campus.edu");
        user.setRole(role);

        String token = jwtService.generateToken(user, "FAC-0010");
        String tamperedToken = token.substring(0, token.length() - 5) + "abcde";

        Optional<Claims> claimsOpt = jwtService.parseAndValidateToken(tamperedToken);
        assertFalse(claimsOpt.isPresent(), "Tampered token must be rejected");
    }

    @Test
    @DisplayName("Should reject invalid or empty token strings safely")
    void shouldRejectInvalidTokenStrings() {
        assertFalse(jwtService.parseAndValidateToken("").isPresent());
        assertFalse(jwtService.parseAndValidateToken("   ").isPresent());
        assertFalse(jwtService.parseAndValidateToken(null).isPresent());
        assertFalse(jwtService.parseAndValidateToken("not.a.valid.jwt").isPresent());
    }

    @Test
    @DisplayName("Should throw IllegalStateException when secret is missing or under 32 bytes")
    void shouldFailWhenSecretIsInsufficient() {
        JwtService insecureService = new JwtService();
        ReflectionTestUtils.setField(insecureService, "secret", "short-secret");
        ReflectionTestUtils.setField(insecureService, "expirationSeconds", 3600L);

        assertThrows(IllegalStateException.class, insecureService::init);

        JwtService emptySecretService = new JwtService();
        ReflectionTestUtils.setField(emptySecretService, "secret", "");
        ReflectionTestUtils.setField(emptySecretService, "expirationSeconds", 3600L);

        assertThrows(IllegalStateException.class, emptySecretService::init);
    }
}
