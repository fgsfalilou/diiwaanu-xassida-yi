// Construit la page des conférences de Serigne Moustapha Mbacke Gainde Fatma
// sur le modèle de conferences-djily-mbacke.html, puis synchronise navigation,
// styles, sitemap, recherche, audit, mémo, bande et miroir de l’application.

import 'dart:convert';
import 'dart:io';

const siteDir = r'C:\Users\akman\AppData\Local\Temp\opencode\diiwaanu-site';
const appDir = r'C:\Users\akman\Documents\khassida_app';
const mirrorDir = r'C:\Users\akman\Documents\khassida_app\store\site';
const photoSource =
    r'C:\Users\akman\Documents\khassida_app\assets\conferences\serignemoustaphafatma.png';
const r2Base = 'https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev';
const templatePage = 'conferences-djily-mbacke.html';
const newPage = 'conferences-moustapha-fatma.html';
const speaker = 'Serigne Moustapha Mbacke Gainde Fatma';
const shortSpeaker = 'S. Moustapha Fatma';
const photoName = 'serignemoustaphafatma.png';
const prefix = 'CONFERENCES_MOUSTAPHA_FATMA';

// Titres fournis, corrigés uniquement sur le plan typographique.
const titres = <String>[
  '2015-10-28 — Touba, Pentagone, Wade et Serigne Saliou — '
      'Serigne Moustapha Mbacke Gainde Fatma révèle tout',
  '2017-06-07 — Alwafa Darou Mouhty 2017 J=9 — La mondialisation — '
      'Serigne Mouhamadou Moustapha Mbacke Gainde Fatma',
  '2022-11-16 — Le retour d’exil du Gabon de Khadim Rassoul '
      '(Serigne Moustapha Mbacke Gainde Fatma)',
  '2022-12-01 — Histoire de la ville sainte de Touba par '
      'Serigne Moustapha Mbacke Gainde Fatma',
  '2022-12-21 — UCAD — Le rapport entre Serigne Touba et le Coran — '
      'S. Moustapha Mbacke Gainde Fatma',
  '2024-08-11 — Les forces dormantes du mouridisme et comment les mettre '
      'en valeur — S. Moustapha Mbacke Gainde Fatma',
  '2025-03-29 — Keur Serigne Bi reçoit '
      'Serigne Moustapha Mbacke Gainde Fatma',
  '2025-08-08 — Fii ak Magal avec Modou Mbacke et '
      'Serigne Moustapha Mbacke Gainde Fatma — 7 août 2025',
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

final djilyPlain = RegExp(
  r'<a href="conferences-djily-mbacke\.html"(?: aria-current="page")?>Conférences — S\. Djily Mbacke</a>',
);
const djilySub =
    '<a href="conferences-djily-mbacke.html"><span class="mouride-sub-num" aria-hidden="true">05</span><span>Serigne Djily Mbacke</span></a>';
const newPlain =
    '<a href="conferences-moustapha-fatma.html">Conférences — S. Moustapha Fatma</a>';
const newSub =
    '<a href="conferences-moustapha-fatma.html"><span class="mouride-sub-num" aria-hidden="true">06</span><span>Serigne Moustapha Mbacke Gainde Fatma</span></a>';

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
    if (line.contains(djilySub)) {
      output.add('$indent$newSub');
      continue;
    }
    final match = djilyPlain.firstMatch(line);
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
      final src = '$r2Base/$prefix/s._moustapha_fatma_-_$n.mp3';
      return '''        <li class="playlist-row" id="fatma-piste-$n"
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
      '<a class="btn btn-gold-outline" href="conferences-moustapha-fatma.html">Conférences de S. Moustapha Fatma →</a>';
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
  ]) {
    final html = readSite(page);
    final updated = addIntroButton(html);
    if (updated != html) writeSite(page, updated);
  }
  stdout.writeln('Navigation : bouton d’intro ajouté sur les cinq pages existantes');

  var voie = readSite('voie-mouride.html');
  const voieAnchor =
      '<a class="btn btn-gold-outline" href="conferences-djily-mbacke.html">S. Djily Mbacke →</a>';
  if (voie.contains(voieAnchor) && !voie.contains(newPage)) {
    voie = voie.replaceFirst(
      voieAnchor,
      '$voieAnchor <a class="btn btn-gold-outline" href="$newPage">S. Moustapha Fatma →</a>',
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
    '<body id="haut" class="conf-page conf-fatma">',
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
    '<p>Retrouvez ici huit enregistrements de $speaker, réunis pour une écoute calme et sans distraction.</p>',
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
    '<a class="btn btn-gold-outline" href="conferences-djily-mbacke.html">Conférences de S. Djily Mbacke →</a></div>',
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
  if (css.contains('.conf-fatma .conf-header')) return;
  css += '''

/* ---------- Conférences de Serigne Moustapha Mbacke Gainde Fatma ---------- */
.conf-fatma .conf-header {
  background-image:
    radial-gradient(circle at 88% 0%, rgba(201,154,46,.22), transparent 42%),
    linear-gradient(180deg, rgba(5, 10, 28, .34), rgba(5, 10, 28, .76)),
    url("../conferences/$photoName"),
    linear-gradient(155deg, var(--night), var(--green-2) 70%, var(--night-2));
  background-position: center, center, center 38%, center;
}
.conf-fatma .conf-stage {
  background-image:
    linear-gradient(180deg, rgba(5, 10, 28, .30), rgba(5, 10, 28, .78) 62%, rgba(5, 10, 28, .90)),
    url("../conferences/$photoName");
}
''';
  write(path, css);
  stdout.writeln('CSS : variante conf-fatma ajoutée');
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
          'Huit conférences de $speaker à écouter en ligne, sans compte ni publicité.',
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
      .replaceAll('212 conférences', '220 conférences')
      .replaceAll('895 entrées', '896 entrées')
      .replaceAll('if (files.length != 31)', 'if (files.length != 32)')
      .replaceAll('PAGES ATTENDUES : 31, trouvé', 'PAGES ATTENDUES : 32, trouvé')
      .replaceAll('if (locs.length != 31)', 'if (locs.length != 32)')
      .replaceAll(
        'SITEMAP ATTENDU : 31 URL, trouvé',
        'SITEMAP ATTENDU : 32 URL, trouvé',
      );
  if (!dart.contains('final fatmaPage')) {
    const anchor = "  if (!voieInfos.contains('href=\"conferences.html\"')) {";
    const addition = r'''  final fatmaPage = read('conferences-moustapha-fatma.html');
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
''';
    dart = dart.replaceFirst(anchor, '$addition$anchor');
  }
  write(path, dart);
  stdout.writeln('Audit : attentes 32 pages et 8 pistes Moustapha Fatma');
}

void patchMemo() {
  final path = '$siteDir\\DEMARRAGE.md';
  var md = read(path);
  md = md
      .replaceAll('31 pages, 31 URL', '32 pages, 32 URL')
      .replaceAll('31 pages · 31 URL · 895 entrées',
          '32 pages · 32 URL · 896 entrées')
      .replaceAll('895 entrées générées', '896 entrées générées')
      .replaceAll('sur les 31 pages', 'sur les 32 pages')
      .replaceAll('les 31 pages', 'les 32 pages')
      .replaceAll('212 conférences', '220 conférences')
      .replaceAll('895 entrées de recherche', '896 entrées de recherche')
      .replaceAll('cinq entrées :', 'six entrées :')
      .replaceAll('5 séries de conférences', '6 séries de conférences');
  if (!md.contains('`conferences-moustapha-fatma.html`')) {
    md = md.replaceFirst(
      '- `index.html` : huit boutons mourides dans l’ordre',
      '- `conferences-moustapha-fatma.html` : huit conférences de Serigne Moustapha Mbacke Gainde Fatma, même structure que `conferences.html` (portrait fourni, un seul lecteur, playlist R2 `CONFERENCES_MOUSTAPHA_FATMA/`, aucun téléchargement).\n'
      '- `index.html` : huit boutons mourides dans l’ordre',
    );
    md = md.replaceFirst(
      '(`conferences-djily-mbacke.html`, 10 MP3, préfixe R2 `CONFERENCES_DJILY_MBACKE/`) ; lecteur unique et aucun téléchargement.',
      '(`conferences-djily-mbacke.html`, 10 MP3, préfixe R2 `CONFERENCES_DJILY_MBACKE/`) et « Serigne Moustapha Mbacke Gainde Fatma » (`conferences-moustapha-fatma.html`, 8 MP3, préfixe R2 `CONFERENCES_MOUSTAPHA_FATMA/`) ; lecteur unique et aucun téléchargement.',
    );
  }
  write(path, md);
  stdout.writeln('Mémo du site : sixième série documentée');
}

void patchTicker() {
  final path = '$siteDir\\tools\\update_ticker.dart';
  var dart = read(path);
  dart = dart
      .replaceAll('212 conférences', '220 conférences')
      .replaceAll('895 entrées', '896 entrées');
  write(path, dart);
  stdout.writeln('Bande : compteurs portés à 220 conférences et 896 entrées');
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
      'Cinq séries déjà publiées, de 10 à 130 conférences.',
      'Six séries déjà publiées, de 8 à 130 conférences.',
    );
    if (!html.contains('aria-label="Voir les 8 conférences de $speaker"')) {
      html = html.replaceAll(
        '<a href="conferences-djily-mbacke.html" aria-label="Voir les 10 conférences de Serigne Djily Mbacke">Serigne Djily Mbacke · 10</a>',
        '<a href="conferences-djily-mbacke.html" aria-label="Voir les 10 conférences de Serigne Djily Mbacke">Serigne Djily Mbacke · 10</a>\n'
        '        <a href="$newPage" aria-label="Voir les 8 conférences de $speaker">$speaker · 8</a>',
      );
    }
    write(path, html);
  }
  stdout.writeln('Intervenants : sixième série ajoutée sur le site et le miroir');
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
  if (titres.length != 8) {
    throw StateError('8 titres attendus');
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
  stdout.writeln('Terminé : 8 conférences $speaker');
}
