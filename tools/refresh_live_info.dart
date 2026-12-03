// Actualise la météo de Touba et le taux USD → XOF affichés dans la bande.
//
// Cette tâche s’exécute côté serveur (automatisation toutes les 15 minutes).
// Elle récupère deux sources ouvertes sans clé, remplace les constantes de
// `tools/update_ticker.dart`, synchronise les pages et le miroir, puis publie
// les dépôts. Les visiteurs ne contactent aucun service météo ou de change. GoatCounter sert uniquement au compteur agrégé.
//
//   dart run tools/refresh_live_info.dart
//
// Si les valeurs affichées sont identiques, le script ne fait aucun commit.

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

String dartLiteral(String text) => text
    .replaceAll('\\', r'\\')
    .replaceAll("'", r"\'")
    .replaceAll('\r', ' ')
    .replaceAll('\n', ' ');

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
    if (rawConst(before, 'meteoInfo') == dartLiteral(meteoInfo) &&
        rawConst(before, 'changeInfo') == dartLiteral(changeInfo)) {
      log('Valeurs inchangées, aucune publication.');
      return;
    }

    var after = replaceConst(before, 'meteoInfo', meteoInfo);
    after = replaceConst(after, 'changeInfo', changeInfo);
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
        'Actualise météo et change dans la bande (auto)',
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
        'Miroir site - infos bande actualisées (auto)',
      ]);
      await run('git', ['-C', appDir, 'push', 'origin', 'main']);
    }
    log('Publié : $meteoInfo | $changeInfo');
  } catch (error) {
    log('ERREUR : $error');
    exitCode = 1;
  }
}
