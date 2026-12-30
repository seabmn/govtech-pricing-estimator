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
    
    // UI-15: Read-Only Role UX
    document.querySelectorAll('.add-button').forEach(btn => btn.style.display = isViewer ? 'none' : 'block');
    document.querySelectorAll('.input-control').forEach(el => el.disabled = isViewer);
    
    const notice = document.getElementById('read-only-notice');
    if(notice) notice.style.display = isViewer ? 'block' : 'none';

    ['a', 'b', 'c'].forEach(ws => {
        const container = document.getElementById(`items-${ws}`);
        if(!container) return;
        container.innerHTML = '';
        
        state.workstreams[ws].forEach((item, index) => {
            const div = document.createElement('div');
            div.className = 'card';
            div.setAttribute('role', 'listitem');
            div.setAttribute('draggable', 'true');
            div.addEventListener('dragstart', (e) => e.dataTransfer.setData('text/plain', JSON.stringify({ws, index})));
            
            div.innerHTML = `
                <div style="margin-bottom: 0.5rem"><strong>${item.role}</strong></div>
                <div class="tabular-nums" style="margin-bottom: 0.5rem">${item.days} days @ \u00A3${state.rates[item.role]}</div>
                ${!isViewer ? `
                    <div style="display: flex; gap: 5px;">
                        <button class="govuk-button govuk-button--secondary" onclick="changeDays('${ws}', ${index}, -1)" aria-label="Decrease days for ${item.role}">-</button>
                        <button class="govuk-button govuk-button--secondary" onclick="changeDays('${ws}', ${index}, 1)" aria-label="Increase days for ${item.role}">+</button>
                        <select class="govuk-select" onchange="moveItem('${ws}', ${index}, this.value)" aria-label="Move ${item.role} to workstream">
                            <option value="">Move to...</option>
                            <option value="a">A</option>
                            <option value="b">B</option>
                            <option value="c">C</option>
                        </select>
                    </div>
                ` : ''}
            `;
            container.appendChild(div);
        });
    });
    updateTotals();
}

function updateTotals() {
    let subtotal = 0;
    Object.values(state.workstreams).forEach(ws => {
        ws.forEach(item => {
            subtotal += item.days * state.rates[item.role];
        });
    });
    
    const contingency = subtotal * 0.15;
    const vat = (subtotal + contingency) * 0.20;
    const grossTotal = subtotal + contingency + vat;
    
    const elSub = document.getElementById('kpi-subtotal');
    if(elSub) elSub.textContent = `\u00A3${subtotal.toLocaleString()}`;
    const elCont = document.getElementById('kpi-contingency');
    if(elCont) elCont.textContent = `\u00A3${contingency.toLocaleString()}`;
    const elVat = document.getElementById('kpi-vat');
    if(elVat) elVat.textContent = `\u00A3${vat.toLocaleString()}`;
    const elGross = document.getElementById('kpi-gross');
    if(elGross) elGross.textContent = `\u00A3${grossTotal.toLocaleString()}`;
}

window.changeDays = (ws, index, delta) => {
    state.workstreams[ws][index].days = Math.max(1, state.workstreams[ws][index].days + delta);
    render();
};

window.moveItem = (fromWs, index, toWs) => {
    if (!toWs || fromWs === toWs) return;
    const item = state.workstreams[fromWs].splice(index, 1)[0];
    state.workstreams[toWs].push(item);
    render();
};

function showAlert(message) {
    const banner = document.getElementById('notification-banner');
    if(banner) {
        banner.innerHTML = `<div class="govuk-notification-banner" role="alert"><p class="govuk-notification-banner__heading">${message}</p></div>`;
        setTimeout(() => banner.innerHTML = '', 3000);
    }
}

document.addEventListener('DOMContentLoaded', () => {
    const persona = document.getElementById('persona-switcher');
    if(persona) persona.addEventListener('change', (e) => {
        state.persona = e.target.value;
        render();
    });

    document.querySelectorAll('.add-button').forEach(btn => {
        btn.addEventListener('click', (e) => {
            const ws = e.target.dataset.workstream;
            const roleEl = document.getElementById('role-dropdown');
            if(!roleEl || !roleEl.value) {
                showAlert('Please select a role first.');
                return;
            }
            state.workstreams[ws].push({ role: roleEl.value, days: 1 });
            render();
        });
    });

    const btnMobile = document.getElementById('btn-mobile');
    if(btnMobile) btnMobile.addEventListener('click', () => {
        document.getElementById('viewport').classList.add('mobile-view');
    });

    const btnDesktop = document.getElementById('btn-desktop');
    if(btnDesktop) btnDesktop.addEventListener('click', () => {
        document.getElementById('viewport').classList.remove('mobile-view');
    });

    render();
});
