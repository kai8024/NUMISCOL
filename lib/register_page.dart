import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  bool _loading = false;
  String? _errorMsg;

  final _supabase = Supabase.instance.client;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _phoneCtrl.dispose();
    _countryCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text;
    final phone = _phoneCtrl.text.trim();
    final country = _countryCtrl.text.trim();
    final bio = _bioCtrl.text.trim();

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      // 1) Registrar en Supabase Auth
      final signUpRes = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      // signUpRes may vary por versión; no asumimos error getter
      // Si signUp lanza excepción se captura en catch. Si no, continuamos.

      // 2) Insertar perfil en la tabla `usuarios`
      // role_id = 2 (Coleccionista) — ajusta si tu tabla usa otro id
      final profile = {
        'role_id': 2,
        'nombre': name,
        'email': email,
        'telefono': phone.isEmpty ? null : phone,
        'pais': country.isEmpty ? null : country,
        'bio': bio.isEmpty ? null : bio,
      };

      final resp = await _supabase.from('usuarios').insert([profile]).execute();

      // Manejo de la respuesta de PostgREST:
      // en versiones recientes resp.error puede ser null o tener información; vamos a comprobar resp.error
      if (resp.error != null) {
        // Si hubo error en la inserción del perfil, indicarlo
        setState(() {
          _errorMsg = 'Registro falló: ${resp.error!.message}';
        });
      } else {
        // Éxito: notificar y volver al login para que el usuario confirme correo si aplica
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro exitoso. Revisa tu correo para confirmar.')),
        );
        // Volver al login
        Navigator.pop(context);
      }
    } catch (e) {
      // Errores graves (por ejemplo, email ya registrado en Auth)
      setState(() {
        _errorMsg = 'Error: ${e.toString()}';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.brown.shade700),
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF0CDBD),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF58F64); // fondo naranja
    const btnColor = Color(0xFF7B0F0F); // boton rojo oscuro

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: bgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            child: Column(
              children: [
                const SizedBox(height: 6),
                // Título + barra de progreso similar al mockup
                const Text('Bienvenido', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                // barra de progreso visual simple
                Container(
                  width: double.infinity,
                  height: 8,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(8)),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 0.18, // progreso inicial corto
                    child: Container(decoration: BoxDecoration(color: btnColor, borderRadius: BorderRadius.circular(8))),
                  ),
                ),
                const SizedBox(height: 24),

                // Formulario
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Nombre
                      _inputField(
                        controller: _nameCtrl,
                        hint: 'Nombre completo',
                        icon: Icons.person_outline,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Ingrese su nombre';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Email
                      _inputField(
                        controller: _emailCtrl,
                        hint: 'Correo electrónico',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Ingrese su correo';
                          if (!v.contains('@')) return 'Correo inválido';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Contraseña
                      _inputField(
                        controller: _passCtrl,
                        hint: 'Contraseña',
                        icon: Icons.vpn_key_outlined,
                        obscure: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Ingrese contraseña';
                          if (v.length < 6) return 'Mínimo 6 caracteres';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Confirmar contraseña
                      _inputField(
                        controller: _confirmPassCtrl,
                        hint: 'Confirmar contraseña',
                        icon: Icons.vpn_key_outlined,
                        obscure: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Confirme contraseña';
                          if (v != _passCtrl.text) return 'Las contraseñas no coinciden';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Teléfono (opcional)
                      _inputField(
                        controller: _phoneCtrl,
                        hint: 'Teléfono (opcional)',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),

                      // País (opcional)
                      _inputField(
                        controller: _countryCtrl,
                        hint: 'País (opcional)',
                        icon: Icons.public,
                      ),
                      const SizedBox(height: 12),

                      // Bio (opcional, multiline)
                      TextFormField(
                        controller: _bioCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Bio corta (opcional)',
                          filled: true,
                          fillColor: const Color(0xFFF0CDBD),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          prefixIcon: Icon(Icons.info_outline, color: Colors.brown.shade700),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Mensaje de error
                      if (_errorMsg != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(8)),
                          child: Text(_errorMsg!, style: const TextStyle(color: Colors.red)),
                        ),

                      // Botón siguiente / registrar
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: btnColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Siguiente'),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
