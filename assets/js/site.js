/* Diiwaanu Xassida Yi — JavaScript vanilla, compteur agrégé facultatif. */
(() => {
  'use strict';

  const $ = (selector, root = document) => root.querySelector(selector);
  /* Langue de la page (fr, en, ar, it) : textes ajoutés par ce script. */
  const LANG = (document.documentElement.lang || 'fr').slice(0, 2);
  const T = (fr, en, ar, it) => ({ en, ar, it })[LANG] || fr;
  const ROOT = LANG === 'fr' ? '' : '../';
  const $$ = (selector, root = document) => Array.from(root.querySelectorAll(selector));

  const GOATCOUNTER_SITE_CODE = 'diiwaanuxassidayi';

  function initVisitorCounter() {
    const code = GOATCOUNTER_SITE_CODE;
    if (!/^[a-z0-9][a-z0-9-]{1,62}$/.test(code)) return;
    if (!['www.diiwaanu-xassida-yi.com', 'diiwaanu-xassida-yi.com'].includes(location.hostname)) return;

    const tracker = document.createElement('script');
    tracker.async = true;
    tracker.src = 'https://gc.zgo.at/count.js';
    tracker.dataset.goatcounter = `https://${code}.goatcounter.com/count`;
    tracker.dataset.goatcounterSettings = JSON.stringify({ path: '/site-total', title: 'Visite globale', referrer: '' });
    document.head.appendChild(tracker);

    const wrapper = $('[data-visitor-counter]');
    const output = $('[data-visitor-count]', wrapper || document);
    if (!wrapper || !output) return;

    fetch(`https://${code}.goatcounter.com/counter/TOTAL.json`)
      .then((response) => {
        if (!response.ok) throw new Error('Counter unavailable');
        return response.json();
      })
      .then((data) => {
        if (data.count == null) throw new Error('Counter unavailable');
        output.textContent = String(data.count);
        wrapper.hidden = false;
      })
      .catch(() => {});
  }
  /* ---------- Menu hamburger ---------- */
  function initMenu() {
    const toggle = $('[data-menu-toggle]');
    const panel = $('#site-menu');
    const backdrop = $('[data-menu-backdrop]');
    const close = $('[data-menu-close]');
    if (!toggle || !panel || !backdrop) return;

    const setOpen = (open) => {
      panel.classList.toggle('is-open', open);
      backdrop.classList.toggle('is-open', open);
      toggle.setAttribute('aria-expanded', String(open));
      panel.setAttribute('aria-hidden', String(!open));
      document.body.classList.toggle('menu-open', open);
      if (open) {
        const first = $('a', panel);
        if (first) first.focus();
      } else {
        toggle.focus();
      }
    };

    toggle.addEventListener('click', () => {
      setOpen(toggle.getAttribute('aria-expanded') !== 'true');
    });
    backdrop.addEventListener('click', () => setOpen(false));
    if (close) close.addEventListener('click', () => setOpen(false));
    $$('a', panel).forEach((link) => link.addEventListener('click', () => setOpen(false)));
    document.addEventListener('keydown', (event) => {
      if (event.key === 'Escape' && toggle.getAttribute('aria-expanded') === 'true') {
        setOpen(false);
      }
    });
  }

  /* ---------- Formulaire d’information (sans stockage) ---------- */
  function initNotifyForm() {
    const form = $('#notify-form');
    const status = $('#form-status');
    if (!form || !status) return;

    form.addEventListener('submit', (event) => {
      event.preventDefault();
      if (!form.checkValidity()) {
        form.reportValidity();
        return;
      }

      const email = form.elements.email.value.trim();
      const subject = encodeURIComponent('Information de la sortie — Diiwaanu Xassida Yi');
      const body = encodeURIComponent(
        `Bonjour,\n\nJe souhaite être informé de la mise en ligne de Diiwaanu Xassida Yi.\n\nAdresse e-mail : ${email}\n\nMerci.`
      );
      status.textContent = T('Votre messagerie va s’ouvrir avec le message prêt à envoyer.', 'Your mail app will open with the message ready to send.', 'سيُفتح بريدك برسالة جاهزة للإرسال.', 'La tua posta si aprirà con il messaggio pronto da inviare.');
      window.location.href = `mailto:beguefallou@gmail.com?subject=${subject}&body=${body}`;
    });
  }

  /* ---------- Bibliothèque : recherche, langues, index A → Z ---------- */
  function initLibrary() {
    const list = $('#book-list');
    const count = $('#book-count');
    const alpha = $('#alpha-index');
    const search = $('#book-search');
    if (!list || !count || !search) return;

    const rows = $$('.book-row', list);
    if (!rows.length) return;

    const more = $('[data-more-books]');
    const step = 50;
    let limit = step;
    const state = { query: '', lang: 'Toutes', letter: 'Toutes' };

    const syncAlpha = () => {
      if (!alpha) return;
      $$('[data-letter]', alpha).forEach((button) => {
        button.setAttribute('aria-pressed', String(button.dataset.letter === state.letter));
      });
    };

    const uniqueLetters = Array.from(
      new Set(rows.map((row) => (row.dataset.letter || '#').toUpperCase()))
    ).sort((a, b) => {
      if (a === '#') return 1;
      if (b === '#') return -1;
      return a.localeCompare(b, 'fr');
    });

    if (alpha) {
      alpha.innerHTML = ['Toutes', ...uniqueLetters]
        .map((letter) => (
          `<button type="button" data-letter="${letter}" aria-pressed="${letter === 'Toutes'}">${letter}</button>`
        ))
        .join('');
    }

    const normalise = (value) => String(value || '')
      .toLocaleLowerCase('fr')
      .normalize('NFD')
      .replace(/\p{M}/gu, '')
      .replace(/ـ/g, '');

    /* Recherche tolérante : kh = x, dj = j, ou = u, lettres doublées, espaces
       et tirets ignorés ; en arabe, formes de l’alif, ta marbouta et alif maqsoura unifiées. */
    const fold = (value) => normalise(value)
      .replace(/[أإآٱ]/g, 'ا')
      .replace(/ة/g, 'ه')
      .replace(/ى/g, 'ي')
      .replace(/kh/g, 'x')
      .replace(/dj/g, 'j')
      .replace(/ou/g, 'u')
      .replace(/[\s'’`´\-_.,()]/g, '')
      .replace(/(.)\1+/g, '$1');

    const apply = () => {
      const query = fold(state.query);
      const visibleLimit = query ? rows.length : limit;
      let matching = 0;
      let shown = 0;

      rows.forEach((row) => {
        const title = fold(row.dataset.title);
        const arabic = fold(row.dataset.arabic);
        const lang = row.dataset.lang || '';
        const letter = (row.dataset.letter || '#').toUpperCase();
        const matchesQuery = !query || title.includes(query) || arabic.includes(query);
        const matchesLang = state.lang === 'Toutes' || lang === state.lang;
        const matchesLetter = state.letter === 'Toutes' || letter === state.letter;
        const show = matchesQuery && matchesLang && matchesLetter;
        row.hidden = !show;
        row.classList.remove('is-truncated');
        if (show) {
          matching += 1;
          if (shown < visibleLimit) {
            shown += 1;
          } else {
            row.classList.add('is-truncated');
          }
        }
      });

      const truncated = matching > shown;
      const word = matching > 1 ? 's' : '';
      const recap = truncated
        ? `${shown} khassaïde${shown > 1 ? 's' : ''} affichée${shown > 1 ? 's' : ''} sur ${matching}`
        : `${matching} khassaïde${word} affichée${word}`;
      count.textContent = state.query ? `Recherche « ${state.query} » — ${recap}` : recap;

      if (more) {
        more.hidden = !truncated;
        const next = Math.min(step, matching - shown);
        more.textContent = `Afficher ${next} khassaïde${next > 1 ? 's' : ''} de plus`;
      }
    };

    const reset = () => { limit = step; apply(); };

    const onSearch = (event) => {
      state.query = String(event.target.value || '').trim();
      /* Une recherche démarre toujours depuis la liste complète : une lettre
         restée active faisait sinon afficher « 0 résultat » sans explication. */
      state.letter = 'Toutes';
      syncAlpha();
      reset();
    };
    /* `input` suffit sur les navigateurs modernes ; `change` et `search`
       couvrent la validation clavier et le bouton « effacer » natif. */
    search.addEventListener('input', onSearch);
    search.addEventListener('change', onSearch);
    search.addEventListener('search', onSearch);

    $$('button[data-lang]').forEach((button) => {
      button.addEventListener('click', () => {
        state.lang = button.dataset.lang;
        $$('button[data-lang]').forEach((other) => {
          other.setAttribute('aria-pressed', String(other === button));
        });
        reset();
      });
    });

    if (alpha) {
      alpha.addEventListener('click', (event) => {
        const button = event.target.closest('[data-letter]');
        if (!button) return;
        /* Choisir une lettre efface la recherche : le clic montre toujours
           les khassaïdes de cette lettre, même après une recherche précédente. */
        state.letter = button.dataset.letter;
        state.query = '';
        search.value = '';
        syncAlpha();
        reset();
      });
    }

    if (more) more.addEventListener('click', () => { limit += step; apply(); });

    apply();
  }

  /* ---------- Retour rapide en haut, sur toutes les pages ---------- */
  function initToTop() {
    if ($('.to-top')) return;
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'to-top';
    button.setAttribute('aria-label', 'Retour en haut');
    button.innerHTML = '<span aria-hidden="true">↑</span>';
    document.body.appendChild(button);

    const update = () => button.classList.toggle('is-visible', window.scrollY > 400);
    window.addEventListener('scroll', update, { passive: true });
    update();

    button.addEventListener('click', () => {
      const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
      window.scrollTo({ top: 0, behavior: reduced ? 'auto' : 'smooth' });
    });
  }



  /* ---------- Infos mourides : navigation interne et galerie agrandie ---------- */
  function initMourideNav() {
    const nav = $('.mouride-nav');
    if (!nav) return;
    const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    $$('a', nav).forEach((link) => {
      link.addEventListener('click', (event) => {
        const href = link.getAttribute('href') || '';
        if (!href.startsWith('#')) return;
        const target = $(href);
        if (!target) return;
        event.preventDefault();
        target.scrollIntoView({ behavior: reduced ? 'auto' : 'smooth', block: 'start' });
        if (history.replaceState) history.replaceState(null, '', href);
      });
    });
  }

  /* ---------- Bouton Conférences : sous-menu local, sans navigation automatique ---------- */
  function initConferenceMenu() {
    const toggle = $('[data-conferences-toggle]');
    const submenu = $('#conferences-submenu');
    if (!toggle || !submenu) return;

    const setOpen = (open) => {
      submenu.hidden = !open;
      toggle.setAttribute('aria-expanded', String(open));
    };

    toggle.addEventListener('click', () => {
      setOpen(toggle.getAttribute('aria-expanded') !== 'true');
    });
    $$('a', submenu).forEach((link) => {
      link.addEventListener('click', () => setOpen(false));
    });
    document.addEventListener('click', (event) => {
      if (!submenu.hidden && !toggle.contains(event.target) && !submenu.contains(event.target)) {
        setOpen(false);
      }
    });
    document.addEventListener('keydown', (event) => {
      if (event.key === 'Escape' && !submenu.hidden) {
        setOpen(false);
        toggle.focus();
      }
    });
  }

  function initMourideGallery() {
    const dialog = $('#gallery-lightbox');
    const items = $$('.gallery-item');
    if (!dialog || !items.length) return;
    const image = $('#gallery-image');
    const caption = $('#gallery-caption');
    const close = $('[data-gallery-close]', dialog);

    const closeDialog = () => {
      if (dialog.close) dialog.close(); else dialog.removeAttribute('open');
      if (image) image.removeAttribute('src');
    };

    items.forEach((button) => {
      button.addEventListener('click', () => {
        const source = button.dataset.src || '';
        const label = button.dataset.caption || 'Portrait mouride';
        if (image) {
          image.src = source;
          image.alt = label;
        }
        if (caption) caption.textContent = label;
        if (dialog.showModal) dialog.showModal(); else dialog.setAttribute('open', '');
        if (close) close.focus();
      });
    });

    if (close) close.addEventListener('click', closeDialog);
    dialog.addEventListener('click', (event) => {
      if (event.target === dialog) closeDialog();
    });
    dialog.addEventListener('cancel', () => {
      if (image) image.removeAttribute('src');
    });
  }

  /* ---------- Présentation de la piste et métadonnées du lecteur système ---------- */
  function initTrackDetails(player) {
    const fallback = new URL('assets/audio-neutral.png', document.baseURI).href;
    const session = 'MediaMetadata' in window ? navigator.mediaSession : null;
    const details = document.createElement('div');
    details.className = 'player-track';
    details.hidden = true;
    details.setAttribute('role', 'status');

    const image = document.createElement('img');
    image.alt = '';
    image.width = 64;
    image.height = 64;
    const copy = document.createElement('div');
    const title = document.createElement('strong');
    const artist = document.createElement('span');
    copy.append(title, artist);
    details.append(image, copy);
    player.before(details);

    const updateSession = () => {
      if (!session) return;
      try {
        session.metadata = details.hidden ? null : new MediaMetadata({
          title: title.textContent,
          artist: artist.textContent,
          artwork: [{ src: image.src }],
        });
      } catch {
        // Le lecteur reste utilisable si le navigateur refuse ces métadonnées.
      }
    };

    image.addEventListener('error', () => {
      if (details.hidden || image.src === fallback) return;
      image.src = fallback;
      updateSession();
    });

    return (track) => {
      details.hidden = !track;
      if (track) {
        title.textContent = track.title;
        artist.textContent = track.artist;
        image.src = track.portrait || fallback;
      }
      updateSession();
    };
  }

  /* ---------- Playlist audio : lecture en ligne, aucun téléchargement ---------- */
  function initAudioPlaylist() {
    const player = $('#audio-player');
    const list = $('#playlist');
    const status = $('#audio-status');
    const search = $('#audio-search');
    const eventFilter = $('#audio-event-filter');
    const count = $('#audio-count');
    if (!player || !list) return;
    const rows = $$('.playlist-row', list);
    if (!rows.length) return;
    let current = -1;
    const isConference = list.classList.contains('conf-playlist');
    const portrait = isConference ? $('.conf-portrait img') : null;
    const speaker = isConference
      ? (list.getAttribute('aria-label') || '').replace(/^Playlist des conférences de /, '')
      : '';
    const showTrack = isConference ? initTrackDetails(player) : null;
    const titleOf = (row) => row.dataset.title || 'cet enregistrement';
    const artistOf = (row) => row.dataset.artist || '';
    const normalise = (value) => String(value || '')
      .toLocaleLowerCase('fr')
      .normalize('NFD')
      .replace(/\p{M}/gu, '')
      .replace(/ـ/g, '')
      .trim();
    const visibleIndices = () => rows
      .map((row, index) => row.hidden ? -1 : index)
      .filter((index) => index >= 0);
    const reflect = () => {
      rows.forEach((row, index) => {
        const playing = index === current && !player.paused;
        row.classList.toggle('is-current', index === current);
        const button = $('.playlist-play', row);
        if (button) {
          button.textContent = playing ? '❚❚' : '▶';
          button.setAttribute('aria-label', (playing ? 'Mettre en pause : ' : 'Lire : ') + titleOf(row));
        }
      });
    };
    const announce = (message) => {
      if (status) status.textContent = message;
    };
    const setTrack = (index, play) => {
      if (index < 0 || index >= rows.length || rows[index].hidden) return;
      current = index;
      player.src = rows[index].dataset.src;
      player.load();
      if (showTrack) {
        showTrack({ title: titleOf(rows[index]), artist: speaker, portrait: portrait?.src });
        announce('');
      } else {
        announce('En cours : ' + titleOf(rows[index]));
      }
      reflect();
      if (play) {
        const pending = player.play();
        if (pending && pending.catch) {
          pending.catch((error) => {
            if (current === index && error.name !== 'AbortError' && !player.error) {
              announce('Lecture bloquée par le navigateur : utilisez le bouton du lecteur.');
            }
          });
        }
      }
    };
    const toggle = (index) => {
      if (index !== current) {
        setTrack(index, true);
        return;
      }
      if (player.paused) {
        const pending = player.play();
        if (pending && pending.catch) pending.catch((error) => {
          if (current === index && error.name !== 'AbortError' && !player.error) announce('Lecture indisponible.');
        });
      } else {
        player.pause();
      }
    };
    const step = (offset) => {
      const visible = visibleIndices();
      if (!visible.length) return;
      const position = visible.indexOf(current);
      const next = position < 0
        ? (offset > 0 ? 0 : visible.length - 1)
        : (position + offset + visible.length) % visible.length;
      setTrack(visible[next], true);
    };
    const filterRows = () => {
      const query = normalise(search ? search.value : '');
      const selected = eventFilter ? eventFilter.value : '';
      let matches = 0;
      rows.forEach((row) => {
        const categories = (row.dataset.categories || '').split(/\s+/).filter(Boolean);
        const matchesText = !query || normalise(titleOf(row) + ' ' + artistOf(row)).includes(query);
        const matchesEvent = !selected || (selected === 'autres' ? categories.length === 0 : categories.includes(selected));
        row.hidden = !(matchesText && matchesEvent);
        if (!row.hidden) matches++;
      });
      if (count) {
        count.textContent = matches + (matches === 1 ? ' résultat' : ' résultats') + ' sur ' + rows.length + '.';
      }
      if (current >= 0 && rows[current].hidden) {
        current = -1;
        player.pause();
        player.removeAttribute('src');
        player.load();
        announce('Choisissez une piste pour commencer l’écoute.');
      }
      reflect();
    };
    rows.forEach((row, index) => {
      const button = $('.playlist-play', row);
      if (button) button.addEventListener('click', () => toggle(index));
    });
    const previous = $('[data-audio-prev]');
    const next = $('[data-audio-next]');
    if (previous) previous.addEventListener('click', () => step(-1));
    if (next) next.addEventListener('click', () => step(1));
    player.addEventListener('play', reflect);
    player.addEventListener('pause', reflect);
    player.addEventListener('error', () => {
      if (current < 0 || !player.error || player.error.code === 1) return;
      announce('Impossible de charger cette piste. Vérifiez votre connexion ou essayez une autre piste.');
    });
    player.addEventListener('ended', () => {
      const visible = visibleIndices();
      const position = visible.indexOf(current);
      if (position >= 0 && position < visible.length - 1) {
        setTrack(visible[position + 1], true);
      } else {
        announce('Fin de la playlist.');
        reflect();
      }
    });
    if (search) {
      search.addEventListener('input', filterRows);
      search.addEventListener('search', filterRows);
    }
    if (eventFilter) eventFilter.addEventListener('change', filterRows);
    filterRows();
  }
  /* ---------- Recherche globale : index local, aucun envoi ---------- */
  function initGlobalSearch() {
    const input = $('#global-search');
    const results = $('#search-results');
    const status = $('#search-status');
    if (!input || !results || !status) return;
    const index = window.DIIWAANU_SEARCH_INDEX || [];
    let selected = input.dataset.searchKind || 'Tous';
    const pageSize = 40;
    let limit = pageSize;

    const normalise = (value) => String(value || '')
      .toLocaleLowerCase('fr')
      .normalize('NFD')
      .replace(/\p{M}/gu, '')
      .replace(/ـ/g, '')
      .replace(/[ىی]/g, 'ي')
      .replace(/ک/g, 'ك')
      .replace(/[^\p{L}\p{N}]+/gu, ' ')
      .trim();
    const aliases = new Map([
      ['xassida', 'khassida'], ['xassidas', 'khassida'],
      ['khassaide', 'khassida'], ['khassaides', 'khassida'],
      ['khassidas', 'khassida'], ['sindid', 'sindidi'],
      ['mbacke', 'mbake'], ['mbakke', 'mbake'],
    ]);
    const canonical = (value) => normalise(value).split(' ')
      .map((word) => aliases.get(word) || word).join(' ');
    const prepared = index.map((item, order) => {
      const title = canonical(item.title);
      return { item, order, title, words: new Set(title.split(' ')), full: title + ' ' + canonical(item.text) };
    });
    const rank = (query, words, row) => {
      if (!words.every((word) => row.full.includes(word))) return -1;
      const phraseScore = (row.title === query ? 1000 : 0)
        + (row.title.startsWith(query) ? 150 : 0)
        + (row.title.includes(query) ? 80 : 0);
      return words.reduce((score, word) => {
        if (row.words.has(word)) return score + 20;
        return score + (row.title.includes(word) ? 8 : 1);
      }, phraseScore);
    };
    const more = document.createElement('button');
    more.type = 'button';
    more.className = 'btn btn-gold-outline search-more';
    more.textContent = T('Afficher plus de résultats', 'Show more results', 'عرض المزيد من النتائج', 'Mostra altri risultati');
    more.hidden = true;
    results.after(more);

    const escapeHtml = (value) => String(value || '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');

    const snippetOf = (value) => {
      const text = String(value || '').trim();
      const characters = Array.from(text);
      return characters.length > 120
        ? characters.slice(0, 119).join('').trimEnd() + '…'
        : text;
    };

    const safeSearchUrl = (raw) => {
      const value = String(raw || '').trim();
      if (!value) return null;
      let url;
      try {
        url = new URL(value, window.location.origin);
      } catch {
        return null;
      }
      if (url.protocol === 'https:') return url.href;
      if (url.protocol === 'http:') {
        const local = ['localhost', '127.0.0.1', '::1'].includes(url.hostname);
        if (url.origin === window.location.origin && local) return url.href;
        return null;
      }
      return null;
    };

    const render = () => {
      const query = canonical(input.value);
      status.textContent = query
        ? ''
        : selected === 'Livre'
          ? T('Tapez un titre pour chercher un PDF.', 'Type a title to search for a PDF.', 'اكتب عنوانًا للبحث عن ملف PDF.', 'Digita un titolo per cercare un PDF.')
          : index.length + T(' entrées disponibles — tapez un mot pour chercher.', ' entries available — type a word to search.', ' مدخلًا متاحًا — اكتب كلمة للبحث.', ' voci disponibili — digita una parola per cercare.');
      if (!query) {
        more.hidden = true;
        results.replaceChildren();
        return;
      }
      const words = [...new Set(query.split(' '))];
      const matches = prepared.filter(({ item }) => selected === 'Tous' || item.kind === selected)
        .map((row) => ({ ...row, score: rank(query, words, row) }))
        .filter(({ score }) => score >= 0)
        .sort((a, b) => b.score - a.score || a.order - b.order);
      const found = matches.slice(0, limit).map(({ item }) => item);
      more.hidden = found.length >= matches.length;

      status.textContent = found.length
        ? `${found.length} résultat${found.length === 1 ? '' : 's'} sur ${matches.length}.`
        : T('Aucun résultat pour cette recherche.', 'No results for this search.', 'لا نتائج لهذا البحث.', 'Nessun risultato per questa ricerca.');

      if (!found.length) {
        results.replaceChildren();
        const empty = document.createElement('p');
        empty.className = 'search-empty';
        empty.textContent = T('Essayez un autre mot : un titre, une langue, un nom ou un chapitre.', 'Try another word: a title, a language, a name or a chapter.', 'جرّب كلمة أخرى: عنوانًا أو لغة أو اسمًا أو فصلًا.', 'Prova un’altra parola: un titolo, una lingua, un nome o un capitolo.');
        results.appendChild(empty);
        return;
      }
      results.replaceChildren();
      found.forEach((item) => {
        const href = safeSearchUrl(item.url);
        if (!href) return;
        const link = document.createElement('a');
        link.className = 'search-item';
        link.href = href;
        if (item.external) {
          link.target = '_blank';
          link.rel = 'noopener noreferrer';
        }
        const kind = document.createElement('span');
        kind.className = 'search-kind';
        kind.textContent = item.kind || '';
        const title = document.createElement('span');
        title.className = 'search-title';
        title.textContent = item.title || '';
        const snippet = document.createElement('span');
        snippet.className = 'search-snippet';
        snippet.textContent = snippetOf(item.text);
        link.append(kind, title, snippet);
        results.appendChild(link);
      });
    };
    const reset = () => {
      limit = pageSize;
      render();
    };
    const filters = $$('button[data-search-kind]');
    filters.forEach((button) => {
      button.addEventListener('click', () => {
        selected = button.dataset.searchKind;
        filters.forEach((other) => {
          other.setAttribute('aria-pressed', String(other === button));
        });
        reset();
      });
    });

    more.addEventListener('click', () => {
      limit += pageSize;
      render();
    });
    input.addEventListener('input', reset);
    input.addEventListener('search', reset);
    const params = new URLSearchParams(window.location.search);
    const requested = (params.get('q') || params.get('query') || params.get('recherche') || '').trim();
    if (requested) {
      input.value = requested;
    }
    render();
  }

  /* ---------- Rajaz : un seul lecteur, filtres locaux, aucun téléchargement ---------- */
  function initRajazPlaylist() {
    const player = $('#rajaz-player');
    const list = $('#rajaz-playlist');
    const status = $('#rajaz-status');
    const select = $('#rajaz-artist');
    const search = $('#rajaz-search');
    const count = $('#rajaz-count');
    if (!player || !list) return;
    const rows = $$('.playlist-row', list);
    if (!rows.length) return;
    let current = null;
    const showTrack = initTrackDetails(player);

    const titleOf = (row) => row.dataset.title || 'cette khassaïde';
    const visible = () => rows.filter((row) => !row.hidden);

    const reflect = () => {
      rows.forEach((row) => {
        const playing = row === current && !player.paused;
        row.classList.toggle('is-current', row === current);
        const button = $('.playlist-play', row);
        if (button) {
          button.textContent = playing ? '❚❚' : '▶';
          button.setAttribute('aria-label', (playing ? 'Mettre en pause : ' : 'Lire : ') + titleOf(row));
        }
      });
    };

    const announce = (message) => {
      if (status) status.textContent = message;
    };

    const setTrack = (row, play) => {
      if (!row) return;
      if (current !== row) {
        current = row;
        player.src = row.dataset.src;
        player.load();
        showTrack({ title: titleOf(row), artist: row.dataset.artist });
      }
      announce('');
      reflect();
      if (play) {
        const pending = player.play();
        if (pending && pending.catch) {
          pending.catch((error) => {
            if (current === row && error.name !== 'AbortError') {
              announce('Lecture bloquée par le navigateur : utilisez le bouton du lecteur.');
            }
          });
        }
      }
    };

    const step = (offset) => {
      const shown = visible();
      if (!shown.length) return;
      const index = shown.indexOf(current);
      const next = index < 0 ? 0 : (index + offset + shown.length) % shown.length;
      setTrack(shown[next], true);
    };

    const applyFilters = () => {
      const artist = select ? select.value : '';
      const query = search ? search.value.trim().toLowerCase() : '';
      let shown = 0;
      rows.forEach((row) => {
        const artistOk = !artist || row.dataset.artist === artist;
        const textOk = !query || (row.dataset.search || '').includes(query);
        row.hidden = !(artistOk && textOk);
        if (!row.hidden) shown++;
      });
      if (count) {
        count.textContent = shown + ' enregistrement' + (shown > 1 ? 's' : '');
      }
      if (current && current.hidden) {
        current = null;
        player.pause();
        player.removeAttribute('src');
        player.load();
        showTrack(null);
        announce('Choisissez une khassaïde pour commencer l’écoute.');
      }
      reflect();
    };

    rows.forEach((row) => {
      const button = $('.playlist-play', row);
      if (button) button.addEventListener('click', () => {
        if (row === current && !player.paused) player.pause();
        else setTrack(row, true);
      });
    });
    const previous = $('[data-rajaz-prev]');
    const next = $('[data-rajaz-next]');
    if (previous) previous.addEventListener('click', () => step(-1));
    if (next) next.addEventListener('click', () => step(1));
    player.addEventListener('play', reflect);
    player.addEventListener('pause', reflect);
    player.addEventListener('ended', () => step(1));

    if (select) {
      const requested = new URLSearchParams(window.location.search).get('artiste');
      if (requested && rows.some((row) => row.dataset.artist === requested)) {
        select.value = requested;
      }
      select.addEventListener('change', applyFilters);
    }
    if (search) {
      search.addEventListener('input', applyFilters);
      search.addEventListener('search', applyFilters);
    }
    applyFilters();
  }

  /* ---------- Xassida Lyrics : un seul lecteur vidéo, filtre local, aucune lecture automatique ---------- */
  function initLyricsPlaylist() {
    const player = $('#lyrics-player');
    const list = $('#lyrics-playlist');
    const status = $('#lyrics-status');
    const title = $('#lyrics-player-title');
    const search = $('#lyrics-search');
    const count = $('#lyrics-count');
    if (!player || !list) return;
    const rows = $$('.lyrics-card', list);
    if (!rows.length) return;
    let current = null;
    const firstPoster = 'assets/lyrics/poster-01.jpg';

    const titleOf = (row) => row.dataset.title || 'cette vidéo';
    const visible = () => rows.filter((row) => !row.hidden);

    const reflect = () => {
      rows.forEach((row) => {
        const playing = row === current && !player.paused;
        row.classList.toggle('is-current', row === current);
        const button = $('.lyrics-play', row);
        if (button) {
          button.textContent = playing ? '❚❚' : '▶';
          button.setAttribute('aria-label', (playing ? 'Mettre en pause : ' : 'Lire : ') + titleOf(row));
        }
      });
    };

    const announce = (message) => {
      if (status) status.textContent = message;
    };

    const setTrack = (row, play) => {
      if (!row) return;
      current = row;
      player.pause();
      player.src = row.dataset.src;
      player.poster = row.dataset.poster || firstPoster;
      player.load();
      if (title) title.textContent = 'Lecture : ' + titleOf(row);
      announce('En cours : ' + titleOf(row));
      reflect();
      if (play) {
        const pending = player.play();
        if (pending && pending.catch) {
          pending.catch(() => announce('Lecture bloquée par le navigateur : utilisez le bouton du lecteur.'));
        }
      }
    };

    const stop = () => {
      player.pause();
      player.removeAttribute('src');
      player.poster = firstPoster;
      player.load();
      current = null;
      if (title) title.textContent = 'Lecteur Xassida Lyrics';
      announce('Lecture arrêtée. Choisissez une vidéo pour recommencer.');
      reflect();
    };

    const step = (offset) => {
      const shown = visible();
      if (!shown.length) return;
      const index = shown.indexOf(current);
      const next = index < 0 ? 0 : (index + offset + shown.length) % shown.length;
      setTrack(shown[next], true);
    };

    const applyFilters = () => {
      const query = search ? search.value.trim().toLowerCase() : '';
      let shown = 0;
      rows.forEach((row) => {
        row.hidden = !!query && !(row.dataset.search || '').includes(query);
        if (!row.hidden) shown++;
      });
      if (count) {
        count.textContent = shown + ' vidéo' + (shown > 1 ? 's' : '');
      }
      if (current && current.hidden) stop();
      reflect();
    };

    rows.forEach((row) => {
      const button = $('.lyrics-play', row);
      if (button) button.addEventListener('click', () => {
        if (row === current && !player.paused) {
          player.pause();
          reflect();
        } else {
          setTrack(row, true);
        }
      });
    });
    const previous = $('[data-lyrics-prev]');
    const next = $('[data-lyrics-next]');
    const halt = $('[data-lyrics-stop]');
    if (previous) previous.addEventListener('click', () => step(-1));
    if (next) next.addEventListener('click', () => step(1));
    if (halt) halt.addEventListener('click', stop);
    player.addEventListener('play', reflect);
    player.addEventListener('pause', reflect);
    player.addEventListener('ended', () => {
      announce('Fin de la vidéo. Choisissez la suivante si vous le souhaitez.');
      reflect();
    });

    if (search) {
      search.addEventListener('input', applyFilters);
      search.addEventListener('search', applyFilters);
    }
    applyFilters();
  }

  /* ---------- FATWA : un seul lecteur, filtres locaux, aucun téléchargement ---------- */
  function initFatwaPlaylist() {
    const player = $('#fatwa-player');
    const list = $('#fatwa-playlist');
    const status = $('#fatwa-status');
    const select = $('#fatwa-author');
    const search = $('#fatwa-search');
    const count = $('#fatwa-count');
    if (!player || !list) return;
    const rows = $$('.playlist-row', list);
    if (!rows.length) return;
    let current = null;
    const showTrack = initTrackDetails(player);
    const portraits = new Map($$('.fatwa-authors img').map((image) => [
      image.alt.replace(/^Portrait de /, ''),
      image.src,
    ]));

    const titleOf = (row) => row.dataset.title || 'cette question-réponse';
    const visible = () => rows.filter((row) => !row.hidden);

    const reflect = () => {
      rows.forEach((row) => {
        const playing = row === current && !player.paused;
        row.classList.toggle('is-current', row === current);
        const button = $('.playlist-play', row);
        if (button) {
          button.textContent = playing ? '❚❚' : '▶';
          button.setAttribute('aria-label', (playing ? 'Mettre en pause : ' : 'Lire : ') + titleOf(row));
        }
      });
    };

    const announce = (message) => {
      if (status) status.textContent = message;
    };

    const setTrack = (row, play) => {
      if (!row) return;
      if (current !== row) {
        current = row;
        player.src = row.dataset.src;
        player.load();
        const artist = row.dataset.author;
        showTrack({ title: titleOf(row), artist, portrait: portraits.get(artist) });
      }
      announce('');
      reflect();
      if (play) {
        const pending = player.play();
        if (pending && pending.catch) {
          pending.catch((error) => {
            if (current === row && error.name !== 'AbortError') {
              announce('Lecture bloquée par le navigateur : utilisez le bouton du lecteur.');
            }
          });
        }
      }
    };

    const step = (offset) => {
      const shown = visible();
      if (!shown.length) return;
      const index = shown.indexOf(current);
      const next = index < 0 ? 0 : (index + offset + shown.length) % shown.length;
      setTrack(shown[next], true);
    };

    const applyFilters = () => {
      const author = select ? select.value : '';
      const query = search ? search.value.trim().toLowerCase() : '';
      let shown = 0;
      rows.forEach((row) => {
        const authorOk = !author || row.dataset.author === author;
        const textOk = !query || (row.dataset.search || '').includes(query);
        row.hidden = !(authorOk && textOk);
        if (!row.hidden) shown++;
      });
      if (count) {
        count.textContent = shown + ' enregistrement' + (shown > 1 ? 's' : '');
      }
      if (current && current.hidden) {
        current = null;
        player.pause();
        player.removeAttribute('src');
        player.load();
        showTrack(null);
        announce('Choisissez une question-réponse pour commencer l’écoute.');
      }
      reflect();
    };

    rows.forEach((row) => {
      const button = $('.playlist-play', row);
      if (button) button.addEventListener('click', () => {
        if (row === current && !player.paused) player.pause();
        else setTrack(row, true);
      });
    });
    const previous = $('[data-fatwa-prev]');
    const next = $('[data-fatwa-next]');
    if (previous) previous.addEventListener('click', () => step(-1));
    if (next) next.addEventListener('click', () => step(1));
    player.addEventListener('play', reflect);
    player.addEventListener('pause', reflect);
    player.addEventListener('ended', () => step(1));

    if (select) {
      const requested = new URLSearchParams(window.location.search).get('auteur');
      if (requested && rows.some((row) => row.dataset.author === requested)) {
        select.value = requested;
      }
      select.addEventListener('change', applyFilters);
    }
    if (search) {
      search.addEventListener('input', applyFilters);
      search.addEventListener('search', applyFilters);
    }
    applyFilters();
  }

  /* ---------- Khassida du jour : choix local selon la date ---------- */
  const khassidaDuJour = [
    {title: "COMPLET ALBUM MAGAL 1445 2023 KOUREL HT", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20COMPLET%20ALBUM%20MAGAL%201445%202023%20%20KOUREL%20HT.mp3"},
    {title: "Hizbut Tarqiyyah Darou KHoudoss Touba Magal Touba 2023 Kourel 1", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20Hizbut%20Tarqiyyah%20Darou%20KHoudoss%20Touba%20Magal%20Touba%202023%20Kourel%201.mp3"},
    {title: "Khassasïd Diaalibatou Maraxib interpréter par Serigne Ibrahima Gueye", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20Khassas%C3%AFd_%20Diaalibatou%20Maraxib%20interpr%C3%A9ter%20par%20Serigne%20Ibrahima%20Gueye.mp3"},
    {title: "KHASSIDA SPECIAL DAAJU SERIGNE CISSE", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20KHASSIDA%20%20%20SPECIAL%20DAAJU%20SERIGNE%20CISSE.mp3"},
    {title: "KHASSIDA KOUREL MAGAL 2023 Sélection Meilleure Prestation Hizbout Tarqiyyah", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20KHASSIDA%20KOUREL%20MAGAL%202023_%20S%C3%A9lection%20Meilleure%20Prestation%20Hizbout%20Tarqiyyah.mp3"},
    {title: "KHASSIDA KOUREL RAMADAN 2022 SELECTION DES MEILLEURS DECLAMATIONS", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20KHASSIDA%20KOUREL%20RAMADAN%202022_%20SELECTION%20DES%20MEILLEURS%20DECLAMATIONS.mp3"},
    {title: "KHASSIDA KOUREL RAMADAN 2023 SÉLECTION MEILLEUR PRESTATION HIZBOUT TARQIYYAH Résidence SéxulXadim", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20KHASSIDA%20KOUREL%20RAMADAN%202023_%20S%C3%89LECTION%20MEILLEUR%20PRESTATION%20HIZBOUT%20TARQIYYAH__%20R%C3%A9sidence%20S%C3%A9xulXadim.mp3"},
    {title: "KHASSIDA RAMADAN 2023 SELECTION MEILLEURS DECLAMATION", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20KHASSIDA%20RAMADAN%202023%20SELECTION%20MEILLEURS%20DECLAMATION.mp3"},
    {title: "Khassida Compilation Kurel 1A Touba, Al Mashrabu'c Châfî, Ramadan 1444 2023", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20Khassida_%20Compilation%20Kurel%201A%20%20%20Touba%2C%20Al%20Mashrabu%27c%20Ch%C3%A2f%C3%AE%2C%20Ramadan%201444%20_2023.mp3"},
    {title: "KOUREL RAMADAN 2023 « Mashrabu Çâfî minal manbahi Shâfî» SELECTION DES MEILLEURS DECLAMATIONS", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20KOUREL%20RAMADAN%202023%20%C2%AB%20Mashrabu%20%C3%87%C3%A2f%C3%AE%20minal%20manbahi%20Sh%C3%A2f%C3%AE%C2%BB_%20SELECTION%20DES%20MEILLEURS%20DECLAMATIONS.mp3"},
    {title: "Kun katimane Kourel 1 Hizbut Tarqqiyyah 06e. jour Ramadan 2019 1440", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20Kun%20katimane%20_%20Kourel%201%20Hizbut%20Tarqqiyyah_%2006e.%20jour%20Ramadan%202019%20_%201440.mp3"},
    {title: "Lirabine Khaforine Baye Ablaye Niang Kurel 1 Tout Tank HTDKH Touba DUNDAL WEERU KOOR", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20Lirabine%20Khaforine%20Baye%20Ablaye%20Niang%20Kurel%201%20Tout%20Tank%20HTDKH%20Touba%20DUNDAL%20WEERU%20KOOR.mp3"},
    {title: "MAGAL 2023 SELECTION MEILLEURE PRESTATION HTDKH", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20MAGAL%202023_%20SELECTION%20MEILLEURE%20PRESTATION%20HTDKH.mp3"},
    {title: "Matlabul Fawzayni S Moustapha Seck", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20Matlabul%20Fawzayni%20%20%20S%20%20Moustapha%20Seck.mp3"},
    {title: "MOUKHADIMAT KOURÉL MASSALIKOUL DJINANE KEUR SERIGNE MBACKÉ ABDOULAHI", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20MOUKHADIMAT_%20KOUR%C3%89L%20MASSALIKOUL%20DJINANE_KEUR%20SERIGNE%20MBACK%C3%89%20ABDOULAHI.mp3"},
    {title: "RADITOU KUREL 1 ADOLESCENT HIZBUT TARQIYYAH RAMADAN 2023", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/-%20RADITOU%20KUREL%201%20ADOLESCENT%20HIZBUT%20TARQIYYAH%20RAMADAN%202023.mp3"},
    {title: "332 Khassida Ikfini Kurel 1 Hizbut Tarqyyah Mbacké Kadior 2015", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/332%20-%20Khassida%20Ikfini%20Kurel%201%20Hizbut%20Tarqyyah%20Mbacke%CC%81%20Kadior%202015.mp3"},
    {title: "KHASSIDA MAGAL TOUBA 2020 HT & HTDKH 18 SAFAR 2020 1442", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/KHASSIDA%20-%20MAGAL%20TOUBA%20%202020%20HT%20%26%20HTDKH%2018%20SAFAR%202020%20-%201442.mp3"},
    {title: "KHASSIDA MAGAL TOUBA 2020 HT & HTDKH 18 SAFAR 2023 1445", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/KHASSIDA%20-%20MAGAL%20TOUBA%202020%20HT%20%26%20HTDKH%2018%20SAFAR%202023%20-%201445.mp3"},
    {title: "KHASSIDA MAGAL TOUBA 2021 HT 18 SAFAR 2021 1443", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/KHASSIDA%20-%20MAGAL%20TOUBA%202021%20HT%2018%20SAFAR%202021%20-%201443.mp3"},
    {title: "KHASSIDA MAGAL TOUBA 2022 HT & HTDKH 18 SAFAR 2022 1444", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/KHASSIDA%20-%20MAGAL%20TOUBA%202022%20HT%20%26%20HTDKH%2018%20SAFAR%202022%20-%201444.mp3"},
    {title: "La prestation de S. Ibra GUEYE (Vivification du Ramadan à la Grande Mosquée de Touba Episode 2 )", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/La%20prestation%20de%20S.%20Ibra%20GUEYE%20%20%28Vivification%20du%20Ramadan%20%C3%A0%20la%20Grande%20Mosqu%C3%A9e%20de%20Touba%20-%20Episode%202%20%29.mp3"},
    {title: "MAGAL TOUBA 2023 SINDIDI HIZBUT DAROU KHOUDOSS", url: "https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev/AUDIO/MAGAL%20TOUBA%202023%20-%20SINDIDI%20-%20HIZBUT%20DAROU%20KHOUDOSS.mp3"}
  ];

  function initKhassidaDuJour() {
    const now = new Date();
    const day = Math.floor(
      (Date.UTC(now.getFullYear(), now.getMonth(), now.getDate()) - Date.UTC(2026, 0, 0)) / 86400000
    );
    const track = khassidaDuJour[Math.abs(day) % khassidaDuJour.length];
    if (!track) return;

    // La bande affiche la même khassida que l’accueil, sur toutes les pages.
    document.querySelectorAll('.ticker-part-khassida').forEach((node) => {
      const link = node.querySelector('a');
      const dayLabel = T('Khassida du jour : ', 'Qasīda of the day: ', 'قصيدة اليوم: ', 'Qasīda del giorno: ');
      if (link) link.textContent = dayLabel + track.title;
      else node.textContent = dayLabel + track.title;
    });

    const section = $('#khassida-du-jour');
    const audio = $('#khassida-player');
    const title = $('#khassida-titre');
    const label = $('#khassida-date');
    if (!section || !audio || !title || !label) return;
    audio.src = track.url;
    audio.setAttribute('aria-label', T('Écouter ', 'Listen to ', 'استمع إلى ', 'Ascolta ') + track.title);
    title.textContent = track.title;
    label.textContent = new Intl.DateTimeFormat({ fr: 'fr-FR', en: 'en-GB', ar: 'ar-u-nu-latn', it: 'it-IT' }[LANG] || 'fr-FR', {
      weekday: 'long', day: 'numeric', month: 'long'
    }).format(now);
  }

  /* ---------- Bande d’infos : météo/change repliés, masquage mémorisé ---------- */
  function initTickerLight() {
    const tickers = $$('.ticker');
    if (!tickers.length) return;
    $$('.ticker .ticker-group').forEach((group) => {
      if ($('[data-quran-ticker]', group)) return;
      const item = document.createElement('span');
      item.className = 'ticker-part ticker-part-site';
      item.setAttribute('data-quran-ticker', '');
      const link = document.createElement('a');
      link.className = 'ticker-link';
      link.href = ROOT + 'coran.html';
      link.textContent = T('Coran', 'Quran', 'القرآن', 'Corano');
      if (group.getAttribute('aria-hidden') === 'true') link.tabIndex = -1;
      item.append(link, T(' : 114 sourates en arabe · Mohamed Siddiq Al-Minshawi, Abdel Basset Abdessamad, Mahmoud Khalil Al-Husary et Abdur-Rahman As-Sudais · Taille du texte, suivi des versets et lecture en continu', ': 114 surahs in Arabic · Mohamed Siddiq Al-Minshawi, Abdel Basset Abdessamad, Mahmoud Khalil Al-Husary and Abdur-Rahman As-Sudais · Text size, verse tracking and continuous reading', ': 114 سورة بالعربية · Mohamed Siddiq Al-Minshawi وAbdel Basset Abdessamad وMahmoud Khalil Al-Husary وAbdur-Rahman As-Sudais · حجم النص وتتبع الآيات والقراءة المتواصلة', ': 114 sure in arabo · Mohamed Siddiq Al-Minshawi, Abdel Basset Abdessamad, Mahmoud Khalil Al-Husary e Abdur-Rahman As-Sudais · Dimensione del testo, segui i versetti e lettura continua'));
      const dot = document.createElement('span');
      dot.className = 'ticker-dot';
      dot.setAttribute('aria-hidden', 'true');
      dot.textContent = '◆';
      group.prepend(item, dot);
    });
    const read = (key) => {
      try { return localStorage.getItem(key); } catch (_) { return null; }
    };
    const write = (key, value) => {
      try { localStorage.setItem(key, value); } catch (_) { /* navigation privée */ }
    };
    const hiddenKey = 'diiwaanu-ticker-hidden';
    const detailsKey = 'diiwaanu-ticker-details';
    const hidden = read(hiddenKey) === '1';
    const details = read(detailsKey) === '1';
    document.body.classList.toggle('ticker-hidden', hidden);


  }

  document.addEventListener('DOMContentLoaded', () => {
    initVisitorCounter();
    initTickerLight();
    initMenu();
    initNotifyForm();
    initLibrary();
    initAudioPlaylist();
    initRajazPlaylist();
    initLyricsPlaylist();
    initFatwaPlaylist();
    initGlobalSearch();
    initMourideNav();
    initConferenceMenu();
    initMourideGallery();
    initToTop();
    initKhassidaDuJour();
  });
})();
