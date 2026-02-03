import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../api/market_api.dart';
import '../models/candle.dart';

class CoinDetailScreen extends StatefulWidget {
  final String symbol;
  final double price;
  final double? change24h; // 24ч изменение

  const CoinDetailScreen({
    super.key,
    required this.symbol,
    required this.price,
    this.change24h,
  });

  @override
  State<CoinDetailScreen> createState() => _CoinDetailScreenState();
}

class _CoinDetailScreenState extends State<CoinDetailScreen> {
  final api = MarketApi();

  String timeframe = '1h';
  late Future<List<Candle>> candlesFuture;

  double? tfChangePercent;

  @override
  void initState() {
    super.initState();
    tfChangePercent = widget.change24h; // начальное значение
    loadCandles();
  }

  void loadCandles() {
    candlesFuture = api.getCandles(widget.symbol, timeframe);
  }

  void changeTimeframe(String tf) {
    setState(() {
      timeframe = tf;
      tfChangePercent = null;
      loadCandles();
    });
  }

  void calculateTfChange(List<Candle> candles) {
    if (candles.isEmpty) return;

    final first = candles.first.open;
    final last = candles.last.close;
    final percent = ((last - first) / first) * 100;

    setState(() {
      tfChangePercent = percent;
    });
  }

  Widget tfButton(String tf, String label) {
    final selected = timeframe == tf;

    return Expanded(
      child: GestureDetector(
        onTap: () => changeTimeframe(tf),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? Colors.blue : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.symbol.replaceAll('USDT', ''))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              '\$${widget.price.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),

            /// Динамический процент по таймфрейму
            if (tfChangePercent != null)
              Text(
                '${tfChangePercent!.toStringAsFixed(2)}%',
                style: TextStyle(
                  color: tfChangePercent! >= 0 ? Colors.green : Colors.red,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

            const SizedBox(height: 16),

            Row(
              children: [
                tfButton('1h', '1H'),
                tfButton('4h', '4H'),
                tfButton('1d', '1D'),
              ],
            ),

            const SizedBox(height: 16),

            Expanded(
              child: FutureBuilder<List<Candle>>(
                future: candlesFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final candles = snapshot.data!;

                  // ⚠️ Отложенный вызов setState
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) calculateTfChange(candles);
                  });

                  final spots = List.generate(
                    candles.length,
                        (i) {
                      final c = candles[i];
                      return CandlestickSpot(
                        x: i.toDouble(),
                        open: c.open,
                        high: c.high,
                        low: c.low,
                        close: c.close,
                      );
                    },
                  );

                  return CandlestickChart(
                    CandlestickChartData(
                      candlestickSpots: spots,
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      candlestickTouchData: CandlestickTouchData(
                        enabled: true,
                        handleBuiltInTouches: true,
                        touchTooltipData: CandlestickTouchTooltipData(
                          getTooltipItems: (painter, spot, index) {
                            final c = candles[spot.x.toInt()];
                            return CandlestickTooltipItem(
                              'Open: ${c.open}\nHigh: ${c.high}\nLow: ${c.low}\nClose: ${c.close}',
                            );
                          },
                          getTooltipColor: (spot) =>
                          spot.close >= spot.open ? Colors.green : Colors.red,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
