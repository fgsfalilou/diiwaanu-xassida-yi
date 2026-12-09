import 'dart:io';

// À lancer depuis la racine du dépôt : dart run tools/audit_site.dart
final dir = Directory.current.path;

void main() {
  final files = Directory(dir)
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.html'))
      .toList()
    ..sort((a, b) => a.uri.pathSegments.last.compareTo(b.uri.pathSegments.last));

  var problems = 0;
  final idsByFile = <String, Set<String>>{};
  final hrefRe = RegExp(r'href="([^"]+)"');
  final idRe = RegExp(r'\sid="([^"]+)"');

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final html = file.readAsStringSync();
    final ids = idRe.allMatches(html).map((m) => m.group(1)!).toList();
    idsByFile[name] = ids.toSet();
    if (ids.length != ids.toSet().length) {
      stdout.writeln('IDS DOUBLONNÉS $name : $ids');
      problems++;
    }
    final backdrops = '<div class="menu-backdrop"'.allMatches(html).length;
    if (backdrops != 1) {
      stdout.writeln('BACKDROP $name : $backdrops');
      problems++;
    }
    if (!html.contains('?v=biblio86')) {
      stdout.writeln('CACHE $name : absent');
      problems++;
    }
    // Contrôles d'accessibilité relevés par Lighthouse le 30 novembre 2026.
    final groupesMasques =
        RegExp(r'class="ticker-group" aria-hidden="true"([^>]*)>')
            .allMatches(html)
            .toList();
    if (groupesMasques.length != 1 ||
        !groupesMasques.first.group(1)!.contains('inert')) {
      stdout.writeln('A11Y $name : groupe dupliqué de la bande non inert');
      problems++;
    }
    for (final groupe in groupesMasques) {
      final fin = html.indexOf('</div>', groupe.end);
      const lien = 'class="ticker-link"';
      const lienSafe = 'tabindex="-1" class="ticker-link"';
      final bloc = fin < 0 ? '' : html.substring(groupe.end, fin);
      final liens = lien.allMatches(bloc).length;
      final securises = lienSafe.allMatches(bloc).length;
      if (liens == 0 || liens != securises) {
        stdout.writeln('A11Y $name : liens focalisables dans la bande masquée ($securises/$liens)');
        problems++;
      }
    }
    if (name == 'index.html' &&
        RegExp(r'<a[^>]*class="mouride-btn[^>]*aria-label=').hasMatch(html)) {
      stdout.writeln('A11Y index : aria-label contradictoire sur un bouton');
      problems++;
    }
    final bande = html.indexOf('class="ticker"');
    if (bande < 0 ||
        !html.contains('id="ticker-pause"') ||
        !html.contains('class="ticker-track"') ||
        bande > html.indexOf('<header')) {
      stdout.writeln('BANDE $name : absente ou trop basse');
      problems++;
    }
    final parts = const [
      'site',
      'meteo',
      'change',
      'agenda',
      'chiffres',
      'khassida',
    ];
    if (!html.contains('class="ticker-badge"') ||
        parts.any((part) =>
            !html.contains('class="ticker-part ticker-part-$part"')) ||
        !html.contains('class="ticker-link"')) {
      stdout.writeln('BANDE $name : rubriques modernes absentes');
      problems++;
    }
    if (!html.contains('humidité ') ||
        !html.contains('XOF') ||
        !html.contains('6 janvier 2027') ||
        !html.contains('236 conférences') ||
        !html.contains('1468 entrées')) {
      stdout.writeln('BANDE $name : informations enrichies absentes');
      problems++;
    }
    if (html.contains('ticker-part-source') || html.contains('lesoleil.sn')) {
      stdout.writeln('BANDE $name : rubrique Le Soleil encore présente');
      problems++;
    }
    if (html.contains('biblio28')) {
      stdout.writeln('CACHE $name : biblio28 restant');
      problems++;
    }
    if (!html.contains('https://www.diiwaanu-xassida-yi.com/')) {
      stdout.writeln('CANONIQUE $name : absent');
      problems++;
    }
  }

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final html = file.readAsStringSync();
    for (final match in hrefRe.allMatches(html)) {
      final href = match.group(1)!;
      if (href.startsWith('http') || href.startsWith('mailto:') || href.startsWith('tel:')) continue;
      if (href.startsWith('#')) {
        final anchor = href.substring(1);
        if (anchor.isNotEmpty && !idsByFile[name]!.contains(anchor)) {
          stdout.writeln('ANCRE MANQUANTE $name → $href');
          problems++;
        }
        continue;
      }
      final clean = href.split('#').first.split('?').first;
      if (clean.isEmpty) continue;
      final target = File('$dir/$clean');
      if (!target.existsSync()) {
        stdout.writeln('LIEN CASSÉ $name → $href');
        problems++;
        continue;
      }
      final anchor = href.contains('#') ? href.split('#').last : '';
      if (anchor.isNotEmpty && !idsByFile[clean]!.contains(anchor)) {
        stdout.writeln('ANCRE DISTANTE MANQUANTE $name → $href');
        problems++;
      }
    }
  }

  final sitemap = File('$dir/sitemap.xml').readAsStringSync();
  final locs = RegExp(r'<loc>([^<]+)</loc>').allMatches(sitemap).map((m) => m.group(1)!).toList();
  for (final loc in locs) {
    final name = loc.split('/').last.isEmpty ? 'index.html' : loc.split('/').last;
    if (!File('$dir/$name').existsSync()) {
      stdout.writeln('SITEMAP CASSÉ $loc');
      problems++;
    }
  }

  if (files.length != 38) {
    stdout.writeln('PAGES ATTENDUES : 38, trouvé ${files.length}');
    problems++;
  }
  if (locs.length != 38) {
    stdout.writeln('SITEMAP ATTENDU : 38 URL, trouvé ${locs.length}');
    problems++;
  }

  String read(String name) => File('$dir/$name').readAsStringSync();
  final home = read('index.html');
  for (final marker in ['id="accueil-rubriques"', 'class="bibliotheque-principale"', 'href="bibliotheque.html"', 'class="menu-raccourcis"', 'href="bibliotheque-arabe.html"', 'href="audio.html"', 'id="agenda-accueil"', 'href="actualites.html"', 'href="recherche.html"', 'href="conferences.html"', 'href="faq.html"', 'href="intervenants.html"']) {
    if (!home.contains(marker)) {
      stdout.writeln('ACCUEIL $marker : absent');
      problems++;
    }
  }

  if (home.contains('<span class="kicker">À la une</span>')) {
    stdout.writeln('ACCUEIL : bloc « À la une » toujours présent');
    problems++;
  }
  final homeApercus = 'class="youtube-preview"'.allMatches(home).length;
  if (homeApercus != 0) {
    stdout.writeln('ACCUEIL aperçus YouTube : $homeApercus (attendu 0, directs sur media.html)');
    problems++;
  }
  final raccourcis = RegExp(r'class="menu-raccourcis"[\s\S]*?</nav>').firstMatch(home)?.group(0) ?? '';
  final nbRaccourcis = '<a href='.allMatches(raccourcis).length;
  if (nbRaccourcis != 8) {
    stdout.writeln('ACCUEIL raccourcis du menu : $nbRaccourcis (attendu 8)');
    problems++;
  }
  final featureBlock = RegExp(r'id="fonctionnalites"[\s\S]*?(?=<section id="rubriques-site")')
      .firstMatch(home)?.group(0) ?? '';
  final featureCss = read('assets/css/site.css');
  const cardShot = 'url("../Fondecrandespallettes.jpg")';
  RegExp rule(String selector) => RegExp('${RegExp.escape(selector)}\\s*\\{([\\s\\S]*?)\\}');
  final prayerRule = rule('.card.prayer-card').firstMatch(featureCss)?.group(1) ?? '';
  final commonRule = rule('#fonctionnalites .features .card:not(.prayer-card)')
      .firstMatch(featureCss)?.group(1) ?? '';
  final nbCartes = '<article class="card'.allMatches(featureBlock).length;
  if (nbCartes != 9 ||
      'class="card prayer-card"'.allMatches(featureBlock).length != 1 ||
      featureBlock.contains('class="card feature-')) {
    stdout.writeln('ACCUEIL cartes de présentation : $nbCartes cartes (attendu 9)');
    problems++;
  }
  if (!prayerRule.contains(cardShot) ||
      !commonRule.contains(cardShot) ||
      prayerRule.contains('prayer_background.jpg') ||
      featureCss.contains('--card-shot') ||
      !File('$dir/assets/Fondecrandespallettes.jpg').existsSync()) {
    stdout.writeln('ACCUEIL fonds de présentation : photo unique manquante');
    problems++;
  }
  if (home.contains('<iframe') || home.contains('<video') || home.contains('VIDEOS/promo-')) {
    stdout.writeln('ACCUEIL : lecteur intégré ou vidéo de présentation détecté');
    problems++;
  }
  final voie = read('voie-mouride.html');
  for (final marker in ['id="sous-rubriques"', 'id="fondements"', 'id="lumiere"']) {
    if (!voie.contains(marker)) {
      stdout.writeln('VOIE $marker : absent');
      problems++;
    }
  }
  final faq = read('faq.html');
  if (!faq.contains('id="faq"') || RegExp(r'<details>').allMatches(faq).length < 6) {
    stdout.writeln('FAQ : page ou questions absentes');
    problems++;
  }
  final intervenants = read('intervenants.html');
  if (!intervenants.contains('id="intervenants"') ||
      RegExp(r'href="rajaz\.html\?artiste=').allMatches(intervenants).length < 40 ||
      RegExp(r'href="fatwa\.html\?auteur=').allMatches(intervenants).length < 2 ||
      RegExp(r'href="audio\.html#piste-').allMatches(intervenants).length < 23) {
    stdout.writeln('INTERVENANTS : page ou liens incomplets');
    problems++;
  }
  final chapitres = RegExp(r'href="xam-yoonwi\.html#chapitre-\d+"').allMatches(voie).length;
  if (chapitres < 6) {
    stdout.writeln('VOIE sous-rubriques : $chapitres liens de chapitre');
    problems++;
  }

  final audio = read('audio.html');
  final pistes = '<li class="playlist-row"'.allMatches(audio).length;
  final lecteurs = '<audio'.allMatches(audio).length;
  if (pistes != 23 || lecteurs != 1) {
    stdout.writeln('AUDIO : $pistes pistes, $lecteurs lecteurs');
    problems++;
  }
  if (audio.contains('download')) {
    stdout.writeln('AUDIO : lien de téléchargement présent');
    problems++;
  }

  final recherche = read('recherche.html');
  if (!recherche.contains('assets/js/search-data.js')) {
    stdout.writeln('RECHERCHE : index statique absent');
    problems++;
  }
  final indexJs = read('assets/js/search-data.js');
  final entrees = '"kind":'.allMatches(indexJs).length;
  if (entrees < 800) {
    stdout.writeln('RECHERCHE : $entrees entrées (attendu ≥ 800)');
    problems++;
  }
  if (RegExp(r'\}\s*\{').hasMatch(indexJs)) {
    stdout.writeln('RECHERCHE : deux entrées sans virgule');
    problems++;
  }
  final css = read('assets/css/site.css');
  for (final marker in [
    '/* ---------- Bande d’informations défilante ---------- */',
    '@keyframes ticker-scroll',
    'prefers-reduced-motion: reduce',
    'width: var(--tap);',
    '--ticker-red: #C62828;',
    'background: #FFFFFF;',
    'font-family: system-ui',
    '.ticker-part-meteo { color: var(--ticker-blue); }',
    'animation: ticker-scroll 60s linear infinite;',
    '--ticker-purple: #6A1B9A;',
    '--ticker-green: #0B6E4F;',
    '.ticker-link {',
    '.ticker-part-khassida { color: var(--ticker-green); }',
    'scroll-padding-top: 60px;',
    'z-index: 35;',
  ]) {
    if (!css.contains(marker)) {
      stdout.writeln('CSS BANDE $marker : absent');
      problems++;
    }
  }
  for (final obsolete in ['--ticker-orange:', '.ticker-part-source']) {
    if (css.contains(obsolete)) {
      stdout.writeln('CSS BANDE $obsolete : à retirer');
      problems++;
    }
  }
  if (!RegExp(r'\.ticker \{[^}]*position: sticky;[^}]*top: 0;',
          dotAll: true)
      .hasMatch(css.replaceAll('\r', ''))) {
    stdout.writeln('CSS BANDE : bande non fixe au défilement');
    problems++;
  }
  final siteJs = read('assets/js/site.js');
  for (final marker in [
    'function initAudioPlaylist()',
    'initAudioPlaylist();',
    'function initGlobalSearch()',
    'initGlobalSearch();',
    'function initKhassidaDuJour()',
    'initKhassidaDuJour();',
    "document.querySelectorAll('.ticker-part-khassida')",
  ]) {
    if (!siteJs.contains(marker)) {
      stdout.writeln('JS $marker : absent');
      problems++;
    }
  }

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final html = file.readAsStringSync();
    if (!html.contains('<noscript>') || !html.contains('href="agenda.html"') || !html.contains('href="recherche.html"')) {
      stdout.writeln('NAVIGATION $name : noscript ou nouveaux liens absents');
      problems++;
    }
    final menu = RegExp(r'<aside id="site-menu"[\s\S]*?</aside>').firstMatch(html)?.group(0) ?? '';
    final noscript = RegExp(r'<noscript>[\s\S]*?</noscript>').firstMatch(html)?.group(0) ?? '';
    if ('class="header-xam"'.allMatches(html).length != 1 ||
        'href="xassida-lyrics.html"'.allMatches(menu).length != 1 ||
        menu.contains('href="xam-yoonwi.html"') ||
        !noscript.contains('href="xassida-lyrics.html"')) {
      stdout.writeln('NAVIGATION $name : accès XAM ou Xassida Lyrics incorrect');
      problems++;
    }
  }

  final homeButtons = read('index.html');
  for (final marker in ['class="mouride-actions"', '>Info mouride<', '>Xam sa serigne<', '>Xam sa diine<', '>Galerie mouride<', '>Taalif<', '>Conférences<', 'mouride-btn-rajaz', 'mouride-btn-fatwa']) {
    if (!homeButtons.contains(marker)) {
      stdout.writeln('BOUTONS $marker : absents');
      problems++;
    }
  }
  if (homeButtons.indexOf('id="conferences-toggle"') >=
      homeButtons.indexOf('mouride-btn-rajaz')) {
    stdout.writeln('BOUTONS Rajaz : doit suivre Conférences sur l’accueil');
    problems++;
  }
  if (!File('$dir/assets/pdf/xarnubi.pdf').existsSync()) {
    stdout.writeln('PDF Taalif : assets/pdf/xarnubi.pdf absent');
    problems++;
  }
  final taalif = read('taalif.html');
  if (!taalif.contains('id="taalif"') ||
      !taalif.contains('class="taalif-palette"') ||
      RegExp(r'class="vers"').allMatches(taalif).length < 1000) {
    stdout.writeln('TAALIF : page, palette ou vers absents');
    problems++;
  }
  final voieInfos = read('voie-mouride.html');
  for (final anchor in ['info-mouride', 'xam-sa-serigne', 'xam-sa-diine', 'galerie-mouride', 'conferences']) {
    if (!voieInfos.contains('id="$anchor"')) {
      stdout.writeln('SECTION $anchor : absente');
      problems++;
    }
  }
  if (RegExp(r'class="gallery-item"').allMatches(voieInfos).length < 12) {
    stdout.writeln('GALERIE : moins de 12 portraits');
    problems++;
  }
  final jsMouride = read('assets/js/site.js');
  if (!jsMouride.contains('function initMourideGallery()') || !jsMouride.contains('initMourideGallery();')) {
    stdout.writeln('JS galerie : absent');
    problems++;
  }

  final media = read('media.html');
  if (media.contains('id="nos-videos"') ||
      media.contains('<video') ||
      media.contains('VIDEOS/promo-')) {
    stdout.writeln('MEDIA : lecteur vidéo encore présent');
    problems++;
  }
  if (media.contains('youtube.com/embed') || media.contains('youtube-nocookie') || media.contains('<iframe')) {
    stdout.writeln('MEDIA : lecteur YouTube intégré détecté');
    problems++;
  }
  final indexVideos = '"kind":"Vidéo"'.allMatches(indexJs).length;
  if (indexVideos != 0) {
    stdout.writeln('INDEX vidéos : $indexVideos (attendu 0)');
    problems++;
  }
  if (recherche.contains('data-search-kind="Vidéo"')) {
    stdout.writeln('RECHERCHE filtre vidéos : encore présent');
    problems++;
  }
  final youtubePreviews = 'class="youtube-preview"'.allMatches(media).length;
  if (youtubePreviews != 7) {
    stdout.writeln('MEDIA aperçus YouTube : $youtubePreviews (attendu 7)');
    problems++;
  }
  for (final marker in [
    'id="direct-youtube"',
    'assets/youtube-previews/gmt-tv.jpg',
    'assets/youtube-previews/touba-tv.jpg',
    'target="_blank" rel="noopener noreferrer"',
  ]) {
    if (!media.contains(marker)) {
      stdout.writeln('MEDIA $marker : absent');
      problems++;
    }
  }
  if (media.contains('i.ytimg.com') || media.contains('youtube.com/embed') || media.contains('<iframe')) {
    stdout.writeln('MEDIA : chargement tiers ou lecteur intégré détecté');
    problems++;
  }
  final indexChaines = '"kind":"Chaîne YouTube"'.allMatches(indexJs).length;
  if (indexChaines != 7) {
    stdout.writeln('INDEX chaînes : $indexChaines (attendu 7)');
    problems++;
  }
  if (!recherche.contains('data-search-kind="Chaîne YouTube"')) {
    stdout.writeln('RECHERCHE filtre chaînes : absent');
    problems++;
  }
  final confPage = read('conferences.html');
  final conferences = 'class="playlist-row"'.allMatches(confPage).length;
  if (conferences != 22) {
    stdout.writeln('CONFERENCES pistes : $conferences (attendu 22)');
    problems++;
  }
  final confCss = read('assets/css/site.css');
  if (!confPage.contains('id="conferences"') ||
      !confPage.contains('id="playlist"') ||
      !confPage.contains('id="piste-01"') ||
      !confPage.contains('id="piste-22"') ||
      !confPage.contains('assets/conferences/serigne-moustapha-saliou.jpg') ||
      !confCss.contains('serigne-moustapha-saliou-clair.jpg') ||
      !confCss.contains('.conf-stage') ||
      !confCss.contains('.conf-playlist')) {
    stdout.writeln('CONFERENCES : page dédiée incomplète');
    problems++;
  }
  if (!confPage.contains('/CONFERENCES/s._moustapha_saliou_-_01.mp3') ||
      !confPage.contains('/CONFERENCES/s._moustapha_saliou_-_22.mp3')) {
    stdout.writeln('CONFERENCES : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<audio\b').allMatches(confPage).length != 1) {
    stdout.writeln('CONFERENCES : le lecteur unique est attendu');
    problems++;
  }
  final saliouPage = read('conferences-saliou-sow.html');
  final saliouCount = 'class="playlist-row"'.allMatches(saliouPage).length;
  if (saliouCount != 36) {
    stdout.writeln('SALIOU SOW pistes : $saliouCount (attendu 36)');
    problems++;
  }
  final saliouCss = read('assets/css/site.css');
  if (!saliouPage.contains('id="conferences"') ||
      !saliouPage.contains('id="playlist"') ||
      !saliouPage.contains('id="saliou-piste-01"') ||
      !saliouPage.contains('id="saliou-piste-36"') ||
      !saliouPage.contains('assets/conferences/serigne-saliou-sow.png') ||
      !saliouCss.contains('.conf-saliou .conf-header') ||
      !saliouCss.contains('serigne-saliou-sow.png')) {
    stdout.writeln('SALIOU SOW : page dédiée incomplète');
    problems++;
  }
  if (!saliouPage.contains('/CONFERENCES_SALIOU_SOW/s._saliou_sow_-_01.mp3') ||
      !saliouPage.contains('/CONFERENCES_SALIOU_SOW/s._saliou_sow_-_36.mp3')) {
    stdout.writeln('SALIOU SOW : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<audio\b').allMatches(saliouPage).length != 1) {
    stdout.writeln('SALIOU SOW : le lecteur unique est attendu');
    problems++;
  }
  final boussoPage = read('conferences-bousso-seck.html');
  final boussoCount = 'class="playlist-row"'.allMatches(boussoPage).length;
  if (boussoCount != 14) {
    stdout.writeln('BOUSSO SECK pistes : $boussoCount (attendu 14)');
    problems++;
  }
  final boussoCss = read('assets/css/site.css');
  if (!boussoPage.contains('id="conferences"') ||
      !boussoPage.contains('id="playlist"') ||
      !boussoPage.contains('id="bousso-piste-01"') ||
      !boussoPage.contains('id="bousso-piste-14"') ||
      !boussoPage.contains('assets/conferences/serigneboussoseck.png') ||
      !boussoCss.contains('.conf-bousso .conf-header') ||
      !boussoCss.contains('serigneboussoseck.png')) {
    stdout.writeln('BOUSSO SECK : page dédiée incomplète');
    problems++;
  }
  if (!boussoPage.contains('/CONFERENCES_BOUSSO_SECK/s._bousso_seck_-_01.mp3') ||
      !boussoPage.contains('/CONFERENCES_BOUSSO_SECK/s._bousso_seck_-_14.mp3')) {
    stdout.writeln('BOUSSO SECK : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<audio\b').allMatches(boussoPage).length != 1) {
    stdout.writeln('BOUSSO SECK : le lecteur unique est attendu');
    problems++;
  }
  final bassirouPage = read('conferences-bassirou-mbacke.html');
  final bassirouCount = 'class="playlist-row"'.allMatches(bassirouPage).length;
  if (bassirouCount != 130) {
    stdout.writeln('BASSIROU MBACKE pistes : $bassirouCount (attendu 130)');
    problems++;
  }
  final bassirouCss = read('assets/css/site.css');
  if (!bassirouPage.contains('id="conferences"') ||
      !bassirouPage.contains('id="playlist"') ||
      !bassirouPage.contains('id="bassirou-piste-001"') ||
      !bassirouPage.contains('id="bassirou-piste-130"') ||
      !bassirouPage.contains('assets/conferences/serignebassiroumbackexelcom.png') ||
      !bassirouCss.contains('.conf-bassirou .conf-header') ||
      !bassirouCss.contains('serignebassiroumbackexelcom.png')) {
    stdout.writeln('BASSIROU MBACKE : page dédiée incomplète');
    problems++;
  }
  if (!bassirouPage.contains('/CONFERENCES_BASSIROU_MBACKE/s._bassirou_mbacke_-_001.mp3') ||
      !bassirouPage.contains('/CONFERENCES_BASSIROU_MBACKE/s._bassirou_mbacke_-_130.mp3')) {
    stdout.writeln('BASSIROU MBACKE : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<audio\b').allMatches(bassirouPage).length != 1) {
    stdout.writeln('BASSIROU MBACKE : le lecteur unique est attendu');
    problems++;
  }
  final djilyPage = read('conferences-djily-mbacke.html');
  final djilyCount = 'class="playlist-row"'.allMatches(djilyPage).length;
  if (djilyCount != 10) {
    stdout.writeln('DJILY MBACKE pistes : $djilyCount (attendu 10)');
    problems++;
  }
  final djilyCss = read('assets/css/site.css');
  if (!djilyPage.contains('id="conferences"') ||
      !djilyPage.contains('id="playlist"') ||
      !djilyPage.contains('id="djily-piste-01"') ||
      !djilyPage.contains('id="djily-piste-10"') ||
      !djilyPage.contains('assets/conferences/serignedjilymbacke.png') ||
      !djilyCss.contains('.conf-djily .conf-header') ||
      !djilyCss.contains('serignedjilymbacke.png')) {
    stdout.writeln('DJILY MBACKE : page dédiée incomplète');
    problems++;
  }
  if (!djilyPage.contains('/CONFERENCES_DJILY_MBACKE/s._djily_mbacke_-_01.mp3') ||
      !djilyPage.contains('/CONFERENCES_DJILY_MBACKE/s._djily_mbacke_-_10.mp3')) {
    stdout.writeln('DJILY MBACKE : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<audio\b').allMatches(djilyPage).length != 1) {
    stdout.writeln('DJILY MBACKE : le lecteur unique est attendu');
    problems++;
  }
  final rajazPage = read('rajaz.html');
  final rajazCount = '<li class="playlist-row"'.allMatches(rajazPage).length;
  if (rajazCount != 230) {
    stdout.writeln('RAJAZ pistes : $rajazCount (attendu 230)');
    problems++;
  }
  if (!rajazPage.contains('id="rajaz-piste-001"') ||
      !rajazPage.contains('id="rajaz-piste-234"') ||
      !rajazPage.contains('id="rajaz-player"') ||
      !rajazPage.contains('id="rajaz-artist"') ||
      !rajazPage.contains('id="rajaz-search"') ||
      !rajazPage.contains('id="rajaz-count"')) {
    stdout.writeln('RAJAZ : page dédiée incomplète');
    problems++;
  }
  if (!rajazPage.contains('/RAJAZ/s._rajaz_-_001.mp3') ||
      !rajazPage.contains('/RAJAZ/s._rajaz_-_234.mp3')) {
    stdout.writeln('RAJAZ : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<audio\b').allMatches(rajazPage).length != 1) {
    stdout.writeln('RAJAZ : le lecteur unique est attendu');
    problems++;
  }
  if (!siteJs.contains('function initRajazPlaylist()') ||
      !siteJs.contains('initRajazPlaylist();') ||
      !read('assets/css/site.css').contains('.rajaz-filters')) {
    stdout.writeln('RAJAZ : filtres ou CSS absents');
    problems++;
  }
  final lyricsPage = read('xassida-lyrics.html');
  final lyricsCount = '<li class="lyrics-card"'.allMatches(lyricsPage).length;
  if (lyricsCount != 20) {
    stdout.writeln('LYRICS vidéos : $lyricsCount (attendu 20)');
    problems++;
  }
  if (!lyricsPage.contains('id="lyrics-video-01"') ||
      !lyricsPage.contains('id="lyrics-video-20"') ||
      !lyricsPage.contains('id="lyrics-player"') ||
      !lyricsPage.contains('id="lyrics-search"') ||
      !lyricsPage.contains('id="lyrics-count"')) {
    stdout.writeln('LYRICS : page dédiée incomplète');
    problems++;
  }
  if (!lyricsPage.contains('/XASSIDA_LYRICS/xassida_lyrics_-_01.mp4') ||
      !lyricsPage.contains('/XASSIDA_LYRICS/xassida_lyrics_-_20.mp4')) {
    stdout.writeln('LYRICS : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<video\b').allMatches(lyricsPage).length != 1 ||
      !lyricsPage.contains('preload="none"') ||
      lyricsPage.contains('autoplay') ||
      !File('$dir/assets/lyrics/poster-01.jpg').existsSync() ||
      !File('$dir/assets/lyrics/poster-20.jpg').existsSync()) {
    stdout.writeln('LYRICS : lecteur unique, posters ou absence d’autoplay incorrecte');
    problems++;
  }
  if (!siteJs.contains('function initLyricsPlaylist()') ||
      !siteJs.contains('initLyricsPlaylist();') ||
      !read('assets/css/site.css').contains('.lyrics-filters')) {
    stdout.writeln('LYRICS : filtres, JS ou CSS absents');
    problems++;
  }
  if (!indexJs.contains('{"kind":"Page","title":"Xassida Lyrics"') ||
      !indexJs.contains('"url":"xassida-lyrics.html"')) {
    stdout.writeln('INDEX Xassida Lyrics : entrée absente');
    problems++;
  }
  final fatwaPage = read('fatwa.html');
  final fatwaCount = '<li class="playlist-row"'.allMatches(fatwaPage).length;
  if (fatwaCount != 61) {
    stdout.writeln('FATWA pistes : $fatwaCount (attendu 61)');
    problems++;
  }
  if (!fatwaPage.contains('id="fatwa-piste-001"') ||
      !fatwaPage.contains('id="fatwa-piste-061"') ||
      !fatwaPage.contains('id="fatwa-player"') ||
      !fatwaPage.contains('id="fatwa-author"') ||
      !fatwaPage.contains('id="fatwa-search"') ||
      !fatwaPage.contains('id="fatwa-count"')) {
    stdout.writeln('FATWA : page dédiée incomplète');
    problems++;
  }
  if (!fatwaPage.contains('/FATWA/fatwa_001.mp3') ||
      !fatwaPage.contains('/FATWA/fatwa_061.mp3')) {
    stdout.writeln('FATWA : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<audio\b').allMatches(fatwaPage).length != 1) {
    stdout.writeln('FATWA : le lecteur unique est attendu');
    problems++;
  }
  if (!siteJs.contains('function initFatwaPlaylist()') ||
      !siteJs.contains('initFatwaPlaylist();') ||
      !read('assets/css/site.css').contains('.fatwa-filters')) {
    stdout.writeln('FATWA : filtres ou CSS absents');
    problems++;
  }
  if (homeButtons.indexOf('mouride-btn-rajaz') >=
      homeButtons.indexOf('mouride-btn-fatwa')) {
    stdout.writeln('BOUTONS FATWA : doit suivre Rajaz sur l’accueil');
    problems++;
  }
  if (!fatwaPage.contains('assets/fatwa/serigne-mbacke-a-rahmane.png') ||
      !fatwaPage.contains('assets/fatwa/serigne-cheikhouna-mbacke-abdoul-wadoud.png') ||
      !fatwaPage.contains('alt="Portrait de Serigne Mbacke A. Rahmane"') ||
      !fatwaPage.contains('alt="Portrait de Serigne Cheikhouna MBACKE Abdoul Wadoud"') ||
      !File('$dir/assets/fatwa/serigne-mbacke-a-rahmane.png').existsSync() ||
      !File('$dir/assets/fatwa/serigne-cheikhouna-mbacke-abdoul-wadoud.png').existsSync()) {
    stdout.writeln('FATWA : portraits absents');
    problems++;
  }
  final fatmaPage = read('conferences-moustapha-fatma.html');
  final fatmaCount = 'class="playlist-row"'.allMatches(fatmaPage).length;
  if (fatmaCount != 8) {
    stdout.writeln('MOUSTAPHA FATMA pistes : $fatmaCount (attendu 8)');
    problems++;
  }
  final fatmaCss = read('assets/css/site.css');
  if (!fatmaPage.contains('id="conferences"') ||
      !fatmaPage.contains('id="playlist"') ||
      !fatmaPage.contains('id="fatma-piste-01"') ||
      !fatmaPage.contains('id="fatma-piste-08"') ||
      !fatmaPage.contains('assets/conferences/serignemoustaphafatma.png') ||
      !fatmaCss.contains('.conf-fatma .conf-header') ||
      !fatmaCss.contains('serignemoustaphafatma.png')) {
    stdout.writeln('MOUSTAPHA FATMA : page dédiée incomplète');
    problems++;
  }
  if (!fatmaPage.contains('/CONFERENCES_MOUSTAPHA_FATMA/s._moustapha_fatma_-_01.mp3') ||
      !fatmaPage.contains('/CONFERENCES_MOUSTAPHA_FATMA/s._moustapha_fatma_-_08.mp3')) {
    stdout.writeln('MOUSTAPHA FATMA : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<audio\b').allMatches(fatmaPage).length != 1) {
    stdout.writeln('MOUSTAPHA FATMA : le lecteur unique est attendu');
    problems++;
  }
  final amdyPage = read('conferences-mame-mor-mbacke-amdy.html');
  final amdyCount = 'class="playlist-row"'.allMatches(amdyPage).length;
  if (amdyCount != 16) {
    stdout.writeln('MAME MOR AMDY pistes : $amdyCount (attendu 16)');
    problems++;
  }
  final amdyCss = read('assets/css/site.css');
  if (!amdyPage.contains('id="conferences"') ||
      !amdyPage.contains('id="playlist"') ||
      !amdyPage.contains('id="amdy-piste-01"') ||
      !amdyPage.contains('id="amdy-piste-16"') ||
      !amdyPage.contains('assets/conferences/serignemamemoramdy.png') ||
      !amdyCss.contains('.conf-amdy .conf-header') ||
      !amdyCss.contains('serignemamemoramdy.png')) {
    stdout.writeln('MAME MOR AMDY : page dédiée incomplète');
    problems++;
  }
  if (!amdyPage.contains('/CONFERENCES_MAME_MOR_MBACKE_AMDY/s._mame_mor_mbacke_amdy_-_01.mp3') ||
      !amdyPage.contains('/CONFERENCES_MAME_MOR_MBACKE_AMDY/s._mame_mor_mbacke_amdy_-_16.mp3')) {
    stdout.writeln('MAME MOR AMDY : URLs R2 manquantes');
    problems++;
  }
  if (RegExp(r'<audio\b').allMatches(amdyPage).length != 1) {
    stdout.writeln('MAME MOR AMDY : le lecteur unique est attendu');
    problems++;
  }
  if (!voieInfos.contains('href="conferences.html"')) {
    stdout.writeln('VOIE : lien vers la page conférences absent');
    problems++;
  }
  final indexConferences = '"kind":"Conférence"'.allMatches(indexJs).length;
  if (indexConferences != 22) {
    stdout.writeln('INDEX conférences : $indexConferences (attendu 22)');
    problems++;
  }
  if (!recherche.contains('data-search-kind="Conférence"')) {
    stdout.writeln('RECHERCHE filtre conférences : absent');
    problems++;
  }
  stdout.writeln('Pages : ${files.length} · URLs sitemap : ${locs.length} · Index recherche : $entrees · Problèmes : $problems');
}

