/// Pure calculator state machine for the Calculator tool (not used for money).
class CalculatorModel {
  String display = '0';
  double? _acc;
  String? _op;
  bool _fresh = true;

  void digit(String d) {
    if (display == 'Error') clear();
    if (_fresh) {
      display = d == '.' ? '0.' : d;
      _fresh = false;
    } else if (d == '.' && display.contains('.')) {
      return;
    } else {
      display = display == '0' && d != '.' ? d : '$display$d';
    }
  }

  void operator(String op) {
    if (display == 'Error') return;
    _apply();
    _op = op;
    _fresh = true;
  }

  void equals() {
    if (display == 'Error') return;
    _apply();
    _op = null;
    _fresh = true;
  }

  void clear() {
    display = '0';
    _acc = null;
    _op = null;
    _fresh = true;
  }

  void _apply() {
    final cur = double.tryParse(display) ?? 0;
    final acc = _acc;
    if (acc == null || _op == null) {
      _acc = cur;
      return;
    }
    double r;
    switch (_op) {
      case '+':
        r = acc + cur;
      case '−':
        r = acc - cur;
      case '×':
        r = acc * cur;
      default:
        if (cur == 0) {
          display = 'Error';
          _acc = null;
          _op = null;
          return;
        }
        r = acc / cur;
    }
    _acc = r;
    display = _fmt(r);
  }

  static String _fmt(double v) {
    if (v == v.truncateToDouble() && v.abs() < 1e15) {
      return v.toInt().toString();
    }
    return v.toString();
  }
}
