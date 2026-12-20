import 'package:flutter/material.dart';

import '../services/session_service.dart';
import 'home_page.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  final SessionService service;

  const AuthGate({super.key, required this.service});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  AuthSession? _session;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final session = await widget.service.restore();

      if (!mounted) return;

      setState(() {
        _session = session;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Could not restore your session. Sign in again to continue.';
        _loading = false;
      });
    }
  }

  Future<void> _discardSession() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await widget.service.logout();

      if (!mounted) return;

      setState(() {
        _session = null;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Could not clear the saved session. Please try again.';
        _loading = false;
      });
    }
  }

  void _onAuthenticated() {
    setState(() {
      _session = widget.service.current;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _discardSession,
                    child: const Text('Sign in again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final session = _session;

    if (session == null) {
      return LoginScreen(
        service: widget.service,
        onAuthenticated: _onAuthenticated,
      );
    }

    return HomePage(
      service: widget.service,
      session: session,
      onLoggedOut: () {
        setState(() => _session = null);
      },
    );
  }
}
