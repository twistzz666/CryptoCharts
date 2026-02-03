class Candle {
  final double open;
  final double high;
  final double low;
  final double close;

  Candle({
    required this.open,
    required this.high,
    required this.low,
    required this.close,
  });

  factory Candle.fromBinance(List<dynamic> kline) {
    return Candle(
      open: double.parse(kline[1]),
      high: double.parse(kline[2]),
      low: double.parse(kline[3]),
      close: double.parse(kline[4]),
    );
  }
}
