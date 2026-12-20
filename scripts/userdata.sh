#!/bin/bash
set -euo pipefail

# ============================================================
# LOGGING
# ============================================================

exec > >(tee -a /var/log/userdata.log) 2>&1

echo "Starting ZeroClickInfraDeploy initialization..."

# ============================================================
# INSTALL WEB SERVER
# ============================================================

if command -v apt-get >/dev/null 2>&1; then

    apt-get update -y
    apt-get install -y apache2 curl

    WEB_SERVICE="apache2"

elif command -v dnf >/dev/null 2>&1; then

    dnf install -y httpd

    # Avoid conflicts with curl-minimal on Amazon Linux 2023
    if ! command -v curl >/dev/null 2>&1; then
        dnf install -y curl
    fi

    WEB_SERVICE="httpd"

else

    echo "Unsupported operating system"
    exit 1

fi

# ============================================================
# AWS INSTANCE METADATA - IMDSv2
# ============================================================

METADATA_URL="http://169.254.169.254/latest"

TOKEN=$(curl -fsS \
    --retry 5 \
    --connect-timeout 5 \
    --max-time 15 \
    -X PUT "$METADATA_URL/api/token" \
    -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

get_metadata() {

    curl -fsS \
        --retry 3 \
        --connect-timeout 5 \
        --max-time 15 \
        -H "X-aws-ec2-metadata-token: $TOKEN" \
        "$METADATA_URL/meta-data/$1"

}

INSTANCE_ID=$(get_metadata instance-id)
INSTANCE_TYPE=$(get_metadata instance-type)
PRIVATE_IP=$(get_metadata local-ipv4)
AVAILABILITY_ZONE=$(get_metadata placement/availability-zone)
REGION=$(get_metadata placement/region)

INSTANCE_NAME=$(get_metadata tags/instance/Name 2>/dev/null \
    || echo "$INSTANCE_ID")

# ============================================================
# DYNAMIC SERVER THEME
# Supports multiple EC2 instances and Auto Scaling Groups
# ============================================================

INSTANCE_HASH=$(printf '%s' "$INSTANCE_ID" \
    | sha256sum \
    | cut -c1-8)

HUE=$((16#$INSTANCE_HASH % 360))

THEME_COLOR="hsl($HUE, 75%, 32%)"
THEME_LIGHT="hsl($HUE, 85%, 95%)"

# ============================================================
# HTML ESCAPING
# ============================================================

INSTANCE_NAME_HTML=$(printf '%s' "$INSTANCE_NAME" | sed \
    -e 's/&/\&amp;/g' \
    -e 's/</\&lt;/g' \
    -e 's/>/\&gt;/g' \
    -e 's/"/\&quot;/g' \
    -e "s/'/\&#39;/g")

# ============================================================
# GENERATE HTML DASHBOARD
# ============================================================

mkdir -p /var/www/html

cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>ZeroClickInfraDeploy | Compute</title>

    <style>

        /* ==================================================
           GLOBAL THEME
           ================================================== */

        :root {

            --aws-dark: #232f3e;
            --aws-orange: #ff9900;

            --google-blue: #1a73e8;
            --google-green: #188038;

            --server-color: $THEME_COLOR;
            --server-light: $THEME_LIGHT;

            --background: #f8f9fa;
            --border: #dadce0;

            --text: #202124;
            --secondary: #5f6368;

        }

        * {
            box-sizing: border-box;
        }

        body {

            margin: 0;
            min-height: 100vh;

            font-family: "Segoe UI", Roboto, Arial, sans-serif;

            background: var(--background);
            color: var(--text);

            border-bottom: 5px solid var(--server-color);

        }

        /* ==================================================
           AWS NAVIGATION BAR
           ================================================== */

        .navbar {

            height: 64px;

            background: var(--aws-dark);
            color: white;

            display: flex;
            align-items: center;
            justify-content: space-between;

            padding: 0 28px;

        }

        .brand {

            display: flex;
            align-items: center;

            font-size: 21px;
            font-weight: 600;

        }

        .brand span {

            color: var(--aws-orange);

            font-size: 28px;
            margin-right: 10px;

        }

        .nav-region {

            font-size: 13px;
            color: #d5d9df;

        }

        /* ==================================================
           GOOGLE CLOUD SIDEBAR
           ================================================== */

        .layout {

            display: flex;
            min-height: calc(100vh - 69px);

        }

        .sidebar {

            width: 230px;
            flex-shrink: 0;

            background: white;

            border-right: 1px solid var(--border);

            padding: 24px 12px;

        }

        .sidebar-title {

            font-size: 11px;
            font-weight: 600;

            letter-spacing: 1.5px;

            color: var(--secondary);

            padding: 10px 16px;

            text-transform: uppercase;

        }

        .nav-item {

            display: flex;
            align-items: center;

            gap: 12px;

            padding: 13px 16px;
            margin: 5px 0;

            border-radius: 5px;

            font-size: 14px;
            color: var(--secondary);

        }

        .nav-item.active {

            background: #e8f0fe;
            color: var(--google-blue);

            font-weight: 600;

        }

        .nav-icon {

            width: 20px;

            text-align: center;
            font-size: 16px;

        }

        /* ==================================================
           MAIN CONTENT
           ================================================== */

        main {

            flex: 1;
            min-width: 0;

            padding: 32px;

            max-width: 1600px;

        }

        .breadcrumb {

            color: var(--secondary);

            font-size: 13px;

            margin-bottom: 24px;

        }

        .page-header {

            display: flex;

            align-items: center;
            justify-content: space-between;

            flex-wrap: wrap;

            gap: 12px;

        }

        h1 {

            font-size: 28px;
            font-weight: 500;

            margin: 0;

        }

        .subtitle {

            font-size: 14px;
            color: var(--secondary);

            margin-bottom: 28px;

        }

        /* ==================================================
           SERVER STATUS
           ================================================== */

        .status {

            display: inline-flex;
            align-items: center;

            gap: 8px;

            background: #e6f4ea;
            color: var(--google-green);

            padding: 8px 14px;

            border-radius: 20px;

            font-size: 13px;
            font-weight: 600;

        }

        .status-dot {

            width: 9px;
            height: 9px;

            background: #34a853;

            border-radius: 50%;

            animation: pulse 2s infinite;

        }

        @keyframes pulse {

            0%, 100% {

                box-shadow:
                    0 0 0 0 rgba(52,168,83,0.4);

            }

            50% {

                box-shadow:
                    0 0 0 6px rgba(52,168,83,0);

            }

        }

        /* ==================================================
           CURRENT BACKEND SERVER
           ================================================== */

        .instance-card {

            background: var(--server-light);

            border: 1px solid var(--server-color);
            border-left: 5px solid var(--server-color);

            border-radius: 8px;

            padding: 28px;

            margin-bottom: 24px;

        }

        .instance-card-header {

            display: flex;

            align-items: center;
            justify-content: space-between;

            flex-wrap: wrap;

            gap: 12px;

        }

        .request-label {

            color: var(--server-color);

            font-size: 12px;
            font-weight: 700;

            letter-spacing: 1.5px;

            text-transform: uppercase;

        }

        .instance-name {

            font-size: clamp(18px, 3vw, 30px);

            color: var(--server-color);

            font-weight: 700;

            overflow-wrap: anywhere;

            margin: 16px 0 12px;

        }

        .server-label {

            color: var(--server-color);

            font-size: 14px;
            font-weight: 500;

        }

        .serving-badge {

            background: var(--server-color);
            color: white;

            padding: 7px 12px;

            border-radius: 5px;

            font-size: 11px;
            font-weight: 600;

            letter-spacing: 0.5px;

        }

        .label {

            color: var(--secondary);

            font-size: 11px;
            font-weight: 600;

            letter-spacing: 1px;

            text-transform: uppercase;

        }

        /* ==================================================
           INSTANCE METADATA CARDS
           ================================================== */

        .grid {

            display: grid;

            grid-template-columns:
                repeat(3, minmax(0, 1fr));

            gap: 18px;

        }

        .card {

            background: white;

            border: 1px solid var(--border);

            border-radius: 8px;

            padding: 24px;

            transition:
                box-shadow 0.2s,
                transform 0.2s;

        }

        .card:hover {

            box-shadow:
                0 4px 16px rgba(0,0,0,0.08);

            transform: translateY(-3px);

        }

        .card-icon {

            color: var(--google-blue);
            background: #e8f0fe;

            font-size: 12px;
            font-weight: 700;

            display: inline-flex;

            align-items: center;
            justify-content: center;

            min-width: 42px;
            height: 38px;

            padding: 10px;

            border-radius: 8px;

            margin-bottom: 18px;

        }

        .value {

            font-size: 17px;
            font-weight: 600;

            margin-top: 10px;

            overflow-wrap: anywhere;

        }

        .instance-id {

            font-family: Consolas, "Courier New", monospace;

        }

        /* ==================================================
           DYNAMIC INSTANCE HIGHLIGHTING
           ================================================== */

        .highlight-card {

            background: var(--server-light);

            border-color: var(--server-color);

        }

        .highlight-card .card-icon {

            background: var(--server-color);
            color: white;

        }

        .highlight-card .value {

            color: var(--server-color);

            font-weight: 700;

        }

        /* ==================================================
           RESPONSE STATUS
           ================================================== */

        .success-banner {

            display: flex;
            align-items: center;

            gap: 10px;

            background: #e6f4ea;
            color: var(--google-green);

            border: 1px solid #ceead6;

            border-radius: 8px;

            padding: 18px;

            margin-top: 24px;

            font-size: 14px;

        }

        /* ==================================================
           LOAD BALANCER TESTING
           ================================================== */

        .request-panel {

            background: white;

            border: 1px solid var(--border);

            border-radius: 8px;

            padding: 24px;

            margin-top: 24px;

        }

        .request-panel h3 {

            font-size: 17px;
            font-weight: 600;

            margin: 0 0 10px;

        }

        .request-panel p {

            font-size: 13px;

            color: var(--secondary);

            line-height: 1.7;

            margin-bottom: 20px;

        }

        .button-group {

            display: flex;

            flex-wrap: wrap;

            gap: 12px;

        }

        .request-button {

            background: var(--server-color);
            color: white;

            border: none;

            padding: 13px 24px;

            border-radius: 6px;

            font-size: 14px;
            font-weight: 600;

            cursor: pointer;

            transition: opacity 0.2s;

        }

        .request-button:hover {

            opacity: 0.85;

        }

        .reset-button {

            background: white;

            color: var(--secondary);

            border: 1px solid var(--border);

            padding: 13px 24px;

            border-radius: 6px;

            font-size: 14px;
            font-weight: 600;

            cursor: pointer;

        }

        .reset-button:hover {

            background: #f8f9fa;

        }

        .request-time {

            font-size: 12px;

            color: var(--secondary);

            margin-top: 16px;

        }

        /* ==================================================
           REQUEST STATISTICS
           ================================================== */

        .stats-grid {

            display: grid;

            grid-template-columns:
                repeat(2, minmax(0, 1fr));

            gap: 16px;

            margin-top: 24px;

        }

        .stat-card {

            background: #f8f9fa;

            border: 1px solid var(--border);

            border-radius: 8px;

            padding: 20px;

        }

        .stat-number {

            font-size: 30px;
            font-weight: 600;

            color: var(--server-color);

            margin-top: 10px;

        }

        /* ==================================================
           TRAFFIC DISTRIBUTION
           ================================================== */

        .distribution {

            margin-top: 28px;

        }

        .distribution-item {

            padding: 16px 0;

            border-bottom: 1px solid var(--border);

        }

        .distribution-header {

            display: flex;

            align-items: center;
            justify-content: space-between;

            flex-wrap: wrap;

            gap: 10px;

            font-size: 13px;
            font-weight: 600;

        }

        .distribution-name {

            overflow-wrap: anywhere;

        }

        .distribution-id {

            font-family: Consolas, monospace;

            font-size: 12px;

            color: var(--secondary);

            margin-top: 6px;

            overflow-wrap: anywhere;

        }

        .progress-track {

            height: 10px;

            background: #e8eaed;

            border-radius: 10px;

            overflow: hidden;

            margin-top: 12px;

        }

        .progress-bar {

            height: 100%;

            border-radius: 10px;

            transition: width 0.3s;

        }

        /* ==================================================
           REQUEST HISTORY TABLE
           ================================================== */

        .history {

            margin-top: 28px;

        }

        .table-wrapper {

            overflow-x: auto;

        }

        table {

            width: 100%;

            border-collapse: collapse;

            font-size: 13px;

        }

        th, td {

            text-align: left;

            padding: 14px 12px;

            border-bottom: 1px solid var(--border);

            white-space: nowrap;

        }

        th {

            background: #f8f9fa;

            color: var(--secondary);

            font-size: 11px;
            font-weight: 600;

            text-transform: uppercase;

        }

        .current-row {

            background: var(--server-light);

            color: var(--server-color);

            font-weight: 600;

        }

        .history-dot {

            display: inline-block;

            width: 9px;
            height: 9px;

            border-radius: 50%;

            margin-right: 8px;

        }

        /* ==================================================
           FOOTER
           ================================================== */

        footer {

            display: flex;

            justify-content: space-between;

            flex-wrap: wrap;

            gap: 12px;

            margin-top: 32px;
            padding-top: 20px;

            border-top: 1px solid var(--border);

            color: var(--secondary);

            font-size: 12px;

        }

        .terraform {

            color: #7b42bc;

            font-weight: 600;

        }

        /* ==================================================
           RESPONSIVE DESIGN
           ================================================== */

        @media (max-width: 1000px) {

            .grid {

                grid-template-columns:
                    repeat(2, minmax(0, 1fr));

            }

        }

        @media (max-width: 650px) {

            .sidebar {
                display: none;
            }

            main {
                padding: 20px;
            }

            .grid {
                grid-template-columns: 1fr;
            }

            .navbar {
                padding: 0 16px;
            }

            .brand {
                font-size: 16px;
            }

            .nav-region {
                display: none;
            }

            .instance-card {
                padding: 20px;
            }

            .request-button,
            .reset-button {

                width: 100%;

            }

        }

        @media (prefers-reduced-motion: reduce) {

            * {

                animation: none !important;
                transition: none !important;

            }

        }

    </style>

</head>

<body>

    <!-- TOP NAVIGATION -->

    <header class="navbar">

        <div class="brand">

            <span>&#9729;</span>

            ZeroClickInfraDeploy

        </div>

        <div class="nav-region">

            Amazon Web Services &nbsp; | &nbsp; $REGION

        </div>

    </header>

    <div class="layout">

        <!-- SIDEBAR -->

        <aside class="sidebar">

            <div class="sidebar-title">
                Infrastructure
            </div>

            <div class="nav-item active">

                <span class="nav-icon">&#9638;</span>
                Compute

            </div>

            <div class="nav-item">

                <span class="nav-icon">&#9678;</span>
                Network

            </div>

            <div class="nav-item">

                <span class="nav-icon">&#9672;</span>
                Security

            </div>

            <div class="nav-item">

                <span class="nav-icon">&#8644;</span>
                Load Balancing

            </div>

            <div class="nav-item">

                <span class="nav-icon">&#8767;</span>
                Monitoring

            </div>

        </aside>

        <!-- MAIN DASHBOARD -->

        <main>

            <div class="breadcrumb">

                Compute / EC2 / Instance overview

            </div>

            <div class="page-header">

                <h1>Instance overview</h1>

                <div class="status">

                    <span class="status-dot"></span>

                    Online

                </div>

            </div>

            <p class="subtitle">

                Amazon Web Services &middot;
                Elastic Compute Cloud

            </p>

            <!-- CURRENT RESPONDING INSTANCE -->

            <section class="instance-card">

                <div class="instance-card-header">

                    <div class="request-label">

                        Current request served by

                    </div>

                    <div class="serving-badge">

                        SERVING REQUEST

                    </div>

                </div>

                <div class="instance-name"
                     id="instance-name">

                    $INSTANCE_NAME_HTML

                </div>

                <div class="server-label">

                    Application Server &nbsp; | &nbsp;
                    $AVAILABILITY_ZONE

                </div>

            </section>

            <!-- INSTANCE METADATA -->

            <section class="grid">

                <div class="card highlight-card">

                    <div class="card-icon">ID</div>

                    <div class="label">Instance ID</div>

                    <div class="value instance-id"
                         id="instance-id">

                        $INSTANCE_ID

                    </div>

                </div>

                <div class="card">

                    <div class="card-icon">CPU</div>

                    <div class="label">Instance type</div>

                    <div class="value">

                        $INSTANCE_TYPE

                    </div>

                </div>

                <div class="card">

                    <div class="card-icon">REG</div>

                    <div class="label">Region</div>

                    <div class="value">

                        $REGION

                    </div>

                </div>

                <div class="card highlight-card">

                    <div class="card-icon">AZ</div>

                    <div class="label">Availability zone</div>

                    <div class="value"
                         id="availability-zone">

                        $AVAILABILITY_ZONE

                    </div>

                </div>

                <div class="card highlight-card">

                    <div class="card-icon">IP</div>

                    <div class="label">Private IPv4 address</div>

                    <div class="value"
                         id="private-ip">

                        $PRIVATE_IP

                    </div>

                </div>

                <div class="card">

                    <div class="card-icon">HTTP</div>

                    <div class="label">Web server</div>

                    <div class="value">

                        Apache HTTP

                    </div>

                </div>

            </section>

            <!-- RESPONSE STATUS -->

            <div class="success-banner">

                <span>&#10003;</span>

                Application server is responding successfully.

            </div>

            <!-- LOAD BALANCER VERIFICATION -->

            <section class="request-panel">

                <h3>Load balancing verification</h3>

                <p>

                    Send a new HTTP request through the
                    Application Load Balancer to identify
                    the responding backend server.

                    Instance colors and identifiers are
                    generated dynamically.

                </p>

                <div class="button-group">

                    <button class="request-button"
                            onclick="sendRequest()">

                        &#8635; Send New Request

                    </button>

                    <button class="reset-button"
                            onclick="resetStatistics()">

                        Reset Statistics

                    </button>

                </div>

                <div class="request-time">

                    Page received at:

                    <span id="request-time"></span>

                </div>

                <!-- STATISTICS -->

                <div class="stats-grid">

                    <div class="stat-card">

                        <div class="label">

                            Observed Responses

                        </div>

                        <div class="stat-number"
                             id="total-requests">

                            0

                        </div>

                    </div>

                    <div class="stat-card">

                        <div class="label">

                            Unique Backends Observed

                        </div>

                        <div class="stat-number"
                             id="unique-servers">

                            0

                        </div>

                    </div>

                </div>

                <!-- TRAFFIC DISTRIBUTION -->

                <div class="distribution">

                    <h3>Observed traffic distribution</h3>

                    <div id="distribution-list"></div>

                </div>

                <!-- REQUEST HISTORY -->

                <div class="history">

                    <h3>Recent request history</h3>

                    <div class="table-wrapper">

                        <table>

                            <thead>

                                <tr>

                                    <th>Request</th>
                                    <th>Instance Name</th>
                                    <th>Instance ID</th>
                                    <th>Availability Zone</th>
                                    <th>Private IP</th>
                                    <th>Time</th>

                                </tr>

                            </thead>

                            <tbody id="history-body"></tbody>

                        </table>

                    </div>

                </div>

                <p>

                    Statistics represent dashboard responses
                    observed in this browser tab, not total
                    ALB traffic or target group capacity.

                </p>

            </section>

            <!-- FOOTER -->

            <footer>

                <div>

                    Provisioned with

                    <span class="terraform">

                        Terraform

                    </span>

                </div>

                <div>

                    ZeroClickInfraDeploy | AWS Infrastructure

                </div>

            </footer>

        </main>

    </div>

EOF

# ============================================================
# JAVASCRIPT
# Quoted heredoc prevents Bash variable expansion
# ============================================================

cat <<'EOF' >> /var/www/html/index.html

<script>

    const STORAGE_KEY = "zcid-alb-statistics";

    const currentServer = {

        name: document
            .getElementById("instance-name")
            .textContent.trim(),

        id: document
            .getElementById("instance-id")
            .textContent.trim(),

        az: document
            .getElementById("availability-zone")
            .textContent.trim(),

        ip: document
            .getElementById("private-ip")
            .textContent.trim(),

        color: getComputedStyle(document.documentElement)
            .getPropertyValue("--server-color").trim()

    };

    // ======================================================
    // LOAD BROWSER SESSION STATISTICS
    // ======================================================

    function loadStatistics() {

        try {

            return JSON.parse(
                sessionStorage.getItem(STORAGE_KEY)
            ) || {

                total: 0,
                servers: {},
                history: []

            };

        } catch {

            return {

                total: 0,
                servers: {},
                history: []

            };

        }

    }

    let stats = loadStatistics();

    function saveStatistics() {

        try {

            sessionStorage.setItem(
                STORAGE_KEY,
                JSON.stringify(stats)
            );

        } catch {

            // Dashboard still works without browser storage.

        }

    }

    // ======================================================
    // RECORD ACTUAL BACKEND RESPONSE
    // ======================================================

    function recordResponse() {

        stats.total++;

        if (!stats.servers[currentServer.id]) {

            stats.servers[currentServer.id] = {

                ...currentServer,
                count: 0

            };

        }

        stats.servers[currentServer.id].count++;

        stats.history.unshift({

            ...currentServer,

            request: stats.total,

            time: new Date().toLocaleTimeString()

        });

        // Keep the latest 20 history entries.

        stats.history = stats.history.slice(0, 20);

        saveStatistics();

    }

    // ======================================================
    // CREATE DOM ELEMENTS SAFELY
    // ======================================================

    function createElement(tag, className, text) {

        const element = document.createElement(tag);

        if (className) {

            element.className = className;

        }

        if (text !== undefined) {

            element.textContent = text;

        }

        return element;

    }

    // ======================================================
    // RENDER TRAFFIC DISTRIBUTION
    // ======================================================

    function renderDistribution() {

        const container =
            document.getElementById("distribution-list");

        container.replaceChildren();

        const servers = Object.values(stats.servers);

        servers.sort((a, b) => b.count - a.count);

        if (servers.length === 0) {

            container.appendChild(
                createElement("p", "", "No responses recorded.")
            );

        }

        servers.forEach(server => {

            const percentage =
                (server.count / stats.total) * 100;

            const item = createElement(
                "div",
                "distribution-item"
            );

            const header = createElement(
                "div",
                "distribution-header"
            );

            const name = createElement(
                "span",
                "distribution-name",
                server.name
            );

            name.style.color = server.color;

            const count = createElement(
                "span",
                "",
                server.count + " requests (" +
                percentage.toFixed(1) + "%)"
            );

            header.append(name, count);

            const id = createElement(
                "div",
                "distribution-id",
                server.id + " | " + server.az
            );

            const track = createElement(
                "div",
                "progress-track"
            );

            const bar = createElement(
                "div",
                "progress-bar"
            );

            bar.style.width = percentage + "%";
            bar.style.backgroundColor = server.color;

            track.appendChild(bar);

            item.append(header, id, track);

            container.appendChild(item);

        });

    }

    // ======================================================
    // RENDER REQUEST HISTORY
    // ======================================================

    function renderHistory() {

        const tbody =
            document.getElementById("history-body");

        tbody.replaceChildren();

        stats.history.forEach((entry, index) => {

            const row = document.createElement("tr");

            if (index === 0 &&
                entry.id === currentServer.id) {

                row.className = "current-row";

            }

            row.appendChild(
                createElement(
                    "td", "", "#" + entry.request
                )
            );

            const nameCell = document.createElement("td");

            const dot = createElement(
                "span",
                "history-dot"
            );

            dot.style.backgroundColor = entry.color;

            nameCell.appendChild(dot);

            nameCell.appendChild(
                document.createTextNode(entry.name)
            );

            row.appendChild(nameCell);

            row.appendChild(
                createElement("td", "", entry.id)
            );

            row.appendChild(
                createElement("td", "", entry.az)
            );

            row.appendChild(
                createElement("td", "", entry.ip)
            );

            row.appendChild(
                createElement("td", "", entry.time)
            );

            tbody.appendChild(row);

        });

    }

    // ======================================================
    // UPDATE DASHBOARD
    // ======================================================

    function renderDashboard() {

        document.getElementById(
            "total-requests"
        ).textContent = stats.total;

        document.getElementById(
            "unique-servers"
        ).textContent =
            Object.keys(stats.servers).length;

        renderDistribution();

        renderHistory();

    }

    // ======================================================
    // SEND NEW HTTP REQUEST
    // ======================================================

    function sendRequest() {

        window.location.replace(
            "/?request=" + Date.now() +
            "-" + Math.random().toString(36).slice(2)
        );

    }

    // ======================================================
    // RESET BROWSER STATISTICS
    // ======================================================

    function resetStatistics() {

        stats = {

            total: 0,
            servers: {},
            history: []

        };

        saveStatistics();

        renderDashboard();

    }

    // ======================================================
    // INITIALIZE DASHBOARD
    // ======================================================

    document.getElementById(
        "request-time"
    ).textContent = new Date().toLocaleString();

    const navigation =
        performance.getEntriesByType("navigation")[0];

    if (!navigation ||
        navigation.type !== "back_forward") {

        recordResponse();

    }

    renderDashboard();

</script>

</body>

</html>

EOF

# ============================================================
# ALB HEALTH CHECK ENDPOINT
# ============================================================

printf 'OK\n' > /var/www/html/health

# ============================================================
# INSTANCE IDENTIFICATION ENDPOINT
# ============================================================

printf '%s\n' "$INSTANCE_ID" \
    > /var/www/html/instance-id

# ============================================================
# DISABLE HTTP CACHING
# ============================================================

if [ "$WEB_SERVICE" = "apache2" ]; then

    a2enmod headers

    cat <<'EOF' > /etc/apache2/conf-available/no-cache.conf
<Directory "/var/www/html">

    Header always set Cache-Control "no-store, no-cache, must-revalidate, max-age=0"
    Header always set Pragma "no-cache"
    Header always set Expires "0"

</Directory>
EOF

    a2enconf no-cache

    apache2ctl configtest

else

    cat <<'EOF' > /etc/httpd/conf.d/no-cache.conf
<Directory "/var/www/html">

    Header always set Cache-Control "no-store, no-cache, must-revalidate, max-age=0"
    Header always set Pragma "no-cache"
    Header always set Expires "0"

</Directory>
EOF

    httpd -t

fi

# ============================================================
# START AND ENABLE WEB SERVER
# ============================================================

systemctl enable "$WEB_SERVICE"
systemctl restart "$WEB_SERVICE"

# ============================================================
# VERIFY LOCAL WEB SERVER
# ============================================================

curl -fsS \
    --retry 5 \
    --retry-connrefused \
    http://127.0.0.1/health

# ============================================================
# DEPLOYMENT SUMMARY
# ============================================================

echo "================================================"
echo "ZeroClickInfraDeploy - Deployment Completed"
echo "================================================"

echo "Instance Name : $INSTANCE_NAME"
echo "Instance ID   : $INSTANCE_ID"
echo "Instance Type : $INSTANCE_TYPE"
echo "Region        : $REGION"
echo "AZ            : $AVAILABILITY_ZONE"
echo "Private IP    : $PRIVATE_IP"
echo "Web Server    : $WEB_SERVICE"
echo "Theme Color   : $THEME_COLOR"
echo "Health Check  : /health"
echo "Instance ID   : /instance-id"

echo "================================================"
