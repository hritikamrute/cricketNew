package com.cricket.app.controller;

import com.cricket.app.model.MatchData;
import com.cricket.app.service.MatchService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/score")
public class ScoreApiController {

    @Autowired
    private MatchService matchService;

    @GetMapping("/current")
    public MatchData getCurrentScore() {
        return matchService.getMatchData();
    }

    @PostMapping("/update")
    public void updateScore(@RequestParam String type) {
        matchService.updateScore(type);
    }

    @PostMapping("/update-full")
    public void updateFullScore(@RequestBody MatchData matchData) {
        matchService.updateMatchData(matchData);
    }

    @PostMapping("/reset")
    public String resetMatch(@RequestParam String password) {
        if ("Hritik@1234".equals(password)) {
            matchService.resetMatch();
            return "Match Reset Successfully";
        } else {
            return "Invalid Password";
        }
    }

    @PostMapping("/new-inning")
    public String newInning(@RequestParam String password) {
        if ("Hritik@1234".equals(password)) {
            matchService.startNewInning();
            return "Inning Started Successfully";
        } else {
            return "Invalid Password";
        }
    }
}
