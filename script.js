/* Enkuso Maa Adventures — site behaviour (no dependencies) */
(() => {
  const doc = document.documentElement;
  doc.classList.add('js');

  const CONTACT = {
    email: 'Enkusomaaadventures@gmail.com',
    whatsapp: '254792629837',
  };

  const waLink = text => `https://wa.me/${CONTACT.whatsapp}?text=${encodeURIComponent(text)}`;

  /* ---------- Table labels for the stacked mobile layout ---------- */
  document.querySelectorAll('.data-table').forEach(table => {
    const heads = [...table.querySelectorAll('thead th')].map(th => th.textContent.trim());
    table.querySelectorAll('tbody tr').forEach(tr => {
      [...tr.children].forEach((td, i) => { if (heads[i] && !td.dataset.label) td.dataset.label = heads[i]; });
    });
  });

  /* ---------- Footer year ---------- */
  document.querySelectorAll('[data-year]').forEach(el => { el.textContent = String(new Date().getFullYear()); });

  /* ---------- Mobile navigation ---------- */
  const menuBtn = document.querySelector('.menu-btn');
  const nav = document.getElementById('site-nav');
  if (menuBtn && nav) {
    const icon = menuBtn.querySelector('.icon');
    const setOpen = open => {
      nav.classList.toggle('is-open', open);
      menuBtn.setAttribute('aria-expanded', String(open));
      menuBtn.setAttribute('aria-label', open ? 'Close menu' : 'Open menu');
      if (icon) icon.textContent = open ? 'close' : 'menu';
    };
    menuBtn.addEventListener('click', () => setOpen(menuBtn.getAttribute('aria-expanded') !== 'true'));
    nav.querySelectorAll('a').forEach(a => a.addEventListener('click', () => setOpen(false)));
    document.addEventListener('keydown', e => {
      if (e.key === 'Escape' && nav.classList.contains('is-open')) { setOpen(false); menuBtn.focus(); }
    });
    // Tapping anywhere outside the open menu closes it (phones and tablets)
    document.addEventListener('click', e => {
      if (nav.classList.contains('is-open') && !nav.contains(e.target) && !menuBtn.contains(e.target)) setOpen(false);
    });
    window.matchMedia('(min-width: 1121px)').addEventListener('change', e => { if (e.matches) setOpen(false); });
  }

  /* ---------- Tabs (itineraries) ---------- */
  document.querySelectorAll('[data-tabs]').forEach(group => {
    const tabs = [...group.querySelectorAll('[role="tab"]')];
    const panels = tabs.map(t => document.getElementById(t.getAttribute('aria-controls'))).filter(Boolean);
    if (!tabs.length || panels.length !== tabs.length) return;

    const select = (tab, { focus = false, updateHash = false } = {}) => {
      tabs.forEach((t, i) => {
        const on = t === tab;
        t.setAttribute('aria-selected', String(on));
        t.tabIndex = on ? 0 : -1;
        panels[i].hidden = !on;
      });
      if (focus) tab.focus();
      if (updateHash) history.replaceState(null, '', `#${tab.getAttribute('aria-controls')}`);
      // On phones the tab row scrolls sideways: keep the selected tab in view
      const list = tab.parentElement;
      if (list && list.scrollWidth > list.clientWidth) {
        const l = list.getBoundingClientRect();
        const r = tab.getBoundingClientRect();
        if (r.left < l.left || r.right > l.right) list.scrollBy({ left: r.left - l.left - (l.width - r.width) / 2 });
      }
    };

    tabs.forEach((tab, i) => {
      tab.addEventListener('click', () => select(tab, { updateHash: true }));
      tab.addEventListener('keydown', e => {
        let next = null;
        if (e.key === 'ArrowRight') next = tabs[(i + 1) % tabs.length];
        if (e.key === 'ArrowLeft') next = tabs[(i - 1 + tabs.length) % tabs.length];
        if (e.key === 'Home') next = tabs[0];
        if (e.key === 'End') next = tabs[tabs.length - 1];
        if (next) { e.preventDefault(); select(next, { focus: true, updateHash: true }); }
      });
    });

    const fromHash = () => {
      const id = location.hash.slice(1);
      const match = tabs.find(t => t.getAttribute('aria-controls') === id);
      if (match) {
        select(match);
        document.getElementById(id)?.scrollIntoView({ block: 'start' });
        return true;
      }
      return false;
    };
    if (!fromHash()) select(tabs.find(t => t.getAttribute('aria-selected') === 'true') || tabs[0]);
    window.addEventListener('hashchange', fromHash);

    document.querySelectorAll('[data-open-tab]').forEach(link => {
      link.addEventListener('click', e => {
        const target = tabs.find(t => t.getAttribute('aria-controls') === link.dataset.openTab);
        if (!target) return;
        e.preventDefault();
        select(target, { updateHash: true });
        group.scrollIntoView({ behavior: 'smooth', block: 'start' });
      });
    });
  });

  /* ---------- Shop filter ---------- */
  document.querySelectorAll('[data-filter-group]').forEach(bar => {
    const grid = document.getElementById(bar.dataset.filterGroup);
    if (!grid) return;
    const items = [...grid.querySelectorAll('[data-category]')];
    const status = document.getElementById(`${bar.dataset.filterGroup}-status`);
    const buttons = [...bar.querySelectorAll('[data-filter]')];

    buttons.forEach(btn => {
      const f = btn.dataset.filter;
      const count = f === 'all' ? items.length : items.filter(i => i.dataset.category === f).length;
      const badge = btn.querySelector('.count');
      if (badge) badge.textContent = String(count);
      btn.addEventListener('click', () => {
        buttons.forEach(b => b.setAttribute('aria-pressed', String(b === btn)));
        let shown = 0;
        items.forEach(item => {
          const show = f === 'all' || item.dataset.category === f;
          item.hidden = !show;
          if (show) shown += 1;
        });
        if (status) status.textContent = `Showing ${shown} ${shown === 1 ? 'piece' : 'pieces'}${f === 'all' ? '' : ` in ${btn.dataset.label || f}`}.`;
      });
    });
  });

  /* ---------- WhatsApp order links ---------- */
  document.querySelectorAll('[data-order]').forEach(link => {
    const price = link.dataset.price ? ` (${link.dataset.price})` : '';
    link.href = waLink(`Hello Enkuso, I'd like to order the ${link.dataset.order}${price} from the Beads of Hope shop. Is it available?`);
  });
  document.querySelectorAll('[data-wa]').forEach(link => { link.href = waLink(link.dataset.wa); });

  /* ---------- Enquiry form ---------- */
  const PREFILL = {
    trip: {
      classic: ['classic', 'I would like to book the 3-day Mara Classic Safari.'],
      'beadwork-journey': ['beadwork-journey', 'I would like to book the 4-day Mara & Beadwork Journey.'],
      migration: ['migration', 'I would like to book the 6-day Great Migration Safari.'],
      custom: ['custom', 'I would like a custom Maasai Mara safari.'],
    },
    experience: {
      'half-day': ['culture', 'I would like to book a half-day culture experience.'],
      'full-day': ['culture', 'I would like to book a full-day culture experience.'],
    },
    workshop: {
      bracelet: ['workshop', 'I would like to book the Bracelet Basics workshop (3 hours).'],
      collar: ['workshop', 'I would like to book the Colour & Collar Day workshop (full day).'],
      family: ['workshop', 'I would like to book the Family Bead Circle (2 hours).'],
    },
    lodge: {
      enchoro: ['stay', 'I would like to stay at Enchoro Wildlife Camp in the Maasai Mara.'],
      sopa: ['stay', 'I would like to stay at Mara Sopa Lodge.'],
      keekorok: ['stay', 'I would like to stay at Keekorok Lodge.'],
      figtree: ['stay', 'I would like to stay at Fig Tree Camp.'],
      basecamp: ['stay', 'I would like to stay at Basecamp Masai Mara.'],
      sarova: ['stay', 'I would like to stay at Sarova Mara Game Camp.'],
      serena: ['stay', 'I would like to stay at Mara Serena Safari Lodge.'],
      governors: ['stay', "I would like to stay at one of the Governors' Camps."],
      angama: ['stay', 'I would like to stay at Angama Mara.'],
      mahali: ['stay', 'I would like to stay at Mahali Mzuri.'],
      help: ['stay', 'I would like help choosing a lodge or camp in the Maasai Mara. My budget per person per night is about:'],
    },
    course: {
      'sign-language': ['sign-language', 'I would like to know more about the Kenyan Sign Language classes at Beads of Hope.'],
    },
    park: {
      amboseli: ['expedition', 'I would like to plan a safari expedition to Amboseli National Park.'],
      tsavo: ['expedition', 'I would like to plan a safari expedition to Tsavo East and West.'],
      nairobi: ['expedition', 'I would like to book a half day in Nairobi National Park.'],
      nakuru: ['expedition', 'I would like to plan a safari expedition to Lake Nakuru National Park.'],
      hellsgate: ['expedition', "I would like to plan a trip to Hell's Gate National Park and Lake Naivasha."],
      samburu: ['expedition', 'I would like to plan a safari expedition to Samburu National Reserve.'],
      olpejeta: ['expedition', 'I would like to plan a safari expedition to Ol Pejeta Conservancy.'],
      aberdare: ['expedition', 'I would like to plan a safari expedition to Aberdare National Park.'],
      meru: ['expedition', 'I would like to plan a safari expedition to Meru National Park.'],
    },
    route: {
      'rift-mara': ['expedition', 'I would like to plan the 6-day Rift Valley & the Mara route.'],
      northern: ['expedition', 'I would like to plan the 7-day Northern Circuit route.'],
      'kili-tsavo': ['expedition', 'I would like to plan the 6-day Kilimanjaro & Tsavo route.'],
    },
    gem: {
      'ngare-ndare': ['gems', 'I would like to plan the Ngare Ndare Forest adventure.'],
      thomson: ['gems', "I would like to plan a trip to Thomson's Falls."],
      fourteen: ['gems', 'I would like to plan a trip to Fourteen Falls.'],
      bogoria: ['gems', 'I would like to plan a trip to Lake Bogoria.'],
      magadi: ['gems', 'I would like to plan a day trip to Lake Magadi.'],
      mtkenya: ['gems', 'I would like to plan a Mount Kenya trek to Point Lenana.'],
      longonot: ['gems', 'I would like to plan a Mount Longonot hike.'],
      suswa: ['gems', 'I would like to plan a Mount Suswa caves trip.'],
      marafa: ['gems', 'I would like to plan a visit to the Marafa Depression.'],
      kakamega: ['gems', 'I would like to plan a trip to Kakamega Forest.'],
      custom: ['gems', 'I would like to plan a hidden gems adventure.'],
    },
    item: {
      'maasai-collar': ['order', 'I would like to order the Maasai Beaded Collar (KSh 3,500).'],
      'layered-collar': ['order', 'I would like to order the Layered Celebration Collar (KSh 6,500).'],
      'bib-necklace': ['order', 'I would like to order the Geometric Bib Necklace (KSh 4,800).'],
      'kenya-bracelet': ['order', 'I would like to order the Kenya Colours Bracelet (KSh 900).'],
      'wide-cuff': ['order', 'I would like to order the Wide Beaded Cuff (KSh 1,800).'],
      'beaded-belt': ['order', 'I would like to order the Beaded Leather Belt (KSh 2,600).'],
      'drop-earrings': ['order', 'I would like to order the Beaded Drop Earrings (KSh 1,200).'],
      'ceremonial-set': ['order', 'I would like to commission a Ceremonial Collar & Belt Set (from KSh 12,000).'],
    },
  };

  document.querySelectorAll('form[data-enquiry]').forEach(form => {
    const interest = form.querySelector('[name="interest"]');
    const message = form.querySelector('[name="message"]');
    const status = form.querySelector('.form-status');
    const params = new URLSearchParams(location.search);

    for (const key of Object.keys(PREFILL)) {
      const entry = PREFILL[key][params.get(key)];
      if (entry && interest && message) {
        interest.value = entry[0];
        message.value = `${entry[1]} Please share availability and the next steps.`;
        break;
      }
    }

    form.addEventListener('submit', e => {
      e.preventDefault();
      if (!form.reportValidity()) return;
      const d = new FormData(form);
      const label = interest ? interest.options[interest.selectedIndex].text : 'Enquiry';
      const body = [
        `Name: ${d.get('name')}`,
        `Email: ${d.get('email')}`,
        `Phone / WhatsApp: ${d.get('phone') || 'Not given'}`,
        `Interested in: ${label}`,
        `Travel date: ${d.get('travel-date') || 'Flexible'}`,
        `Guests: ${d.get('guests') || 'Not given'}`,
        '',
        String(d.get('message') || ''),
      ].join('\n');
      if (status) status.textContent = `Opening your email app with the enquiry. If nothing opens, write to ${CONTACT.email} or message us on WhatsApp.`;
      location.href = `mailto:${CONTACT.email}?subject=${encodeURIComponent(`Enquiry: ${label}`)}&body=${encodeURIComponent(body)}`;
    });
  });

  /* ---------- Newsletter (Savannah Dispatch) ---------- */
  document.querySelectorAll('form[data-newsletter]').forEach(form => {
    const status = form.querySelector('.form-status');
    form.addEventListener('submit', e => {
      e.preventDefault();
      if (!form.reportValidity()) return;
      const email = new FormData(form).get('email');
      if (status) status.textContent = 'Opening your email app to confirm your sign-up.';
      location.href = `mailto:${CONTACT.email}?subject=${encodeURIComponent('Subscribe me to the Savannah Dispatch')}&body=${encodeURIComponent(`Please add ${email} to the Savannah Dispatch.`)}`;
    });
  });

  /* ---------- Scroll reveal ---------- */
  const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const targets = document.querySelectorAll('main > section:not(.hero), main > article > section:not(.hero)');
  if (!reduce && 'IntersectionObserver' in window) {
    const io = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) { entry.target.classList.add('is-visible'); io.unobserve(entry.target); }
      });
    }, { threshold: 0, rootMargin: '0px 0px -40px 0px' }); // threshold 0: very tall single-column sections on phones must still reveal
    targets.forEach(t => { t.classList.add('reveal'); io.observe(t); });
    window.addEventListener('beforeprint', () => targets.forEach(t => t.classList.add('is-visible')));
  }
})();
