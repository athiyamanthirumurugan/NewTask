import Foundation

// MARK: - Price Quote Model
struct PriceQuote: Codable {
    let symbol: String
    let price: Double
    let change24h: Double
    let changePercent24h: Double
    let source: PriceSource
    let timestamp: Date
    
    init(symbol: String, price: Double, change24h: Double = 0.0, changePercent24h: Double = 0.0, source: PriceSource) {
        self.symbol = symbol
        self.price = price
        self.change24h = change24h
        self.changePercent24h = changePercent24h
        self.source = source
        self.timestamp = Date()
    }
}

// MARK: - Price Source Enum
enum PriceSource: String, Codable, CaseIterable {
    case coinGecko = "coingecko"
    case coinCap = "coincap"
    case binance = "binance"
    
    var displayName: String {
        switch self {
        case .coinGecko:
            return "CoinGecko"
        case .coinCap:
            return "CoinCap"
        case .binance:
            return "Binance"
        }
    }
    
    var baseURL: String {
        switch self {
        case .coinGecko:
            return "https://api.coingecko.com/api/v3"
        case .coinCap:
            return "https://api.coincap.io/v2"
        case .binance:
            return "https://api.binance.com/api/v3"
        }
    }
}

// MARK: - Aggregated Price
struct AggregatedPrice {
    let symbol: String
    let medianPrice: Double
    let prices: [PriceQuote]
    let lastUpdated: Date
    
    static func aggregate(quotes: [PriceQuote]) -> AggregatedPrice? {
        guard !quotes.isEmpty else { return nil }
        
        let sortedPrices = quotes.map { $0.price }.sorted()
        let medianPrice: Double
        
        if sortedPrices.count % 2 == 0 {
            let mid1 = sortedPrices[sortedPrices.count / 2 - 1]
            let mid2 = sortedPrices[sortedPrices.count / 2]
            medianPrice = (mid1 + mid2) / 2.0
        } else {
            medianPrice = sortedPrices[sortedPrices.count / 2]
        }
        
        return AggregatedPrice(
            symbol: quotes.first?.symbol ?? "BTC",
            medianPrice: medianPrice,
            prices: quotes,
            lastUpdated: Date()
        )
    }
}

// MARK: - API Response Models

// CoinGecko Response
struct CoinGeckoResponse: Codable {
    let bitcoin: CoinGeckoBitcoin
}

struct CoinGeckoBitcoin: Codable {
    let usd: Double
    let usd_24h_change: Double?
    
    private enum CodingKeys: String, CodingKey {
        case usd
        case usd_24h_change = "usd_24h_change"
    }
}

// CoinCap Response
struct CoinCapResponse: Codable {
    let data: CoinCapData
}

struct CoinCapData: Codable {
    let priceUsd: String
    let changePercent24Hr: String?
    
    private enum CodingKeys: String, CodingKey {
        case priceUsd
        case changePercent24Hr
    }
}

// Binance Response
struct BinanceResponse: Codable {
    let price: String
    let priceChangePercent: String?
    
    private enum CodingKeys: String, CodingKey {
        case price
        case priceChangePercent
    }
}