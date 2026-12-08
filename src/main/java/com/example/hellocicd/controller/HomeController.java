package com.example.hellocicd.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@Controller
public class HomeController {


//    welcome
    @GetMapping("/")
    public String home(){
        return "home";
    }

}
