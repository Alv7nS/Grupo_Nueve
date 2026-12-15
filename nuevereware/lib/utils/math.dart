/// Matemática Discreta — Nuevé ReWare
///
/// Método numérico: regressão linear pelo método dos mínimos quadrados.
/// Objetivo: estimar a tendência das doações ao longo dos meses e prever
/// o número de doações do mês seguinte.
///
/// Também calcula estatísticas descritivas: média, mediana, mínimo,
/// máximo e desvio-padrão.
import 'dart:math';

class AnaliseDoacoes {
  final List<double> meses;
  final List<double> doacoes;

  AnaliseDoacoes(this.meses, this.doacoes) {
    if (meses.length != doacoes.length || meses.length < 2) {
      throw ArgumentError(
        'É preciso ter pelo menos dois meses e o mesmo número de valores.',
      );
    }
  }

  double get mediaDoacoes =>
      doacoes.reduce((a, b) => a + b) / doacoes.length;

  double get medianaDoacoes {
    final ordenadas = [...doacoes]..sort();
    final meio = ordenadas.length ~/ 2;

    if (ordenadas.length.isOdd) {
      return ordenadas[meio];
    }
    return (ordenadas[meio - 1] + ordenadas[meio]) / 2;
  }

  double get minimoDoacoes => doacoes.reduce(min);
  double get maximoDoacoes => doacoes.reduce(max);

  double get desvioPadrao {
    final media = mediaDoacoes;
    final somaQuadrados = doacoes.fold<double>(
      0,
      (soma, valor) => soma + pow(valor - media, 2),
    );
    return sqrt(somaQuadrados / doacoes.length);
  }

  /// Declive (m) da reta y = mx + b, calculado por mínimos quadrados.
  double get declive {
    final mediaX = meses.reduce((a, b) => a + b) / meses.length;
    final mediaY = mediaDoacoes;

    var numerador = 0.0;
    var denominador = 0.0;

    for (var i = 0; i < meses.length; i++) {
      numerador += (meses[i] - mediaX) * (doacoes[i] - mediaY);
      denominador += pow(meses[i] - mediaX, 2);
    }

    if (denominador == 0) {
      throw StateError('Não é possível calcular a regressão.');
    }
    return numerador / denominador;
  }

  /// Ordenada na origem (b) da reta y = mx + b.
  double get ordenadaOrigem {
    final mediaX = meses.reduce((a, b) => a + b) / meses.length;
    return mediaDoacoes - declive * mediaX;
  }

  /// Prevê as doações para um mês futuro.
  double preverDoacoes(double mes) {
    final previsao = declive * mes + ordenadaOrigem;
    return previsao < 0 ? 0 : previsao;
  }
}

void main() {
  // Exemplo: número de doações registadas em seis meses.
  // Na app, estes valores podem vir da base de dados/API.
  final analise = AnaliseDoacoes(
    [1, 2, 3, 4, 5, 6],
    [12, 18, 15, 24, 30, 27],
  );

  print('Média de doações: ${analise.mediaDoacoes.toStringAsFixed(2)}');
  print('Mediana: ${analise.medianaDoacoes.toStringAsFixed(2)}');
  print('Mínimo: ${analise.minimoDoacoes.toStringAsFixed(0)}');
  print('Máximo: ${analise.maximoDoacoes.toStringAsFixed(0)}');
  print('Desvio-padrão: ${analise.desvioPadrao.toStringAsFixed(2)}');
  print(
    'Reta de regressão: y = ${analise.declive.toStringAsFixed(2)}x '
    '+ ${analise.ordenadaOrigem.toStringAsFixed(2)}',
  );
  print(
    'Previsão para o mês 7: '
    '${analise.preverDoacoes(7).toStringAsFixed(2)} doações',
  );
  } 