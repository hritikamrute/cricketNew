<!DOCTYPE html>
<html>

<head>
    <title>Umpire Control Panel</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f0f2f5;
            padding: 20px;
        }

        .control-panel {
            background-color: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
            max-width: 600px;
            margin: 0 auto;
        }

        h2 {
            text-align: center;
            color: #333;
        }

        .grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 15px;
            margin-top: 20px;
        }

        button {
            padding: 20px;
            font-size: 1.2em;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: transform 0.1s;
        }

        button:active {
            transform: scale(0.98);
        }

        .run-btn {
            background-color: #4CAF50;
            color: white;
        }

        .boundary-btn {
            background-color: #2196F3;
            color: white;
        }

        .wicket-btn {
            background-color: #f44336;
            color: white;
        }

        .extra-btn {
            background-color: #FF9800;
            color: white;
        }

        .form-group {
            margin-top: 20px;
        }

        label {
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
        }

        input {
            width: 100%;
            padding: 10px;
            margin-bottom: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            box-sizing: border-box;
        }

        .update-btn {
            width: 100%;
            background-color: #333;
            color: white;
        }

        @media (max-width: 600px) {
            .grid {
                grid-template-columns: repeat(2, 1fr);
                gap: 10px;
            }

            .control-panel {
                padding: 15px;
                width: 95%;
            }

            button {
                padding: 15px;
                font-size: 1em;
            }

            .grid button:last-child {
                grid-column: span 2;
                /* Make WICKET button span full width in 2-col grid */
            }

            h2 {
                font-size: 1.5em;
            }
        }
    </style>
</head>

<body>

    <div class="control-panel">
        <h2>Umpire Control Board</h2>

        <!-- Added Live Score Display -->
        <div
            style="background: #e3f2fd; padding: 15px; border-radius: 8px; text-align: center; margin-bottom: 20px; border: 1px solid #90caf9;">
            <h3 style="margin:0; color: #1565c0;">
                <span id="liveBattingTeam">Team A</span>:
                <span id="liveRuns">0</span>/<span id="liveWickets">0</span>
                (<span id="liveOvers">0.0</span>)
            </h3>
            <div id="targetDisplay" style="display:none; color: #d32f2f; font-weight: bold; margin-top: 5px;">
                Target: <span id="liveTarget">0</span>
            </div>
            <small>vs <span id="liveBowlingTeam">Team B</span></small>
        </div>

        <div class="grid">
            <button class="run-btn" onclick="updateScore('0')">0 Dot</button>
            <button class="run-btn" onclick="updateScore('1')">1 Run</button>
            <button class="run-btn" onclick="updateScore('2')">2 Runs</button>
            <button class="run-btn" onclick="updateScore('3')">3 Runs</button>
            <button class="boundary-btn" onclick="updateScore('4')">4 Runs</button>
            <button class="boundary-btn" onclick="updateScore('6')">6 Runs</button>
            <button class="extra-btn" onclick="updateScore('WIDE')">Wide</button>
            <button class="wicket-btn" onclick="updateScore('WICKET')">WICKET</button>
        </div>

        <div style="margin-top:20px;">
            <h3>No Ball Section</h3>
            <div class="grid" style="margin-top:10px;">
                <button class="extra-btn" onclick="updateScore('NB_0')">NB (1)</button>
                <button class="extra-btn" onclick="updateScore('NB_1')">NB + 1 (2)</button>
                <button class="extra-btn" onclick="updateScore('NB_2')">NB + 2 (3)</button>
                <button class="extra-btn" onclick="updateScore('NB_4')">NB + 4 (5)</button>
                <button class="extra-btn" onclick="updateScore('NB_6')">NB + 6 (7)</button>
            </div>
        </div>

        <hr style="margin: 30px 0;">

        <h3>Match Details</h3>
        <div class="form-group">
            <label>Batting Team</label>
            <input type="text" id="battingTeam">
        </div>
        <div class="form-group">
            <label>Bowling Team</label>
            <input type="text" id="bowlingTeam">
        </div>
        <div class="form-group">
            <label>Current Batsman</label>
            <input type="text" id="currentBatsman">
        </div>
        <div class="form-group">
            <label>Current Bowler</label>
            <input type="text" id="currentBowler">
        </div>
        <div class="form-group">
            <label>Max Overs</label>
            <input type="number" id="maxOvers" value="20">
        </div>
        <!-- Removed Overs Manual Adjust as it is auto-calculated now -->
        <button class="update-btn" onclick="updateFullDetails()">Update Details</button>

        <hr style="margin: 30px 0;">
        <div style="display: flex; gap: 10px;">
            <button class="boundary-btn" style="flex: 1; background-color: #ff9800;" onclick="inningCompleted()">INNING
                COMPLETED</button>
            <button class="wicket-btn" style="flex: 1; background-color: #000;" onclick="resetMatch()">RESET NEW
                MATCH</button>
        </div>
    </div>

    <script>
        function inningCompleted() {
            let pass = prompt("Enter Admin Password to Start New Inning:");
            if (pass != null) {
                fetch('/api/score/new-inning?password=' + encodeURIComponent(pass), { method: 'POST' })
                    .then(response => response.text())
                    .then(msg => {
                        alert(msg);
                        if (msg.includes("Successfully")) {
                            loadCurrentData();
                        }
                    });
            }
        }

        function resetMatch() {
            let pass = prompt("Enter Admin Password to Reset Match:");
            if (pass != null) {
                fetch('/api/score/reset?password=' + encodeURIComponent(pass), { method: 'POST' })
                    .then(response => response.text())
                    .then(msg => {
                        alert(msg);
                        if (msg.includes("Successfully")) {
                            loadCurrentData();
                        }
                    });
            }
        }

        function updateScore(type) {
            fetch('/api/score/update?type=' + type, { method: 'POST' })
                .then(res => {
                    if (res.ok) console.log('Score updated');
                    // Refresh local data to keep inputs in sync
                    loadCurrentData();
                });
        }

        function updateFullDetails() {
            const data = {
                battingTeam: document.getElementById('battingTeam').value,
                bowlingTeam: document.getElementById('bowlingTeam').value,
                currentBatsman: document.getElementById('currentBatsman').value,
                currentBowler: document.getElementById('currentBowler').value,
                maxOvers: parseInt(document.getElementById('maxOvers').value)
                // Overs is managed by server logic now
                // We need to keep runs/wickets same if not editing them explicitly here
                // For simplicity, let's fetch current state first or assume umpire knows what they are doing.
                // A better approach: read current state, merge with form, send back.
                // For this demo: we'll just read what's in the form, but we need to fetch 'runs' and 'wickets' from server to not lose them.
            };

            fetch('/api/score/current')
                .then(res => res.json())
                .then(current => {
                    const merged = { ...current, ...data };
                    fetch('/api/score/update-full', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify(merged)
                    }).then(res => {
                        if (res.ok) alert('Details Updated');
                    });
                });
        }

        function loadCurrentData() {
            fetch('/api/score/current')
                .then(res => res.json())
                .then(data => {
                    document.getElementById('battingTeam').value = data.battingTeam;
                    document.getElementById('bowlingTeam').value = data.bowlingTeam;
                    document.getElementById('currentBatsman').value = data.currentBatsman;
                    document.getElementById('currentBowler').value = data.currentBowler;
                    document.getElementById('maxOvers').value = data.maxOvers;

                    // Update Live Score Header
                    document.getElementById('liveBattingTeam').innerText = data.battingTeam;
                    document.getElementById('liveBowlingTeam').innerText = data.bowlingTeam;
                    document.getElementById('liveRuns').innerText = data.runs;
                    document.getElementById('liveWickets').innerText = data.wickets;
                    document.getElementById('liveOvers').innerText = data.overs;

                    if (data.target > 0) {
                        document.getElementById('liveTarget').innerText = data.target;
                        document.getElementById('targetDisplay').style.display = 'block';
                    } else {
                        document.getElementById('targetDisplay').style.display = 'none';
                    }
                });
        }

        // Initial Load
        loadCurrentData();
    </script>

</body>

</html>