//
//  NetworkManager.swift
//  NewsApp
//
//  Created by Gowtham on 12/09/25.
//

import Foundation
import Alamofire

class NetworkManager {
    static let shared = NetworkManager()
    
    private init() {}
    
    // MARK: - API Keys and URLs
    private let newsAPIKey = "df86f76de349436189b9233bf24ba5c1"
    private let weatherAPIKey = "e12297ccf7ab61f0a02f0b693d740aad"
    private let newsBaseURL = "https://newsapi.org/v2"
    private let weatherBaseURL = "https://api.openweathermap.org/data/2.5"
    private let exchangeRateBaseURL = "https://api.exchangerate.host"
    private let coinGeckoBaseURL = "https://api.coingecko.com/api/v3"
    
    // MARK: - News API
    func fetchTopNews(completion: @escaping (Result<NewsResponse, Error>) -> Void) {
        let parameters: [String: Any] = [
            "country": "us",
            "category": "general",
            "apiKey": newsAPIKey
        ]
        
        AF.request("\(newsBaseURL)/top-headlines", parameters: parameters)
            .responseDecodable(of: NewsResponse.self) { response in
                switch response.result {
                case .success(let newsResponse):
                    completion(.success(newsResponse))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    func searchNews(query: String, completion: @escaping (Result<NewsResponse, Error>) -> Void) {
        let parameters: [String: Any] = [
            "q": query,
            "apiKey": newsAPIKey,
            "sortBy": "publishedAt"
        ]
        
        AF.request("\(newsBaseURL)/everything", parameters: parameters)
            .responseDecodable(of: NewsResponse.self) { response in
                switch response.result {
                case .success(let newsResponse):
                    completion(.success(newsResponse))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // MARK: - Weather API
    func fetchWeather(for city: String, completion: @escaping (Result<WeatherResponse, Error>) -> Void) {
        let parameters: [String: Any] = [
            "q": city,
            "appid": weatherAPIKey,
            "units": "metric"
        ]
        
        AF.request("\(weatherBaseURL)/weather", parameters: parameters)
            .responseDecodable(of: WeatherResponse.self) { response in
                switch response.result {
                case .success(let weatherResponse):
                    completion(.success(weatherResponse))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    func fetchWeatherByCoordinate(lat: Double, lon: Double, completion: @escaping (Result<WeatherResponse, Error>) -> Void) {
        let parameters: [String: Any] = [
            "lat": lat,
            "lon": lon,
            "appid": weatherAPIKey,
            "units": "metric"
        ]
        
        AF.request("\(weatherBaseURL)/weather", parameters: parameters)
            .responseDecodable(of: WeatherResponse.self) { response in
                switch response.result {
                case .success(let weatherResponse):
                    completion(.success(weatherResponse))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // MARK: - Currency Exchange API
    func getExchangeRate(from baseCurrency: String, to targetCurrency: String, completion: @escaping (Result<ExchangeRateResponse, Error>) -> Void) {
        let url = "\(exchangeRateBaseURL)/convert?from=\(baseCurrency)&to=\(targetCurrency)&amount=1"
        
        AF.request(url)
            .responseDecodable(of: ExchangeRateResponse.self) { response in
                switch response.result {
                case .success(let exchangeResponse):
                    completion(.success(exchangeResponse))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // MARK: - CoinGecko API
    func getBitcoinPrice(completion: @escaping (Result<CoinResponse, Error>) -> Void) {
        let url = "\(coinGeckoBaseURL)/simple/price?ids=bitcoin&vs_currencies=usd"
        
        AF.request(url)
            .responseDecodable(of: CoinResponse.self) { response in
                switch response.result {
                case .success(let coinResponse):
                    completion(.success(coinResponse))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
}

// MARK: - Data Models
struct NewsResponse: Codable {
    let status: String
    let totalResults: Int
    let articles: [Article]
}

struct Article: Codable {
    let source: Source?
    let author: String?
    let title: String
    let description: String?
    let url: String?
    let urlToImage: String?
    let publishedAt: String?
    let content: String?
}

struct Source: Codable {
    let id: String?
    let name: String?
}

struct WeatherResponse: Codable {
    let coord: Coordinate?
    let weather: [Weather]
    let main: Main
    let name: String
    let sys: Sys?
}

struct Coordinate: Codable {
    let lon: Double
    let lat: Double
}

struct Weather: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String
}

struct Main: Codable {
    let temp: Double
    let feelsLike: Double
    let tempMin: Double
    let tempMax: Double
    let pressure: Int
    let humidity: Int
    
    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case pressure
        case humidity
    }
}

struct Sys: Codable {
    let country: String?
}

struct ExchangeRateResponse: Codable {
    let success: Bool
    let query: Query
    let info: Info
    let result: Double
}

struct Query: Codable {
    let from: String
    let to: String
    let amount: Double
}

struct Info: Codable {
    let rate: Double
}

struct CoinResponse: Codable {
    let bitcoin: BitcoinPrice
}

struct BitcoinPrice: Codable {
    let usd: Double
}
