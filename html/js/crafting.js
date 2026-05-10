// ==========================================
// SH-CRAFTING | Crafting JS
// ==========================================

let craftingInProgress = false;
let craftProgressInterval = null;

// ==========================================
// START CRAFT
// ==========================================

function startCraft() {
    if (!selectedRecipe || craftingInProgress) return;

    craftingInProgress = true;

    fetch('https://sh-crafting/craftItem', {
        method: 'POST',
        body: JSON.stringify({
            recipeId: selectedRecipe.id,
            benchId: craftingData.benchId,
        }),
    })
    .then(resp => resp.json())
    .then(result => {
        if (result.success) {
            showCraftProgress(selectedRecipe.name, result.duration);
            updateQueueBadge(result.queuePosition);

            // Disable craft button
            const craftBtn = document.getElementById('craft-btn');
            craftBtn.disabled = true;
            craftBtn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> CRAFTING...';
        } else {
            craftingInProgress = false;
        }
    })
    .catch(() => {
        craftingInProgress = false;
    });
}

// ==========================================
// CRAFT PROGRESS
// ==========================================

function showCraftProgress(itemName, duration) {
    const progressEl = document.getElementById('craft-progress');
    const ringFill = document.getElementById('progress-ring-fill');
    const percentEl = document.getElementById('progress-percent');
    const nameEl = document.getElementById('progress-item-name');

    nameEl.textContent = 'Crafting ' + itemName + '...';

    const circumference = 2 * Math.PI * 54;
    ringFill.style.strokeDasharray = circumference;
    ringFill.style.strokeDashoffset = circumference;

    progressEl.classList.remove('hidden');

    let elapsed = 0;
    const interval = 100; // Update every 100ms

    craftProgressInterval = setInterval(() => {
        elapsed += interval;
        const progress = Math.min(elapsed / (duration * 1000), 1);
        const offset = circumference * (1 - progress);

        ringFill.style.strokeDashoffset = offset;
        percentEl.textContent = Math.round(progress * 100) + '%';

        if (progress >= 1) {
            clearInterval(craftProgressInterval);
            craftProgressInterval = null;

            setTimeout(() => {
                progressEl.classList.add('hidden');
                ringFill.style.strokeDashoffset = circumference;
                percentEl.textContent = '0%';
            }, 500);
        }
    }, interval);
}

// ==========================================
// CRAFT COMPLETE
// ==========================================

function onCraftComplete(data) {
    craftingInProgress = false;

    // Hide progress
    const progressEl = document.getElementById('craft-progress');
    progressEl.classList.add('hidden');

    if (craftProgressInterval) {
        clearInterval(craftProgressInterval);
        craftProgressInterval = null;
    }

    // Re-enable craft button
    const craftBtn = document.getElementById('craft-btn');
    if (craftBtn) {
        craftBtn.disabled = false;
        craftBtn.innerHTML = '<i class="fa-solid fa-hammer"></i> CRAFT ITEM';
    }

    // Refresh recipes
    refreshRecipes();
}

// ==========================================
// LEVEL UP
// ==========================================

function onLevelUp(data) {
    // Show level up overlay
    const overlay = document.getElementById('levelup-overlay');
    document.getElementById('levelup-new-level').textContent = data.newLevel;
    overlay.classList.remove('hidden');

    // Hide after animation
    setTimeout(() => {
        overlay.classList.add('hidden');
    }, 2500);

    // Update UI
    if (playerInfo) {
        playerInfo.level = data.newLevel;
        playerInfo.xp = data.xp;
        playerInfo.xpNeeded = data.xpNeeded;
        updateSidebarLevel(playerInfo);
    }
}

// ==========================================
// UPDATE XP
// ==========================================

function onUpdateXP(data) {
    if (playerInfo) {
        playerInfo.level = data.level;
        playerInfo.xp = data.xp;
        playerInfo.xpNeeded = data.xpNeeded;
        updateSidebarLevel(playerInfo);
    }
}

// ==========================================
// QUEUE
// ==========================================

function updateQueueBadge(count) {
    const badge = document.getElementById('queue-count');
    if (count > 0) {
        badge.textContent = count;
        badge.classList.remove('hidden');
    } else {
        badge.classList.add('hidden');
    }
}

function refreshQueue() {
    fetch('https://sh-crafting/getQueue', {
        method: 'POST',
        body: JSON.stringify({}),
    })
    .then(resp => resp.json())
    .then(queue => {
        renderQueue(queue);
    });
}

function renderQueue(queue) {
    const container = document.getElementById('queue-list');
    const slotsEl = document.getElementById('queue-slots');

    const maxQueue = craftingData ? craftingData.queueMax : 5;
    slotsEl.textContent = queue.length + ' / ' + maxQueue;

    updateQueueBadge(queue.length);

    if (queue.length === 0) {
        container.innerHTML = `
            <div class="queue-empty">
                <i class="fa-solid fa-inbox"></i>
                <p>No items in queue</p>
            </div>
        `;
        return;
    }

    let html = '';
    queue.forEach(item => {
        const now = Math.floor(Date.now() / 1000);
        const elapsed = now - item.startTime;
        const remaining = Math.max(0, item.duration - elapsed);
        const progress = ((item.duration - remaining) / item.duration) * 100;

        html += `
            <div class="queue-item">
                <div class="queue-item-icon">
                    <i class="fa-solid fa-hammer"></i>
                </div>
                <div class="queue-item-info">
                    <h4>${item.recipeName}</h4>
                    <div class="queue-item-progress">
                        <div class="queue-item-progress-fill" style="width: ${progress}%"></div>
                    </div>
                </div>
                <span class="queue-item-time">${remaining}s</span>
            </div>
        `;
    });

    container.innerHTML = html;
}

// ==========================================
// REFRESH RECIPES
// ==========================================

function refreshRecipes() {
    if (!craftingData) return;

    fetch('https://sh-crafting/refreshRecipes', {
        method: 'POST',
        body: JSON.stringify({ benchType: craftingData.benchType }),
    })
    .then(resp => resp.json())
    .then(recipes => {
        craftingData.recipes = recipes;
        buildRecipesGrid(recipes);

        // Re-select if we had one selected
        if (selectedRecipe) {
            const updated = recipes.find(r => r.id === selectedRecipe.id);
            if (updated) {
                selectRecipe(updated.id);
            }
        }

        // Re-apply category filter
        if (currentCategory !== 'all') {
            filterCategory(currentCategory);
        }
    });

    // Also refresh player info
    fetch('https://sh-crafting/refreshPlayerInfo', {
        method: 'POST',
        body: JSON.stringify({}),
    })
    .then(resp => resp.json())
    .then(info => {
        if (info) {
            playerInfo = info;
            updateSidebarLevel(info);
        }
    });
}

// Auto-refresh queue when queue tab is open
setInterval(() => {
    if (currentUI === 'crafting') {
        const queueTab = document.getElementById('tab-queue');
        if (queueTab && queueTab.classList.contains('active')) {
            refreshQueue();
        }
    }
}, 2000);
