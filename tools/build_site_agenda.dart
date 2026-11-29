import 'dart:convert';
import 'dart:io';

const oldVersion = 'biblio54';
const newVersion = 'biblio62';

const entries = <Map<String, Object>>[
  {
    'kind': 'Page',
    'title': 'Calendrier mouride - tous les Magal',
    'text': 'Les dix Magal de la fiche mouride : Touba, Darou Khoudoss, Darou Salam, Mbacké Kadior, Porokhane, Kazu Rajab, Darou Karim, Darou Mousty, les Khalifes et Keur Cheikh.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Grand Magal de Touba - 18 Safar',
    'text': 'Touba. Départ en exil de Serigne Touba en 1895. Repère 2027 : 23 juillet.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Magal de Darou Khoudoss - 20 Mouharram',
    'text': 'Touba, Darou Khoudoss. Rappel à Dieu de Serigne Touba en 1927, premier Magal organisé en 1935. Repère 2027 : 26 juin.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Magal de Darou Salam - retour dexil 1902',
    'text': 'Darou Salam. Retour de Serigne Touba après presque huit ans dexil au Gabon, le 11 novembre 1902.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Magal de Mbacké Kadior - 28 Joumada Oula',
    'text': 'Mbacké Kadior, région de Louga. Naissance de Cheikh Mouhamadou Lamine Bara Mbacké en 1891. Repère 2027 : 29 octobre.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Magal de Porokhane - Mame Diarra',
    'text': 'Porokhane. Magal de la mère de Serigne Touba, Sokhna Diaratoul Lahi Bousso. Date annoncée localement.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Magal de Kazu Rajab - 27 Rajab',
    'text': 'Touba et partout dans le monde. Voyage nocturne du Prophète et naissance de Serigne Fallou Mbacké. Repères 2027 : 6 janvier et 26 décembre.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Magal de Darou Karim - Serigne Massamba',
    'text': 'Darou Karim. Magal du frère et scribe de Serigne Touba. Date annoncée localement.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Magal de Darou Mousty - Mame Thierno',
    'text': 'Darou Mousty. Magal du premier disciple de Serigne Touba. Date annoncée localement.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Magal de Touba - les Khalifes',
    'text': 'Touba. Magals de Serigne Modou Moustapha, Serigne Fallou, Serigne Abdoul Ahad, Serigne Abdou Khadre et Serigne Saliou.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Magal',
    'title': 'Magal de Keur Cheikh - Lamp Fall',
    'text': 'Diourbel, Keur Cheikh. Magal de Cheikh Ibrahima Fall, Babul Mouridina. Date annoncée localement.',
    'url': 'agenda.html',
    'external': false,
  },
  {
    'kind': 'Conseil',
    'title': 'Comment vivre un Magal',
    'text': 'Prier et lire les Khassaïdes, donner et partager, se réconcilier et pardonner, se souvenir de Serigne Touba et repartir meilleur.',
    'url': 'agenda.html',
    'external': false,
  },
];

String read(String path) => File(path).readAsStringSync(encoding: utf8);

void write(String path, String content) =>
    File(path).writeAsStringSync(content, encoding: utf8, flush: true);

void patchSearch() {
  const path = 'assets/js/search-data.js';
  final content = read(path);
  if (content.contains('"kind":"Magal"')) {
    stdout.writeln('Index : entrées Magal déjà présentes');
    return;
  }
  final end = content.lastIndexOf('];');
  if (end < 0) throw StateError('Fin du tableau introuvable');
  final before = content.substring(0, end);
  final after = content.substring(end);
  final separator = before.trimRight().endsWith(',') ? '' : ',';
  final addition = entries.map(jsonEncode).join(',');
  write(path, '$before$separator$addition$after');
  stdout.writeln('Index : ${entries.length} entrées Magal ajoutées');
}

void patchMemo() {
  var memo = read('DEMARRAGE.md');
  if (!memo.contains('`agenda.html` reprend la fiche mouride complète')) {
    memo = memo.replaceFirst(
      '- `agenda.html` : dates 2027 et 2026 du calendrier de l’application, réglage Touba (+1 jour).',
      '- `agenda.html` reprend la fiche mouride complète `Calendrier mouride .png` fournie dans la galerie du téléphone : dix Magal, leur lieu, leur histoire et « Comment vivre un Magal ? ». Les dates hijri indiquées donnent des repères calculés (2027) avec le réglage Touba (+1 jour) ; les autres restent « Date annoncée localement ». L’application affiche la même fiche dans l’onglet « Événements ».',
    );
    write('DEMARRAGE.md', memo);
    stdout.writeln('Mémo : agenda mouride documenté');
  }
}

void bumpCache() {
  var changed = 0;
  for (final entity in Directory('.').listSync(recursive: true)) {
    if (entity is! File) continue;
    final path = entity.path.replaceAll('\\', '/');
    if (path.contains('/pdfs/') || path.contains('/build/') || path.contains('/.git/')) {
      continue;
    }
    if (!path.endsWith('.html') &&
        !path.endsWith('.js') &&
        !path.endsWith('.dart') &&
        !path.endsWith('.md')) {
      continue;
    }
    final content = read(entity.path);
    if (!content.contains('?v=$oldVersion')) continue;
    write(entity.path, content.replaceAll('?v=$oldVersion', '?v=$newVersion'));
    changed++;
  }
  final memoPath = 'DEMARRAGE.md';
  var memo = read(memoPath);
  if (memo.contains('`?v=$oldVersion`')) {
    memo = memo.replaceAll('`?v=$oldVersion`', '`?v=$newVersion`');
    memo = memo.replaceAll('doit passer à `$oldVersion`', 'doit passer à `$newVersion`');
    write(memoPath, memo);
  }
  final generator = 'tools/build_site_fatwa.dart';
  var dart = read(generator);
  dart = dart.replaceAll("const oldVersion = '$oldVersion';", "const oldVersion = '$oldVersion';")
      .replaceAll("const newVersion = '$oldVersion';", "const newVersion = '$newVersion';");
  write(generator, dart);
  stdout.writeln('Cache : $oldVersion → $newVersion sur $changed fichiers');
}

void main() {
  patchSearch();
  patchMemo();
  bumpCache();
  stdout.writeln('Terminé : agenda mouride complet et cache $newVersion');
}
