import 'package:flutter/material.dart';

/// Observador compartido para que pantallas con [RouteAware] (ej.
/// [MyReserveScreen]) sepan cuándo vuelven a quedar visibles tras un pop
/// encima de ellas y puedan refrescar sus datos.
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
