// ============================================
// MatrasPoint — script.js
// ============================================

document.addEventListener('DOMContentLoaded', () => {

    // ---- Dynamic copyright year ----
    const yearEl = document.getElementById('currentYear');
    if (yearEl) yearEl.textContent = new Date().getFullYear();

    // ---- Fade-in on scroll (IntersectionObserver) ----
    const fadeObserver = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                entry.target.classList.add('visible');
            }
        });
    }, { threshold: 0.1 });

    document.querySelectorAll('.fade-in').forEach(el => fadeObserver.observe(el));

    // ---- Header scroll effect ----
    const header = document.querySelector('.header');
    if (header) {
        window.addEventListener('scroll', () => {
            if (window.scrollY > 20) {
                header.classList.add('scrolled');
            } else {
                header.classList.remove('scrolled');
            }
        });
    }

    // ---- Mobile burger menu ----
    const menuToggle = document.querySelector('.menu-toggle');
    const navList = document.querySelector('.nav-list');

    if (menuToggle && navList) {
        menuToggle.addEventListener('click', () => {
            menuToggle.classList.toggle('active');
            navList.classList.toggle('active');
            document.body.classList.toggle('menu-open');
        });

        // Close menu when clicking a link
        navList.querySelectorAll('a').forEach(link => {
            link.addEventListener('click', () => {
                menuToggle.classList.remove('active');
                navList.classList.remove('active');
                document.body.classList.remove('menu-open');
            });
        });
    }

    // ---- Smooth scroll for anchor links ----
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function (e) {
            e.preventDefault();
            const target = document.querySelector(this.getAttribute('href'));
            if (target) {
                target.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        });
    });

    // ---- Modal ----
    const modalOverlay = document.getElementById('modalOverlay');
    const quickOrderModal = document.getElementById('quick-order-modal');

    function openModal() {
        if (modalOverlay && quickOrderModal) {
            modalOverlay.classList.add('active');
            quickOrderModal.classList.add('active');
            document.body.style.overflow = 'hidden';
        }
    }

    function closeModal() {
        if (modalOverlay && quickOrderModal) {
            modalOverlay.classList.remove('active');
            quickOrderModal.classList.remove('active');
            document.body.style.overflow = '';
        }
    }

    document.querySelectorAll('.open-modal').forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.preventDefault();
            openModal();
        });
    });

    const modalClose = document.querySelector('.modal-close');
    if (modalClose) modalClose.addEventListener('click', closeModal);

    if (modalOverlay) {
        modalOverlay.addEventListener('click', (e) => {
            if (e.target === modalOverlay) closeModal();
        });
    }

    // Close modal on Escape key
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') closeModal();
    });

    // ---- CRM: send lead to email via PHP ----
    function sendToCRM(formData, formType) {
        const leadData = {
            formType: formType,
            name: formData.name,
            phone: formData.phone,
            message: formData.message || '',
            source: window.location.href,
            timestamp: new Date().toISOString()
        };

        fetch('/send_email.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(leadData)
        })
            .then(res => {
                if (!res.ok) throw new Error('Ошибка отправки');
                return res.json();
            })
            .then(data => {
                if (!data.success) console.error('Ошибка:', data.error);
            })
            .catch(err => {
                console.error('Ошибка отправки:', err);
                // Fallback: save to localStorage for later retry
                try {
                    const pending = JSON.parse(localStorage.getItem('pendingLeads') || '[]');
                    pending.push(leadData);
                    localStorage.setItem('pendingLeads', JSON.stringify(pending));
                } catch (_) { /* ignore */ }
            });
    }

    // ---- Universal form handler ----
    function handleFormSubmit(form, formType, successMsg) {
        form.addEventListener('submit', function (e) {
            e.preventDefault();

            const formData = {
                name: form.querySelector('input[name="name"]')?.value || '',
                phone: form.querySelector('input[name="phone"]')?.value || '',
                message: form.querySelector('textarea[name="message"]')?.value || ''
            };

            if (!formData.phone || formData.phone.length < 10) {
                alert('Пожалуйста, введите корректный номер телефона');
                return;
            }

            sendToCRM(formData, formType);
            alert(successMsg || 'Спасибо! Ваша заявка принята. Мы свяжемся с вами в ближайшее время.');

            if (form.closest('.modal')) closeModal();
            form.reset();
        });
    }

    // ---- Initialize forms ----
    const ctaForm = document.getElementById('ctaForm');
    if (ctaForm) {
        handleFormSubmit(ctaForm, 'cta_form', 'Спасибо! Наш специалист свяжется с вами в течение 5 минут.');
    }

    const quickOrderForm = document.getElementById('quickOrderForm');
    if (quickOrderForm) {
        handleFormSubmit(quickOrderForm, 'quick_order', 'Спасибо! Мы отправим прайс-лист на вашу почту в течение 5 минут.');
    }

    // ---- Phone Mask (IMask) ----
    document.querySelectorAll('input[type="tel"]').forEach(input => {
        IMask(input, {
            mask: '+{7} (000) 000-00-00'
        });
    });
});
