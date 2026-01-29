package com.cricket.app.model;

import java.util.ArrayList;
import java.util.List;

public class MatchData {
    private String battingTeam;
    private String bowlingTeam;
    private int runs;
    private int wickets;
    private double overs;
    private String currentBatsman;
    private String currentBowler;
    private String matchStatus; // "In Progress", "Finished"
    private int totalLegalBalls; // To track overs accurately
    private int target; // Target runs for 2nd inning
    private int maxOvers; // Maximum overs for the match
    private List<String> lastBalls = new ArrayList<>();

    public MatchData() {
        // Default init
        this.battingTeam = "Team A";
        this.bowlingTeam = "Team B";
        this.runs = 0;
        this.wickets = 0;
        this.overs = 0.0;
        this.totalLegalBalls = 0;
        this.target = 0;
        this.maxOvers = 20; // Default T20
        this.currentBatsman = "Batsman 1";
        this.currentBowler = "Bowler 1";
        this.matchStatus = "In Progress";
        this.lastBalls = new ArrayList<>();
    }

    // Getters and Setters
    public String getBattingTeam() {
        return battingTeam;
    }

    public void setBattingTeam(String battingTeam) {
        this.battingTeam = battingTeam;
    }

    public String getBowlingTeam() {
        return bowlingTeam;
    }

    public void setBowlingTeam(String bowlingTeam) {
        this.bowlingTeam = bowlingTeam;
    }

    public int getRuns() {
        return runs;
    }

    public void setRuns(int runs) {
        this.runs = runs;
    }

    public int getWickets() {
        return wickets;
    }

    public void setWickets(int wickets) {
        this.wickets = wickets;
    }

    public double getOvers() {
        return overs;
    }

    public void setOvers(double overs) {
        this.overs = overs;
    }

    public String getCurrentBatsman() {
        return currentBatsman;
    }

    public void setCurrentBatsman(String currentBatsman) {
        this.currentBatsman = currentBatsman;
    }

    public String getCurrentBowler() {
        return currentBowler;
    }

    public void setCurrentBowler(String currentBowler) {
        this.currentBowler = currentBowler;
    }

    public String getMatchStatus() {
        return matchStatus;
    }

    public void setMatchStatus(String matchStatus) {
        this.matchStatus = matchStatus;
    }

    public int getTotalLegalBalls() {
        return totalLegalBalls;
    }

    public void setTotalLegalBalls(int totalLegalBalls) {
        this.totalLegalBalls = totalLegalBalls;
    }

    public int getTarget() {
        return target;
    }

    public void setTarget(int target) {
        this.target = target;
    }

    public int getMaxOvers() {
        return maxOvers;
    }

    public void setMaxOvers(int maxOvers) {
        this.maxOvers = maxOvers;
    }

    public List<String> getLastBalls() {
        return lastBalls;
    }

    public void setLastBalls(List<String> lastBalls) {
        this.lastBalls = lastBalls;
    }
}
