import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _feedback;
  bool _isFeedbackError = true;
  String _selectedRole = 'client';

  static const _roles = ['client', 'franchisee', 'production'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      _showFeedback('Заполните все поля', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
      _feedback = null;
    });

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      _showFeedback(e.message, isError: true);
    } catch (_) {
      _showFeedback('Ошибка соединения', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      _showFeedback('Заполните все поля', isError: true);
      return;
    }
    if (password.length < 6) {
      _showFeedback('Пароль минимум 6 символов', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
      _feedback = null;
    });

    try {
      await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'role': _selectedRole},
      );
      _showFeedback('Аккаунт создан. Войдите.', isError: false);
      _tabController.animateTo(0);
    } on AuthException catch (e) {
      _showFeedback(e.message, isError: true);
    } catch (_) {
      _showFeedback('Ошибка соединения', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showFeedback(String message, {required bool isError}) {
    if (!mounted) return;
    setState(() {
      _feedback = message;
      _isFeedbackError = isError;
    });
  }

  String _roleName(String key) {
    switch (key) {
      case 'client':
        return 'КЛИЕНТ';
      case 'franchisee':
        return 'ФРАНЧАЙЗИ';
      case 'production':
        return 'ПРОИЗВОДСТВО';
      default:
        return key.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.surface,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: AppTheme.primary,
                padding: EdgeInsets.fromLTRB(
                  32,
                  60 + MediaQuery.paddingOf(context).top,
                  32,
                  40,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'AVISHU',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 64,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.onPrimary,
                        letterSpacing: 4,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 1,
                      width: 80,
                      color: AppTheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'UNIFIED ENTRY POINT',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.outline,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),

                    if (_feedback != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 24),
                        color: _isFeedbackError
                            ? AppTheme.primary.withValues(alpha: 0.04)
                            : const Color(0x0F4CAF50),
                        child: Row(
                          children: [
                            Icon(
                              _isFeedbackError
                                  ? Icons.error_outline
                                  : Icons.check_circle_outline,
                              size: 18,
                              color: _isFeedbackError
                                  ? AppTheme.primary
                                  : const Color(0xFF2E7D32),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _feedback!,
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: _isFeedbackError
                                      ? AppTheme.primary
                                      : const Color(0xFF2E7D32),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppTheme.outlineVariant,
                            width: 1,
                          ),
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        tabs: const [
                          Tab(text: 'ВХОД'),
                          Tab(text: 'РЕГИСТРАЦИЯ'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    Text(
                      'EMAIL',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.primary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'name@avishu.com',
                        hintStyle: GoogleFonts.inter(
                          color: AppTheme.primary.withValues(alpha: 0.3),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    Text(
                      'ПАРОЛЬ',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.primary,
                      ),
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        hintStyle: GoogleFonts.inter(
                          color: AppTheme.primary.withValues(alpha: 0.3),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    AnimatedBuilder(
                      animation: _tabController,
                      builder: (context, child) {
                        if (_tabController.index == 0) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'СИСТЕМНАЯ РОЛЬ',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: _roles.map((r) {
                                final isSelected = r == _selectedRole;
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedRole = r),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      margin: EdgeInsets.only(
                                        right: r != _roles.last ? 8 : 0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppTheme.primary
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: isSelected
                                              ? AppTheme.primary
                                              : AppTheme.outlineVariant,
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        _roleName(r),
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.5,
                                          color: isSelected
                                              ? AppTheme.onPrimary
                                              : AppTheme.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 32),
                          ],
                        );
                      },
                    ),

                    AnimatedBuilder(
                      animation: _tabController,
                      builder: (context, _) {
                        final isLogin = _tabController.index == 0;
                        return SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : (isLogin ? _signIn : _signUp),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    isLogin ? 'ВОЙТИ' : 'СОЗДАТЬ АККАУНТ',
                                  ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 64),

                    Container(
                      height: 1,
                      color: AppTheme.outlineVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '© AVISHU 2026  ·  ALL RIGHTS RESERVED',
                      style: GoogleFonts.inter(
                        color: AppTheme.outline,
                        fontSize: 10,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
