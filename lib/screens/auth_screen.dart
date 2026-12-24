import 'package:flutter/material.dart';

import '../core/icons.dart';
import '../state/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/eco_dialog.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static final RegExp _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _pass = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passFocus = FocusNode();

  bool _badName = false;
  bool _badEmail = false;
  bool _badPass = false;
  bool _alertOn = false;
  bool _loading = false;
  String _alertText = '';

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(_handleFocusChange);
    _emailFocus.addListener(_handleFocusChange);
    _passFocus.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameFocus.removeListener(_handleFocusChange);
    _emailFocus.removeListener(_handleFocusChange);
    _passFocus.removeListener(_handleFocusChange);
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  void _clearErrors() {
    _badName = false;
    _badEmail = false;
    _badPass = false;
    _alertOn = false;
    _alertText = '';
  }

  void _submit(EcoStore store) {
    final bool isLogin = store.authMode == 'login';
    final bool nameOk = isLogin || _name.text.trim().isNotEmpty;
    final bool emailOk = _emailRe.hasMatch(_email.text.trim());
    final bool passOk = _pass.text.length >= 8;

    final List<String> msgs = <String>[];
    if (!nameOk) msgs.add('enter a display name (one character is okay)');
    if (!emailOk) msgs.add('enter an email like name@example.com');
    if (!passOk) msgs.add('use a password with at least 8 characters');

    setState(() {
      _badName = !nameOk;
      _badEmail = !emailOk;
      _badPass = !passOk;
      if (msgs.isNotEmpty) {
        _alertOn = msgs.length > 1;
        _alertText = 'Please correct the highlighted fields: '
            '${msgs.join('; ')}.';
      } else {
        _alertOn = false;
        _loading = true;
      }
    });

    if (msgs.isNotEmpty) return;

    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      store.setPlayerName(_name.text);
      setState(() => _loading = false);
      store.toast('Welcome to EcoTrack, ${store.playerName}!', kIcons['leaf']);
      if (!isLogin) _showTutorialPrompt(store);
      store.go(AppRoute.home);
    });
  }

  void _showTutorialPrompt(EcoStore store) {
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => EcoDialog(
        title: const Text('Would you like a quick tutorial?'),
        content: const Text(
          'Take a short tour of the main sections and try starting an activity.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Show me around'),
          ),
        ],
      ),
    ).then((bool? wantsTutorial) {
      if (wantsTutorial == true) {
        store.startTutorial();
      } else {
        store.finishTutorial();
      }
    });
  }

  Widget _field({
    required String label,
    required TextEditingController ctrl,
    required String hint,
    required bool invalid,
    required String error,
    String? helper,
    bool obscure = false,
    TextInputType? keyboard,
    TextInputAction? textInputAction,
    FocusNode? focusNode,
    void Function()? onSubmitted,
    required ColorScheme cs,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Eco.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: label,
                    style: F.b(13.5, wght: 800, color: cs.ink2),
                  ),
                  TextSpan(
                    text: ' *',
                    style: F.b(13.5, wght: 800, color: cs.danger),
                  ),
                ],
              ),
            ),
          ),
          TextField(
            controller: ctrl,
            obscureText: obscure,
            keyboardType: keyboard,
            textInputAction: textInputAction,
            focusNode: focusNode,
            onSubmitted: (_) => onSubmitted?.call(),
            onChanged: (_) {
              if (invalid || _alertOn) setState(_clearErrors);
            },
            style: F.b(16),
            cursorColor: cs.leaf,
            decoration: InputDecoration(
              hintText: focusNode?.hasFocus == true ? null : hint,
              errorText: invalid ? error : null,
              errorStyle: F.b(13, wght: 700, color: cs.danger),
            ),
          ),
          if (helper != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(helper, style: F.b(12.5, color: cs.muted)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final EcoStore store = EcoScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final bool isLogin = store.authMode == 'login';

    final Widget alert = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Eco.s12),
      margin: const EdgeInsets.only(bottom: Eco.s16),
      decoration: BoxDecoration(
        color: cs.dangerTint,
        borderRadius: BorderRadius.circular(Eco.rSm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: EcoIcon('info', size: 17, color: cs.danger),
          ),
          const SizedBox(width: Eco.s8),
          Expanded(
            child: Text(
              _alertText,
              style: F.b(
                13.5,
                wght: 700,
                height: 1.45,
                color: cs.danger,
              ),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: cs.ground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(Eco.s20, Eco.s8, Eco.s20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: EcoIconButton(
                  'chevronL',
                  plain: true,
                  onPressed: () => store.go(AppRoute.welcome),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(Eco.s20, 10, Eco.s20, 28),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            MascotCrop('face-happy', size: 64, radius: 32),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    isLogin ? 'Welcome back' : 'Join EcoTrack',
                                    style: F.role(context.type.headlineMedium!,
                                        wght: 600, ls: -0.01, height: 1.16),
                                  ),
                                  const SizedBox(height: Eco.s4),
                                  Text(
                                    isLogin
                                        ? 'Pick up where you left off.'
                                        : 'Your first activity takes about 20 seconds.',
                                    style: F.role(context.type.labelLarge!,
                                        color: cs.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Eco.s20),
                        EcoSegmented(
                          items: const <String>['Log in', 'Sign up'],
                          index: isLogin ? 0 : 1,
                          onChanged: (int i) {
                            setState(_clearErrors);
                            store.setAuthMode(i == 0 ? 'login' : 'signup');
                          },
                        ),
                        const SizedBox(height: 22),
                        if (_alertOn) alert,
                        if (!isLogin)
                          _field(
                            label: 'Your name',
                            ctrl: _name,
                            hint: 'Jane Doe',
                            invalid: _badName,
                            error:
                                'Enter a display name; one character is okay.',
                            focusNode: _nameFocus,
                            keyboard: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            onSubmitted: () => _emailFocus.requestFocus(),
                            cs: cs,
                          ),
                        _field(
                          label: 'Email',
                          ctrl: _email,
                          hint: 'you@example.com',
                          invalid: _badEmail,
                          error:
                              'Enter an email in the format name@example.com.',
                          keyboard: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          focusNode: _emailFocus,
                          onSubmitted: () => _passFocus.requestFocus(),
                          cs: cs,
                        ),
                        _field(
                          label: 'Password',
                          ctrl: _pass,
                          hint: 'At least 8 characters',
                          invalid: _badPass,
                          obscure: true,
                          error: isLogin
                              ? 'The password is incorrect.'
                              : 'Use at least 8 characters so your account stays safe.',
                          helper: isLogin
                              ? null
                              : 'We only use this to sign you back in — nothing is shared.',
                          textInputAction: TextInputAction.done,
                          focusNode: _passFocus,
                          onSubmitted: () => _submit(store),
                          cs: cs,
                        ),
                        const SizedBox(height: 6),
                        EcoButton(
                          label: isLogin ? 'Log in' : 'Create my account',
                          block: true,
                          loading: _loading,
                          loadingLabel: 'Signing you in…',
                          onPressed: () => _submit(store),
                        ),
                        const SizedBox(height: Eco.s20),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Divider(color: cs.outline, height: 1),
                            ),
                            const SizedBox(width: Eco.s12),
                            Text('or',
                                style: F.role(context.type.bodySmall!,
                                    color: cs.muted, height: 1.45)),
                            const SizedBox(width: Eco.s12),
                            Expanded(
                              child: Divider(color: cs.outline, height: 1),
                            ),
                          ],
                        ),
                        const SizedBox(height: Eco.s16),
                        EcoButton(
                          label: 'Continue with Google account',
                          leading: 'google',
                          tone: EcoButtonTone.ghost,
                          block: true,
                          onPressed: () {
                            if (!isLogin) _showTutorialPrompt(store);
                            store.go(AppRoute.home);
                          },
                        ),
                        const SizedBox(height: 10),
                        EcoButton(
                          label: 'Continue as guest',
                          leading: 'user',
                          tone: EcoButtonTone.ghost,
                          block: true,
                          onPressed: () {
                            store.setPlayerName('Guest');
                            _showTutorialPrompt(store);
                            store.go(AppRoute.home);
                          },
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Prototype only — no account is created and nothing leaves this device.',
                          textAlign: TextAlign.center,
                          style: F.role(context.type.bodySmall!,
                              color: cs.muted, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
