package com.example.service;

import com.example.dao.UserDAO;
import com.example.dto.UserDTO;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;

/**
 * Handles user registration and authentication.
 * Passwords are hashed with SHA-256 before storage.
 * See AUTHENTICATION_DOCUMENTATION.md for full details.
 */
@Service
public class UserService {

    private static final Logger logger = LoggerFactory.getLogger(UserService.class);

    private final UserDAO userDAO;

    public UserService(UserDAO userDAO) {
        this.userDAO = userDAO;
    }

    /**
     * Register a new user. Returns true on success, false if username already exists.
     */
    public boolean registerUser(String username, String password, String email) {
        if (userDAO.findByUsername(username) != null) {
            logger.warn("Registration failed — username '{}' already exists", username);
            return false;
        }

        String hashedPassword = hashPassword(password);
        UserDTO user = new UserDTO(username, hashedPassword, email);
        userDAO.save(user);
        logger.info("User '{}' registered successfully", username);
        return true;
    }

    /**
     * Authenticate a user. Returns true if credentials are valid.
     */
    public boolean authenticate(String username, String password) {
        UserDTO user = userDAO.findByUsername(username);
        if (user == null) {
            logger.warn("Login failed — user '{}' not found", username);
            return false;
        }

        String hashedPassword = hashPassword(password);
        if (hashedPassword.equals(user.getPassword())) {
            logger.info("Login successful for user '{}'", username);
            return true;
        }

        logger.warn("Login failed — incorrect password for user '{}'", username);
        return false;
    }

    private String hashPassword(String password) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(password.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hash);
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 algorithm not available", e);
        }
    }
}
