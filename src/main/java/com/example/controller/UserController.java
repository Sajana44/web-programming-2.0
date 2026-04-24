package com.example.controller;

import com.example.security.JwtUtil;
import com.example.service.UserService;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

/**
 * Handles user registration, login, and logout.
 * Stores the logged-in username and JWT token in the HTTP session.
 * See AUTHENTICATION_DOCUMENTATION.md for full details.
 */
@Controller
public class UserController {

    private static final Logger logger = LoggerFactory.getLogger(UserController.class);

    @Autowired
    private UserService userService;

    @Autowired
    private JwtUtil jwtUtil;

    // ==================== LOGIN ====================

    @GetMapping("/login")
    public String showLoginPage() {
        return "login";
    }

    @PostMapping("/login")
    public String login(
            @RequestParam("username") String username,
            @RequestParam("password") String password,
            HttpSession session,
            Model model) {

        if (userService.authenticate(username, password)) {
            session.setAttribute("loggedInUser", username);
            // Generate a JWT token and store it in the session so that the
            // employee form's JavaScript fetch() can send it in the Authorization
            // header when calling JWT-protected API endpoints like /api/register.
            String token = jwtUtil.generateToken(username);
            session.setAttribute("jwtToken", token);
            return "redirect:/register";
        }

        model.addAttribute("error", "Invalid username or password.");
        return "login";
    }

    // ==================== REGISTER (User Account) ====================

    @GetMapping("/signup")
    public String showSignupPage() {
        return "signup";
    }

    // User registration is now handled by the REST API at POST /api/auth/register
    // (see AuthController). The signup form submits via JavaScript fetch().

    // ==================== LOGOUT ====================

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login?loggedOut=true";
    }
}
