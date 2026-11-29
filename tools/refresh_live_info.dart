// Actualise la bande d’informations : météo de Touba, taux USD → XOF et
// dernier titre du flux RSS public du Soleil.
//
// Cette tâche s’exécute côté serveur (automatisation toutes les 15 minutes).
// Elle récupère les sources hors visite, remplace les constantes de
// `tools/update_ticker.dart`, synchronise les pages et le miroir, puis publie
// les dépôts. Les visiteurs du site ne contactent aucun service externe.
//
//   dart run tools/refresh_live_info.dart
//
// Si les valeurs affichées sont identiques, le script ne fait aucun commit.
// Une panne du flux RSS ne bloque pas la météo ni le change : l’ancien titre
// est alors conservé tel quel.

import 'dart:convert';
import 'dart:io';

const siteDir = r'C:\Users\akman\AppData\Local\Temp\opencode\diiwaanu-site';
const appDir = r'C:\Users\akman\Documents\khassida_app';
const logPath =
    r'C:\Users\akman\AppData\Local\Temp\opencode\ticker_refresh.log';
const weatherUrl =
    'https://api.open-meteo.com/v1/forecast?latitude=14.87&longitude=-15.88'
    '&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m'
    '&timezone=Africa%2FDakar';
const rateUrl = 'https://open.er-api.com/v6/latest/USD';
const rssUrl = 'https://lesoleil.sn/feed/';

void log(String message) {
  final line = '${DateTime.now().toIso8601String()} — $message\n';
  File(logPath).writeAsStringSync(line, mode: FileMode.append, flush: true);
  stdout.writeln(message);
}

Future<String> fetchText(String url) async {
  final client = HttpClient();
  try {
    final request = await client
        .getUrl(Uri.parse(url))
        .timeout(const Duration(seconds: 30));
    final response =
        await request.close().timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw StateError('HTTP ${response.statusCode} pour $url');
    }
    return await utf8.decoder.bind(response).join();
  } finally {
    client.close();
  }
}

String fr(num value, int digits) =>
    value.toStringAsFixed(digits).replaceAll('.', ',');

String dateFromIso(String iso) {
  final parts = iso.split('T')[0].split('-');
  return '${parts[2]}/${parts[1]}/${parts[0]}';
}

String hourFromIso(String iso) => iso.split('T')[1].substring(0, 2);

String dateFromUnix(int seconds) {
  final date = DateTime.fromMillisecondsSinceEpoch(
    seconds * 1000,
    isUtc: true,
  );
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String weatherLabel(int code) {
  if (code == 0) return 'dégagé';
  if (code == 1) return 'plutôt dégagé';
  if (code == 2) return 'partiellement nuageux';
  if (code == 3) return 'couvert';
  if (code == 45 || code == 48) return 'brume';
  if (code >= 51 && code <= 57) return 'bruine';
  if (code >= 61 && code <= 67) return 'pluie';
  if (code >= 71 && code <= 77) return 'neige';
  if (code >= 80 && code <= 82) return 'averses';
  if (code >= 95) return 'orage';
  return 'nuageux';
}

String decodeXmlEntities(String text) => text.replaceAllMapped(
      RegExp(
        r'&#(x[0-9a-fA-F]+|[0-9]+);|&(amp|lt|gt|quot|apos|nbsp|hellip|rsquo|lsquo|rdquo|ldquo|ndash|mdash|eacute|egrave|agrave|ecirc|acirc|ugrave|ocirc|icirc|ccedilla);',
      ),
      (match) {
        final numeric = match.group(1);
        if (numeric != null) {
          final code = numeric.toLowerCase().startsWith('x')
              ? int.parse(numeric.substring(1), radix: 16)
              : int.parse(numeric);
          return String.fromCharCode(code);
        }
        const names = <String, String>{
          'amp': '&',
          'lt': '<',
          'gt': '>',
          'quot': '"',
          'apos': "'",
          'nbsp': ' ',
          'hellip': '…',
          'rsquo': '’',
          'lsquo': '‘',
          'rdquo': '”',
          'ldquo': '“',
          'ndash': '–',
          'mdash': '—',
          'eacute': 'é',
          'egrave': 'è',
          'agrave': 'à',
          'ecirc': 'ê',
          'acirc': 'â',
          'ugrave': 'ù',
          'ocirc': 'ô',
          'icirc': 'î',
          'ccedilla': 'ç',
        };
        return names[match.group(2)!] ?? match.group(0)!;
      },
    );

String escapeHtml(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');

String dartLiteral(String text) => text
    .replaceAll('\\', r'\\')
    .replaceAll("'", r"\'")
    .replaceAll('\r', ' ')
    .replaceAll('\n', ' ');

String shorten(String text, int max) {
  final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.length <= max) return clean;
  final cut = clean.substring(0, max);
  final space = cut.lastIndexOf(' ');
  return '${space > 40 ? cut.substring(0, space) : cut}…';
}

Map<String, String> latestFromRss(String xml) {
  final item = RegExp(r'<item>[\s\S]*?</item>').firstMatch(xml);
  if (item == null) throw StateError('Aucun article dans le flux RSS');
  final body = item.group(0)!;
  String tag(String name) {
    final match = RegExp('<$name>[\\s\\S]*?</$name>').firstMatch(body);
    if (match == null) throw StateError('Balise $name absente du flux RSS');
    var value = match.group(0)!;
    value = value.substring(name.length + 2, value.length - name.length - 3);
    value = value.trim();
    if (value.startsWith('<![CDATA[') && value.endsWith(']]>')) {
      value = value.substring(9, value.length - 3).trim();
    }
    return decodeXmlEntities(value);
  }

  final link = tag('link');
  if (!link.startsWith('https://lesoleil.sn/')) {
    throw StateError('Lien du flux RSS inattendu : $link');
  }
  return {'title': tag('title'), 'link': link};
}

RegExp constPattern(String name) => RegExp(
      "const $name = '((?:\\\\.|[^'\\\\])*)';",
      dotAll: true,
    );

String rawConst(String source, String name) {
  final match = constPattern(name).firstMatch(source);
  if (match == null) throw StateError('Constante $name introuvable');
  return match.group(1)!;
}

String replaceConst(String source, String name, String value) =>
    source.replaceAllMapped(
      constPattern(name),
      (_) => "const $name = '${dartLiteral(value)}';",
    );

Future<void> run(String executable, List<String> args, {String? directory}) async {
  final result = await Process.run(
    executable,
    args,
    workingDirectory: directory,
  );
  if (result.exitCode != 0) {
    throw StateError(
      '$executable ${args.join(' ')} a échoué : ${result.stderr}',
    );
  }
}

Future<bool> hasChanges(String repo) async {
  final result = await Process.run('git', ['-C', repo, 'status', '--porcelain']);
  if (result.exitCode != 0) {
    throw StateError('git status a échoué : ${result.stderr}');
  }
  return (result.stdout as String).trim().isNotEmpty;
}

Future<void> main() async {
  try {
    final weather = jsonDecode(await fetchText(weatherUrl)) as Map<String, dynamic>;
    final rates = jsonDecode(await fetchText(rateUrl)) as Map<String, dynamic>;
    final current = weather['current'] as Map<String, dynamic>;
    final time = current['time'] as String;
    final meteoInfo =
        'Météo Touba (${dateFromIso(time)}, ${hourFromIso(time)} h GMT) : '
        '${fr(current['temperature_2m'] as num, 1)} °C, '
        '${weatherLabel((current['weather_code'] as num).round())}, '
        'vent ${fr(current['wind_speed_10m'] as num, 1)} km/h, '
        'humidité ${(current['relative_humidity_2m'] as num).round()} % '
        '(Open-Meteo)';
    final changeInfo =
        '1 USD ≈ ${fr(rates['rates']['XOF'] as num, 2)} XOF, '
        'taux indicatif et non le cours du marché au Sénégal '
        '(exchangerate-api, ${dateFromUnix(rates['time_last_update_unix'] as int)})';

    final tool = File('$siteDir\\tools\\update_ticker.dart');
    final before = tool.readAsStringSync(encoding: utf8);
    var sourceInfo = before.contains('const sourceInfo = ')
        ? rawConst(before, 'sourceInfo').replaceAll(r"\'", "'")
        : 'À la une : Le Soleil';
    var sourceTitle = 'titre conservé';

    try {
      final article = latestFromRss(await fetchText(rssUrl));
      final title = shorten(article['title']!, 110);
      sourceTitle = title;
      sourceInfo =
          '<a class="ticker-link" href="${escapeHtml(article['link']!)}">'
          'Le Soleil</a> : ${escapeHtml(title)}';
    } catch (error) {
      log('Flux Le Soleil indisponible, titre conservé : $error');
    }

    if (rawConst(before, 'meteoInfo') == dartLiteral(meteoInfo) &&
        rawConst(before, 'changeInfo') == dartLiteral(changeInfo) &&
        rawConst(before, 'sourceInfo') == dartLiteral(sourceInfo)) {
      log('Valeurs inchangées, aucune publication.');
      return;
    }

    var after = replaceConst(before, 'meteoInfo', meteoInfo);
    after = replaceConst(after, 'changeInfo', changeInfo);
    after = replaceConst(after, 'sourceInfo', sourceInfo);
    tool.writeAsStringSync(after, encoding: utf8, flush: true);

    await run(
      'dart',
      ['run', 'tools/update_ticker.dart', '--no-bump'],
      directory: siteDir,
    );

    if (await hasChanges(siteDir)) {
      await run('git', ['-C', siteDir, 'add', '-A']);
      await run('git', [
        '-C',
        siteDir,
        'commit',
        '-m',
        'Actualise bande infos météo change et à la une (auto)',
      ]);
      await run('git', [
        '-C',
        siteDir,
        'push',
        'origin',
        'HEAD:main',
        'HEAD:master',
      ]);
    }
    if (await hasChanges(appDir)) {
      await run('git', ['-C', appDir, 'add', '-A']);
      await run('git', [
        '-C',
        appDir,
        'commit',
        '-m',
        'Miroir site - bande infos actualisées (auto)',
      ]);
      await run('git', ['-C', appDir, 'push', 'origin', 'main']);
    }
    log('Publié : $meteoInfo | $changeInfo | Le Soleil : $sourceTitle');
  } catch (error) {
    log('ERREUR : $error');
    exitCode = 1;
  }
}
