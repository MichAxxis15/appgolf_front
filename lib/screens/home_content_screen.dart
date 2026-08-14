import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/user_session.dart';
import '../services/auth_service.dart';
import '../widgets/news_card.dart';

/// Home del socio: header con identidad, saldo + Plack, resumen de stats y
/// carrusel de noticias. Layout alineado al Figma "Home v2".
/// Cada dato que todavía no tiene fuente real queda marcado con
/// `// TODO(backend)` en su punto exacto.
class HomeContentScreen extends StatelessWidget {
  const HomeContentScreen({super.key});

  // TODO(backend): noticias 100% estático/dummy — no existe modelo/endpoint
  // de noticias en el proyecto. Reemplazar por la
  // fuente real cuando exista.
  static const List<_NoticiaDummy> _noticias = [
    _NoticiaDummy(
      imagen: 'assets/anuncios/a.jpg',
      titulo: 'Torneo de otoño',
      descripcion:
          'Inscríbete al torneo de otoño del club y compite por el trofeo '
          'anual. Cupo limitado para socios activos.',
    ),
    _NoticiaDummy(
      imagen: 'assets/anuncios/b.jpg',
      titulo: 'Nuevo horario de Spa',
      descripcion:
          'A partir de este mes el Spa amplía su horario de atención entre '
          'semana. Consulta la disponibilidad en recepción.',
    ),
    _NoticiaDummy(
      imagen: 'assets/anuncios/c.jpg',
      titulo: 'Mantenimiento del campo',
      descripcion:
          'El hoyo 7 estará cerrado por mantenimiento programado. La '
          'reapertura se anunciará próximamente.',
    ),
  ];

  Future<void> _abrirPlack() async {
    // Comportamiento existente, sin cambios: deep link a la app
    // Match Play, con fallback a Play Store.
    final Uri appUri = Uri.parse(
      'intent://details?id=com.cuarto101.matchplay#Intent;scheme=market;package=com.android.vending;end',
    );

    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri);
    } else {
      final Uri playStoreUri = Uri.parse(
        'https://play.google.com/store/apps/details?id=com.cuarto101.matchplay',
      );
      if (await canLaunchUrl(playStoreUri)) {
        await launchUrl(playStoreUri);
      } else {
        debugPrint('No se pudo abrir la app ni la Play Store');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Igual que MyReserveScreen: el flujo de login real todavía no llama a
    // AuthService.login(), así que currentSession
    // es null en la práctica hoy — mismo fallback dummy que el resto de la
    // app usa mientras el módulo de auth se conecta.
    final UserSession session = AuthService.instance.currentSession ?? UserSession.dummy();

    // Sin Scaffold a propósito (no usa AppBar/FAB; el snackbar de "Saber
    // más" funciona con el ScaffoldMessenger raíz de MaterialApp). El hueco
    // bajo Noticias en sí no es el problema — todas las pantallas dentro
    // del IndexedStack de home_screen.dart ocupan el mismo alto que el
    // contenedor padre sin importar su contenido, así que siempre va a
    // quedar espacio sobrante aquí. Lo que sí hay que controlar es DE QUÉ
    // COLOR se pinta ese espacio: sin nada que lo llene explícitamente, se
    // ve el `scaffoldBackgroundColor` del Scaffold exterior de
    // home_screen.dart — que al no haber `theme:` en MaterialApp, es el
    // lila/rosado por defecto del ColorScheme de Material 3. width/height:
    // double.infinity fuerza este Container a ocupar todo el alto
    // disponible (igual que hacía el Scaffold que quité antes) pero
    // pintado con el gris correcto, sin reintroducir un Scaffold.
    // Pasada de escala (ajuste visual, no de layout): el card debe ocupar
    // ≈85% del ancho de pantalla, dejando un asomo de la siguiente card en
    // el carrusel — se calcula del MediaQuery en vez de un ancho fijo para
    // que escale igual en cualquier tamaño de pantalla.
    final double screenWidth = MediaQuery.of(context).size.width;
    // Resta el padding izquierdo del carrusel (16) para que el card no se
    // desborde de su slot en el viewport.
    final double cardWidth = screenWidth * 0.85 - 16;
    // Imagen 4:3 (ver news_card.dart) + estimado del bloque de texto+botón
    // ya agrandado (padding 18*2 + título + párrafo 3 líneas + botón). Es
    // un valor de partida, no medido del Figma — ver nota del prompt.
    final double cardHeight = (cardWidth * 3 / 4) + 170;

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.reserveBackground,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(session: session),
            // Figma (nodo 4:2): el header y la tarjeta de saldo son bloques
            // secuenciales en una columna, sin overlap — separados por un
            // gap chico. Nada de Stack/Positioned con offsets negativos.
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _SaldoYPlackCard(onPlackTap: _abrirPlack),
            ),
            const SizedBox(height: 24),
            const _FilaStats(),
            const SizedBox(height: 40),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Noticias',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.black),
              ),
            ),
            const SizedBox(height: 20),
            CarouselSlider(
              options: CarouselOptions(
                height: cardHeight,
                viewportFraction: 0.85,
                enableInfiniteScroll: false,
                padEnds: false,
              ),
              items: _noticias.map((noticia) {
                return Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: NewsCard(
                    width: cardWidth,
                    imageAsset: noticia.imagen,
                    titulo: noticia.titulo,
                    descripcion: noticia.descripcion,
                    onSaberMas: () {
                      // TODO(backend): sin pantalla de detalle de noticia
                      // todavía — no hay modelo/endpoint de noticias.
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Contenido disponible próximamente.')),
                      );
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _NoticiaDummy {
  const _NoticiaDummy({required this.imagen, required this.titulo, required this.descripcion});

  final String imagen;
  final String titulo;
  final String descripcion;
}

class _Header extends StatelessWidget {
  const _Header({required this.session});

  final UserSession session;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // El bottom padding ya no necesita dejar hueco para una card
      // superpuesta (ver Column en build()) — mismo criterio de padding
      // que el resto de headers de la app (ej. reportes_screen.dart).
      padding: const EdgeInsets.fromLTRB(16, 56, 16, 24),
      decoration: const BoxDecoration(
        color: AppColors.reservePrimary900,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Row(
        children: [
          // TODO(backend): UserSession no trae foto de perfil todavía —
          // placeholder de ícono hasta que exista el campo real.
          const CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.white,
            child: Icon(Icons.person, size: 30, color: AppColors.reservePrimary900),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Hola, ${session.nombre}!',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.white),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Socio ${session.socioId}',
                  style: TextStyle(fontSize: 13, color: AppColors.white.withValues(alpha: 0.75)),
                ),
              ],
            ),
          ),
          IconButton(
            // TODO(backend): destino del carrito (¿Proshop?) sin confirmar.
            onPressed: () {},
            icon: const Icon(Icons.shopping_cart_outlined, color: AppColors.white),
          ),
          IconButton(
            // TODO(backend): destino de la campana (¿notificaciones?) sin
            // confirmar.
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: AppColors.white),
          ),
        ],
      ),
    );
  }
}

class _SaldoYPlackCard extends StatelessWidget {
  const _SaldoYPlackCard({required this.onPlackTap});

  final VoidCallback onPlackTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: AppColors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saldo',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.black),
                ),
                const SizedBox(height: 2),
                // TODO(backend): origen real del saldo — hoy hardcodeado,
                // igual que antes del rediseño.
                const Text(
                  r'$10,000.00',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.black),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onPlackTap,
            child: Container(
              // Figma (nodo 189:248): rectángulo semi-redondeado y padding
              // muy ajustado — no la píldora completa que había antes.
              padding: const EdgeInsets.all(3),
              // Mismo token que AppColors.reservePrimary900 usado en
              // _Header — ambos verdes deben ser idénticos a propósito.
              decoration: BoxDecoration(color: AppColors.reservePrimary900, borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Plack',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.white),
                  ),
                  const SizedBox(width: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/logo_plack.png',
                      width: 40,
                      height: 40,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaStats extends StatelessWidget {
  const _FilaStats();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: const [
          // TODO(backend): Reservas es el más cercano a un dato real —
          // vendría de ReservacionService.obtenerReservas(socioId).length
          // (filtrando estado). No se conecta en esta pasada.
          _StatBadge(label: 'Reservas', valor: '3'),
          // TODO(backend): no existe dominio de "pases" en el front todavía.
          _StatBadge(label: 'Pases', valor: '12'),
          // TODO(backend): no existe dominio de "actividades" en el front
          // todavía.
          _StatBadge(label: 'Actividades', valor: '7'),
          _GhinBadge(),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.label, required this.valor});

  final String label;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Figma (nodo 31:54 y hermanos): texto negro 15px extra-light, no
        // el gris 11px que había antes.
        Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w300, color: AppColors.black)),
        const SizedBox(height: 6),
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          // Figma (nodo 32:60 y hermanos): negro semitransparente, no gris
          // — mismo fondo que usa el badge de GHIN (_GhinBadge).
          decoration: BoxDecoration(
            color: AppColors.black.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            valor,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: AppColors.white),
          ),
        ),
      ],
    );
  }
}

class _GhinBadge extends StatelessWidget {
  const _GhinBadge();

  @override
  Widget build(BuildContext context) {
    // TODO(backend): GHIN sigue 100% placeholder visual, igual que antes
    // del rediseño (assets/usga.png + hándicap/número hardcodeados — sin
    // cambios funcionales, según decisión cerrada). El Figma muestra un
    // badge de DOS líneas (hándicap arriba, número de jugador abajo); no
    // existe fuente real de hándicap todavía, así que la primera línea
    // queda con un valor de ejemplo hasta que haya un dato real que mostrar.
    return Column(
      children: [
        Image.asset('assets/usga.png', height: 30),
        const SizedBox(height: 6),
        Container(
          // Ancho ajustado al contenido (no cuadrado fijo como los otros
          // 3): el Figma (nodo 35:68) lo hace más ancho que alto para las
          // 2 líneas. Sin `width` explícito porque este widget vive en un
          // Row sin Expanded — double.infinity aquí rompería el layout.
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          alignment: Alignment.center,
          // Mismo fondo negro semitransparente que _StatBadge (nodo 35:68
          // usa el mismo rgba(0,0,0,0.5) que los otros 3, no un verde
          // distinto).
          decoration: BoxDecoration(
            color: AppColors.black.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '16.9',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.white),
              ),
              Text(
                '1192207',
                style: TextStyle(fontSize: 12, color: AppColors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
