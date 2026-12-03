const List<String> _satuan = <String>[
  '',
  'Satu',
  'Dua',
  'Tiga',
  'Empat',
  'Lima',
  'Enam',
  'Tujuh',
  'Delapan',
  'Sembilan',
];

const int _maxTerbilang = 999999999999999;

String _belowThousand(int n) {
  if (n == 0) {
    return '';
  }
  if (n < 10) {
    return _satuan[n];
  }
  if (n == 10) {
    return 'Sepuluh';
  }
  if (n == 11) {
    return 'Sebelas';
  }
  if (n < 20) {
    return '${_satuan[n % 10]} Belas';
  }
  if (n < 100) {
    final tens = '${_satuan[n ~/ 10]} Puluh';
    final rem = n % 10;
    return rem == 0 ? tens : '$tens ${_satuan[rem]}';
  }
  if (n < 200) {
    final rem = n % 100;
    return rem == 0 ? 'Seratus' : 'Seratus ${_belowThousand(rem)}';
  }
  final hundreds = '${_satuan[n ~/ 100]} Ratus';
  final rem = n % 100;
  return rem == 0 ? hundreds : '$hundreds ${_belowThousand(rem)}';
}

/// Converts an integer [n] into Indonesian words with Title Case.
/// Returns `'Nilai terlalu besar'` if `n > 999999999999999`.
String terbilang(int n) {
  if (n < 0) {
    return 'Minus ${terbilang(-n)}';
  }
  if (n == 0) {
    return 'Nol';
  }
  if (n > _maxTerbilang) {
    return 'Nilai terlalu besar';
  }

  final parts = <String>[];
  var remaining = n;

  final trilyun = remaining ~/ 1000000000000;
  remaining %= 1000000000000;
  if (trilyun > 0) {
    parts.add('${_belowThousand(trilyun)} Trilyun');
  }

  final milyar = remaining ~/ 1000000000;
  remaining %= 1000000000;
  if (milyar > 0) {
    parts.add('${_belowThousand(milyar)} Milyar');
  }

  final juta = remaining ~/ 1000000;
  remaining %= 1000000;
  if (juta > 0) {
    parts.add('${_belowThousand(juta)} Juta');
  }

  final ribu = remaining ~/ 1000;
  remaining %= 1000;
  if (ribu > 0) {
    if (ribu == 1) {
      parts.add('Seribu');
    } else {
      parts.add('${_belowThousand(ribu)} Ribu');
    }
  }

  if (remaining > 0) {
    parts.add(_belowThousand(remaining));
  }

  return parts.join(' ').trim();
}

/// Converts [n] into Indonesian rupiah words ending with `' RUPIAH'`.
String terbilangRupiah(int n) {
  final words = terbilang(n);
  if (words == 'Nilai terlalu besar') {
    return words;
  }
  return '$words RUPIAH';
}
