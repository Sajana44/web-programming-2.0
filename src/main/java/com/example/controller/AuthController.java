package com.example.controller;

import com.example.security.JwtUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

/**
 * Basic-auth style login endpoint.
 *
 * POST /api/auth/login  { "username": "...", "password": "..." }
 *   -> 200 { "token": "<jwt>" } on success
 *   -> 401 { "status": "error", "message": "Invalid credentials" } on failure
 *
 * Credentials are hardcoded for the demo. Replace with a user store + hashed
 * passwords in any real application.
 */
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private static final Logger logger = LoggerFactory.getLogger(AuthController.class);

    private static final String DEMO_USERNAME = "admin";
    private static final String DEMO_PASSWORD = "password123";

    @Autowired
    private JwtUtil jwtUtil;

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> body) {
        String username = body.get("username");
        String password = body.get("password");

        if (DEMO_USERNAME.equals(username) && DEMO_PASSWORD.equals(password)) {
            String token = jwtUtil.generateToken(username);
            logger.info("Login success for user: {}", username);
            Map<String, Object> response = new HashMap<>();
            response.put("status", "success");
            response.put("token", token);
            return ResponseEntity.ok(response);
        }

        logger.warn("Login failed for user: {}", username);
        Map<String, Object> response = new HashMap<>();
        response.put("status", "error");
        response.put("message", "Invalid credentials");
        return ResponseEntity.status(401).body(response);
    }
}
