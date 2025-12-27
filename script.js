// Mobile menu toggle
const menuToggle = document.querySelector('.menu-toggle');
const navList = document.querySelector('.nav-list');

if (menuToggle) {
    menuToggle.addEventListener('click', () => {
        navList.classList.toggle('active');
    });
}

// Close menu when clicking on a link
const navLinks = document.querySelectorAll('.nav-list a');
navLinks.forEach(link => {
    link.addEventListener('click', () => {
        navList.classList.remove('active');
    });
});

// Smooth scroll for anchor links
document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function (e) {
        e.preventDefault();
        const target = document.querySelector(this.getAttribute('href'));
        if (target) {
            target.scrollIntoView({
                behavior: 'smooth',
                block: 'start'
            });
        }
    });
});

// Function to send data to CRM (Email)
function sendToCRM(formData, formType) {
    const leadData = {
        formType: formType,
        name: formData.name,
        phone: formData.phone,
        message: formData.message || '',
        source: window.location.href,
        timestamp: new Date().toISOString()
    };
    
    console.log('Отправка лида на email:', leadData);
    
    // Отправка на email через PHP скрипт
    fetch('/send_email.php', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(leadData)
    })
    .then(response => {
        if (!response.ok) {
            throw new Error('Ошибка отправки');
        }
        return response.json();
    })
    .then(data => {
        if (data.success) {
            console.log('Заявка успешно отправлена на email');
            
            // Опционально: отправка в Яндекс.Метрику или Google Analytics
            // if (typeof ym !== 'undefined') {
            //     ym(COUNTER_ID, 'reachGoal', 'form_submit');
            // }
        } else {
            console.error('Ошибка отправки:', data.error);
        }
    })
    .catch(error => {
        console.error('Ошибка отправки на email:', error);
        // Fallback: можно сохранить в localStorage для последующей отправки
        try {
            const pendingLeads = JSON.parse(localStorage.getItem('pendingLeads') || '[]');
            pendingLeads.push(leadData);
            localStorage.setItem('pendingLeads', JSON.stringify(pendingLeads));
            console.log('Заявка сохранена для последующей отправки');
        } catch (e) {
            console.error('Ошибка сохранения в localStorage:', e);
        }
    });
}

// Universal form handler
function handleFormSubmit(form, formType, successMessage) {
    form.addEventListener('submit', function(e) {
        e.preventDefault();
        
        const formData = {
            name: form.querySelector('input[name="name"]')?.value || '',
            phone: form.querySelector('input[name="phone"]')?.value || '',
            message: form.querySelector('textarea[name="message"]')?.value || ''
        };
        
        // Validate phone
        if (!formData.phone || formData.phone.length < 10) {
            alert('Пожалуйста, введите корректный номер телефона');
            return;
        }
        
        // Send to CRM
        sendToCRM(formData, formType);
        
        // Show success message
        if (successMessage) {
            alert(successMessage);
        } else {
            alert('Спасибо! Ваша заявка принята. Мы свяжемся с вами в ближайшее время.');
        }
        
        // Close modal if exists
        const modal = form.closest('.modal');
        if (modal) {
            closeModal();
        }
        
        // Close exit popup if exists
        const exitPopup = form.closest('.exit-popup');
        if (exitPopup) {
            closeExitPopup();
        }
        
        // Reset form
        form.reset();
    });
}

// Initialize all forms
const heroForm = document.getElementById('heroForm');
if (heroForm) {
    handleFormSubmit(heroForm, 'hero_form', 'Спасибо! Скидка 10% активирована. Мы перезвоним вам в течение 5 минут.');
}

const ctaForm = document.getElementById('ctaForm');
if (ctaForm) {
    handleFormSubmit(ctaForm, 'cta_form', 'Спасибо! Наш специалист свяжется с вами в течение 5 минут.');
}

const aboutForm = document.getElementById('aboutForm');
if (aboutForm) {
    handleFormSubmit(aboutForm, 'about_form', 'Спасибо! Мы перезвоним вам в ближайшее время.');
}

const contactForm = document.getElementById('contactForm');
if (contactForm) {
    handleFormSubmit(contactForm, 'contact_form', 'Спасибо! Ваше сообщение отправлено. Мы свяжемся с вами в ближайшее время.');
}

const quickOrderForm = document.getElementById('quickOrderForm');
if (quickOrderForm) {
    handleFormSubmit(quickOrderForm, 'quick_order', 'Спасибо! Ваша заявка принята. Мы свяжемся с вами в течение 5 минут.');
}

const exitForm = document.getElementById('exitForm');
if (exitForm) {
    handleFormSubmit(exitForm, 'exit_intent', 'Спасибо! Промокод на скидку 10% отправлен на ваш номер телефона.');
}

// Modal functionality
const modalOverlay = document.getElementById('modalOverlay');
const quickOrderModal = document.getElementById('quick-order-modal');

function openModal(modalId) {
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

// Open modal buttons
document.querySelectorAll('.open-modal').forEach(button => {
    button.addEventListener('click', (e) => {
        e.preventDefault();
        const modalId = button.getAttribute('data-modal');
        if (modalId === 'quick-order') {
            openModal(modalId);
        }
    });
});

// Close modal
const modalClose = document.querySelector('.modal-close');
if (modalClose) {
    modalClose.addEventListener('click', closeModal);
}

if (modalOverlay) {
    modalOverlay.addEventListener('click', (e) => {
        if (e.target === modalOverlay) {
            closeModal();
        }
    });
}

// Exit Intent Popup
const exitPopup = document.getElementById('exitPopup');
let exitIntentShown = false;

function showExitPopup() {
    if (!exitIntentShown && exitPopup) {
        exitPopup.classList.add('active');
        document.body.style.overflow = 'hidden';
        exitIntentShown = true;
    }
}

function closeExitPopup() {
    if (exitPopup) {
        exitPopup.classList.remove('active');
        document.body.style.overflow = '';
    }
}

const exitPopupClose = document.querySelector('.exit-popup-close');
if (exitPopupClose) {
    exitPopupClose.addEventListener('click', closeExitPopup);
}

// Exit intent detection
document.addEventListener('mouseout', (e) => {
    if (!e.toElement && !e.relatedTarget && !exitIntentShown) {
        // User is moving mouse to top of screen (likely to close tab)
        if (e.clientY < 10) {
            setTimeout(() => {
                showExitPopup();
            }, 500);
        }
    }
});

// Also detect when user tries to leave page
let isLeaving = false;
window.addEventListener('beforeunload', () => {
    isLeaving = true;
});

// Add scroll effect to header
let lastScroll = 0;
const header = document.querySelector('.header');

window.addEventListener('scroll', () => {
    const currentScroll = window.pageYOffset;
    
    if (currentScroll > 100) {
        header.style.boxShadow = '0 2px 20px rgba(0, 0, 0, 0.15)';
    } else {
        header.style.boxShadow = '0 2px 10px rgba(0, 0, 0, 0.1)';
    }
    
    lastScroll = currentScroll;
});

// Animate on scroll
const observerOptions = {
    threshold: 0.1,
    rootMargin: '0px 0px -50px 0px'
};

const observer = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
        if (entry.isIntersecting) {
            entry.target.style.opacity = '1';
            entry.target.style.transform = 'translateY(0)';
        }
    });
}, observerOptions);

// Observe product cards
document.querySelectorAll('.product-card').forEach(card => {
    card.style.opacity = '0';
    card.style.transform = 'translateY(20px)';
    card.style.transition = 'opacity 0.6s, transform 0.6s';
    observer.observe(card);
});

// Show floating CTA after scroll
const floatingCTA = document.querySelector('.floating-cta');
if (floatingCTA) {
    window.addEventListener('scroll', () => {
        if (window.pageYOffset > 300) {
            floatingCTA.classList.add('visible');
        } else {
            floatingCTA.classList.remove('visible');
        }
    });
}
