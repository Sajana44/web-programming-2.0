package com.example.controller;

import com.example.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Controller
public class UserController {

    @Autowired
    private UserService userService;

    // SHOW LOGIN PAGE
    @GetMapping("/login")
    public String showLoginForm() {
        return "Login";
    }

    // HANDLE LOGIN FORM
    @PostMapping("/login")
    public String handleLogin(
            @RequestParam("email") String email,
            @RequestParam("password") String password,
            jakarta.servlet.http.HttpSession session,
            Model model) {

        if (userService.authenticateByEmail(email, password)) {
            // Store user in session
            com.example.dto.UserDTO user = userService.getUserByEmail(email);
            session.setAttribute("loggedInUser", user);
            // Redirect to employee form after successful login
            return "redirect:/employee";
        } else {
            model.addAttribute("errorMessage", "Invalid email or password.");
            return "Login";
        }
    }

    // SHOW SIGNUP PAGE
    @GetMapping("/signup")
    public String showSignupForm() {
        return "signup";
    }

    // HANDLE SIGNUP FORM
    @PostMapping("/signup")
    public String handleSignup(
            @RequestParam("firstName") String firstName,
            @RequestParam("lastName") String lastName,
            @RequestParam("email") String email,
            @RequestParam("password") String password,
            @RequestParam(value = "phone", required = false) String phone,
            Model model) {

        if (firstName.isBlank() || lastName.isBlank() ||
            email.isBlank() || password.isBlank()) {

            model.addAttribute("errorMessage", "Please fill all fields.");
            return "signup";
        }

        try {
            userService.registerUser(firstName, lastName, email, password, phone);

            // ✅ FIXED FLOW → LOGIN FIRST
            return "redirect:/login";

        } catch (Exception e) {
            e.printStackTrace();
            model.addAttribute("errorMessage", e.getMessage());
            return "signup";
        }
    }
}
