import 'dart:convert';
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';
import 'package:integration_test/common.dart';

// Only drives the dedicated local QA app, never an existing user browser session.
Future<void> main() async {
  final driver = await FlutterDriver.connect(
    printCommunication: false,
    logCommunicationToFile: false,
  );
  final web = driver.webDriver;
  Future<void> cdp(String command, Map<String, Object?> params) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse('http://localhost:4444/session/${web.id}/goog/cdp/execute'),
      );
      request.headers.contentType = ContentType.json;
      final payload = utf8.encode(
        jsonEncode({'cmd': command, 'params': params}),
      );
      request.contentLength = payload.length;
      request.add(payload);
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode != 200) {
        throw StateError(
          'Chrome network control failed: ${response.statusCode}',
        );
      }
      if ((jsonDecode(body) as Map)['value'] is Map &&
          (jsonDecode(body)['value'] as Map).containsKey('error')) {
        throw StateError('Chrome rejected the network test command');
      }
    } finally {
      client.close();
    }
  }

  Future<void> waitForExtension() async {
    final deadline = DateTime.now().add(const Duration(seconds: 90));
    while (DateTime.now().isBefore(deadline)) {
      if (await web.execute(r'return typeof(window.$flutterDriver)', []) ==
          'function') {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    throw StateError('Flutter driver did not initialize after navigation');
  }

  Future<void> result(String stage) async {
    final response = Response.fromJson(
      await driver.requestData(null, timeout: const Duration(minutes: 8)),
    );
    if (!response.allTestsPassed) {
      throw StateError('$stage: ${response.formattedFailureDetails}');
    }
    stdout.writeln('PASS: $stage');
  }

  try {
    await result(
      'signup, login, masters, reservation, remote history, cancellation and logout',
    );
    final base = Uri.parse(await web.currentUrl);
    if (base.host != 'localhost' || base.port != 7358) {
      throw StateError('Unexpected QA origin');
    }
    await web.get(
      base
          .replace(
            path: '/',
            queryParameters: {'qa_mode': 'reload'},
            fragment: '',
          )
          .toString(),
    );
    await waitForExtension();
    await driver.waitFor(
      find.text('Entrar'),
      timeout: const Duration(seconds: 90),
    );
    await result(
      'real browser navigation clears memory session and blocks private routes',
    );
    await cdp('Network.enable', {});
    await cdp('Network.setBlockedURLs', {
      'urls': ['*://zdfvzywralbmaxltmtio.supabase.co/*'],
    });
    await web.get(
      base
          .replace(
            path: '/',
            queryParameters: {'qa_mode': 'offline'},
            fragment: '',
          )
          .toString(),
    );
    await waitForExtension();
    await driver.waitFor(
      find.byType('AppErrorState'),
      timeout: const Duration(seconds: 90),
    );
    await cdp('Network.setBlockedURLs', {'urls': <String>[]});
    await driver.tap(find.text('Reintentar'));
    await result('real network block and retry');
    stdout.writeln('ALL_CHROME_JOURNEY_STAGES_PASSED');
  } finally {
    try {
      await cdp('Network.setBlockedURLs', {'urls': <String>[]});
    } finally {
      await driver.close();
    }
  }
}
