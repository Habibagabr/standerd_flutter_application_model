import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:standerd_flutter_application_model/core/config/env_config.dart';
import 'package:standerd_flutter_application_model/core/cubits/cancel_on_close.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/error/error.dart';
import 'package:standerd_flutter_application_model/core/extensions/extensions.dart';
import 'package:standerd_flutter_application_model/core/network/network.dart';
import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';
import 'package:standerd_flutter_application_model/features/auth/cubit/auth_cubit.dart';

import '../demo_kit.dart';
import '../demo_server.dart';

// ── 3. Networking and safe API calls ──

class SafeApiDemo extends StatefulWidget {
  const SafeApiDemo({super.key});

  @override
  State<SafeApiDemo> createState() => _SafeApiDemoState();
}

class _SafeApiDemoState extends State<SafeApiDemo> {
  String? _result;
  bool? _ok;
  bool _busy = false;

  Future<void> _call(String path) async {
    setState(() => _busy = true);
    // No try/catch here: the client never throws.
    final ApiResult<List<String>> result = await demoApi.get(
      path,
      cancelToken: CancelScope.app,
      parse: productNames,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case ApiSuccess(:final data):
          _ok = true;
          _result = 'ApiSuccess: ${data.join(', ')}';
        case ApiFailure(:final failure):
          _ok = false;
          _result = 'ApiFailure (${failure.type.name}): ${failure.message}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Call the API',
      note:
          'Every button calls ApiClient.get against a demo server. The '
          'screen code has no try/catch: each call returns ApiSuccess or '
          'ApiFailure with a translated message.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoButtons(
            children: [
              FilledButton(
                onPressed: _busy ? null : () => _call('/products'),
                child: const Text('200 OK'),
              ),
              OutlinedButton(
                onPressed: _busy ? null : () => _call('/missing'),
                child: const Text('404'),
              ),
              OutlinedButton(
                onPressed: _busy ? null : () => _call('/server'),
                child: const Text('500'),
              ),
              OutlinedButton(
                onPressed: _busy ? null : () => _call('/offline'),
                child: const Text('No connection'),
              ),
              OutlinedButton(
                onPressed: _busy ? null : () => _call('/broken'),
                child: const Text('Unexpected JSON'),
              ),
            ],
          ),
          if (_busy) const LinearProgressIndicator(),
          ResultBox(_result, ok: _ok),
          if (_result?.contains('unknown') ?? false)
            const ResultBox(
              'Unexpected JSON is a bug in the app, not a server error: it '
              'was also sent to the error reporter.',
            ),
        ],
      ),
    );
  }
}

// ── 4. Request cancellation ──

/// A screen cubit like the app's: `with BasicCubit` is all it takes.
class _SlowCubit extends Cubit<String> with BasicCubit {
  _SlowCubit() : super('Loading a large request (8 s)…');

  String _latest = '';
  int sent = 0;
  int cancelled = 0;
  int done = 0;

  Future<void> load() async {
    handle(
      await demoApi.get('/slow', cancelToken: cancelToken, parse: (_) => 'ok'),
      onSuccess: (_) => emit('Finished.'),
      onFailure: (failure) => emit(failure.message),
    );
  }

  /// Latest only: each keystroke cancels the search before it.
  Future<void> search(String text) async {
    sent++;
    _latest = text;
    emit('Searching "$text"…');
    final ApiResult<List<String>> result = await demoApi.get(
      '/search',
      cancelToken: cancelTokenFor('search'),
      query: {'q': text},
      parse: productNames,
    );
    if (result case ApiFailure(isCancelled: true)) {
      cancelled++;
      // Only to refresh the counters on screen.
      emit('Searching "$_latest"… ($cancelled cancelled so far)');
    }
    handle(
      result,
      onSuccess: (names) {
        done++;
        emit(names.first);
      },
      onFailure: (failure) => emit(failure.message),
    );
  }
}

class CancellationDemo extends StatelessWidget {
  const CancellationDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DemoSection(
          title: 'Leave a screen during a request',
          note:
              'Open the screen, then go back before 8 s. The request is '
              'cancelled: the server log below shows CANCELLED and no error '
              'is shown to the user.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const _SlowScreen()),
                ),
                child: const Text('Open a slow screen'),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Latest-only search',
          note:
              'Type fast: each letter cancels the search before it, so only '
              'the last one finishes.',
          child: BlocProvider(
            create: (_) => _SlowCubit(),
            child: const _SearchBox(),
          ),
        ),
        const DemoSection(title: 'Server log', child: _ServerLog()),
      ],
    );
  }
}

class _SlowScreen extends StatelessWidget {
  const _SlowScreen();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _SlowCubit()..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Slow screen')),
        body: Padding(
          padding: screenPadding(),
          child: BlocBuilder<_SlowCubit, String>(
            builder: (context, state) => Column(
              children: [
                const AppLoading(),
                AppGaps.verticalMd,
                Text(state, textAlign: TextAlign.center),
                AppGaps.verticalMd,
                const Text(
                  'Press back now: the request is cancelled.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    final _SlowCubit cubit = context.read<_SlowCubit>();
    return BlocBuilder<_SlowCubit, String>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            hint: 'Type a product…',
            prefixIcon: Icons.search_rounded,
            onChanged: cubit.search,
          ),
          AppGaps.verticalSm,
          InfoRow('Requests sent', cubit.sent),
          InfoRow('Cancelled', cubit.cancelled),
          InfoRow('Finished', cubit.done),
          InfoRow(
            'Shown',
            state == 'Loading a large request (8 s)…' ? '—' : state,
          ),
        ],
      ),
    );
  }
}

class _ServerLog extends StatelessWidget {
  const _ServerLog();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: DemoServer.instance.log,
      builder: (context, lines, _) => lines.isEmpty
          ? const Text('No requests yet.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final String line in lines)
                  Text(
                    line,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: line.contains('CANCELLED')
                          ? context.appColors.error
                          : null,
                    ),
                  ),
              ],
            ),
    );
  }
}

// ── 5. Tokens and the auth interceptor ──

class TokensDemo extends StatefulWidget {
  const TokensDemo({super.key});

  @override
  State<TokensDemo> createState() => _TokensDemoState();
}

class _TokensDemoState extends State<TokensDemo> {
  String? _access;
  String? _refresh;

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    final TokenStorage storage = getIt<TokenStorage>();
    final String? access = await storage.readAccessToken();
    final String? refresh = await storage.readRefreshToken();
    if (!mounted) return;
    setState(() {
      _access = _short(access);
      _refresh = _short(refresh);
    });
  }

  String _short(String? token) => token == null
      ? 'none'
      : '${token.substring(0, token.length.clamp(0, 8))}… (${token.length} chars)';

  Future<void> _expire() async {
    final bool ok = await showAppDialog(
      context: context,
      icon: Icons.timer_off_outlined,
      title: 'Expire the session?',
      body: const Text(
        'Does what the interceptor does on a 401 it cannot refresh: the '
        'tokens are cleared and the app goes to login.',
      ),
      isDestructive: true,
    );
    if (ok) await getIt<AuthCubit>().sessionExpired();
  }

  @override
  Widget build(BuildContext context) {
    final EnvConfig env = getIt<EnvConfig>();
    return Column(
      children: [
        DemoSection(
          title: 'Stored tokens',
          note:
              'Kept in the Android Keystore / iOS Keychain, never in '
              'plain preferences.',
          child: Column(
            children: [
              InfoRow('Strategy (env)', env.tokenStrategy.name),
              InfoRow('Access token', _access),
              InfoRow('Refresh token', _refresh),
            ],
          ),
        ),
        DemoSection(
          title: 'Session expiry',
          note:
              'Every request gets "Authorization: Bearer <token>". With '
              'accessRefresh a 401 is refreshed and retried once; otherwise '
              'the user is sent to login.',
          child: OutlinedButton.icon(
            onPressed: _expire,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Simulate an expired session'),
          ),
        ),
      ],
    );
  }
}

// ── 6. SSL pinning ──

class SslPinningDemo extends StatefulWidget {
  const SslPinningDemo({super.key});

  @override
  State<SslPinningDemo> createState() => _SslPinningDemoState();
}

class _SslPinningDemoState extends State<SslPinningDemo> {
  static const String _host = 'www.google.com';

  /// A pin no real server has.
  static const String _wrongPin =
      'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';

  String? _result;
  bool? _ok;

  Future<void> _call({required bool pinned}) async {
    setState(() => _result = 'Connecting to $_host…');
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://$_host'));
    if (pinned) {
      dio.httpClientAdapter = SslPinning(const [_wrongPin]).adapterFor(_host);
    }
    final ApiResult<void> result = await ApiClient(dio).get(
      '/generate_204',
      cancelToken: CancelScope.app,
      parse: ApiClient.ignoreBody,
    );
    if (!mounted) return;
    setState(() {
      switch (result) {
        case ApiSuccess():
          _ok = !pinned;
          _result = 'Connected (no pinning).';
        case ApiFailure(:final failure):
          _ok = pinned && failure.type == ApiErrorType.badCertificate;
          _result =
              '${failure.type.name}: ${failure.message}'
              '${_ok! ? '\nBlocked at the TLS handshake: nothing was sent.' : ''}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final EnvConfig env = getIt<EnvConfig>();
    return Column(
      children: [
        DemoSection(
          title: 'This build',
          child: Column(
            children: [
              InfoRow('API', env.baseUrl),
              CheckRow('Pinning on in env', ok: env.ssl.pinningEnabled),
              CheckRow('Pinning active (https only)', ok: env.usesSslPinning),
              InfoRow('Pins', env.ssl.pins.length),
            ],
          ),
        ),
        DemoSection(
          title: 'Try a pin',
          note:
              'Needs internet. With a wrong pin the connection is refused '
              'before any request is sent; without pinning it connects.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DemoButtons(
                children: [
                  FilledButton(
                    onPressed: () => _call(pinned: true),
                    child: const Text('Wrong pin'),
                  ),
                  OutlinedButton(
                    onPressed: () => _call(pinned: false),
                    child: const Text('No pinning'),
                  ),
                ],
              ),
              ResultBox(_result, ok: _ok),
            ],
          ),
        ),
      ],
    );
  }
}

// ── 7. Error handling ──

class ErrorHandlingDemo extends StatelessWidget {
  const ErrorHandlingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Every error type',
      note:
          'ErrorHandler turns any error into one of these, with the '
          'message in the app language. Switch to Arabic to see it change.',
      child: Column(
        children: [
          for (final ApiErrorType type in ApiErrorType.values)
            InfoRow(type.name, ErrorHandler.messageFor(type, context.tr)),
        ],
      ),
    );
  }
}

// ── 8. Global error handling ──

class GlobalErrorsDemo extends StatelessWidget {
  const GlobalErrorsDemo({super.key});

  void _told(BuildContext context) => context.showInfoSnackBar(
    'Thrown. The global handler caught and reported it '
    '(console in debug, Crashlytics when on).',
  );

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Throw an error',
      note: 'None of these crash the app.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: () {
              _told(context);
              throw StateError('Showcase: error in a tap handler');
            },
            child: const Text('Framework error (in a tap)'),
          ),
          AppGaps.verticalSm,
          OutlinedButton(
            onPressed: () {
              _told(context);
              unawaited(
                Future<void>.delayed(
                  Duration.zero,
                  () => throw StateError('Showcase: error after an await'),
                ),
              );
            },
            child: const Text('Async error (nobody awaits it)'),
          ),
          AppGaps.verticalSm,
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const _BrokenScreen()),
            ),
            child: const Text('Build error (a broken screen)'),
          ),
        ],
      ),
    );
  }
}

class _BrokenScreen extends StatelessWidget {
  const _BrokenScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Broken screen')),
      body: Builder(
        builder: (_) => throw StateError('Showcase: error while building'),
      ),
    );
  }
}
