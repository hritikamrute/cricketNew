package com.cricket.app.service;

import com.cricket.app.model.MatchData;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;

import javax.annotation.PostConstruct;
import java.io.File;
import java.io.IOException;

@Service
public class MatchService {

    private static final String DATA_FILE = "match_data.json";
    private MatchData matchData;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Autowired
    private SimpMessagingTemplate messagingTemplate;

    @PostConstruct
    public void init() {
        loadMatchData();
    }

    private void loadMatchData() {
        File file = new File(DATA_FILE);
        if (file.exists()) {
            try {
                matchData = objectMapper.readValue(file, MatchData.class);
            } catch (IOException e) {
                e.printStackTrace();
                matchData = new MatchData();
            }
        } else {
            matchData = new MatchData();
            saveMatchData();
        }
    }

    public synchronized void saveMatchData() {
        try {
            objectMapper.writeValue(new File(DATA_FILE), matchData);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    public MatchData getMatchData() {
        return matchData;
    }

    public void updateScore(String type) {
        if ("WICKET".equalsIgnoreCase(type)) {
            matchData.setWickets(matchData.getWickets() + 1);
            matchData.getLastBalls().add("W");
            handleLegalBall();
        } else if ("WIDE".equalsIgnoreCase(type)) {
            matchData.setRuns(matchData.getRuns() + 1);
            matchData.getLastBalls().add("Wd");
            // Wide does not count as legal ball
        } else if ("NO_BALL".equalsIgnoreCase(type)) {
            matchData.setRuns(matchData.getRuns() + 1);
            matchData.getLastBalls().add("NB");
            // No Ball does not count as legal ball
        } else if (type.startsWith("NB_")) {
            // "NB_0", "NB_1", "NB_4", "NB_6"
            // Base 1 run for NB + extras
            try {
                int extra = Integer.parseInt(type.split("_")[1]);
                matchData.setRuns(matchData.getRuns() + 1 + extra);
                matchData.getLastBalls().add("NB+" + extra);
            } catch (Exception e) {
                matchData.setRuns(matchData.getRuns() + 1);
                matchData.getLastBalls().add("NB");
            }
        } else {
            // Normal Runs (0, 1, 2, 3, 4, 6)
            try {
                int runsToAdd = Integer.parseInt(type);
                matchData.setRuns(matchData.getRuns() + runsToAdd);
                matchData.getLastBalls().add(String.valueOf(runsToAdd));
                handleLegalBall();
            } catch (NumberFormatException e) {
                // Return safely if unknown type
                return;
            }
        }
        // Check for Win Conditions if 2nd Inning
        if (matchData.getTarget() > 0) {
            checkWinCondition();
        }

        saveMatchData();
        broadcastUpdate();
    }

    private void checkWinCondition() {
        if (matchData.getRuns() >= matchData.getTarget()) {
            matchData.setMatchStatus(
                    matchData.getBattingTeam() + " WON by " + (10 - matchData.getWickets()) + " wickets!");
        } else if (matchData.getOvers() >= matchData.getMaxOvers() || matchData.getWickets() >= 10) {
            int runsNeeded = matchData.getTarget() - matchData.getRuns() - 1; // actually run difference
            // If target is 101, score is 100. Team lost by 0 runs? No. Run margin = Target
            // - Runs - 1 ? No
            // Margin = Target - CurrentScore - 1? No.
            // Target 150. Score 140. Margin 9 runs.
            // Correct margin = (matchData.getTarget() - 1) - matchData.getRuns().
            int margin = (matchData.getTarget() - 1) - matchData.getRuns();

            if (margin == 0) {
                matchData.setMatchStatus("MATCH TIED!");
            } else {
                matchData.setMatchStatus(matchData.getBowlingTeam() + " WON by " + margin + " runs!");
            }
        }
    }

    private void handleLegalBall() {
        int balls = matchData.getTotalLegalBalls() + 1;
        matchData.setTotalLegalBalls(balls);

        // Calculate overs (e.g., 7 balls = 1.1)
        int completedOvers = balls / 6;
        int ballsInOver = balls % 6;
        double newOvers = completedOvers + (ballsInOver / 10.0);
        matchData.setOvers(newOvers);
    }

    // Explicit setter for entire object if needed
    public void updateMatchData(MatchData newData) {
        this.matchData = newData;
        saveMatchData();
        broadcastUpdate();
    }

    public void resetMatch() {
        this.matchData = new MatchData(); // Re-initialize with defaults (target=0)
        this.matchData.getLastBalls().clear();
        saveMatchData();
        broadcastUpdate();
    }

    public void startNewInning() {
        String oldBatting = matchData.getBattingTeam();
        String oldBowling = matchData.getBowlingTeam();

        // Swap teams
        matchData.setBattingTeam(oldBowling);
        matchData.setBowlingTeam(oldBatting);

        // Set Target (Current Runs + 1)
        matchData.setTarget(matchData.getRuns() + 1);

        // Reset Score
        matchData.setRuns(0);
        matchData.setWickets(0);
        matchData.setOvers(0.0);
        matchData.setOvers(0.0);
        matchData.setTotalLegalBalls(0);
        matchData.getLastBalls().clear();

        // Reset players (optional, but good practice)
        matchData.setCurrentBatsman("Batsman 1");
        matchData.setCurrentBowler("Bowler 1");

        matchData.setMatchStatus("Inning Break / 2nd Inning");

        saveMatchData();
        broadcastUpdate();
    }

    private void broadcastUpdate() {
        messagingTemplate.convertAndSend("/topic/score", matchData);
    }
}
