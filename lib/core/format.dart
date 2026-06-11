// Senda — Formato de moneda es-CR (₡ con separador de miles ".").
String money(num value) {
  final s = value.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '₡${b.toString()}';
}

/// Saludo según la hora del dispositivo.
String greeting(int hour) {
  if (hour < 12) return '¡Buenos días!';
  if (hour < 18) return '¡Buenas tardes!';
  return '¡Buenas noches!';
}
