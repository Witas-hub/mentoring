// Menu mobilne
const toggle = document.getElementById('navToggle');
const links = document.getElementById('navLinks');

function setMenu(open) {
  links.classList.toggle('open', open);
  toggle.classList.toggle('open', open);
  toggle.setAttribute('aria-expanded', open);
  toggle.setAttribute('aria-label', open ? 'Zamknij menu' : 'Otwórz menu');
}

toggle.addEventListener('click', () => {
  const open = !links.classList.contains('open');
  setMenu(open);
  if (open) links.querySelector('a').focus();
});

// Kliknięcie w link zamyka menu
links.querySelectorAll('a').forEach(a => a.addEventListener('click', () => setMenu(false)));

// Escape zamyka menu i wraca na przycisk
document.addEventListener('keydown', e => {
  if (e.key === 'Escape' && links.classList.contains('open')) {
    setMenu(false);
    toggle.focus();
  }
});

// Animacja pojawiania się sekcji
const items = document.querySelectorAll('.card, .steps li, .price, .about__text, .about__photo');
items.forEach(el => el.classList.add('reveal'));

const observer = new IntersectionObserver(entries => {
  entries.forEach(e => {
    if (e.isIntersecting) {
      e.target.classList.add('visible');
      observer.unobserve(e.target);
    }
  });
}, { threshold: 0.15 });

items.forEach(el => observer.observe(el));

// Rok w stopce
document.getElementById('year').textContent = new Date().getFullYear();
