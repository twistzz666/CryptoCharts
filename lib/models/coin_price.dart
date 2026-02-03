class CoinPrice {
  final String symbol;
  final double price;
  final double change24h;

  CoinPrice({
    required this.symbol,
    required this.price,
    required this.change24h,
  });

  factory CoinPrice.fromJson(Map<String, dynamic> json) {
    return CoinPrice(
      symbol: json['symbol'],
      price: double.parse(json['lastPrice']),
      change24h: double.parse(json['priceChangePercent']),
    );
  }
}
