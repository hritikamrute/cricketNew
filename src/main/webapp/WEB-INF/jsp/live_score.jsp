<!DOCTYPE html>
<html>

<head>
    <title>Live Cricket Score</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/sockjs-client/1.5.0/sockjs.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/stomp.js/2.3.3/stomp.min.js"></script>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #0d1b2a;
            color: #e0e1dd;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }

        .scoreboard {
            background-color: #1b263b;
            padding: 40px;
            border-radius: 15px;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.5);
            text-align: center;
            width: 80%;
            max-width: 800px;
        }

        h1 {
            color: #778da9;
            margin-bottom: 20px;
        }

        .match-info {
            font-size: 1.5em;
            margin-bottom: 30px;
            color: #415a77;
        }

        .score-container {
            display: flex;
            justify-content: center;
            align-items: center;
            font-size: 5em;
            font-weight: bold;
            color: #ffffff;
            margin: 20px 0;
        }

        .wickets {
            color: #e63946;
            margin-left: 20px;
        }

        .overs {
            font-size: 1.5em;
            color: #a8dadc;
            margin-top: 10px;
        }

        .status {
            margin-top: 30px;
            font-size: 1.2em;
            font-style: italic;
            color: #415a77;
        }

        .batsman-bowler {
            display: flex;
            justify-content: space-around;
            margin-top: 40px;
            font-size: 1.2em;
        }

        .player-box {
            background: #415a77;
            padding: 10px 20px;
            border-radius: 8px;
        }

        .last-balls-container {
            display: flex;
            justify-content: center;
            gap: 10px;
            margin-top: 20px;
            font-size: 1.2em;
        }

        .ball-badge {
            width: 40px;
            height: 40px;
            background-color: #e0e1dd;
            color: #0d1b2a;
            border-radius: 50%;
            display: flex;
            justify-content: center;
            align-items: center;
            font-weight: bold;
        }

        .ball-W {
            background-color: #e63946;
            color: white;
        }

        .ball-4 {
            background-color: #2a9d8f;
            color: white;
        }

        .ball-6 {
            background-color: #2a9d8f;
            color: white;
            border: 2px solid #e9c46a;
        }

        .ball-Wd {
            background-color: #f4a261;
            color: white;
        }

        .ball-NB {
            background-color: #f4a261;
            color: white;
        }

        .ball-0 {
            background-color: #6c757d;
            color: white;
        }

        @media (max-width: 768px) {
            .scoreboard {
                width: 95%;
                padding: 20px;
            }

            .match-info {
                font-size: 1.2em;
            }

            .score-container {
                font-size: 3.5em;
            }

            .batsman-bowler {
                flex-direction: column;
                gap: 20px;
            }

            .player-box {
                width: 100%;
                box-sizing: border-box;
            }

            .stats-container {
                flex-wrap: wrap;
                font-size: 1em;
            }
        }
    </style>
</head>

<body>

    <div class="scoreboard">
        <h1>Live Match Center</h1>
        <div class="match-info">
            <span id="battingTeam">Team A</span> vs <span id="bowlingTeam">Team B</span>
        </div>

        <div class="score-container">
            <span id="runs">0</span>
            <span class="wickets">/ <span id="wickets">0</span></span>
        </div>

        <div class="overs">
            Overs: <span id="overs">0.0</span>
        </div>

        <div id="targetDisplay" style="display:none; font-size: 1.5em; color: #ffeb3b; margin-top: 10px;">
            Target: <span id="target">200</span>
        </div>

        <!-- Added Stats Container -->
        <div class="stats-container"
            style="display: flex; justify-content: center; gap: 20px; margin-top: 20px; font-size: 1.2em; color: #8ecae6;">
            <div>CRR: <span id="crr">0.00</span></div>
            <div id="projectedDisplay">Projected: <span id="projected">0</span></div>
            <div id="rrrDisplay" style="display:none; color: #ffadad;">RRR: <span id="rrr">0.00</span></div>
        </div>

        <div class="last-balls-container" id="lastBallsList">
            <!-- Badges will be injected here -->
        </div>

        <div class="batsman-bowler">
            <div class="player-box">
                <div>Batting</div>
                <div id="currentBatsman">Player 1</div>
            </div>
            <div class="player-box">
                <div>Bowling</div>
                <div id="currentBowler">Player 2</div>
            </div>
        </div>

        <div class="status" id="matchStatus">Match In Progress</div>
    </div>

    <script>
        var stompClient = null;

        function connect() {
            var socket = new SockJS('/ws');
            stompClient = Stomp.over(socket);
            stompClient.connect({}, function (frame) {
                console.log('Connected: ' + frame);
                stompClient.subscribe('/topic/score', function (scoreData) {
                    updateScoreboard(JSON.parse(scoreData.body));
                });
            });
        }

        function updateScoreboard(data) {
            document.getElementById('battingTeam').innerText = data.battingTeam;
            document.getElementById('bowlingTeam').innerText = data.bowlingTeam;
            document.getElementById('runs').innerText = data.runs;
            document.getElementById('wickets').innerText = data.wickets;
            document.getElementById('overs').innerText = data.overs;
            document.getElementById('currentBatsman').innerText = data.currentBatsman;
            document.getElementById('currentBowler').innerText = data.currentBowler;
            document.getElementById('matchStatus').innerText = data.matchStatus;

            if (data.target > 0) {
                document.getElementById('target').innerText = data.target;
                document.getElementById('targetDisplay').style.display = 'block';
                document.getElementById('projectedDisplay').style.display = 'none'; // Hide projected in 2nd inning usually, or keep it? Requirement says "Projected", usually only 1st inning. Let's hide or calculate based on current runs. Prompt: "Show projected". I will show it always or maybe logical. Let's show Projected in 1st Inning, RRR in 2nd.
            } else {
                document.getElementById('targetDisplay').style.display = 'none';
                document.getElementById('projectedDisplay').style.display = 'block';
                document.getElementById('rrrDisplay').style.display = 'none';
            }

            // --- Calculation Logic ---

            // Convert 5.3 overs to 5.5 decimal
            // Correct way to parse "5.3" -> 5 overs 3 balls
            let oversFloat = data.overs;
            let completedOvers = Math.floor(oversFloat);
            let balls = Math.round((oversFloat - completedOvers) * 10);
            let realOvers = completedOvers + (balls / 6.0);

            // CRR
            let crr = 0;
            if (realOvers > 0) {
                crr = data.runs / realOvers;
            }
            document.getElementById('crr').innerText = crr.toFixed(2);

            // Projected Score (CRR * MaxOvers)
            if (realOvers > 0) {
                let proj = Math.round(crr * data.maxOvers);
                document.getElementById('projected').innerText = proj;
            } else {
                document.getElementById('projected').innerText = "0";
            }

            // RRR (Required Run Rate) - 2nd Inning
            if (data.target > 0) {
                document.getElementById('projectedDisplay').style.display = 'none'; // Usually projected score isn't shown in chase, Target is there.
                document.getElementById('rrrDisplay').style.display = 'block';

                let runsNeeded = data.target - data.runs;
                let oversRemaining = data.maxOvers - realOvers;

                // Avoid division by zero or negative
                if (oversRemaining <= 0) {
                    if (runsNeeded > 0) document.getElementById('rrr').innerText = "Imp";
                    else document.getElementById('rrr').innerText = "0.00";
                } else {
                    let rrr = runsNeeded / oversRemaining;
                    if (rrr < 0) rrr = 0; // Win achieved
                    document.getElementById('rrr').innerText = rrr.toFixed(2);
                }
            }

            // Last 6 Balls
            const ballsContainer = document.getElementById('lastBallsList');
            if (ballsContainer) {
                ballsContainer.innerHTML = ''; // Clear previous
                if (data.lastBalls && data.lastBalls.length > 0) {
                    let recent = data.lastBalls.slice(-6);
                    recent.forEach(ball => {
                        let badge = document.createElement('div');
                        badge.classList.add('ball-badge');

                        // Style class
                        if (ball === 'W') badge.classList.add('ball-W');
                        else if (ball === '4') badge.classList.add('ball-4');
                        else if (ball === '6') badge.classList.add('ball-6');
                        else if (ball.includes('Wd')) badge.classList.add('ball-Wd');
                        else if (ball.includes('NB')) badge.classList.add('ball-NB');
                        else if (ball === '0') badge.classList.add('ball-0');

                        badge.innerText = ball;
                        ballsContainer.appendChild(badge);
                    });
                }
            }
        }

        // Initial fetch
        fetch('/api/score/current')
            .then(response => response.json())
            .then(data => updateScoreboard(data));

        connect();
    </script>

</body>

</html>