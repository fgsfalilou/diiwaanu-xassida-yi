// Construit la page des conférences de Serigne Mame Mor Mbacke Amdy
// sur le modèle de conferences-djily-mbacke.html, puis synchronise navigation,
// styles, sitemap, recherche, audit, mémo, bande et miroir de l’application.

import 'dart:convert';
import 'dart:io';

const siteDir = r'C:\Users\akman\AppData\Local\Temp\opencode\diiwaanu-site';
const appDir = r'C:\Users\akman\Documents\khassida_app';
const mirrorDir = r'C:\Users\akman\Documents\khassida_app\store\site';
const photoSource =
    r'C:\Users\akman\Documents\khassida_app\assets\conferences\serignemamemoramdy.png';
const r2Base = 'https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev';
const templatePage = 'conferences-djily-mbacke.html';
const newPage = 'conferences-mame-mor-mbacke-amdy.html';
const speaker = 'Serigne Mame Mor Mbacke Amdy';
const shortSpeaker = 'S. Mame Mor Amdy';
const photoName = 'serignemamemoramdy.png';
const prefix = 'CONFERENCES_MAME_MOR_MBACKE_AMDY';

// Titres fournis, corrigés uniquement sur le plan typographique.
// La partie illisible du 11e titre a été retirée à la demande de l'utilisateur.
const titres = <String>[
  '2021-05-12 — S. Mame Mor MBACKE Amdy — '
      'Thème : Lenn ci Ay Teggin yu Serigne bi Denkaane',
  '2023-04-08 — Des leçons à tirer sur la vie de Cheikhoul Khadime '
      '(par Serigne Mame Mor Mbacke Amdy)',
  '2025-04-27 — Serigne Mame Mor Mbacke Hamdy',
  '2025-11-08 — Waxtanu Serigne Mame Mor Mbacke Amdy — '
      'Journée Khassida Portugal Edition 2025',
  '2026-01-07 — Conférence de Serigne Mame Mor Mbacke Amdy — '
      'Les grands enseignements de Cheikh Ahmadou Bamba',
  '2026-02-21 — Ndiarin~u Xassida yi Serigne Mame Mor Mbacke Amdy — '
      'Dundal koor HTDKH RAMADAN 2026-1447H',
  "2026-03-09 — Ja`ngat Xassida Huqql Buka^'u — par Serigne Mame Mor "
      'Mbacke Amdy — 18e jour Koor 2026, Grande M. TOUBA',
  '2026-03-14 — SERIGNE MAME MOR MBACKE AMDY — Conférence du Ramadan '
      'wilaya section Touba 4ème Vendredi',
  '2026-07-22 — Ndeysaan Wakhtane Serigne Mame Mor Mbacke Amdy '
      'Ci Jaar Jaari Serigne Touba — Safar 1448H-2026',
  '2026-07-22 — Oh Jaar Jaari Serigne bi #7 Safar '
      'Serigne Mame mor Mbacke Amdy',
  '2026-07-23 — Magal 2026 — Serigne Touba : vie et parcours — '
      'Serigne Mame Mor Mbacke Amdy',
  '2026-07-23 — Serigne Mame Mor Mbacke Amdy — '
      'Wakhtane vie et parcours de Serigne Touba',
  '2026-07-25 — WAXTAANU SAFAR — INVITÉ SERIGNE MAME MOR AMDY MBACKE — '
      'SAMEDI 25 JUILLET 2026',
  '2026-08-24 — Thème Ndaw Ak Sollo Soumou Ame '
      'Par Serigne Mame Mor Mbacke Amdy',
  "2026-10-21 — Lane moy degg degii yite' diou kawe' par Serigne "
      'Mame Mor Amdy Mbacke',
  '2026-11-14 — Waxtaanu Serigne Mame Mor Mbacke Amdy — '
      'Journée Khassaïdes de Portigaal 14 novembre 2026',
];

String esc(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String read(String path) => File(path).readAsStringSync(encoding: utf8);
String readSite(String name) => read('$siteDir\\$name');

void write(String path, String content) {
  File(path).writeAsStringSync(content, encoding: utf8, flush: true);
  stdout.writeln('Écrit : ${File(path).uri.pathSegments.last}');
}

void writeSite(String name, String content) => write('$siteDir\\$name', content);

List<File> htmlFiles(String dir) => Directory(dir)
    .listSync()
    .whereType<File>()
    .where((f) => f.path.toLowerCase().endsWith('.html'))
    .toList();

String replaceOne(String source, String from, String to, String label) {
  if (!source.contains(from)) {
    throw StateError('Marqueur introuvable : $label');
  }
  return source.replaceFirst(from, to);
}

final fatmaPlain = RegExp(
  r'<a href="conferences-moustapha-fatma\.html"(?: aria-current="page")?>Conférences — S\. Moustapha Fatma</a>',
);
const fatmaSub =
    '<a href="conferences-moustapha-fatma.html"><span class="mouride-sub-num" aria-hidden="true">06</span><span>Serigne Moustapha Mbacke Gainde Fatma</span></a>';
const newPlain =
    '<a href="conferences-mame-mor-mbacke-amdy.html">Conférences — S. Mame Mor Amdy</a>';
const newSub =
    '<a href="conferences-mame-mor-mbacke-amdy.html"><span class="mouride-sub-num" aria-hidden="true">07</span><span>Serigne Mame Mor Mbacke Amdy</span></a>';

String addLinks(String html) {
  final lines = html.split(RegExp(r'\r?\n'));
  final output = <String>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    output.add(line);
    if (line.contains(newPage)) continue;
    if (i + 1 < lines.length && lines[i + 1].contains(newPage)) continue;
    if (line.contains('<div class="links">')) continue;

    final indent = RegExp(r'^\s*').firstMatch(line)?.group(0) ?? '';
    if (line.contains(fatmaSub)) {
      output.add('$indent$newSub');
      continue;
    }
    final match = fatmaPlain.firstMatch(line);
    if (match == null) continue;
    if (line.trimLeft().startsWith('<li>')) {
      output.add('$indent<li>$newPlain</li>');
    } else if (line.contains('${match.group(0)} · ')) {
      output[output.length - 1] =
          line.replaceFirst(match.group(0)!, '${match.group(0)} · $newPlain');
    } else {
      output.add('$indent$newPlain');
    }
  }
  return output.join('\n');
}

String playlistRows() => List<String>.generate(titres.length, (i) {
      final n = (i + 1).toString().padLeft(2, '0');
      final titre = titres[i];
      final full = 'Conférence $n — $speaker : $titre';
      final src = '$r2Base/$prefix/s._mame_mor_mbacke_amdy_-_$n.mp3';
      return '''        <li class="playlist-row" id="amdy-piste-$n"
             data-title="${esc(full)}" data-src="$src">
           <button class="playlist-play" type="button" aria-label="Lire : ${esc(full)}"><span aria-hidden="true">▶</span></button>
           <div class="playlist-copy">
             <h3><span class="playlist-num" aria-hidden="true">$n</span>${esc(titre)}</h3>
             <p class="playlist-duration">$speaker · MP3</p>
           </div>
         </li>''';
    }).join('\n');

String addIntroButton(String html) {
  final regex = RegExp(r'<div class="links">.*?</div>', dotAll: true);
  final match = regex.firstMatch(html);
  if (match == null) throw StateError('Liens intro introuvables');
  final block = match.group(0)!;
  if (block.contains(newPage)) return html;
  const button =
      '<a class="btn btn-gold-outline" href="conferences-mame-mor-mbacke-amdy.html">Conférences de S. Mame Mor Amdy →</a>';
  return html.replaceRange(
    match.start,
    match.end,
    block.replaceFirst('</div>', ' $button</div>'),
  );
}

void patchNavigation() {
  for (final file in htmlFiles(siteDir)) {
    final name = file.uri.pathSegments.last;
    if (name == newPage) continue;
    final html = file.readAsStringSync(encoding: utf8);
    final updated = addLinks(html);
    if (updated != html) {
      file.writeAsStringSync(updated, encoding: utf8, flush: true);
    }
  }
  stdout.writeln('Navigation : lien $newPage ajouté sur les pages du site');

  for (final page in [
    'conferences.html',
    'conferences-saliou-sow.html',
    'conferences-bousso-seck.html',
    'conferences-bassirou-mbacke.html',
    'conferences-djily-mbacke.html',
    'conferences-moustapha-fatma.html',
  ]) {
    final html = readSite(page);
    final updated = addIntroButton(html);
    if (updated != html) writeSite(page, updated);
  }
  stdout.writeln('Navigation : bouton d’intro ajouté sur les six pages existantes');

  var voie = readSite('voie-mouride.html');
  const voieAnchor =
      '<a class="btn btn-gold-outline" href="conferences-moustapha-fatma.html">S. Moustapha Fatma →</a>';
  if (voie.contains(voieAnchor) && !voie.contains(newPage)) {
    voie = voie.replaceFirst(
      voieAnchor,
      '$voieAnchor <a class="btn btn-gold-outline" href="$newPage">S. Mame Mor Amdy →</a>',
    );
    writeSite('voie-mouride.html', voie);
  }
}

String buildPage() {
  var h = readSite(templatePage);

  h = h.replaceAll(
    'https://www.diiwaanu-xassida-yi.com/$templatePage',
    'https://www.diiwaanu-xassida-yi.com/$newPage',
  );
  h = replaceOne(
    h,
    '<title>Conférences — Serigne Djily Mbacke — Diiwaanu Xassida Yi</title>',
    '<title>Conférences — $speaker — Diiwaanu Xassida Yi</title>',
    'title',
  );
  for (final meta in [
    '<meta name="description" content="Les conférences de Serigne Djily Mbacke à écouter en ligne, sans compte ni publicité.">',
    '<meta property="og:title" content="Conférences — Serigne Djily Mbacke — Diiwaanu Xassida Yi">',
    '<meta property="og:description" content="Les conférences de Serigne Djily Mbacke à écouter en ligne, sans compte ni publicité.">',
  ]) {
    h = replaceOne(
      h,
      meta,
      meta.replaceAll('Serigne Djily Mbacke', speaker),
      'meta',
    );
  }
  h = replaceOne(
    h,
    'https://www.diiwaanu-xassida-yi.com/assets/conferences/serignedjilymbacke.png',
    'https://www.diiwaanu-xassida-yi.com/assets/conferences/$photoName',
    'og:image',
  );
  h = replaceOne(
    h,
    '<body id="haut" class="conf-page conf-djily">',
    '<body id="haut" class="conf-page conf-amdy">',
    'body',
  );
  h = replaceOne(
    h,
    '<h1>Serigne Djily Mbacke<br><span>en conférences</span></h1>',
    '<h1>$speaker<br><span>en conférences</span></h1>',
    'h1',
  );
  h = replaceOne(
    h,
    '<p class="lead">Écoutez les enregistrements de Serigne Djily Mbacke en ligne, sans compte ni publicité.</p>',
    '<p class="lead">Écoutez les enregistrements de $speaker en ligne, sans compte ni publicité.</p>',
    'lead',
  );
  h = replaceOne(
    h,
    '<h2>Les conférences de Serigne Djily Mbacke</h2>',
    '<h2>Les conférences de $speaker</h2>',
    'intro h2',
  );
  h = replaceOne(
    h,
    '<p>Retrouvez ici dix enregistrements de Serigne Djily Mbacke, réunis pour une écoute calme et sans distraction.</p>',
    '<p>Retrouvez ici seize enregistrements de $speaker, réunis pour une écoute calme et sans distraction.</p>',
    'intro texte',
  );
  h = replaceOne(
    h,
    'aria-label="Lecteur des conférences de Serigne Djily Mbacke"',
    'aria-label="Lecteur des conférences de $speaker"',
    'lecteur',
  );
  h = replaceOne(
    h,
    'aria-label="Playlist des conférences de Serigne Djily Mbacke"',
    'aria-label="Playlist des conférences de $speaker"',
    'playlist',
  );
  h = replaceOne(
    h,
    '<img src="assets/conferences/serignedjilymbacke.png" alt="Portrait de Serigne Djily Mbacke">',
    '<img src="assets/conferences/$photoName" alt="Portrait de $speaker">',
    'portrait',
  );

  final introLinks = RegExp(
    r'<div class="links">.*?</div>',
    dotAll: true,
  ).firstMatch(h);
  if (introLinks == null) throw StateError('Liens intro introuvables');
  h = h.replaceRange(
    introLinks.start,
    introLinks.end,
    '<div class="links"><a class="btn btn-gold" href="audio.html">Écouter les khassaïdes →</a> '
    '<a class="btn btn-gold-outline" href="conferences.html">Conférences de S. Moustapha Saliou →</a> '
    '<a class="btn btn-gold-outline" href="conferences-saliou-sow.html">Conférences de S. Saliou Sow →</a> '
    '<a class="btn btn-gold-outline" href="conferences-bousso-seck.html">Conférences de S. Bousso Seck →</a> '
    '<a class="btn btn-gold-outline" href="conferences-bassirou-mbacke.html">Conférences de S. Bassirou Mbacke →</a> '
    '<a class="btn btn-gold-outline" href="conferences-djily-mbacke.html">Conférences de S. Djily Mbacke →</a> '
    '<a class="btn btn-gold-outline" href="conferences-moustapha-fatma.html">Conférences de S. Moustapha Fatma →</a></div>',
  );

  h = replaceOne(
    h,
    '<li><a href="conferences-djily-mbacke.html" aria-current="page">Conférences — S. Djily Mbacke</a></li>',
    '<li><a href="conferences-djily-mbacke.html">Conférences — S. Djily Mbacke</a></li>',
    'menu précédent',
  );
  h = replaceOne(
    h,
    '<li>$newPlain</li>',
    '<li><a href="$newPage" aria-current="page">Conférences — $shortSpeaker</a></li>',
    'menu courant',
  );

  final playlist = RegExp(r'<ol id="playlist".*?</ol>', dotAll: true);
  if (!playlist.hasMatch(h)) throw StateError('Playlist introuvable');
  h = h.replaceFirst(
    playlist,
    '<ol id="playlist" class="playlist conf-playlist" aria-label="Playlist des conférences de $speaker">\n'
    '${playlistRows()}\n      </ol>',
  );
  return h;
}

void copyPhoto() {
  final source = File(photoSource);
  if (!source.existsSync()) throw StateError('Photo introuvable : $photoSource');
  source.copySync('$siteDir\\assets\\conferences\\$photoName');
  stdout.writeln('Photo copiée dans le site');
}

void patchCss() {
  final path = '$siteDir\\assets\\css\\site.css';
  var css = read(path);
  if (css.contains('.conf-amdy .conf-header')) return;
  css += '''

/* ---------- Conférences de Serigne Mame Mor Mbacke Amdy ---------- */
.conf-amdy .conf-header {
  background-image:
    radial-gradient(circle at 88% 0%, rgba(201,154,46,.22), transparent 42%),
    linear-gradient(180deg, rgba(5, 10, 28, .34), rgba(5, 10, 28, .76)),
    url("../conferences/$photoName"),
    linear-gradient(155deg, var(--night), var(--green-2) 70%, var(--night-2));
  background-position: center, center, center 38%, center;
}
.conf-amdy .conf-stage {
  background-image:
    linear-gradient(180deg, rgba(5, 10, 28, .30), rgba(5, 10, 28, .78) 62%, rgba(5, 10, 28, .90)),
    url("../conferences/$photoName");
}
''';
  write(path, css);
  stdout.writeln('CSS : variante conf-amdy ajoutée');
}

void patchSitemap() {
  for (final dir in [siteDir, mirrorDir]) {
    final path = '$dir\\sitemap.xml';
    var xml = read(path);
    if (xml.contains(newPage)) continue;
    xml = xml.replaceFirst(
      '</urlset>',
      '''  <url>
    <loc>https://www.diiwaanu-xassida-yi.com/$newPage</loc>
    <lastmod>2026-11-29</lastmod>
    <changefreq>monthly</changefreq>
    <priority>0.7</priority>
  </url>
</urlset>''',
    );
    write(path, xml);
  }
  stdout.writeln('Sitemap : $newPage ajouté au site et au miroir');
}

void patchSearch() {
  final path = '$siteDir\\assets\\js\\search-data.js';
  var js = read(path);
  if (!js.contains('"url":"$newPage"')) {
    final entry = jsonEncode({
      'kind': 'Page',
      'title': 'Conférences — $speaker',
      'text':
          'Seize conférences de $speaker à écouter en ligne, sans compte ni publicité.',
      'url': newPage,
      'external': false,
    });
    js = js.replaceFirst(
      'window.DIIWAANU_SEARCH_INDEX = [',
      'window.DIIWAANU_SEARCH_INDEX = [$entry,',
    );
    write(path, js);
  }
  write('$mirrorDir\\assets\\js\\search-data.js', js);
  stdout.writeln('Recherche : entrée $speaker ajoutée (site et miroir)');
}

void patchAudit() {
  final path = '$siteDir\\tools\\audit_site.dart';
  var dart = read(path);
  dart = dart
      .replaceAll('220 conférences', '236 conférences')
      .replaceAll('896 entrées', '897 entrées')
      .replaceAll('if (files.length != 32)', 'if (files.length != 33)')
      .replaceAll('PAGES ATTENDUES : 32, trouvé', 'PAGES ATTENDUES : 33, trouvé')
      .replaceAll('if (locs.length != 32)', 'if (locs.length != 33)')
      .replaceAll(
        'SITEMAP ATTENDU : 32 URL, trouvé',
        'SITEMAP ATTENDU : 33 URL, trouvé',
      );
  if (!dart.contains('final amdyPage')) {
    const anchor = "  if (!voieInfos.contains('href=\"conferences.html\"')) {";
    const addition = r'''  final amdyPage = read('conferences-mame-mor-mbacke-amdy.html');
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
''';
    dart = dart.replaceFirst(anchor, '$addition$anchor');
  }
  write(path, dart);
  stdout.writeln('Audit : attentes 33 pages et 16 pistes Mame Mor Amdy');
}

void patchMemo() {
  final path = '$siteDir\\DEMARRAGE.md';
  var md = read(path);
  md = md
      .replaceAll('32 pages, 32 URL', '33 pages, 33 URL')
      .replaceAll('32 pages · 32 URL · 896 entrées',
          '33 pages · 33 URL · 897 entrées')
      .replaceAll('896 entrées générées', '897 entrées générées')
      .replaceAll('sur les 32 pages', 'sur les 33 pages')
      .replaceAll('les 32 pages', 'les 33 pages')
      .replaceAll('220 conférences', '236 conférences')
      .replaceAll('896 entrées de recherche', '897 entrées de recherche')
      .replaceAll('six entrées :', 'sept entrées :')
      .replaceAll('6 séries de conférences', '7 séries de conférences');
  if (!md.contains('`conferences-mame-mor-mbacke-amdy.html`')) {
    md = md.replaceFirst(
      '- `index.html` : huit boutons mourides dans l’ordre',
      '- `conferences-mame-mor-mbacke-amdy.html` : seize conférences de Serigne Mame Mor Mbacke Amdy, même structure que `conferences.html` (portrait fourni, un seul lecteur, playlist R2 `CONFERENCES_MAME_MOR_MBACKE_AMDY/`, aucun téléchargement).\n'
      '- `index.html` : huit boutons mourides dans l’ordre',
    );
    md = md.replaceFirst(
      '(`conferences-moustapha-fatma.html`, 8 MP3, préfixe R2 `CONFERENCES_MOUSTAPHA_FATMA/`) ; lecteur unique et aucun téléchargement.',
      '(`conferences-moustapha-fatma.html`, 8 MP3, préfixe R2 `CONFERENCES_MOUSTAPHA_FATMA/`) et « Serigne Mame Mor Mbacke Amdy » (`conferences-mame-mor-mbacke-amdy.html`, 16 MP3, préfixe R2 `CONFERENCES_MAME_MOR_MBACKE_AMDY/`) ; lecteur unique et aucun téléchargement.',
    );
  }
  write(path, md);
  stdout.writeln('Mémo du site : septième série documentée');
}

void patchTicker() {
  final path = '$siteDir\\tools\\update_ticker.dart';
  var dart = read(path);
  dart = dart
      .replaceAll('220 conférences', '236 conférences')
      .replaceAll('896 entrées', '897 entrées');
  write(path, dart);
  stdout.writeln('Bande : compteurs portés à 236 conférences et 897 entrées');
}

void patchMirror() {
  for (final file in htmlFiles(mirrorDir)) {
    final html = file.readAsStringSync(encoding: utf8);
    final updated = addLinks(html);
    if (updated != html) {
      file.writeAsStringSync(updated, encoding: utf8, flush: true);
    }
  }
  stdout.writeln('Miroir : navigation synchronisée');
}

void patchIntervenantsCards() {
  for (final dir in [siteDir, mirrorDir]) {
    final path = '$dir\\intervenants.html';
    var html = read(path);
    html = html.replaceAll(
      'Six séries déjà publiées, de 8 à 130 conférences.',
      'Sept séries de conférences et deux pages audio dédiées à Serigne Abdou Rahmane Mbacké et Serigne Sam Mbaye.',
    );
    if (!html.contains('aria-label="Voir les 16 conférences de $speaker"')) {
      html = html.replaceAll(
        '<a href="conferences-moustapha-fatma.html" aria-label="Voir les 8 conférences de Serigne Moustapha Mbacke Gainde Fatma">Serigne Moustapha Mbacke Gainde Fatma · 8</a>',
        '<a href="conferences-moustapha-fatma.html" aria-label="Voir les 8 conférences de Serigne Moustapha Mbacke Gainde Fatma">Serigne Moustapha Mbacke Gainde Fatma · 8</a>\n'
        '        <a href="$newPage" aria-label="Voir les 16 conférences de $speaker">$speaker · 16</a>',
      );
    }
    if (!html.contains('href="serigne-abdou-rahmane-mbacke.html"')) {
      html = html.replaceFirst(
        '<a href="$newPage" aria-label="Voir les 16 conférences de $speaker">$speaker · 16</a>',
        '<a href="$newPage" aria-label="Voir les 16 conférences de $speaker">$speaker · 16</a>\n'
        '        <a href="serigne-abdou-rahmane-mbacke.html" aria-label="Voir les 116 audios de Serigne Abdou Rahmane Mbacké">Serigne Abdou Rahmane Mbacké · 116 audios</a>',
      );
    }
    if (!html.contains('href="serigne-sam-mbaye.html"')) {
      html = html.replaceFirst(
        '<a href="serigne-abdou-rahmane-mbacke.html" aria-label="Voir les 116 audios de Serigne Abdou Rahmane Mbacké">Serigne Abdou Rahmane Mbacké · 116 audios</a>',
        '<a href="serigne-abdou-rahmane-mbacke.html" aria-label="Voir les 116 audios de Serigne Abdou Rahmane Mbacké">Serigne Abdou Rahmane Mbacké · 116 audios</a>\n'
        '        <a href="serigne-sam-mbaye.html" aria-label="Voir les 268 audios de Serigne Sam Mbaye">Serigne Sam Mbaye · 268 audios</a>',
      );
    }
    write(path, html);
  }
  stdout.writeln('Intervenants : septième série ajoutée sur le site et le miroir');
}

void syncMirrorAssets() {
  for (final relative in [
    'assets\\css\\site.css',
    'assets\\js\\search-data.js',
    'sitemap.xml',
  ]) {
    File('$siteDir\\$relative').copySync('$mirrorDir\\$relative');
  }
  stdout.writeln('Miroir : CSS, recherche et sitemap synchronisés');
}

void main() {
  if (titres.length != 16) {
    throw StateError('16 titres attendus');
  }
  copyPhoto();
  patchNavigation();
  writeSite(newPage, buildPage());
  patchCss();
  patchSitemap();
  patchSearch();
  patchAudit();
  patchMemo();
  patchTicker();
  patchMirror();
  patchIntervenantsCards();
  syncMirrorAssets();
  stdout.writeln('Terminé : 16 conférences $speaker');
}
