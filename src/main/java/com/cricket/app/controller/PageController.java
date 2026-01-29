package com.cricket.app.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class PageController {

    @GetMapping("/")
    public String liveScore() {
        return "live_score";
    }

    @GetMapping("/umpire")
    public String umpire() {
        return "umpire";
    }
}
