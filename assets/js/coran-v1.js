(() => {
  const byId = id => document.getElementById(id);
  const audio = byId('qAudio');
  const chapterSelect = byId('qChapter');
  const reciter = byId('qReciter');
  const continuous = byId('qContinuous');
  const play = byId('qPlay');
  const followButton = byId('qFollow');
  const ayahs = byId('qAyahs');
  const status = byId('qStatus');
  const reciters = { shuraim: 'Shuraym', basit: 'AbdulBaset/Murattal' };
  const fatihaAudio = audio.getAttribute('src');
  // Al-Fatiha/Shuraim: starts already validated on this exact recording.
  const fatihaStarts = [2.843, 5.564, 9.014, 12.245, 14.986, 19.917, 23.378];
  let chapter = 1;
  let verse = 1;
  let verseCount = 7;
  let active = null;
  let follow = false;
  let fontScale = 1;
  let busy = false;
  let requestId = 0;
  let chapters;

  const isOriginalFatiha = () => chapter === 1 && reciter.value === 'shuraim';
  const setStatus = message => { status.textContent = message; };
  const pad = number => String(number).padStart(3, '0');

  function sync() {
    let next = null;
    if (follow) {
      next = isOriginalFatiha()
        ? fatihaStarts.findLastIndex(start => audio.currentTime >= start) + 1 || null
        : verse;
    }
    if (active === next) return;
    if (active !== null) ayahs.children[active - 1]?.classList.remove('active');
    active = next;
    if (next === null) return;
    const row = ayahs.children[next - 1];
    row.classList.add('active');
    row.scrollIntoView({ block: 'center', behavior: 'smooth' });
  }

  function resetHighlight() {
    if (active !== null) ayahs.children[active - 1]?.classList.remove('active');
    active = null;
  }

  function setTrack(number) {
    verse = number;
    audio.src = isOriginalFatiha()
      ? fatihaAudio
      : `https://verses.quran.foundation/${reciters[reciter.value]}/mp3/${pad(chapter)}${pad(number)}.mp3`;
    byId('qTrack').textContent = isOriginalFatiha() ? '' : `Verset ${number} sur ${verseCount}`;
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

  function renderVerses(texts) {
    const rows = texts.map((text, index) => {
      const row = document.createElement('article');
      row.className = 'q-ayah';
      const paragraph = document.createElement('p');
      paragraph.className = 'q-ayah-text';
      paragraph.dir = 'rtl';
      paragraph.lang = 'ar';
      paragraph.textContent = text;
      const number = document.createElement('span');
      number.className = 'q-ayah-num';
      number.textContent = String(index + 1);
      number.setAttribute('aria-label', `Verset ${index + 1}`);
      row.append(paragraph, number);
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
      const { ar, name, verses } = (await readChapters())[number - 1];
      if (id !== requestId) return;
      resetHighlight();
      chapter = number;
      verseCount = verses.length;
      chapterSelect.value = String(number);
      byId('qTitle').textContent = name;
      byId('qArabicTitle').textContent = ar;
      byId('qCount').textContent = `${verseCount} versets`;
      renderVerses(verses);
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
    if (!isOriginalFatiha() && verse < verseCount) {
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
})();
