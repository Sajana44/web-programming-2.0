package com.example.dto;

/**
 * Data Transfer Object for user accounts.
 * Used by the DAO layer to store/retrieve user data from the database.
 * See AUTHENTICATION_DOCUMENTATION.md for full details.
 */
public class UserDTO {

    private Long id;
    private String username;
    private String password; // stored as SHA-256 hash
    private String email;

    public UserDTO() {}

    public UserDTO(String username, String password, String email) {
        this.username = username;
        this.password = password;
        this.email = email;
    }

    public UserDTO(Long id, String username, String password, String email) {
        this.id = id;
        this.username = username;
        this.password = password;
        this.email = email;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
}
