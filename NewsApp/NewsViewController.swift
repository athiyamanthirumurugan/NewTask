//
//  NewsViewController.swift
//  NewsApp
//
//  Created by Gowtham on 12/09/25.
//

import UIKit

class NewsViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    private var articles: [Article] = []
    private var currentUser: User?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        getCurrentUser()
        fetchNews()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getCurrentUser()
    }
    
    private func setupUI() {
        title = "News"
        
        // Set up table view
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
        
        // Register custom cell if needed
        tableView.register(NewsTableViewCell.self, forCellReuseIdentifier: "NewsCell")
        
        // Add refresh button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .refresh,
            target: self,
            action: #selector(refreshNews)
        )
    }
    
    private func getCurrentUser() {
        currentUser = CoreDataManager.shared.getCurrentLoggedInUser()
        if currentUser == nil {
            // User is not logged in, redirect to login
            navigateToLogin()
        }
    }
    
    private func navigateToLogin() {
        DispatchQueue.main.async {
            if let loginVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "BYZ-38-t0r") as? LoginViewController {
                loginVC.modalPresentationStyle = .fullScreen
                self.present(loginVC, animated: true, completion: nil)
            }
        }
    }
    
    @objc private func refreshNews() {
        fetchNews()
    }
    
    private func fetchNews() {
        NetworkManager.shared.fetchTopNews { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let newsResponse):
                    self?.articles = newsResponse.articles
                    self?.tableView.reloadData()
                case .failure(let error):
                    print("Error fetching news: \(error)")
                    self?.showAlert(title: "Error", message: "Failed to load news. Please try again.")
                }
            }
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func markArticleAsRead(_ article: Article, at indexPath: IndexPath) {
        guard let user = currentUser else { return }
        
        // Check if article already exists in Core Data
        let existingArticles = CoreDataManager.shared.getReadNewsArticles(for: user)
        let articleExists = existingArticles.contains { $0.title == article.title }
        
        if !articleExists {
            // Save article to Core Data
            let savedArticle = CoreDataManager.shared.saveNewsArticle(
                title: article.title,
                description: article.description,
                content: article.content,
                author: article.author,
                source: article.source?.name,
                url: article.url,
                imageUrl: article.urlToImage,
                publishedAt: dateFromString(article.publishedAt),
                user: user
            )
            
            // Mark as read
            CoreDataManager.shared.markNewsAsRead(article: savedArticle)
            
            // Update UI
            tableView.reloadRows(at: [indexPath], with: .none)
            
            showAlert(title: "Success", message: "Article marked as read! You earned $1.00")
        } else {
            showAlert(title: "Already Read", message: "You have already read this article.")
        }
    }
    
    private func dateFromString(_ dateString: String?) -> Date? {
        guard let dateString = dateString else { return nil }
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: dateString)
    }
    
    private func isArticleRead(_ article: Article) -> Bool {
        guard let user = currentUser else { return false }
        let readArticles = CoreDataManager.shared.getReadNewsArticles(for: user)
        return readArticles.contains { $0.title == article.title }
    }
}

// MARK: - UITableViewDataSource
extension NewsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return articles.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NewsCell", for: indexPath) as! NewsTableViewCell
        let article = articles[indexPath.row]
        cell.configure(with: article, isRead: isArticleRead(article))
        return cell
    }
}

// MARK: - UITableViewDelegate
extension NewsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let article = articles[indexPath.row]
        
        // Show article detail
        showArticleDetail(article, at: indexPath)
    }
    
    private func showArticleDetail(_ article: Article, at indexPath: IndexPath) {
        let alert = UIAlertController(title: article.title, message: article.description, preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Mark as Read", style: .default) { [weak self] _ in
            self?.markArticleAsRead(article, at: indexPath)
        })
        
        if let urlString = article.url, let url = URL(string: urlString) {
            alert.addAction(UIAlertAction(title: "Open in Safari", style: .default) { _ in
                UIApplication.shared.open(url)
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
}

// MARK: - Custom News Table View Cell
class NewsTableViewCell: UITableViewCell {
    
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let sourceLabel = UILabel()
    private let readIndicator = UIView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        // Title Label
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Description Label
        descriptionLabel.font = UIFont.systemFont(ofSize: 14)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 3
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Source Label
        sourceLabel.font = UIFont.systemFont(ofSize: 12)
        sourceLabel.textColor = .systemBlue
        sourceLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Read Indicator
        readIndicator.backgroundColor = .systemGreen
        readIndicator.layer.cornerRadius = 4
        readIndicator.translatesAutoresizingMaskIntoConstraints = false
        readIndicator.isHidden = true
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(sourceLabel)
        contentView.addSubview(readIndicator)
        
        NSLayoutConstraint.activate([
            // Read Indicator
            readIndicator.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            readIndicator.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            readIndicator.widthAnchor.constraint(equalToConstant: 8),
            readIndicator.heightAnchor.constraint(equalToConstant: 8),
            
            // Title Label
            titleLabel.leadingAnchor.constraint(equalTo: readIndicator.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            
            // Description Label
            descriptionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            
            // Source Label
            sourceLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            sourceLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            sourceLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8),
            sourceLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with article: Article, isRead: Bool) {
        titleLabel.text = article.title
        descriptionLabel.text = article.description
        sourceLabel.text = article.source?.name
        readIndicator.isHidden = !isRead
        
        // Change opacity if read
        contentView.alpha = isRead ? 0.7 : 1.0
    }
}