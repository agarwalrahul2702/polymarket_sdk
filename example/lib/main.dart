import 'package:flutter/material.dart';
import 'package:polymarket_sdk/polymarket_sdk.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Polymarket SDK Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const PolymarketDemo(),
    );
  }
}

class PolymarketDemo extends StatefulWidget {
  const PolymarketDemo({super.key});

  @override
  State<PolymarketDemo> createState() => _PolymarketDemoState();
}

class _PolymarketDemoState extends State<PolymarketDemo> {
  late final PolymarketSDK _sdk;
  List<Market> _markets = [];
  bool _isLoading = false;
  String _status = 'Not initialized';

  @override
  void initState() {
    super.initState();
    _initializeSDK();
  }

  void _initializeSDK() {
    _sdk = PolymarketSDK(
      config: PolymarketConfig.development(),
      signingInterface: DemoSigningInterface(),
    );
    setState(() {
      _status = 'SDK Initialized';
    });
  }

  Future<void> _loadMarkets() async {
    setState(() {
      _isLoading = true;
      _status = 'Loading markets...';
    });

    try {
      final markets = await _sdk.markets.getActiveMarkets(limit: 10);
      setState(() {
        _markets = markets;
        _status = 'Loaded ${markets.length} markets';
      });
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _authenticateUser() async {
    setState(() {
      _isLoading = true;
      _status = 'Authenticating...';
    });

    try {
      await _sdk.auth.authenticate();
      setState(() {
        _status = 'Authenticated successfully';
      });
    } catch (e) {
      setState(() {
        _status = 'Authentication failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Polymarket SDK Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[200],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status: $_status'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: _isLoading ? null : _authenticateUser,
                      child: const Text('Authenticate'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _loadMarkets,
                      child: const Text('Load Markets'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_isLoading)
            const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              itemCount: _markets.length,
              itemBuilder: (context, index) {
                final market = _markets[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(
                      market.question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      'Volume: \$${(market.volume ?? 0).toStringAsFixed(0)} | '
                      '${market.isOpen ? "Open" : "Closed"}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${market.outcomes.length} outcomes',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    onTap: () {
                      _showMarketDetails(market);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showMarketDetails(Market market) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(market.question),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (market.description != null) ...[
                Text(market.description!),
                const SizedBox(height: 16),
              ],
              Text('Condition ID: ${market.conditionId}'),
              const SizedBox(height: 8),
              Text('Slug: ${market.slug}'),
              const SizedBox(height: 8),
              Text('Outcomes: ${market.outcomes.join(", ")}'),
              const SizedBox(height: 8),
              Text('Volume: \$${(market.volume ?? 0).toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              Text('Status: ${market.isOpen ? "Open for trading" : "Closed"}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          if (market.isOpen)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showTradeDialog(market);
              },
              child: const Text('Trade'),
            ),
        ],
      ),
    );
  }

  void _showTradeDialog(Market market) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Trade'),
        content: Text('Trading functionality would be implemented here for:\n${market.question}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _sdk.dispose();
    super.dispose();
  }
}

/// Demo implementation of signing interface
/// In production, this would integrate with your wallet solution
class DemoSigningInterface extends SigningInterface {
  @override
  Future<String> getAddress() async {
    // Return demo address
    return '0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb8';
  }

  @override
  Future<String> signMessage(String message) async {
    // Simulate signing delay
    await Future.delayed(const Duration(seconds: 1));
    // Return demo signature
    return '0xdemo_signature_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Future<String> signTypedData(TypedDataRequest request) async {
    // Show approval dialog (in production)
    print('Signing request: ${request.readableDescription}');

    // Simulate signing delay
    await Future.delayed(const Duration(seconds: 1));

    // Return demo signature
    return '0xdemo_typed_signature_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Future<bool> requestApproval(ApprovalRequest request) async {
    // In production, show approval UI
    print('Approval requested: ${request.title}');
    return true;
  }
}