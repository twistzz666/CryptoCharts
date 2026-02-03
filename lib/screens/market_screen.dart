import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/market_provider.dart';
import 'coin_detail_screen.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pricesAsync = ref.watch(coinListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Crypto Prices')),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(coinListProvider),
        child: pricesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (coins) => ListView.builder(
            itemCount: coins.length,
            itemBuilder: (context, index) {
              final coin = coins[index];
              final isUp = coin.change24h >= 0;

              return ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CoinDetailScreen(
                        symbol: coin.symbol,
                        price: coin.price,
                        change24h: coin.change24h, // теперь корректно
                      ),
                    ),
                  );
                },
                leading: CircleAvatar(
                  child: Text(coin.symbol.substring(0, 3)),
                ),
                title: Text(coin.symbol.replaceAll('USDT', '')),
                subtitle: Text('\$${coin.price.toStringAsFixed(2)}'),
                trailing: Text(
                  '${coin.change24h.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: isUp ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
