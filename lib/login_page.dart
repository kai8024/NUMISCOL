import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _loading = false;
  String? _errorMsg;

  final _supabase = Supabase.instance.client;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      final res = await _supabase.auth.signInWithPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );

      if (res.session != null || res.user != null) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        setState(() => _errorMsg = 'Usuario o contraseña incorrectos.');
      }
    } on AuthException catch (_) {
      setState(() => _errorMsg = 'Usuario o contraseña incorrectos.');
    } catch (e) {
      setState(() => _errorMsg = 'Ocurrió un error. Intente nuevamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _errorMsg = 'Ingrese su correo para recuperar contraseña.');
      return;
    }

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      await _supabase.auth.resetPasswordForEmail(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enlace de recuperación enviado. Revise su correo.')),
      );
    } catch (e) {
      setState(() => _errorMsg = 'Error al enviar enlace: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.brown.shade700),
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF0CDBD),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF58F64);
    const btnColor = Color(0xFF7B0F0F);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 245, 143, 100),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo circular
                Container(
                  margin: const EdgeInsets.only(bottom: 22),
                  child: CircleAvatar(
                    radius: 72,
                    backgroundColor: Colors.orange,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logo.png',
                        width: 130,
                        height: 130,
                        fit: BoxFit.contain,
                        errorBuilder: (ctx, err, st) => const Icon(
                          Icons.monetization_on,
                          size: 72,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),

                // Campos
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _inputField(
                        controller: _emailCtrl,
                        hint: 'Correo electrónico',
                        icon: Icons.email_outlined,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Ingrese su correo';
                          if (!v.contains('@')) return 'Correo inválido';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _inputField(
                        controller: _passCtrl,
                        hint: 'Contraseña',
                        icon: Icons.vpn_key_outlined,
                        obscure: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Ingrese su contraseña';
                          if (v.length < 6) return 'Mínimo 6 caracteres';
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // Botón iniciar sesión
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _signIn,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: btnColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text('Iniciar sesión', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Enlaces
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/register'),
                        child: const Text(
                          '¿Aún no tienes cuenta? Regístrate',
                          style: TextStyle(decoration: TextDecoration.underline, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _resetPassword,
                        child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(color: Colors.white70)),
                      ),

                      const SizedBox(height: 18),

                      if (_errorMsg != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          margin: const EdgeInsets.only(top: 6),
                          decoration: BoxDecoration(
                            color: Colors.red.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(_errorMsg!, style: const TextStyle(color: Colors.red)),
                        ),
                      const SizedBox(height: 18),

                      // Divider y redes sociales
                      const Divider(color: Colors.white54),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Marca y enlace de Términos
                Column(
                  children: [
                    
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/terminos');
                      },
                      child: const Text(
                        'Términos y Condiciones',
                        style: TextStyle(
                          color: Colors.blueAccent,
                          decoration: TextDecoration.underline,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Text(
                      'NumisCOL • Colombia',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para botones sociales
  Widget _socialButton(String asset, IconData fallback) {
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Social login no configurado aún')),
      ),
      child: CircleAvatar(
        radius: 22,
        backgroundColor: const Color(0xFFF58F64),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Image.asset(
            asset,
            width: 28,
            height: 28,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(fallback),
          ),
        ),
      ),
    );
  }
}
