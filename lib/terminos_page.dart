import 'package:flutter/material.dart';

class TerminosPage extends StatelessWidget {
  const TerminosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE0B2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF914D),
        title: const Text(
          'Términos y Condiciones',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Bienvenido a NumisCol',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 15),
              Text(
                '''
TÉRMINOS Y CONDICIONES DE USO – NUMISCOL

Última actualización: 29 de octubre de 2025

1. Aceptación de los términos

Al registrarte, acceder o utilizar la aplicación NumisCol, declaras que has leído, comprendido y aceptas cumplir con estos Términos y Condiciones.
Si no estás de acuerdo con alguno de los apartados, no debes usar la aplicación.

2. Objeto de la aplicación

NumisCol es una plataforma digital dedicada a la comunidad numismática colombiana, permitiendo a los usuarios:

Crear y gestionar colecciones personales de monedas.

Publicar piezas para venta o intercambio.

Interactuar con otros usuarios del entorno numismático.

Acceder a información educativa y de valor histórico.

3. Registro de usuario

Para acceder a ciertas funciones, el usuario deberá registrarse proporcionando información veraz, completa y actualizada, incluyendo su nombre, correo electrónico y número de teléfono.
El usuario es responsable de mantener la confidencialidad de su contraseña y de toda actividad realizada con su cuenta.

4. Publicación y compraventa de piezas

Los usuarios podrán publicar piezas para venta o intercambio en la sección Mercado.
NumisCol no se hace responsable por:

La autenticidad, estado o valor real de las monedas publicadas.

Transacciones realizadas entre usuarios fuera de la plataforma.

En caso de habilitar pagos dentro de la app, NumisCol actuará como intermediario tecnológico, aplicando una comisión por servicio.
Todas las transacciones estarán sujetas a la Ley 1480 de 2011 (Estatuto del Consumidor) y la Ley 527 de 1999 (Comercio Electrónico).

5. Protección de datos personales

NumisCol cumple con la Ley 1581 de 2012 y el Decreto 1377 de 2013, referentes a la protección de datos personales en Colombia.
Los datos recolectados serán tratados únicamente para:

Crear y administrar tu cuenta.

Mejorar la experiencia de usuario.

Facilitar transacciones dentro de la aplicación.


6. Propiedad intelectual

Todos los derechos sobre el contenido, el diseño, los logotipos y el software de NumisCol pertenecen a sus desarrolladores.
El uso no autorizado de estos elementos puede constituir una infracción conforme a la Ley 23 de 1982 (Derecho de Autor) y la Decisión Andina 351 de 1993.

7. Conducta del usuario

Está prohibido:

Publicar contenido falso, ilegal, ofensivo o que infrinja derechos de terceros.

Usar NumisCol con fines fraudulentos, comerciales no autorizados o que vulneren la ley colombiana.

Manipular precios o realizar estafas dentro del sistema.

NumisCol se reserva el derecho de suspender o eliminar cuentas que incumplan estas normas.

8. Responsabilidad limitada

NumisCol no garantiza la disponibilidad continua del servicio ni la ausencia de errores técnicos.
La aplicación se ofrece “tal como está”, sin garantías explícitas ni implícitas.
NumisCol no será responsable por daños directos o indirectos derivados del uso o imposibilidad de uso de la aplicación.

9. Modificaciones

NumisCol podrá actualizar estos Términos y Condiciones en cualquier momento.
Los cambios se notificarán a los usuarios a través de la aplicación o por correo electrónico.

10. Legislación aplicable

Estos Términos se rigen por la legislación de la República de Colombia, especialmente en concordancia con:

Ley 1480 de 2011 (Estatuto del Consumidor)

Ley 1581 de 2012 (Protección de Datos Personales)

Ley 527 de 1999 (Comercio Electrónico)

Ley 23 de 1982 (Derechos de Autor)

Cualquier controversia será resuelta ante los tribunales competentes de la ciudad de Bogotá D.C.
''',
                style: TextStyle(fontSize: 16, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
