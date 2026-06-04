<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Staff Support Panel</title>
<style>
*, *::before, *::after {
    margin: 0; padding: 0; box-sizing: border-box;
    font-family: 'Segoe UI', sans-serif;
}
body {
    background: #f1f5f9;
    display: flex;
    height: 100vh;
    overflow: hidden;
}

/* ── LEFT: ticket list ── */
.ticket-list {
    width: 320px; min-width: 260px;
    background: #1e293b; color: white;
    display: flex; flex-direction: column; overflow: hidden;
}
.ticket-list-header {
    padding: 18px 20px; background: #0f172a;
    font-size: 16px; font-weight: 700;
    display: flex; justify-content: space-between; align-items: center;
    flex-shrink: 0;
}
.ticket-list-header .badge {
    background: #ef4444; font-size: 11px;
    padding: 3px 8px; border-radius: 20px; font-weight: 700;
}
.ticket-scroll { flex: 1; overflow-y: auto; padding: 10px; }
.ticket-item {
    padding: 14px; border-radius: 10px; margin-bottom: 8px;
    cursor: pointer; background: rgba(255,255,255,0.05);
    border: 1px solid rgba(255,255,255,0.07); transition: 0.2s;
}
.ticket-item:hover, .ticket-item.active {
    background: rgba(59,130,246,0.2);
    border-color: rgba(59,130,246,0.4);
}
.ticket-item .t-order   { font-size: 14px; font-weight: 700; color: #facc15; }
.ticket-item .t-customer{ font-size: 12px; color: #94a3b8; margin-top: 4px; }
.ticket-item .t-issue   { font-size: 12px; color: #cbd5e1; margin-top: 4px;
    white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.ticket-item .t-time    { font-size: 11px; color: #64748b; margin-top: 6px; }
.no-tickets { padding: 30px 20px; text-align: center; color: #64748b; font-size: 14px; }

/* ── RIGHT: chat area ── */
.chat-panel { flex: 1; display: flex; flex-direction: column; overflow: hidden; }
.chat-panel-header {
    padding: 16px 22px; background: #0f172a; color: white;
    display: flex; justify-content: space-between; align-items: center; flex-shrink: 0;
}
.chat-panel-header h2 { font-size: 16px; font-weight: 700; }
.chat-panel-header .meta { font-size: 12px; color: #94a3b8; margin-top: 3px; }
.ws-indicator { display: flex; align-items: center; gap: 6px; font-size: 12px; color: #94a3b8; }
.ws-dot { width: 8px; height: 8px; border-radius: 50%; background: #ef4444; }
.ws-dot.connected { background: #22c55e; }

.ticket-info-bar {
    padding: 10px 22px; background: #f8fafc;
    border-bottom: 1px solid #e2e8f0;
    display: flex; gap: 20px; flex-wrap: wrap; flex-shrink: 0;
}
.ticket-info-bar.hidden { display: none; }
.info-chip { font-size: 12px; color: #475569; }
.info-chip b { color: #0f172a; }

.chat-messages {
    flex: 1; overflow-y: auto; padding: 20px;
    display: flex; flex-direction: column; gap: 10px; background: #f1f5f9;
}
.placeholder-msg { margin: auto; text-align: center; color: #94a3b8; }
.placeholder-msg .icon { font-size: 48px; margin-bottom: 12px; }
.placeholder-msg p { font-size: 14px; }

.msg {
    padding: 10px 14px; border-radius: 12px;
    max-width: 75%; font-size: 13.5px; line-height: 1.5; word-break: break-word;
}
.msg.customer {
    background: white; color: #1e293b;
    border: 1px solid #e2e8f0; align-self: flex-start;
}
.msg.staff { background: #0284c7; color: white; align-self: flex-end; }
.msg .sender-label {
    font-size: 10px; font-weight: 700; opacity: 0.65;
    margin-bottom: 4px; text-transform: uppercase; letter-spacing: 0.5px;
}

.chat-footer {
    padding: 14px 20px; border-top: 1px solid #e2e8f0;
    background: white; display: flex; gap: 10px; align-items: center; flex-shrink: 0;
}
.chat-footer input {
    flex: 1; padding: 11px 14px;
    border: 1px solid #cbd5e1; border-radius: 8px;
    font-size: 14px; outline: none; color: #0f172a;
    background: #f8fafc; transition: 0.2s;
}
.chat-footer input:focus {
    border-color: #0284c7; background: white;
    box-shadow: 0 0 0 3px rgba(2,132,199,0.12);
}
.chat-footer input:disabled { background: #f1f5f9; cursor: not-allowed; color: #94a3b8; }
.chat-footer button {
    padding: 11px 20px; background: #0284c7; color: white;
    border: none; border-radius: 8px; font-weight: 700;
    font-size: 14px; cursor: pointer; transition: 0.2s; white-space: nowrap;
}
.chat-footer button:hover  { background: #0369a1; }
.chat-footer button:disabled { background: #94a3b8; cursor: not-allowed; }

.resolve-btn {
    padding: 8px 16px; background: #22c55e; color: white;
    border: none; border-radius: 8px; font-size: 13px; font-weight: 700;
    cursor: pointer; transition: 0.2s;
}
.resolve-btn:hover { background: #16a34a; }
</style>
</head>
<body>

<!-- ── LEFT PANE ── -->
<div class="ticket-list">
    <div class="ticket-list-header">
        <span>🚨 Open Tickets</span>
        <span class="badge" id="ticketCount">0</span>
    </div>
    <div class="ticket-scroll" id="ticketScroll">
        <div class="no-tickets" id="noTickets">Loading tickets...</div>
    </div>
</div>

<!-- ── RIGHT PANE ── -->
<div class="chat-panel">
    <div class="chat-panel-header">
        <div>
            <h2 id="chatTitle">Staff Support</h2>
            <div class="meta" id="chatMeta">Select a ticket to start chatting</div>
        </div>
        <div style="display:flex; align-items:center; gap:10px;">
            <button class="resolve-btn" id="resolveBtn" onclick="resolveTicket()" style="display:none;">
                ✅ Resolve
            </button>
            <div class="ws-indicator">
                <div class="ws-dot" id="wsDot"></div>
                <span id="wsLabel">Connecting...</span>
            </div>
        </div>
    </div>

    <div class="ticket-info-bar hidden" id="ticketInfoBar">
        <span class="info-chip"><b>Order:</b>        <span id="infoOrder">--</span></span>
        <span class="info-chip"><b>Customer:</b>     <span id="infoCustomer">--</span></span>
        <span class="info-chip"><b>Phone:</b>        <span id="infoPhone">--</span></span>
        <span class="info-chip"><b>Issue:</b>        <span id="infoIssue">--</span></span>
        <span class="info-chip"><b>Delivery Boy:</b> <span id="infoDelivery">--</span></span>
    </div>

    <div class="chat-messages" id="chatMessages">
        <div class="placeholder-msg">
            <div class="icon">💬</div>
            <p>Select a ticket from the left to begin</p>
        </div>
    </div>

    <div class="chat-footer">
        <input type="text" id="staffMsg" placeholder="Select a ticket first..." disabled
               onkeypress="if(event.key==='Enter') sendStaffReply()">
        <button id="sendBtn" onclick="sendStaffReply()" disabled>Send</button>
    </div>
</div>

<script>
// ── State ──────────────────────────────────────────────────────────────────
let activeOrderId  = "";
let activeTicketId = "";
let socket         = null;
let allTickets     = [];

// ── FIX 1: connect as STAFF by passing role=STAFF in the WS URL ───────────
function connectSocket() {
    const proto = location.protocol === "https:" ? "wss:" : "ws:";
    // role=STAFF tells the server this session receives ALL orders
    const url   = proto + "//" + location.host + "/billing_system/supportChat?role=STAFF";
    socket = new WebSocket(url);

    socket.onopen = () => {
        document.getElementById("wsDot").classList.add("connected");
        document.getElementById("wsLabel").textContent = "Connected";
        console.log("[STAFF WS] connected");
    };

    socket.onclose = () => {
        document.getElementById("wsDot").classList.remove("connected");
        document.getElementById("wsLabel").textContent = "Reconnecting...";
        console.warn("[STAFF WS] closed – retrying in 3s");
        setTimeout(connectSocket, 3000);
    };

    socket.onerror = (e) => console.error("[STAFF WS] error", e);

    socket.onmessage = (event) => {
        try {
            const data = JSON.parse(event.data);
            console.log("[STAFF WS] received", data);

            // Only render customer messages that match the currently open ticket
            if (data.sender === "CUSTOMER"
                    && String(data.order_id) === String(activeOrderId)) {
                appendMsg("customer", data.message, "Customer");
            }

            // Refresh ticket count in case a brand-new ticket arrived
            // (new tickets come via TicketManagerServlet, so we rely on the poller)
        } catch (err) {
            console.error("[STAFF WS] parse error", err);
        }
    };
}

// ── Ticket list: load + poll every 15 s ───────────────────────────────────
function loadTickets() {
    fetch("GetOpenTicketsServlet")
        .then(r => r.json())
        .then(tickets => {
            allTickets = tickets;
            renderTicketList(tickets);
        })
        .catch(err => console.error("loadTickets error:", err));
}

// ── FIX 2: store ticket data in a JS object keyed by id, NOT in onclick ──
//    This avoids the single-quote XSS / JS-injection risk entirely.
const ticketDataMap = {};

function renderTicketList(tickets) {
    const scroll = document.getElementById("ticketScroll");
    document.getElementById("ticketCount").textContent = tickets.length;

    if (!tickets || tickets.length === 0) {
        scroll.innerHTML = '<div class="no-tickets">✅ No open tickets</div>';
        return;
    }

    // Cache data safely
    tickets.forEach(t => { ticketDataMap[t.id] = t; });

    let html = "";
    tickets.forEach(t => {
        const active = (String(t.bill_id) === String(activeOrderId)) ? " active" : "";
        // FIX: use data-id attribute — NO raw values in onclick string
        html += `
        <div class="ticket-item${active}" data-id="${escHtml(String(t.id))}">
            <div class="t-order">🚨 Ticket #${escHtml(String(t.id))} &nbsp;·&nbsp; Order #${escHtml(String(t.bill_id))}</div>
            <div class="t-customer">👤 ${escHtml(t.customer_name)} &nbsp;·&nbsp; 📞 ${escHtml(t.customer_phone)}</div>
            <div class="t-issue">${escHtml(t.issue_type)}</div>
            <div class="t-time">${escHtml(t.created_at || "")}</div>
        </div>`;
    });

    scroll.innerHTML = html;

    // Attach click listeners after rendering
    scroll.querySelectorAll(".ticket-item[data-id]").forEach(el => {
        el.addEventListener("click", () => {
            const tid = el.getAttribute("data-id");
            const t   = ticketDataMap[tid];
            if (t) selectTicket(t);
        });
    });
}

function startTicketPoller() {
    loadTickets();
    setInterval(loadTickets, 15000);
}

// ── Select a ticket ───────────────────────────────────────────────────────
function selectTicket(t) {
    activeOrderId  = String(t.bill_id);
    activeTicketId = String(t.id);

    // Highlight active ticket
    document.querySelectorAll(".ticket-item").forEach(el => el.classList.remove("active"));
    const el = document.querySelector(`.ticket-item[data-id="${escHtml(String(t.id))}"]`);
    if (el) el.classList.add("active");

    // Header
    document.getElementById("chatTitle").textContent =
        "Order #" + t.bill_id + " — " + t.customer_name;
    document.getElementById("chatMeta").textContent  = "Issue: " + t.issue_type;

    // Info bar
    document.getElementById("ticketInfoBar").classList.remove("hidden");
    document.getElementById("infoOrder").textContent    = "#" + t.bill_id;
    document.getElementById("infoCustomer").textContent = t.customer_name;
    document.getElementById("infoPhone").textContent    = t.customer_phone;
    document.getElementById("infoIssue").textContent    = t.issue_type;
    document.getElementById("infoDelivery").textContent = t.staff_id || "--";

    // Resolve button
    document.getElementById("resolveBtn").style.display = "inline-block";

    // Enable input
    const inp = document.getElementById("staffMsg");
    inp.disabled    = false;
    inp.placeholder = "Reply to " + t.customer_name + "...";
    inp.focus();
    document.getElementById("sendBtn").disabled = false;

    // Load message history
    loadTicketMessages(t.id, t.bill_id);
}

// ── FIX 3: load persisted messages from DB via servlet ───────────────────
function loadTicketMessages(ticketId, billId) {
    const area = document.getElementById("chatMessages");
    area.innerHTML = '<div class="placeholder-msg"><div class="icon" style="font-size:24px">⏳</div><p>Loading messages...</p></div>';

    fetch("GetTicketMessagesServlet?ticket_id=" + encodeURIComponent(ticketId))
        .then(r => r.json())
        .then(messages => {
            area.innerHTML = "";
            if (!messages || messages.length === 0) {
                appendMsg("customer", "🎫 Ticket opened. No messages yet.", "System");
            } else {
                messages.forEach(m => {
                    const type  = m.sender === "STAFF" ? "staff"    : "customer";
                    const label = m.sender === "STAFF" ? "Staff (You)" : "Customer";
                    appendMsg(type, m.message, label);
                });
            }
        })
        .catch(() => {
            area.innerHTML = "";
            appendMsg("customer", "🎫 Ticket opened. Chat with the customer below.", "System");
        });
}

// ── Send reply via WebSocket ──────────────────────────────────────────────
function sendStaffReply() {
    if (!activeOrderId)  { alert("Please select a ticket first!"); return; }

    const input = document.getElementById("staffMsg");
    const msg   = input.value.trim();
    if (!msg) return;

    if (!socket || socket.readyState !== WebSocket.OPEN) {
        alert("WebSocket not connected. Please wait…");
        return;
    }

    const payload = {
        order_id  : activeOrderId,
        sender    : "STAFF",
        message   : msg,
        ticket_id : activeTicketId
    };

    console.log("[STAFF WS] sending", payload);
    socket.send(JSON.stringify(payload));

    // Show immediately in UI (echo from server will be ignored via dedup if needed)
    appendMsg("staff", msg, "Staff (You)");
    input.value = "";
    input.focus();
}

// ── Resolve ticket ────────────────────────────────────────────────────────
function resolveTicket() {
    if (!activeTicketId) return;
    if (!confirm("Mark Ticket #" + activeTicketId + " as RESOLVED?")) return;

    fetch("UpdateTicketServlet", {
        method  : "POST",
        headers : { "Content-Type": "application/x-www-form-urlencoded" },
        body    : "ticket_type=support&ticket_id="
                + encodeURIComponent(activeTicketId)
                + "&response=Resolved+by+staff."
    }).then(() => {
        appendMsg("staff", "✅ Ticket marked as RESOLVED.", "Staff (You)");
        document.getElementById("resolveBtn").style.display = "none";
        document.getElementById("staffMsg").disabled  = true;
        document.getElementById("sendBtn").disabled   = true;
        activeOrderId  = "";
        activeTicketId = "";
        loadTickets();
    }).catch(e => alert("Failed to resolve: " + e));
}

// ── UI helpers ─────────────────────────────────────────────────────────────
function appendMsg(type, text, label) {
    const area = document.getElementById("chatMessages");
    const ph   = area.querySelector(".placeholder-msg");
    if (ph) ph.remove();

    const div = document.createElement("div");
    div.className = "msg " + type;
    // Use textContent for safety; label is internal so escHtml is enough
    const labelEl = document.createElement("div");
    labelEl.className   = "sender-label";
    labelEl.textContent = label;
    const textEl = document.createElement("div");
    textEl.textContent  = text;
    div.appendChild(labelEl);
    div.appendChild(textEl);

    area.appendChild(div);
    area.scrollTop = area.scrollHeight;
}

function escHtml(str) {
    if (!str) return "";
    return String(str)
        .replace(/&/g,  "&amp;")
        .replace(/</g,  "&lt;")
        .replace(/>/g,  "&gt;")
        .replace(/"/g,  "&quot;")
        .replace(/'/g,  "&#x27;");
}

// ── Boot ───────────────────────────────────────────────────────────────────
connectSocket();
startTicketPoller();

// Auto-select ticket if page was opened with ?order_id=NNN from staffDashboard
(function autoSelectFromURL() {
    const params  = new URLSearchParams(location.search);
    const orderId = params.get("order_id");
    if (!orderId) return;
    // Wait for first ticket load then select matching ticket
    const interval = setInterval(() => {
        const match = allTickets.find(t => String(t.bill_id) === String(orderId));
        if (match) {
            selectTicket(match);
            clearInterval(interval);
        }
    }, 500);
    // Give up after 10 s
    setTimeout(() => clearInterval(interval), 10000);
})();
</script>
</body>
</html>
