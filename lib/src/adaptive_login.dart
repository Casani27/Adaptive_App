// SE ELIMINÓ 'dart:io' de aquí
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/link.dart';

import 'app_state.dart';

typedef _AdaptiveLoginButtonWidget = Widget Function({
  required VoidCallback? onPressed,
});

class AdaptiveLogin extends StatelessWidget {
  const AdaptiveLogin({
    super.key,
    required this.clientId,
    required this.scopes,
    required this.loginButtonChild,
  });

  final ClientId clientId;
  final List<String> scopes;
  final Widget loginButtonChild;

  @override
  Widget build(BuildContext context) {
    // ---- INICIO DE LA CORRECCIÓN ----
    // Se obtiene la plataforma de una manera segura para la web
    final platform = Theme.of(context).platform;
    if (kIsWeb ||
        platform == TargetPlatform.android ||
        platform == TargetPlatform.iOS) {
      // ---- FIN DE LA CORRECCIÓN ----
      return _GoogleSignInLogin(
        button: _loginButton,
        scopes: scopes,
        clientId: clientId.identifier,
      );
    } else {
      return _GoogleApisAuthLogin(
        button: _loginButton,
        scopes: scopes,
        clientId: clientId,
      );
    }
  }

  Widget _loginButton({required VoidCallback? onPressed}) => ElevatedButton(
        onPressed: onPressed,
        child: loginButtonChild,
      );
}

// ... El resto del archivo se queda igual que la última versión que te di ...

class _GoogleSignInLogin extends StatefulWidget {
  const _GoogleSignInLogin({
    required this.button,
    required this.scopes,
    required this.clientId,
  });

  final _AdaptiveLoginButtonWidget button;
  final List<String> scopes;
  final String clientId;

  @override
  State<_GoogleSignInLogin> createState() => _GoogleSignInLoginState();
}

class _GoogleSignInLoginState extends State<_GoogleSignInLogin> {
  late final GoogleSignIn _googleSignIn;

  @override
  void initState() {
    super.initState();
    _googleSignIn = GoogleSignIn(
      scopes: widget.scopes,
      clientId: widget.clientId,
    );
  }

  Future<void> _handleSignIn() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return;

      final authClient = await _googleSignIn.authenticatedClient();

      if (!mounted) return;

      if (authClient != null) {
        context.read<AuthedUserPlaylists>().authClient = authClient;
        context.go('/');
      }
    } catch (error) {
      print('Error al iniciar sesión: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: widget.button(onPressed: _handleSignIn),
      ),
    );
  }
}

class _GoogleApisAuthLogin extends StatefulWidget {
  const _GoogleApisAuthLogin({
    required this.button,
    required this.scopes,
    required this.clientId,
  });

  final _AdaptiveLoginButtonWidget button;
  final List<String> scopes;
  final ClientId clientId;

  @override
  State<_GoogleApisAuthLogin> createState() => _GoogleApisAuthLoginState();
}

class _GoogleApisAuthLoginState extends State<_GoogleApisAuthLogin> {
  Uri? _authUrl;

  @override
  void initState() {
    super.initState();
    _handleConsent();
  }

  void _handleConsent() {
    clientViaUserConsent(widget.clientId, widget.scopes, (url) {
      if (!mounted) return;
      setState(() {
        _authUrl = Uri.parse(url);
      });
    }).then((authClient) {
      if (!mounted) return;
      context.read<AuthedUserPlaylists>().authClient = authClient;
      context.go('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    final authUrl = _authUrl;
    if (authUrl != null) {
      return Scaffold(
        body: Center(
          child: Link(
            uri: authUrl,
            builder: (context, followLink) =>
                widget.button(onPressed: followLink),
          ),
        ),
      );
    }
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
