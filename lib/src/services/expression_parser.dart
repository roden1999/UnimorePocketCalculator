class ExpressionParser {
  late String _source;
  int _index = 0;

  double evaluate(String expression) {
    _source = expression.replaceAll('×', '*').replaceAll('÷', '/');
    _index = 0;
    final result = _parseExpression();
    _skipWhitespace();
    if (_index != _source.length || !result.isFinite) {
      throw const FormatException('Invalid calculation.');
    }
    return result;
  }

  double _parseExpression() {
    var value = _parseTerm();
    while (true) {
      _skipWhitespace();
      if (_consume('+')) {
        value += _parseTerm();
      } else if (_consume('-')) {
        value -= _parseTerm();
      } else {
        return value;
      }
    }
  }

  double _parseTerm() {
    var value = _parseFactor();
    while (true) {
      _skipWhitespace();
      if (_consume('*')) {
        value *= _parseFactor();
      } else if (_consume('/')) {
        final divisor = _parseFactor();
        if (divisor == 0) {
          throw const FormatException('Cannot divide by zero.');
        }
        value /= divisor;
      } else {
        return value;
      }
    }
  }

  double _parseFactor() {
    _skipWhitespace();
    if (_consume('-')) {
      return -_parseFactor();
    }
    final start = _index;
    var dotSeen = false;
    while (_index < _source.length) {
      final code = _source.codeUnitAt(_index);
      if (code >= 48 && code <= 57) {
        _index++;
      } else if (_source[_index] == '.' && !dotSeen) {
        dotSeen = true;
        _index++;
      } else {
        break;
      }
    }
    if (start == _index) {
      throw const FormatException('Enter a valid expression.');
    }
    return double.parse(_source.substring(start, _index));
  }

  bool _consume(String token) {
    if (_index < _source.length && _source[_index] == token) {
      _index++;
      return true;
    }
    return false;
  }

  void _skipWhitespace() {
    while (_index < _source.length && _source[_index].trim().isEmpty) {
      _index++;
    }
  }
}
