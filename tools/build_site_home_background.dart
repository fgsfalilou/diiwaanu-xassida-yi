import 'dart:convert';
import 'dart:io';

const oldVersion = 'biblio55';
const newVersion = 'biblio80';

String read(String path) => File(path).readAsStringSync(encoding: utf8);

void write(String path, String content) =>
    File(path).writeAsStringSync(content, encoding: utf8, flush: true);

void patchMemo() {
  var memo = read('DEMARRAGE.md');
  if (!memo.contains('`assets/home_background.jpg`')) {
    memo = memo.replaceFirst(
      '- `index.html` : huit boutons mourides dans l’ordre',
      '- `index.html` : la nouvelle photo fournie (`assets/home_background.jpg`, 2096×1184) '
      'remplace le fond de l’accueil uniquement, avec le même voile vert/or. Les autres pages '
      'gardent `assets/prayer_background.jpg` (Grande Mosquée de Touba).\n'
      '- `index.html` : huit boutons mourides dans l’ordre',
    );
  }
  memo = memo.replaceAll('`?v=$oldVersion`', '`?v=$newVersion`');
  memo = memo.replaceAll('à `biblio54`', 'à `$newVersion`');
  memo = memo.replaceAll('à `$oldVersion`', 'à `$newVersion`');
  write('DEMARRAGE.md', memo);
  stdout.writeln('Mémo : nouvelle photo d’accueil documentée');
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
  for (final tool in ['tools/audit_site.dart', 'tools/build_site_fatwa.dart', 'tools/build_site_agenda.dart']) {
    final file = File(tool);
    if (!file.existsSync()) continue;
    var dart = read(tool);
    final updated = dart.replaceAll("'$oldVersion'", "'$newVersion'");
    if (updated != dart) write(tool, updated);
  }
  stdout.writeln('Cache : $oldVersion → $newVersion sur $changed fichiers');
}

void main() {
  patchMemo();
  bumpCache();
  stdout.writeln('Terminé : fond d’accueil remplacé, cache $newVersion');
}
