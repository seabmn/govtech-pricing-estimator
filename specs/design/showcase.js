const state = {
    persona: 'BidManager',
    workstreams: {
        a: [],
        b: [],
        c: []
    },
    rates: {
        'Junior Dev': 450,
        'Senior Dev': 650,
        'Principal Architect': 850,
        'Delivery Manager': 750,
        'UX Designer': 600,
        'QA Tester': 500,
        'Business Analyst': 575
    }
};

function render() {
    const isViewer = state.persona === 'BidViewer';
    document.querySelectorAll('.add-button').forEach(btn => btn.style.display = isViewer ? 'none' : 'block');
    document.getElementById('read-only-notice').style.display = isViewer ? 'block' : 'none';
    document.getElementById('role-dropdown').disabled = isViewer;

    ['a', 'b', 'c'].forEach(ws => {
        const container = document.getElementById(`items-${ws}`);
        container.innerHTML = '';
        state.workstreams[ws].forEach((item, index) => {
            const div = document.createElement('div');
            div.className = 'card';
            div.draggable = !isViewer;
            div.ondragstart = (e) => e.dataTransfer.setData('text/plain', JSON.stringify({ws, index}));
            div.innerHTML = `
                <p>${item.role}: ${item.days} days</p>
                ${!isViewer ? `
                    <button onclick="changeDays('${ws}', ${index}, -1)">-</button>
                    <button onclick="changeDays('${ws}', ${index}, 1)">+</button>
                    <select onchange="moveItem('${ws}', ${index}, this.value)">
                        <option value="">Move to...</option>
                        <option value="a">A</option>
                        <option value="b">B</option>
                        <option value="c">C</option>
                    </select>
                ` : ''}
            `;
            container.appendChild(div);
        });
    });
    updateTotals();
}

function updateTotals() {
    let totalCost = 0, totalDays = 0, totalRoles = 0;
    Object.values(state.workstreams).forEach(ws => {
        ws.forEach(item => {
            totalCost += item.days * state.rates[item.role];
            totalDays += item.days;
            totalRoles++;
        });
    });
    document.getElementById('kpi-total').textContent = `\u00A3${totalCost.toLocaleString()}`;
    document.getElementById('kpi-days').textContent = totalDays;
    document.getElementById('kpi-roles').textContent = totalRoles;
}

window.changeDays = (ws, index, delta) => {
    state.workstreams[ws][index].days = Math.max(0, state.workstreams[ws][index].days + delta);
    render();
};

window.moveItem = (fromWs, index, toWs) => {
    if (!toWs || fromWs === toWs) return;
    const item = state.workstreams[fromWs].splice(index, 1)[0];
    state.workstreams[toWs].push(item);
    render();
};

document.querySelectorAll('.column').forEach(col => {
    col.ondragover = (e) => e.preventDefault();
    col.ondrop = (e) => {
        e.preventDefault();
        const data = JSON.parse(e.dataTransfer.getData('text/plain'));
        const toWs = col.id.split('-')[1];
        window.moveItem(data.ws, data.index, toWs);
    };
});

document.getElementById('persona-switcher').addEventListener('change', (e) => {
    state.persona = e.target.value;
    render();
});

document.querySelectorAll('.add-button').forEach(btn => {
    btn.addEventListener('click', (e) => {
        const ws = e.target.dataset.workstream;
        const role = document.getElementById('role-dropdown').value;
        state.workstreams[ws].push({ role, days: 1 });
        render();
    });
});

document.getElementById('btn-mobile').addEventListener('click', () => document.getElementById('viewport').classList.add('mobile-view'));
document.getElementById('btn-desktop').addEventListener('click', () => document.getElementById('viewport').classList.remove('mobile-view'));

render();
