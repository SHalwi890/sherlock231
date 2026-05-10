// ==========================================
// SH-CRAFTING | Admin JS
// ==========================================

let adminData = null;

// ==========================================
// OPEN ADMIN PANEL
// ==========================================

function openAdmin(data) {
    closeAllPanels();
    adminData = data;

    // Populate overview stats
    document.getElementById('admin-total-players').textContent = data.stats.totalPlayers;
    document.getElementById('admin-total-benches').textContent = data.stats.totalBenches;
    document.getElementById('admin-total-crafted').textContent = data.stats.totalCrafted;
    document.getElementById('admin-avg-level').textContent = data.stats.avgLevel;

    // Populate players table
    populatePlayersTable(data.players);

    // Populate benches table
    populateBenchesTable(data.benches);

    // Populate history table
    populateHistoryTable(data.history);

    // Set XP mode buttons
    updateXPModeButtons(data.settings.xp_mode || 'normal');

    // Set crafting toggle
    const craftingToggle = document.getElementById('crafting-toggle');
    const isEnabled = data.settings.crafting_enabled !== 'false';
    craftingToggle.checked = isEnabled;
    document.getElementById('crafting-status-text').textContent = isEnabled ? 'Enabled' : 'Disabled';

    // Reset to overview tab
    switchAdminTab('admin-overview');

    document.getElementById('admin-container').classList.remove('hidden');
    currentUI = 'admin';
}

// ==========================================
// ADMIN TABS
// ==========================================

function switchAdminTab(tab) {
    document.querySelectorAll('.admin-tab-btn').forEach(btn => {
        btn.classList.toggle('active', btn.dataset.tab === tab);
    });

    document.querySelectorAll('.admin-tab-content').forEach(content => {
        content.classList.toggle('active', content.id === tab);
    });
}

// ==========================================
// PLAYERS TABLE
// ==========================================

function populatePlayersTable(players) {
    const tbody = document.getElementById('admin-players-tbody');
    let html = '';

    if (!players || players.length === 0) {
        html = '<tr><td colspan="5" style="text-align: center; color: var(--text-dim);">No players found</td></tr>';
    } else {
        players.forEach(player => {
            html += `
                <tr>
                    <td>${player.citizenid}</td>
                    <td>${player.level}</td>
                    <td>${player.xp}</td>
                    <td>${player.total_crafted}</td>
                    <td>
                        <button class="admin-action-btn" onclick="editPlayerLevel('${player.citizenid}', ${player.level})">
                            <i class="fa-solid fa-pen"></i> Level
                        </button>
                        <button class="admin-action-btn danger" onclick="resetPlayerData('${player.citizenid}')">
                            <i class="fa-solid fa-rotate-left"></i> Reset
                        </button>
                    </td>
                </tr>
            `;
        });
    }

    tbody.innerHTML = html;
}

// ==========================================
// BENCHES TABLE
// ==========================================

function populateBenchesTable(benches) {
    const tbody = document.getElementById('admin-benches-tbody');
    let html = '';

    if (!benches || benches.length === 0) {
        html = '<tr><td colspan="5" style="text-align: center; color: var(--text-dim);">No active benches</td></tr>';
    } else {
        benches.forEach(bench => {
            const location = `${bench.coords_x.toFixed(1)}, ${bench.coords_y.toFixed(1)}, ${bench.coords_z.toFixed(1)}`;
            html += `
                <tr>
                    <td>${bench.bench_id}</td>
                    <td>${bench.bench_type}</td>
                    <td>${bench.owner_citizenid}</td>
                    <td>${location}</td>
                    <td>
                        <button class="admin-action-btn" onclick="teleportToBench('${bench.bench_id}')">
                            <i class="fa-solid fa-location-arrow"></i> TP
                        </button>
                        <button class="admin-action-btn danger" onclick="deleteBench('${bench.bench_id}')">
                            <i class="fa-solid fa-trash"></i> Delete
                        </button>
                    </td>
                </tr>
            `;
        });
    }

    tbody.innerHTML = html;
}

// ==========================================
// HISTORY TABLE
// ==========================================

function populateHistoryTable(history) {
    const tbody = document.getElementById('admin-history-tbody');
    let html = '';

    if (!history || history.length === 0) {
        html = '<tr><td colspan="4" style="text-align: center; color: var(--text-dim);">No crafting history</td></tr>';
    } else {
        history.forEach(entry => {
            const date = new Date(entry.crafted_at).toLocaleString();
            html += `
                <tr>
                    <td>${entry.citizenid}</td>
                    <td>${entry.recipe_id}</td>
                    <td>+${entry.xp_earned} XP</td>
                    <td>${date}</td>
                </tr>
            `;
        });
    }

    tbody.innerHTML = html;
}

// ==========================================
// XP MODE
// ==========================================

function setXPMode(mode) {
    fetch('https://sh-crafting/setXPMode', {
        method: 'POST',
        body: JSON.stringify({ mode: mode }),
    });
    updateXPModeButtons(mode);
}

function updateXPModeButtons(activeMode) {
    document.querySelectorAll('.mode-btn').forEach(btn => {
        btn.classList.toggle('active', btn.dataset.mode === activeMode);
    });
}

// ==========================================
// TOGGLE CRAFTING
// ==========================================

function toggleCrafting(enabled) {
    fetch('https://sh-crafting/toggleCrafting', {
        method: 'POST',
        body: JSON.stringify({ enabled: enabled }),
    });
    document.getElementById('crafting-status-text').textContent = enabled ? 'Enabled' : 'Disabled';
}

// ==========================================
// PLAYER ACTIONS
// ==========================================

function editPlayerLevel(citizenid, currentLevel) {
    const newLevel = prompt('Set new level for ' + citizenid + ':', currentLevel);
    if (newLevel !== null && !isNaN(newLevel) && parseInt(newLevel) > 0) {
        fetch('https://sh-crafting/setPlayerLevel', {
            method: 'POST',
            body: JSON.stringify({ citizenid: citizenid, level: parseInt(newLevel) }),
        });

        // Refresh admin data
        setTimeout(refreshAdminData, 500);
    }
}

function resetPlayerData(citizenid) {
    if (confirm('Reset all crafting data for ' + citizenid + '?')) {
        fetch('https://sh-crafting/resetPlayer', {
            method: 'POST',
            body: JSON.stringify({ citizenid: citizenid }),
        });

        setTimeout(refreshAdminData, 500);
    }
}

// ==========================================
// BENCH ACTIONS
// ==========================================

function teleportToBench(benchId) {
    fetch('https://sh-crafting/teleportToBench', {
        method: 'POST',
        body: JSON.stringify({ benchId: benchId }),
    });
}

function deleteBench(benchId) {
    if (confirm('Delete this bench?')) {
        fetch('https://sh-crafting/deleteBench', {
            method: 'POST',
            body: JSON.stringify({ benchId: benchId }),
        });

        setTimeout(refreshAdminData, 500);
    }
}

// ==========================================
// REFRESH ADMIN DATA
// ==========================================

function refreshAdminData() {
    fetch('https://sh-crafting/getAdminData', {
        method: 'POST',
        body: JSON.stringify({}),
    })
    .then(resp => resp.json())
    .then(data => {
        if (data) {
            adminData = data;
            document.getElementById('admin-total-players').textContent = data.stats.totalPlayers;
            document.getElementById('admin-total-benches').textContent = data.stats.totalBenches;
            document.getElementById('admin-total-crafted').textContent = data.stats.totalCrafted;
            document.getElementById('admin-avg-level').textContent = data.stats.avgLevel;
            populatePlayersTable(data.players);
            populateBenchesTable(data.benches);
            populateHistoryTable(data.history);
        }
    });
}
