import 'package:flutter/material.dart';

import '../../core/api.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.api,
    required this.onSignedIn,
  });

  final Api api;
  final ValueChanged<Map<String, dynamic>> onSignedIn;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _registering = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    final credentials = {
      'email': _email.text,
      'password': _password.text,
    };
    final api = widget.api;

    try {
      if (_registering) {
        await api.call('POST', '/auth/register', {
          'fullName': _name.text,
          ...credentials,
        });
      }
      final session = await api.call('POST', '/auth/login', credentials);
      api.token = session['token'];
      final profile = await api.call('GET', '/users/me');
      if (mounted) widget.onSignedIn(Map<String, dynamic>.from(profile));
    } catch (error) {
      api.token = null;
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (_busy) const SliverToBoxAdapter(child: LinearProgressIndicator()),
        if (_error case final error?)
          SliverToBoxAdapter(
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_stories, size: 80),
              Text(
                'Your next chapter',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (_registering)
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(_registering ? 'Register' : 'Sign in'),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() => _registering = !_registering),
                child: Text(
                  _registering ? 'Back to login' : 'Create student account',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
