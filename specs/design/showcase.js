// specs/design/showcase.js

const SFIA_ROLES = [
    { name: 'Junior Dev', rate: 450 },
    { name: 'Senior Dev', rate: 650 },
    { name: 'Principal Architect', rate: 850 },
    { name: 'Delivery / Project Manager', rate: 750 },
    { name: 'UX Designer', rate: 600 },
    { name: 'QA Tester', rate: 500 },
    { name: 'Business Analyst', rate: 575 }
];

function init() {
    console.log("Showcase initialized.");
    // Setup persona switcher
    const roleSelect = document.getElementById('role-select');
    roleSelect.addEventListener('change', (e) => setPersona(e.target.value));
}

function toggleView(view) {
    const container = document.querySelector('.viewport-container');
    if (view === 'mobile') {
        container.classList.add('mobile-view');
    } else {
        container.classList.remove('mobile-view');
    }
}

function updateTotals(total) {
    const totalEl = document.getElementById('total-display');
    if (totalEl) {
        totalEl.textContent = `Total: \u00A3${total.toLocaleString()}`;
    }
}

// Persona Switcher (UI-15)
function setPersona(persona) {
    const isBidViewer = persona === 'BidViewer';
    const mutatingActions = document.querySelectorAll('.mutating-action');
    const readOnlyNotice = document.getElementById('read-only-notice');
    
    mutatingActions.forEach(el => {
        el.style.display = isBidViewer ? 'none' : 'block';
    });
    
    if (readOnlyNotice) {
        readOnlyNotice.style.display = isBidViewer ? 'block' : 'none';
    }
}

// Placeholder for drag-and-drop / single-tap logic
function handleDragStart(e) { console.log('Dragging:', e.target.id); }
function handleMobileTap(action) { console.log('Mobile tap action:', action); }

document.addEventListener('DOMContentLoaded', init);
