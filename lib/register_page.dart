import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Instancia global de supabase
final supabase = Supabase.instance.client;

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
  
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();


  // Controladores para los campos
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController correoController = TextEditingController();
  final TextEditingController contrasenaController = TextEditingController();
  final TextEditingController confirmarContrasenaController = TextEditingController();

  bool _obscurePassword = true;

  Future<void> _registrarUsuario() async {
  if (_formKey.currentState!.validate()) {
    if (contrasenaController.text != confirmarContrasenaController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden')),
      );
      return;
      
    }

    try {
      // 1️⃣ Crear usuario en Supabase Auth
      final authResponse = await supabase.auth.signUp(
        email: correoController.text.trim(),
        password: contrasenaController.text.trim(),
      );

      final user = authResponse.user;
      if (user == null) {
        throw Exception("No se pudo crear el usuario en Auth");
      }

      // 2️⃣ Insertar datos en la tabla usuarios
      final response = await supabase.from('usuarios').insert({
        'auth_id': user.id, // Guardamos el UUID de Auth
        'nombre': nombreController.text.trim(),
        'email': correoController.text.trim(),
        'password_hash': contrasenaController.text.trim(),
        'role_id': 1, // rol por defecto
      });

      if (response != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro exitoso')),
        );

        // Navegar al login después del registro
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al registrar: $error')),
      );
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF914D), // Color de fondo estilo mockup
            appBar: AppBar(
        backgroundColor: const Color(0xFFFF914D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/login');
            // 👆 Aquí cambias '/login' por la ruta de tu pantalla inicial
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

              // Campo Nombre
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

              // Campo Correo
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

              // Campo Contraseña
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
                validator: (value) =>
                    value != null && value.length < 6 ? "La contraseña debe tener al menos 6 caracteres" : null,
              ),
              const SizedBox(height: 15),

              

              // Confirmar Contraseña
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
              const SizedBox(height: 25),

              // Botón de registro
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[900],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 15),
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
