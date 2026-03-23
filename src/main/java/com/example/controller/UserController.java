package com.example.controller;

import com.example.model.User;
import com.example.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Controller
public class UserController {

    @Autowired
    private UserService userService;

    // Show registration page
    @GetMapping("/register")
    public String showRegisterForm() {
        return "register";
    }

    // Handle registration
    @PostMapping("/register")
    public String registerUser(@ModelAttribute User user, Model model) {
        userService.registerUser(user);
        model.addAttribute("user", user); // send data to JSP
        return "userSummary"; 
    }









    // Show login page
    @GetMapping("/login")
    public String showLoginForm() {
        return "login";
    }

    // Handle login
   @PostMapping("/login")
    public String loginUser(@RequestParam("email") String email,
                           @RequestParam("password") String password,
                           Model model) {

    User user = userService.loginUser(email, password);

    if (user != null) {
        model.addAttribute("user", user);
        return "dashboard";
    } else {
        model.addAttribute("error", "Invalid email or password");
        return "login";
    }
}
}





