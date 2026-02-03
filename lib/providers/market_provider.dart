import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/market_api.dart';
import '../models/coin_price.dart';

final marketApiProvider = Provider((ref) => MarketApi());

final coinListProvider = FutureProvider<List<CoinPrice>>((ref) async {
  final api = ref.read(marketApiProvider);

  return api.getPrices([
    'BTCUSDT',
    'ETHUSDT',
    'SOLUSDT',
    'BNBUSDT',
    'XRPUSDT',
    'ADAUSDT',
  ]);
});
