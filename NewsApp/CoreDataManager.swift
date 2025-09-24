//
//  CoreDataManager.swift
//  NewsApp
//
//  Created by Gowtham on 12/09/25.
//

import Foundation
import CoreData
import UIKit

class CoreDataManager {
    
    static let shared = CoreDataManager()
    
    private init() {}
    
    // MARK: - Core Data stack
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "NewsApp")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    // MARK: - Core Data Saving support
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    // MARK: - User Management
    func createUser(username: String, email: String, password: String) -> User? {
        let user = User(context: context)
        user.userId = UUID()
        user.username = username
        user.email = email
        user.password = password
        user.isLoggedIn = false
        
        saveContext()
        return user
    }
    
    func getUserByEmail(_ email: String) -> User? {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "email == %@", email)
        request.fetchLimit = 1
        
        do {
            let users = try context.fetch(request)
            return users.first
        } catch {
            print("Error fetching user by email: \(error)")
            return nil
        }
    }
    
    func loginUser(email: String, password: String) -> User? {
        guard let user = getUserByEmail(email), user.password == password else {
            return nil
        }
        
        user.isLoggedIn = true
        saveContext()
        return user
    }
    
    func logoutCurrentUser() {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "isLoggedIn == %@", NSNumber(value: true))
        
        do {
            let loggedInUsers = try context.fetch(request)
            for user in loggedInUsers {
                user.isLoggedIn = false
            }
            saveContext()
        } catch {
            print("Error logging out user: \(error)")
        }
    }
    
    func getCurrentLoggedInUser() -> User? {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "isLoggedIn == %@", NSNumber(value: true))
        request.fetchLimit = 1
        
        do {
            let users = try context.fetch(request)
            return users.first
        } catch {
            print("Error fetching current user: \(error)")
            return nil
        }
    }
    
    // MARK: - News Article Management
    func saveNewsArticle(title: String, description: String?, content: String?, 
                        author: String?, source: String?, url: String?, 
                        imageUrl: String?, publishedAt: Date?, user: User) -> NewsArticle {
        let article = NewsArticle(context: context)
        article.articleId = UUID()
        article.title = title
        article.articleDescription = description
        article.content = content
        article.author = author
        article.source = source
        article.url = url
        article.imageUrl = imageUrl
        article.publishedAt = publishedAt
        article.isRead = false
        article.user = user
        
        saveContext()
        return article
    }
    
    func markNewsAsRead(article: NewsArticle) {
        article.isRead = true
        article.readAt = Date()
        
        // Add wallet transaction for reading news
        if let user = article.user {
            addWalletTransaction(user: user, type: "NEWS_READ", amount: 1.0)
        }
        
        saveContext()
    }
    
    func getReadNewsArticles(for user: User) -> [NewsArticle] {
        let request: NSFetchRequest<NewsArticle> = NewsArticle.fetchRequest()
        request.predicate = NSPredicate(format: "user == %@ AND isRead == %@", 
                                       user, NSNumber(value: true))
        request.sortDescriptors = [NSSortDescriptor(key: "readAt", ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching read news articles: \(error)")
            return []
        }
    }
    
    // MARK: - Weather History Management
    func saveWeatherHistory(city: String, country: String?, temperature: Double, 
                           weatherDescription: String?, humidity: Int32, 
                           latitude: Double?, longitude: Double?, user: User) -> WeatherHistory {
        let weather = WeatherHistory(context: context)
        weather.historyId = UUID()
        weather.city = city
        weather.country = country
        weather.temperature = temperature
        weather.weatherDescription = weatherDescription
        weather.humidity = humidity
        weather.latitude = latitude ?? 0.0
        weather.longitude = longitude ?? 0.0
        weather.queriedAt = Date()
        weather.user = user
        
        // Add wallet transaction for checking weather
        addWalletTransaction(user: user, type: "WEATHER_CHECK", amount: 1.0)
        
        saveContext()
        return weather
    }
    
    func getWeatherHistory(for user: User) -> [WeatherHistory] {
        let request: NSFetchRequest<WeatherHistory> = WeatherHistory.fetchRequest()
        request.predicate = NSPredicate(format: "user == %@", user)
        request.sortDescriptors = [NSSortDescriptor(key: "queriedAt", ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching weather history: \(error)")
            return []
        }
    }
    
    // MARK: - Wallet Transaction Management
    func addWalletTransaction(user: User, type: String, amount: Double) {
        let transaction = WalletTransaction(context: context)
        transaction.transactionId = UUID()
        transaction.transactionType = type
        transaction.amount = amount
        transaction.createdAt = Date()
        transaction.user = user
        
        saveContext()
    }
    
    func getWalletTransactions(for user: User) -> [WalletTransaction] {
        let request: NSFetchRequest<WalletTransaction> = WalletTransaction.fetchRequest()
        request.predicate = NSPredicate(format: "user == %@", user)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching wallet transactions: \(error)")
            return []
        }
    }
    
    func getTotalEarnings(for user: User) -> (newsEarnings: Double, weatherEarnings: Double, total: Double) {
        let transactions = getWalletTransactions(for: user)
        
        let newsEarnings = transactions
            .filter { $0.transactionType == "NEWS_READ" }
            .reduce(0.0) { $0 + $1.amount }
        
        let weatherEarnings = transactions
            .filter { $0.transactionType == "WEATHER_CHECK" }
            .reduce(0.0) { $0 + $1.amount }
        
        let total = newsEarnings + weatherEarnings
        
        return (newsEarnings, weatherEarnings, total)
    }
}