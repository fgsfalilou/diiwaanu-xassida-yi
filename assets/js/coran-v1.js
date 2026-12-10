(() => {
  const byId = id => document.getElementById(id);
  const audio = byId('qAudio');
  const chapterSelect = byId('qChapter');
  const reciter = byId('qReciter');
  const continuous = byId('qContinuous');
  const play = byId('qPlay');
  const followButton = byId('qFollow');
  const trButton = byId('qTranslation');
  const ayahs = byId('qAyahs');
  const status = byId('qStatus');
  const reciters = {
    minshawi: 'https://verses.quran.foundation/Minshawi/Murattal/mp3',
    basit: 'https://verses.quran.foundation/AbdulBaset/Murattal/mp3',
    husary: 'https://mirrors.quranicaudio.com/everyayah/Husary_64kbps',
    sudais: 'https://verses.quran.foundation/Sudais/mp3',
  };
  let chapter = 1;
  let verse = 1;
  let verseCount = 7;
  let active = null;
  let follow = false;
  // Par défaut : texte continu comme un mushaf, sans traduction.
  let showTranslation = false;
  let fontScale = 1;
  let busy = false;
  let requestId = 0;
  let chapters;
  let translations = [];

  const setStatus = message => { status.textContent = message; };
  const pad = number => String(number).padStart(3, '0');

  function sync() {
    const next = follow ? verse : null;
    if (active === next) return;
    if (active !== null) ayahs.children[active - 1]?.classList.remove('active');
    active = next;
    if (next === null) return;
    const row = ayahs.children[next - 1];
    if (row) {
      row.classList.add('active');
      row.scrollIntoView({ block: 'center', behavior: 'smooth' });
    }
  }

  function resetHighlight() {
    if (active !== null) ayahs.children[active - 1]?.classList.remove('active');
    active = null;
  }

  function setTrack(number) {
    verse = number;
    audio.src = `${reciters[reciter.value]}/${pad(chapter)}${pad(number)}.mp3`;
    byId('qTrack').textContent = `Verset ${number} sur ${verseCount}`;
  }

  async function startAudio() {
    try {
      await audio.play();
    } catch (error) {
      if (error.name === 'AbortError') return;
      setStatus(error.name === 'NotAllowedError'
        ? 'Appuie sur Lecture pour reprendre la récitation.'
        : 'Lecture impossible. Vérifie la connexion puis réessaie.');
    }
  }

  function readChapters() {
    chapters ??= fetch('assets/quran/chapitres-v1.json').then(response => {
      if (!response.ok) throw new Error('Coran indisponible');
      return response.json().then(data => data.chapters);
    }).catch(error => { chapters = undefined; throw error; });
    return chapters;
  }

  function readTranslation(number) {
    return fetch(`assets/quran/fr/${pad(number)}.json`).then(response => {
      if (!response.ok) throw new Error('Traduction indisponible');
      return response.json();
    }).then(data => (data.ayahs || []).map(item => item.text || ''))
      .catch(() => []);
  }

  const arabicDigits = number =>
    String(number).replace(/\d/g, d => String.fromCharCode(0x0660 + Number(d)));

  function renderVerses(texts) {
    // Sans traduction : texte continu comme dans un mushaf, le numéro du verset
    // puis la suite sur la même ligne.
    active = null;
    ayahs.classList.toggle('q-mushaf', !showTranslation);
    if (!showTranslation) {
      const spans = texts.map((text, index) => {
        const verseEl = document.createElement('span');
        verseEl.className = 'q-ayah';
        verseEl.dataset.ayah = String(index + 1);
        const body = document.createElement('span');
        body.className = 'q-ayah-text';
        body.lang = 'ar';
        body.textContent = text;
        const number = document.createElement('span');
        number.className = 'q-ayah-num';
        number.textContent = arabicDigits(index + 1);
        number.setAttribute('aria-label', `Verset ${index + 1}`);
        verseEl.append(body, '\u00A0', number, ' ');
        return verseEl;
      });
      ayahs.replaceChildren(...spans);
      return;
    }
    const rows = texts.map((text, index) => {
      const row = document.createElement('article');
      row.className = 'q-ayah';
      row.dataset.ayah = String(index + 1);
      const main = document.createElement('div');
      main.className = 'q-ayah-main';
      const paragraph = document.createElement('p');
      paragraph.className = 'q-ayah-text';
      paragraph.dir = 'rtl';
      paragraph.lang = 'ar';
      paragraph.textContent = text;
      main.append(paragraph);
      const tr = translations[index];
      if (showTranslation && tr) {
        const trp = document.createElement('p');
        trp.className = 'q-ayah-tr';
        trp.lang = 'fr';
        trp.textContent = tr;
        main.append(trp);
      }
      const number = document.createElement('span');
      number.className = 'q-ayah-num';
      number.textContent = String(index + 1);
      number.setAttribute('aria-label', `Verset ${index + 1}`);
      row.append(main, number);
      return row;
    });
    ayahs.replaceChildren(...rows);
  }

  async function openChapter(number, autoplay = false) {
    const id = ++requestId;
    audio.pause();
    busy = true;
    play.disabled = true;
    reciter.disabled = true;
    setStatus('Chargement de la sourate…');
    try {
      const [chapterData, tr] = await Promise.all([
        readChapters().then(list => list[number - 1]),
        readTranslation(number),
      ]);
      if (id !== requestId) return;
      resetHighlight();
      chapter = number;
      verseCount = chapterData.verses.length;
      translations = tr;
      chapterSelect.value = String(number);
      byId('qTitle').textContent = chapterData.name;
      byId('qArabicTitle').textContent = chapterData.ar;
      byId('qCount').textContent = `${verseCount} versets`;
      renderVerses(chapterData.verses);
      setTrack(1);
      setStatus('Sourate prête à lire.');
      if (autoplay && continuous.checked) {
        byId('qTitle').scrollIntoView({ block: 'start' });
        void startAudio();
      }
    } catch (_) {
      if (id !== requestId) return;
      chapterSelect.value = String(chapter);
      setStatus('Impossible de charger la sourate. Réessaie avec une connexion.');
    } finally {
      if (id === requestId) {
        busy = false;
        play.disabled = false;
        reciter.disabled = false;
      }
    }
  }

  chapterSelect.addEventListener('change', () => void openChapter(Number(chapterSelect.value)));
  reciter.addEventListener('change', () => {
    audio.pause();
    resetHighlight();
    setTrack(1);
    setStatus('Récitant sélectionné.');
  });
  play.addEventListener('click', () => {
    if (audio.paused) void startAudio();
    else audio.pause();
  });
  audio.addEventListener('play', () => {
    play.textContent = 'Pause';
    setStatus('Récitation en cours.');
    sync();
  });
  audio.addEventListener('pause', () => { play.textContent = 'Lecture'; });
  audio.addEventListener('timeupdate', () => { if (!busy && !audio.paused) sync(); });
  audio.addEventListener('seeked', () => { if (!busy) sync(); });
  audio.addEventListener('error', () => setStatus('Lecture impossible. Vérifie la connexion puis réessaie.'));
  audio.addEventListener('ended', () => {
    if (busy || !audio.ended) return;
    if (verse < verseCount) {
      setTrack(verse + 1);
      void startAudio();
    } else if (continuous.checked && chapter < 114) {
      void openChapter(chapter + 1, true);
    } else {
      resetHighlight();
      setTrack(1);
      play.textContent = 'Lecture';
      setStatus('Fin de la sourate.');
    }
  });
  followButton.addEventListener('click', () => {
    follow = !follow;
    followButton.textContent = `Suivre la récitation : ${follow ? 'oui' : 'non'}`;
    followButton.setAttribute('aria-pressed', String(follow));
    if (!follow) resetHighlight();
    else if (!audio.paused || audio.currentTime > 0) sync();
  });
  byId('qFont').addEventListener('click', () => {
    fontScale = fontScale >= 1.5 ? 1 : +(fontScale + 0.15).toFixed(2);
    ayahs.style.setProperty('--q-font-scale', String(fontScale));
  });
  if (trButton) {
    trButton.addEventListener('click', () => {
      showTranslation = !showTranslation;
      trButton.textContent = `Traduction : ${showTranslation ? 'oui' : 'non'}`;
      trButton.setAttribute('aria-pressed', String(showTranslation));
      renderVerses((chapters && chapters[chapter - 1] && chapters[chapter - 1].verses) || Array.from(ayahs.querySelectorAll('.q-ayah-text')).map(p => p.textContent || ''));
    });
  }
  // Au chargement, la sourate affichée (Al-Fatiha) passe en texte continu ;
  // sa traduction est gardée pour le bouton « Traduction ».
  translations = Array.from(ayahs.querySelectorAll('.q-ayah-tr')).map(p => p.textContent || '');
  renderVerses(Array.from(ayahs.querySelectorAll('.q-ayah-text')).map(p => p.textContent || ''));
})();
