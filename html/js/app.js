// ==========================================
// SH-CRAFTING | Main App JS
// ==========================================

let currentUI = null;
let craftingData = null;
let selectedRecipe = null;
let currentCategory = 'all';
let playerInfo = null;

// ==========================================
// NUI MESSAGE HANDLER
// ==========================================

window.addEventListener('message', function(event) {
    const data = event.data;

    switch (data.action) {
        case 'openVendor':
            openVendor(data.data);
            break;
        case 'openCrafting':
            openCrafting(data.data);
            break;
        case 'openAdmin':
            openAdmin(data.data);
            break;
        case 'craftComplete':
            onCraftComplete(data.data);
            break;
        case 'levelUp':
            onLevelUp(data.data);
            break;
        case 'updateXP':
            onUpdateXP(data.data);
            break;
    }
});

// ==========================================
// KEYBOARD HANDLER
// ==========================================

document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        closeUI();
    }
});

// ==========================================
// CLOSE UI
// ==========================================

function closeUI() {
    document.querySelectorAll('.ui-container').forEach(el => el.classList.add('hidden'));
    currentUI = null;
    selectedRecipe = null;
    fetch('https://sh-crafting/closeUI', { method: 'POST', body: JSON.stringify({}) });
}

// ==========================================
// VENDOR
// ==========================================

function openVendor(data) {
    closeAllPanels();
    document.getElementById('bench-price').textContent = data.price.toLocaleString();
    document.getElementById('vendor-container').classList.remove('hidden');
    currentUI = 'vendor';
}

function purchaseBench() {
    fetch('https://sh-crafting/purchaseBench', {
        method: 'POST',
        body: JSON.stringify({}),
    });
}

// ==========================================
// CRAFTING
// ==========================================

function openCrafting(data) {
    closeAllPanels();
    craftingData = data;
    playerInfo = data.playerInfo;

    // Set bench info
    document.getElementById('bench-type-icon').className = data.benchIcon;
    document.getElementById('bench-type-label').textContent = data.benchLabel;

    // Update sidebar level
    updateSidebarLevel(playerInfo);

    // Build category filter
    buildCategoryFilter(data.recipes);

    // Build recipes grid
    buildRecipesGrid(data.recipes);

    // Build levels timeline
    buildLevelsTimeline(playerInfo);

    // Reset detail panel
    resetDetailPanel();

    // Reset tabs
    switchTab('crafting');

    document.getElementById('crafting-container').classList.remove('hidden');
    currentUI = 'crafting';
}

function updateSidebarLevel(info) {
    document.getElementById('sidebar-level').textContent = info.level;
    document.getElementById('sidebar-xp').textContent = info.xp;
    document.getElementById('sidebar-xp-needed').textContent = info.xpNeeded;

    const percent = info.xpNeeded > 0 ? (info.xp / info.xpNeeded) * 100 : 0;
    document.getElementById('sidebar-xp-bar').style.width = percent + '%';

    // Update profile tab too
    document.getElementById('profile-name').textContent = info.name;
    document.getElementById('profile-citizenid').textContent = info.citizenid;
    document.getElementById('profile-level').textContent = info.level;
    document.getElementById('profile-xp').textContent = info.xp;
    document.getElementById('profile-crafted').textContent = info.totalCrafted;
    document.getElementById('profile-multiplier').textContent = info.xpMultiplier + 'x';

    document.getElementById('profile-xp-bar').style.width = percent + '%';
    document.getElementById('profile-xp-text').textContent = Math.round(percent) + '%';
    document.getElementById('profile-current-lvl').textContent = info.level;
    document.getElementById('profile-next-lvl').textContent = info.level + 1;
}

function buildCategoryFilter(recipes) {
    const container = document.getElementById('category-filter');
    const categories = new Set();

    recipes.forEach(r => categories.add(r.category));

    let html = `
        <button class="category-btn active" data-category="all" onclick="filterCategory('all')">
            <i class="fa-solid fa-border-all"></i>
            <span>All</span>
        </button>
    `;

    categories.forEach(cat => {
        const recipe = recipes.find(r => r.category === cat);
        if (recipe) {
            html += `
                <button class="category-btn" data-category="${cat}" onclick="filterCategory('${cat}')">
                    <i class="${recipe.categoryIcon}"></i>
                    <span>${recipe.categoryLabel}</span>
                </button>
            `;
        }
    });

    container.innerHTML = html;
}

function filterCategory(category) {
    currentCategory = category;

    // Update active button
    document.querySelectorAll('.category-btn').forEach(btn => {
        btn.classList.toggle('active', btn.dataset.category === category);
    });

    // Filter recipes
    document.querySelectorAll('.recipe-card').forEach(card => {
        if (category === 'all' || card.dataset.category === category) {
            card.style.display = '';
        } else {
            card.style.display = 'none';
        }
    });
}

function buildRecipesGrid(recipes) {
    const grid = document.getElementById('recipes-grid');
    let html = '';

    recipes.forEach(recipe => {
        const locked = !recipe.meetsLevel;
        const iconClass = getRecipeIcon(recipe.category);

        html += `
            <div class="recipe-card ${locked ? 'locked' : ''}" 
                 data-recipe-id="${recipe.id}" 
                 data-category="${recipe.category}"
                 onclick="${locked ? '' : `selectRecipe('${recipe.id}')`}">
                <div class="recipe-card-icon">
                    <i class="${iconClass}"></i>
                </div>
                <h4>${recipe.name}</h4>
                <div class="recipe-card-meta">
                    <span><i class="fa-solid fa-clock"></i> ${recipe.duration}s</span>
                    <span><i class="fa-solid fa-bolt"></i> +${recipe.xp} XP</span>
                </div>
                ${locked ? `<span class="lock-badge"><i class="fa-solid fa-lock"></i> Lvl ${recipe.requiredLevel}</span>` : ''}
                ${!locked && recipe.hasIngredients ? '<i class="fa-solid fa-check-circle has-materials"></i>' : ''}
            </div>
        `;
    });

    grid.innerHTML = html;
}

function getRecipeIcon(category) {
    const icons = {
        'materials': 'fa-solid fa-cubes',
        'tools': 'fa-solid fa-wrench',
        'basic_weapons': 'fa-solid fa-shield',
        'weapons': 'fa-solid fa-gun',
        'ammo': 'fa-solid fa-bullseye',
        'attachments': 'fa-solid fa-crosshairs',
        'electronics': 'fa-solid fa-microchip',
        'gadgets': 'fa-solid fa-mobile-screen',
        'hacking_tools': 'fa-solid fa-terminal',
        'chemicals': 'fa-solid fa-flask-vial',
        'medicine': 'fa-solid fa-pills',
        'drugs': 'fa-solid fa-cannabis',
    };
    return icons[category] || 'fa-solid fa-cube';
}

function selectRecipe(recipeId) {
    const recipe = craftingData.recipes.find(r => r.id === recipeId);
    if (!recipe) return;

    selectedRecipe = recipe;

    // Update selected state
    document.querySelectorAll('.recipe-card').forEach(card => {
        card.classList.toggle('selected', card.dataset.recipeId === recipeId);
    });

    // Show detail panel
    document.querySelector('.detail-placeholder').classList.add('hidden');
    document.getElementById('detail-content').classList.remove('hidden');

    // Fill detail info
    document.getElementById('model-icon').className = 'fa-solid fa-cube model-3d-icon';
    document.getElementById('preview-category').textContent = recipe.categoryLabel;
    document.getElementById('detail-name').textContent = recipe.name;
    document.getElementById('detail-description').textContent = recipe.description;
    document.getElementById('detail-duration').textContent = recipe.duration;
    document.getElementById('detail-xp').textContent = recipe.xp;
    document.getElementById('detail-amount').textContent = recipe.amount;
    document.getElementById('detail-level').textContent = recipe.requiredLevel;

    // Build ingredients list
    let ingredientsHtml = '';
    recipe.ingredients.forEach(ing => {
        const has = true; // We don't have exact count on client, server validates
        ingredientsHtml += `
            <div class="ingredient-item ${has ? 'has' : 'missing'}">
                <span class="ingredient-name">${ing.label}</span>
                <span class="ingredient-amount">x${ing.amount}</span>
            </div>
        `;
    });
    document.getElementById('detail-ingredients').innerHTML = ingredientsHtml;

    // Update craft button
    const craftBtn = document.getElementById('craft-btn');
    if (!recipe.meetsLevel) {
        craftBtn.disabled = true;
        craftBtn.innerHTML = '<i class="fa-solid fa-lock"></i> LEVEL ' + recipe.requiredLevel + ' REQUIRED';
    } else if (!recipe.hasIngredients) {
        craftBtn.disabled = true;
        craftBtn.innerHTML = '<i class="fa-solid fa-xmark"></i> MISSING MATERIALS';
    } else {
        craftBtn.disabled = false;
        craftBtn.innerHTML = '<i class="fa-solid fa-hammer"></i> CRAFT ITEM';
    }
}

function resetDetailPanel() {
    document.querySelector('.detail-placeholder').classList.remove('hidden');
    document.getElementById('detail-content').classList.add('hidden');
    selectedRecipe = null;
}

// ==========================================
// TABS
// ==========================================

function switchTab(tab) {
    // Update tab buttons
    document.querySelectorAll('.tab-btn').forEach(btn => {
        btn.classList.toggle('active', btn.dataset.tab === tab);
    });

    // Update tab content
    document.querySelectorAll('.tab-content').forEach(content => {
        content.classList.toggle('active', content.id === 'tab-' + tab);
    });

    // Show/hide category filter
    const catFilter = document.getElementById('category-filter');
    if (tab === 'crafting') {
        catFilter.style.display = '';
    } else {
        catFilter.style.display = 'none';
    }
}

// ==========================================
// LEVELS TIMELINE
// ==========================================

function buildLevelsTimeline(info) {
    const container = document.getElementById('levels-timeline');
    let html = '';

    if (info.rewards) {
        const sortedLevels = Object.keys(info.rewards).map(Number).sort((a, b) => a - b);

        sortedLevels.forEach(level => {
            const reward = info.rewards[level];
            const unlocked = info.level >= level;
            const current = info.level === level - 1;

            html += `
                <div class="level-reward-item ${unlocked ? 'unlocked' : ''} ${current ? 'current' : ''}">
                    <div class="level-badge">${level}</div>
                    <div class="level-reward-info">
                        <h4>Level ${level}</h4>
                        <p>${reward.label}</p>
                    </div>
                    ${unlocked ? '<i class="fa-solid fa-check-circle level-check"></i>' : ''}
                </div>
            `;
        });
    }

    container.innerHTML = html || '<p style="color: var(--text-dim); text-align: center; padding: 20px;">No rewards configured</p>';
}

// ==========================================
// HELPERS
// ==========================================

function closeAllPanels() {
    document.querySelectorAll('.ui-container').forEach(el => el.classList.add('hidden'));
}
