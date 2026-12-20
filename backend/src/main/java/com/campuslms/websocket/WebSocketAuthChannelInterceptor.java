package com.campuslms.websocket;

import com.campuslms.security.JwtService;
import com.campuslms.security.UserPrincipal;
import io.jsonwebtoken.Claims;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.messaging.support.MessageBuilder;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.AuthenticationCredentialsNotFoundException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Component;

import java.security.Principal;
import java.util.Optional;

@Component
public class WebSocketAuthChannelInterceptor implements ChannelInterceptor {

    private static final Logger log = LoggerFactory.getLogger(WebSocketAuthChannelInterceptor.class);

    private final JwtService jwtService;
    private final WebSocketSubscriptionAuthorizer subscriptionAuthorizer;

    public WebSocketAuthChannelInterceptor(
            JwtService jwtService,
            WebSocketSubscriptionAuthorizer subscriptionAuthorizer
    ) {
        this.jwtService = jwtService;
        this.subscriptionAuthorizer = subscriptionAuthorizer;
    }

    @Override
    public Message<?> preSend(Message<?> message, MessageChannel channel) {
        StompHeaderAccessor accessor = MessageHeaderAccessor.getAccessor(message, StompHeaderAccessor.class);
        if (accessor == null) {
            return message;
        }

        boolean wasWrapped = false;
        if (!accessor.isMutable()) {
            accessor = StompHeaderAccessor.wrap(message);
            wasWrapped = true;
        }

        StompCommand command = accessor.getCommand();
        if (command == null) {
            return message;
        }

        if (StompCommand.CONNECT.equals(command)) {
            handleConnect(accessor);
        } else if (StompCommand.SUBSCRIBE.equals(command)) {
            handleSubscribe(accessor);
        } else if (StompCommand.SEND.equals(command)) {
            handleSend(accessor);
        }

        if (wasWrapped) {
            return MessageBuilder.createMessage(message.getPayload(), accessor.getMessageHeaders());
        }

        return message;
    }

    private void handleConnect(StompHeaderAccessor accessor) {
        String authHeader = accessor.getFirstNativeHeader("Authorization");
        if (authHeader == null || authHeader.isBlank()) {
            authHeader = accessor.getFirstNativeHeader("passcode");
        }

        if (authHeader == null || authHeader.isBlank()) {
            // Check if already authenticated via HTTP handshake session
            Principal user = accessor.getUser();
            if (user instanceof Authentication auth && auth.isAuthenticated()) {
                return;
            }
            log.warn("WebSocket STOMP CONNECT rejected: missing authorization token");
            throw new AuthenticationCredentialsNotFoundException("Authentication token is required to connect to WebSocket");
        }

        String token = authHeader.trim();
        if (token.startsWith("Bearer ")) {
            token = token.substring(7).trim();
        }

        Optional<Claims> claimsOpt = jwtService.parseAndValidateToken(token);
        if (claimsOpt.isEmpty()) {
            log.warn("WebSocket STOMP CONNECT rejected: invalid or expired JWT token");
            throw new AccessDeniedException("Invalid or expired JWT token");
        }

        Claims claims = claimsOpt.get();
        try {
            Long userId = Long.valueOf(claims.getSubject());
            String role = claims.get("role", String.class);
            String email = claims.get("email", String.class);

            if (role == null || email == null) {
                log.warn("WebSocket STOMP CONNECT rejected: incomplete JWT claims");
                throw new AccessDeniedException("Incomplete JWT claims");
            }

            UserPrincipal principal = new UserPrincipal(userId, email, role);
            UsernamePasswordAuthenticationToken authentication = new UsernamePasswordAuthenticationToken(
                    principal,
                    null,
                    principal.getAuthorities()
            );

            accessor.setUser(authentication);
            log.debug("WebSocket STOMP CONNECT authenticated for user ID: {} role: {}", userId, role);
        } catch (Exception e) {
            log.warn("WebSocket STOMP CONNECT failed during claims processing: {}", e.getMessage());
            throw new AccessDeniedException("Failed to process authentication claims: " + e.getMessage());
        }
    }

    private void handleSubscribe(StompHeaderAccessor accessor) {
        Principal principal = accessor.getUser();
        if (principal == null) {
            log.warn("WebSocket STOMP SUBSCRIBE rejected: unauthenticated client");
            throw new AccessDeniedException("Authentication required to subscribe to topics");
        }

        UserPrincipal user;
        if (principal instanceof Authentication auth && auth.getPrincipal() instanceof UserPrincipal up) {
            user = up;
        } else {
            log.warn("WebSocket STOMP SUBSCRIBE rejected: unrecognized principal type");
            throw new AccessDeniedException("Invalid authentication principal");
        }

        String destination = accessor.getDestination();
        subscriptionAuthorizer.authorizeSubscription(user, destination);
    }

    private void handleSend(StompHeaderAccessor accessor) {
        // Only server publishes events to attendance topics; clients are purely consumers
        log.warn("WebSocket STOMP SEND rejected: client publishing prohibited");
        throw new AccessDeniedException("Client message publishing is prohibited on this broker");
    }
}
