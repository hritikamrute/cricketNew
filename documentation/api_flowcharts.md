# Cricket Scoreboard API Documentation

This document outlines the algorithms and flowcharts for the backend APIs used in the Cricket Scoreboard Application.

## 1. Get Current Score
**Endpoint:** `GET /api/score/current`

### Algorithm
1.  Receive GET request.
2.  Call `MatchService.getMatchData()`.
3.  Read `matchData` object from memory (initialized from `match_data.json`).
4.  Return `matchData` as JSON response.

### Flowchart
```mermaid
graph TD
    A[Client Request GET /current] --> B[Controller: getCurrentScore]
    B --> C[Service: getMatchData]
    C --> D{Data Exists?}
    D -- Yes --> E[Return RAM Object]
    D -- No --> F[Load from JSON File]
    F --> E
    E --> G[Return JSON Response]
```

---

## 2. Update Score (One Ball/Event)
**Endpoint:** `POST /api/score/update`
**Params:** `type` (e.g., "1", "4", "WICKET", "WIDE", "NB_4")

### Algorithm
1.  Receive POST request with `type`.
2.  **Determine Event Type**:
    *   **WICKET**: Increment `wickets`, Increment `totalLegalBalls`.
    *   **WIDE/NO_BALL**: Increment `runs` (Extras), **Do NOT** increment `totalLegalBalls`.
    *   **NB_X** (No Ball + Runs): Increment `runs` by (1 + X), **Do NOT** increment `totalLegalBalls`.
    *   **Runs (0-6)**: Parse integer, increment `runs`, Increment `totalLegalBalls`.
3.  **Calculate Overs**:
    *   `balls = totalLegalBalls`.
    *   `overs = (balls / 6) + (balls % 6) / 10.0`.
4.  **Check Win Condition** (if `target > 0`):
    *   If `runs >= target` -> Status: "Batting Team WON".
    *   If `overs >= maxOvers` or `wickets >= 10` -> Compare runs vs target -> Status: "Bowling Team WON" or "TIED".
5.  **Persist**: Save updated `matchData` to `match_data.json`.
6.  **Broadcast**: Push update via WebSocket to `/topic/score`.

### Flowchart
```mermaid
graph TD
    A[Client POST /update?type=X] --> B[Controller: updateScore]
    B --> C[Service: updateScore]
    C --> D{Check Type}
    D -- Wicket --> E[Wickets++, LegalBalls++]
    D -- Wide/NB --> F[Runs++, LegalBalls Unchanged]
    D -- Runs --> G[Runs+X, LegalBalls++]
    E --> H[Recalculate Overs]
    G --> H
    F --> I[Check Win Condition]
    H --> I
    I --> J[Save to JSON]
    J --> K[Broadcast WS Update]
```

---

## 3. Reset Match
**Endpoint:** `POST /api/score/reset`
**Params:** `password`

### Algorithm
1.  Receive POST request with `password`.
2.  **Authenticate**: Check if `password == "Hritik@1234"`.
    *   If **False**: Return "Invalid Password".
    *   If **True**:
3.  **Reset Data**:
    *   Create new `MatchData` object (runs=0, wickets=0, overs=0, target=0).
4.  **Persist**: Save to `match_data.json`.
5.  **Broadcast**: Push reset data via WebSocket.
6.  Return "Match Reset Successfully".

### Flowchart
```mermaid
graph TD
    A[Client POST /reset] --> B{Password Correct?}
    B -- No --> C[Return Error "Invalid Password"]
    B -- Yes --> D[Service: resetMatch]
    D --> E[Init new MatchData default]
    E --> F[Save to JSON]
    F --> G[Broadcast Update]
    G --> H[Return Success Message]
```

---

## 4. Start New Inning
**Endpoint:** `POST /api/score/new-inning`
**Params:** `password`

### Algorithm
1.  Receive POST request with `password`.
2.  **Authenticate**: Check if `password == "Hritik@1234"`.
    *   If **False**: Return "Invalid Password".
    *   If **True**:
3.  **Swap & Setup**:
    *   Store current teams in temp variables.
    *   `BattingTeam = OldBowlingTeam`.
    *   `BowlingTeam = OldBattingTeam`.
    *   `Target = OldRuns + 1`.
    *   `Runs = 0`, `Wickets = 0`, `Overs = 0`, `LegalBalls = 0`.
    *   `Status = "Inning Break"`.
4.  **Persist**: Save to `match_data.json`.
5.  **Broadcast**: Push update via WebSocket.
6.  Return "Inning Started Successfully".

### Flowchart
```mermaid
graph TD
    A[Client POST /new-inning] --> B{Password Correct?}
    B -- No --> C[Return Error]
    B -- Yes --> D[Service: startNewInning]
    D --> E[Swap Batting/Bowling Teams]
    E --> F[Set Target = CurrentRuns + 1]
    F --> G[Reset Runs/Wickets/Overs to 0]
    G --> H[Save & Broadcast]
    H --> I[Return Success]
```

---

## 5. Update Full Details (Manual Edit)
**Endpoint:** `POST /api/score/update-full`
**Body:** `MatchData` JSON

### Algorithm
1.  Receive POST request with full `MatchData` JSON body.
2.  **Overwrite**: Replace backend `matchData` object with received object.
3.  **Persist**: Save to `match_data.json`.
4.  **Broadcast**: Push update via WebSocket.

### Flowchart
```mermaid
graph TD
    A[Client POST /update-full] --> B[Controller: updateFullScore]
    B --> C[Service: updateMatchData]
    C --> D[Replace Server Object with Payload]
    D --> E[Save to JSON & Broadcast]
```
