package com.example.service;

import com.example.model.User;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
public class UserService {

    private List<User> users = new ArrayList<>();

    // Register user
    public void registerUser(User user) {
        users.add(user);
    }

    // Validate login
    public User loginUser(String email, String password) {
        for (User user : users) {
            if (user.getEmail().equals(email) &&
                user.getPassword().equals(password)) {
                return user;
            }
        }
        return null;
    }
}