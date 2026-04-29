// MenuAyam — Main JS
document.addEventListener('DOMContentLoaded', () => {
    // Auto-dismiss flash messages after 4s
    document.querySelectorAll('.flash').forEach(el => {
        setTimeout(() => el.remove(), 4000);
    });

    // Mobile nav toggle
    const toggle = document.querySelector('.nav-toggle');
    const links = document.querySelector('.nav-links');
    if (toggle && links) {
        toggle.addEventListener('click', () => {
            links.style.display = links.style.display === 'flex' ? 'none' : 'flex';
        });
    }
});

function toggleNav() {
    const links = document.querySelector('.nav-links');
    if (links) {
        links.style.display = links.style.display === 'flex' ? 'none' : 'flex';
    }
}
