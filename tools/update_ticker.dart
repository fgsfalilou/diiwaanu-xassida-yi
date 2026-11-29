// Met à jour le texte de la bande d’informations du site.
//
// Pour changer les informations affichées : modifier les trois constantes
// `siteInfo`, `meteoInfo` et `changeInfo` ci-dessous, puis lancer depuis la
// racine du dépôt du site :
//
//   dart run tools/update_ticker.dart
//
// Le script remplace le texte dans les 31 pages, les générateurs et le miroir
// `store/site/` de l’application, puis fait passer le cache à la version
// suivante. Le site reste statique : aucun appel réseau pour les visiteurs.

import 'dart:convert';
import 'dart:io';

const appDir = r'C:\Users\akman\Documents\khassida_app';

const siteInfo = 'Nouveau : l’index des intervenants regroupe Rajaz, conférences, '
    'FATWA et audio · 230 khassaïdes Rajaz à écouter en ligne · '
    '61 questions-réponses FATWA, deux auteurs · 8 questions dans la FAQ · '
    '23 enregistrements audio, lecture en ligne, aucun téléchargement';

const meteoInfo = 'Infos du 29/11/2026 : Touba 26,9 °C, couvert, vent 10 km/h '
    '(Open-Meteo, 13 h GMT)';

const changeInfo = '1 USD ≈ 599,31 XOF, taux indicatif et non le cours du '
    'marché au Sénégal (exchangerate-api, 29/11/2026)';

final part = RegExp(
  r'(<span class="ticker-part ticker-part-(?:site|meteo|change)">)[^<]*(</span>)',
);

String textFor(String className) {
  if (className.contains('ticker-part-meteo')) return meteoInfo;
  if (className.contains('ticker-part-change')) return changeInfo;
  return siteInfo;
}

String updateParts(String source) => source.replaceAllMapped(
      part,
      (match) =>
          '${match.group(1)}${textFor(match.group(1)!)}${match.group(2)}',
    );

String read(String path) => File(path).readAsStringSync(encoding: utf8);

void write(String path, String content) =>
    File(path).writeAsStringSync(content, encoding: utf8, flush: true);

List<File> textFiles(String root, List<String> extensions) => Directory(root)
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => extensions.any(f.path.endsWith))
    .where((f) => !f.path.contains(r'\.git\'))
    .where((f) => !f.path.contains(r'\pdfs\'))
    .toList();

String bumpVersion(
  String source,
  String current,
  String next,
  String nextNext,
  bool isMemo,
) {
  var text = source;
  if (isMemo) {
    text = text.replaceAll('`$next`', '`__VERSION_SUIVANTE__`');
  }
  text = text.replaceAll(current, next);
  if (isMemo) {
    text = text.replaceAll('`__VERSION_SUIVANTE__`', '`$nextNext`');
  }
  return text;
}

void main() {
  final siteDir = Directory.current.path;
  final index = read('$siteDir\\index.html');
  final found = RegExp(r'biblio(\d+)').firstMatch(index);
  if (found == null) throw StateError('Version du cache introuvable');
  final current = found.group(0)!;
  final number = int.parse(found.group(1)!);
  final next = 'biblio${number + 1}';
  final nextNext = 'biblio${number + 2}';

  var texts = 0;
  for (final root in [
    siteDir,
    '$appDir\\store\\site',
    '$siteDir\\tools',
    '$appDir\\tools',
  ]) {
    if (!Directory(root).existsSync()) continue;
    for (final file in textFiles(root, const ['.html', '.dart'])) {
      final before = read(file.path);
      final after = updateParts(before);
      if (after == before) continue;
      write(file.path, after);
      texts++;
    }
  }
  stdout.writeln('Texte de la bande mis à jour dans $texts fichiers.');

  var bumps = 0;
  for (final entry in [
    [siteDir, const ['.html', '.js', '.dart', '.md']],
    ['$appDir\\store\\site', const ['.html', '.js', '.md']],
    ['$appDir\\tools', const ['.dart', '.md']],
  ] as List<List<dynamic>>) {
    final root = entry[0] as String;
    final extensions = entry[1] as List<String>;
    if (!Directory(root).existsSync()) continue;
    for (final file in textFiles(root, extensions)) {
      final before = read(file.path);
      if (!before.contains(current)) continue;
      final isMemo = file.path.split(RegExp(r'[\\/]')).last == 'DEMARRAGE.md';
      write(file.path, bumpVersion(before, current, next, nextNext, isMemo));
      bumps++;
    }
  }
  final appMemo = '$appDir\\DEMARRAGE.md';
  if (File(appMemo).existsSync()) {
    final before = read(appMemo);
    if (before.contains(current)) {
      write(appMemo, bumpVersion(before, current, next, nextNext, true));
      bumps++;
    }
  }
  stdout.writeln('Cache : $current -> $next ($bumps fichiers).');
  stdout.writeln('Prochaine valeur : $nextNext.');
}
