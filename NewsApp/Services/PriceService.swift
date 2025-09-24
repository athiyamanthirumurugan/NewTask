import Foundation

// MARK: - Price Service
class PriceService {
    static let shared = PriceService()
    
    private init() {}
    
    private let session = URLSession.shared
    private let timeoutInterval: TimeInterval = 10.0
    
    // MARK: - Fetch Aggregated Price
    func fetchAggregatedBTCPrice() async -> AggregatedPrice? {
        async let coinGeckoPrice = fetchCoinGeckoPrice()
        async let coinCapPrice = fetchCoinCapPrice()
        async let binancePrice = fetchBinancePrice()
        
        let results = await [coinGeckoPrice, coinCapPrice, binancePrice]
        let validQuotes = results.compactMap { $0 }
        
        guard !validQuotes.isEmpty else {
            print("No valid price quotes received")
            return nil
        }
        
        return AggregatedPrice.aggregate(quotes: validQuotes)
    }
    
    // MARK: - CoinGecko API
    private func fetchCoinGeckoPrice() async -> PriceQuote? {
        let urlString = "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies=usd&include_24hr_change=true"
        
        guard let url = URL(string: urlString) else {
            print("Invalid CoinGecko URL")
            return nil
        }
        
        do {
            let (data, _) = try await session.data(from: url)
            let response = try JSONDecoder().decode(CoinGeckoResponse.self, from: data)
            
            return PriceQuote(
                symbol: "BTC",
                price: response.bitcoin.usd,
                change24h: 0.0,
                changePercent24h: response.bitcoin.usd_24h_change ?? 0.0,
                source: .coinGecko
            )
        } catch {
            print("CoinGecko API error: \(error)")
            return nil
        }
    }
    
    // MARK: - CoinCap API
    private func fetchCoinCapPrice() async -> PriceQuote? {
        let urlString = "https://api.coincap.io/v2/assets/bitcoin"
        
        guard let url = URL(string: urlString) else {
            print("Invalid CoinCap URL")
            return nil
        }
        
        do {
            let (data, _) = try await session.data(from: url)
            let response = try JSONDecoder().decode(CoinCapResponse.self, from: data)
            
            guard let price = Double(response.data.priceUsd) else {
                print("Invalid CoinCap price format")
                return nil
            }
            
            let changePercent = Double(response.data.changePercent24Hr ?? "0") ?? 0.0
            
            return PriceQuote(
                symbol: "BTC",
                price: price,
                change24h: 0.0,
                changePercent24h: changePercent,
                source: .coinCap
            )
        } catch {
            print("CoinCap API error: \(error)")
            return nil
        }
    }
    
    // MARK: - Binance API
    private func fetchBinancePrice() async -> PriceQuote? {
        let urlString = "https://api.binance.com/api/v3/ticker/24hr?symbol=BTCUSDT"
        
        guard let url = URL(string: urlString) else {
            print("Invalid Binance URL")
            return nil
        }
        
        do {
            let (data, _) = try await session.data(from: url)
            let response = try JSONDecoder().decode(BinanceResponse.self, from: data)
            
            guard let price = Double(response.price) else {
                print("Invalid Binance price format")
                return nil
            }
            
            let changePercent = Double(response.priceChangePercent ?? "0") ?? 0.0
            
            return PriceQuote(
                symbol: "BTC",
                price: price,
                change24h: 0.0,
                changePercent24h: changePercent,
                source: .binance
            )
        } catch {
            print("Binance API error: \(error)")
            return nil
        }
    }
    
    // MARK: - Mock Price (for testing)
    func getMockPrice() -> AggregatedPrice {
        let mockQuotes = [
            PriceQuote(symbol: "BTC", price: 42150.0, changePercent24h: 2.5, source: .coinGecko),
            PriceQuote(symbol: "BTC", price: 42200.0, changePercent24h: 2.3, source: .coinCap),
            PriceQuote(symbol: "BTC", price: 42180.0, changePercent24h: 2.7, source: .binance)
        ]
        
        return AggregatedPrice.aggregate(quotes: mockQuotes) ?? AggregatedPrice(
            symbol: "BTC",
            medianPrice: 42000.0,
            prices: mockQuotes,
            lastUpdated: Date()
        )
    }
}