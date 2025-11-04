import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController correoController = TextEditingController();
  final TextEditingController telefonoController = TextEditingController();
  final TextEditingController contrasenaController = TextEditingController();
  final TextEditingController confirmarContrasenaController = TextEditingController();

  bool _obscurePassword = true;
  bool _aceptaTerminos = false;

  final RegExp passwordRegExp =
      RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\W).{6,}$');

  Future<void> _registrarUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_aceptaTerminos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes aceptar los términos y condiciones')),
      );
      return;
    }

    if (contrasenaController.text != confirmarContrasenaController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden')),
      );
      return;
    }

    try {
      // Crear usuario en Supabase Auth
      final authResponse = await supabase.auth.signUp(
        email: correoController.text.trim(),
        password: contrasenaController.text.trim(),
        data: {
          'nombre': nombreController.text.trim(),
          'telefono': telefonoController.text.trim(),
        },
        emailRedirectTo: 'numiscol://login-callback',
      );

      final user = authResponse.user;
      

      if (user == null) {
        throw Exception("No se pudo crear el usuario.");
      }

      // Insertar datos del usuario en la tabla 'usuarios'
      try {
        await supabase.from('usuarios').insert({
          'id': user.id,
          'nombre': nombreController.text.trim(),
          'email': correoController.text.trim(),
          'telefono': telefonoController.text.trim(),
        });
        print("✅ Usuario insertado correctamente en la tabla usuarios.");
      } catch (e) {
        print("⚠️ Error al insertar en usuarios: $e");
      }

      // Crear colección por defecto para ese usuario
      try {
        await supabase.from('colecciones').insert({
          'usuario_id': user.id,
          'nombre': 'Mi Colección',
          'descripcion': 'Colección creada automáticamente al registrarte',
        });
        print("✅ Colección creada correctamente para el usuario ${user.id}");
      } catch (e) {
        print("⚠️ Error al crear colección: $e");
      }

      // Mostrar diálogo de confirmación
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("¡Registro exitoso!"),
            content: const Text(
              "Se ha enviado un enlace de verificación a tu correo electrónico.\n\n"
              "Por favor revisa tu bandeja de entrada y verifica tu cuenta antes de iniciar sesión.",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, '/login');
                },
                child: const Text("Entendido"),
              ),
            ],
          ),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al registrar: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF914D),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF914D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 80),
              const Text(
                "Bienvenido",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: nombreController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person),
                  labelText: "Nombre completo",
                  filled: true,
                  fillColor: Colors.orange[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Ingrese su nombre" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: correoController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email),
                  labelText: "Correo electrónico",
                  filled: true,
                  fillColor: Colors.orange[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    value == null || !value.contains('@') ? "Ingrese un correo válido" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: telefonoController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.phone),
                  labelText: "Número de celular",
                  filled: true,
                  fillColor: Colors.orange[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value == null || value.isEmpty ? "Ingrese su número de celular" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: contrasenaController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock),
                  labelText: "Contraseña",
                  filled: true,
                  fillColor: Colors.orange[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Ingrese una contraseña";
                  } else if (!passwordRegExp.hasMatch(value)) {
                    return "Debe tener mayúscula, minúscula, símbolo y 6 caracteres";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: confirmarContrasenaController,
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  labelText: "Confirmar contraseña",
                  filled: true,
                  fillColor: Colors.orange[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Confirme su contraseña" : null,
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Checkbox(
                    value: _aceptaTerminos,
                    activeColor: Colors.red[900],
                    onChanged: (value) {
                      setState(() {
                        _aceptaTerminos = value ?? false;
                      });
                    },
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/terminos');
                      },
                      child: const Text.rich(
                        TextSpan(
                          text: 'Acepto los ',
                          style: TextStyle(fontSize: 14),
                          children: [
                            TextSpan(
                              text: 'Términos y Condiciones',
                              style: TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[900],
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 80, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _registrarUsuario,
                child: const Text(
                  "Siguiente",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
