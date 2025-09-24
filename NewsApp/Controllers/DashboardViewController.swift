import UIKit
import Combine

class DashboardViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // Header
    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let btcPriceLabel = UILabel()
    private let refreshButton = UIButton(type: .system)
    
    // Balance Card
    private let balanceCard = UIView()
    private let balanceLabel = UILabel()
    private let balanceAmountLabel = UILabel()
    private let usdValueLabel = UILabel()
    
    // Action Buttons
    private let actionButtonsContainer = UIView()
    private let sendButton = UIButton(type: .system)
    private let receiveButton = UIButton(type: .system)
    
    // Transactions Section
    private let transactionsHeaderView = UIView()
    private let transactionsTitle = UILabel()
    private let viewAllButton = UIButton(type: .system)
    private let transactionsTableView = UITableView()
    
    private let refreshControl = UIRefreshControl()
    
    // MARK: - Properties
    private let viewModel = DashboardViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupNavigationBar()
        bindViewModel()
        setupTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.refreshData()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Configure scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        setupHeader()
        setupBalanceCard()
        setupActionButtons()
        setupTransactionsSection()
    }
    
    private func setupHeader() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(headerView)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "STOK Wallet"
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = .label
        headerView.addSubview(titleLabel)
        
        btcPriceLabel.translatesAutoresizingMaskIntoConstraints = false
        btcPriceLabel.text = "BTC: $0.00"
        btcPriceLabel.font = .systemFont(ofSize: 14, weight: .medium)
        btcPriceLabel.textColor = .secondaryLabel
        headerView.addSubview(btcPriceLabel)
        
        refreshButton.translatesAutoresizingMaskIntoConstraints = false
        refreshButton.setImage(UIImage(systemName: "arrow.clockwise"), for: .normal)
        refreshButton.tintColor = .systemBlue
        refreshButton.addTarget(self, action: #selector(refreshData), for: .touchUpInside)
        headerView.addSubview(refreshButton)
    }
    
    private func setupBalanceCard() {
        balanceCard.translatesAutoresizingMaskIntoConstraints = false
        balanceCard.backgroundColor = .secondarySystemBackground
        balanceCard.layer.cornerRadius = 16
        balanceCard.layer.shadowColor = UIColor.black.cgColor
        balanceCard.layer.shadowOffset = CGSize(width: 0, height: 2)
        balanceCard.layer.shadowRadius = 8
        balanceCard.layer.shadowOpacity = 0.1
        contentView.addSubview(balanceCard)
        
        balanceLabel.translatesAutoresizingMaskIntoConstraints = false
        balanceLabel.text = "Total Balance"
        balanceLabel.font = .systemFont(ofSize: 16, weight: .medium)
        balanceLabel.textColor = .secondaryLabel
        balanceCard.addSubview(balanceLabel)
        
        balanceAmountLabel.translatesAutoresizingMaskIntoConstraints = false
        balanceAmountLabel.text = "0.00 STOK"
        balanceAmountLabel.font = .systemFont(ofSize: 36, weight: .bold)
        balanceAmountLabel.textColor = .label
        balanceCard.addSubview(balanceAmountLabel)
        
        usdValueLabel.translatesAutoresizingMaskIntoConstraints = false
        usdValueLabel.text = "$0.00"
        usdValueLabel.font = .systemFont(ofSize: 18, weight: .medium)
        usdValueLabel.textColor = .secondaryLabel
        balanceCard.addSubview(usdValueLabel)
    }
    
    private func setupActionButtons() {
        actionButtonsContainer.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(actionButtonsContainer)
        
        sendButton.translatesAutoresizingMaskIntoConstraints = false
        sendButton.setTitle("Send", for: .normal)
        sendButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        sendButton.backgroundColor = .systemBlue
        sendButton.setTitleColor(.white, for: .normal)
        sendButton.layer.cornerRadius = 12
        sendButton.addTarget(self, action: #selector(sendButtonTapped), for: .touchUpInside)
        actionButtonsContainer.addSubview(sendButton)
        
        receiveButton.translatesAutoresizingMaskIntoConstraints = false
        receiveButton.setTitle("Receive", for: .normal)
        receiveButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        receiveButton.backgroundColor = .clear
        receiveButton.setTitleColor(.systemBlue, for: .normal)
        receiveButton.layer.cornerRadius = 12
        receiveButton.layer.borderWidth = 2
        receiveButton.layer.borderColor = UIColor.systemBlue.cgColor
        receiveButton.addTarget(self, action: #selector(receiveButtonTapped), for: .touchUpInside)
        actionButtonsContainer.addSubview(receiveButton)
    }
    
    private func setupTransactionsSection() {
        transactionsHeaderView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(transactionsHeaderView)
        
        transactionsTitle.translatesAutoresizingMaskIntoConstraints = false
        transactionsTitle.text = "Recent Transactions"
        transactionsTitle.font = .systemFont(ofSize: 20, weight: .bold)
        transactionsTitle.textColor = .label
        transactionsHeaderView.addSubview(transactionsTitle)
        
        viewAllButton.translatesAutoresizingMaskIntoConstraints = false
        viewAllButton.setTitle("View All", for: .normal)
        viewAllButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        viewAllButton.setTitleColor(.systemBlue, for: .normal)
        viewAllButton.addTarget(self, action: #selector(viewAllTransactions), for: .touchUpInside)
        transactionsHeaderView.addSubview(viewAllButton)
        
        transactionsTableView.translatesAutoresizingMaskIntoConstraints = false
        transactionsTableView.backgroundColor = .clear
        transactionsTableView.separatorStyle = .none
        transactionsTableView.isScrollEnabled = false
        transactionsTableView.register(TransactionCell.self, forCellReuseIdentifier: "TransactionCell")
        contentView.addSubview(transactionsTableView)
    }
    
    private func setupTableView() {
        transactionsTableView.delegate = self
        transactionsTableView.dataSource = self
    }
    
    private func setupNavigationBar() {
        navigationItem.hidesBackButton = true
        navigationController?.navigationBar.prefersLargeTitles = false
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Header
            headerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            headerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            headerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            headerView.heightAnchor.constraint(equalToConstant: 60),
            
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            
            btcPriceLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 16),
            btcPriceLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            
            refreshButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            refreshButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            refreshButton.widthAnchor.constraint(equalToConstant: 44),
            refreshButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Balance card
            balanceCard.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 20),
            balanceCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            balanceCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            balanceCard.heightAnchor.constraint(equalToConstant: 140),
            
            balanceLabel.topAnchor.constraint(equalTo: balanceCard.topAnchor, constant: 20),
            balanceLabel.leadingAnchor.constraint(equalTo: balanceCard.leadingAnchor, constant: 20),
            
            balanceAmountLabel.topAnchor.constraint(equalTo: balanceLabel.bottomAnchor, constant: 8),
            balanceAmountLabel.leadingAnchor.constraint(equalTo: balanceCard.leadingAnchor, constant: 20),
            balanceAmountLabel.trailingAnchor.constraint(equalTo: balanceCard.trailingAnchor, constant: -20),
            
            usdValueLabel.topAnchor.constraint(equalTo: balanceAmountLabel.bottomAnchor, constant: 4),
            usdValueLabel.leadingAnchor.constraint(equalTo: balanceCard.leadingAnchor, constant: 20),
            
            // Action buttons
            actionButtonsContainer.topAnchor.constraint(equalTo: balanceCard.bottomAnchor, constant: 24),
            actionButtonsContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            actionButtonsContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            actionButtonsContainer.heightAnchor.constraint(equalToConstant: 56),
            
            sendButton.leadingAnchor.constraint(equalTo: actionButtonsContainer.leadingAnchor),
            sendButton.topAnchor.constraint(equalTo: actionButtonsContainer.topAnchor),
            sendButton.bottomAnchor.constraint(equalTo: actionButtonsContainer.bottomAnchor),
            sendButton.widthAnchor.constraint(equalTo: actionButtonsContainer.widthAnchor, multiplier: 0.48),
            
            receiveButton.trailingAnchor.constraint(equalTo: actionButtonsContainer.trailingAnchor),
            receiveButton.topAnchor.constraint(equalTo: actionButtonsContainer.topAnchor),
            receiveButton.bottomAnchor.constraint(equalTo: actionButtonsContainer.bottomAnchor),
            receiveButton.widthAnchor.constraint(equalTo: actionButtonsContainer.widthAnchor, multiplier: 0.48),
            
            // Transactions header
            transactionsHeaderView.topAnchor.constraint(equalTo: actionButtonsContainer.bottomAnchor, constant: 32),
            transactionsHeaderView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            transactionsHeaderView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            transactionsHeaderView.heightAnchor.constraint(equalToConstant: 40),
            
            transactionsTitle.leadingAnchor.constraint(equalTo: transactionsHeaderView.leadingAnchor),
            transactionsTitle.centerYAnchor.constraint(equalTo: transactionsHeaderView.centerYAnchor),
            
            viewAllButton.trailingAnchor.constraint(equalTo: transactionsHeaderView.trailingAnchor),
            viewAllButton.centerYAnchor.constraint(equalTo: transactionsHeaderView.centerYAnchor),
            
            // Transactions table
            transactionsTableView.topAnchor.constraint(equalTo: transactionsHeaderView.bottomAnchor, constant: 16),
            transactionsTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            transactionsTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            transactionsTableView.heightAnchor.constraint(equalToConstant: 400),
            transactionsTableView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    // MARK: - View Model Binding
    private func bindViewModel() {
        viewModel.$balance
            .receive(on: DispatchQueue.main)
            .sink { [weak self] balance in
                self?.balanceAmountLabel.text = "\(self?.viewModel.formattedBalance ?? "0.00") STOK"
                self?.usdValueLabel.text = self?.viewModel.formattedUSDValue
            }
            .store(in: &cancellables)
        
        viewModel.$btcPrice
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.btcPriceLabel.text = "BTC: \(self?.viewModel.formattedBTCPrice ?? "$0.00")"
            }
            .store(in: &cancellables)
        
        viewModel.$transactions
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.transactionsTableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$isRefreshing
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isRefreshing in
                if !isRefreshing {
                    self?.refreshControl.endRefreshing()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Actions
    @objc private func refreshData() {
        viewModel.refreshData()
    }
    
    @objc private func sendButtonTapped() {
        let sendVC = SendViewController()
        let navController = UINavigationController(rootViewController: sendVC)
        present(navController, animated: true)
    }
    
    @objc private func receiveButtonTapped() {
        let receiveVC = ReceiveViewController()
        let navController = UINavigationController(rootViewController: receiveVC)
        present(navController, animated: true)
    }
    
    @objc private func viewAllTransactions() {
        // Could navigate to a full transactions list view controller
        print("View all transactions tapped")
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension DashboardViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.recentTransactions.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TransactionCell", for: indexPath) as! TransactionCell
        let transaction = viewModel.recentTransactions[indexPath.row]
        let displayInfo = viewModel.getTransactionDisplayInfo(for: transaction)
        cell.configure(title: displayInfo.title, subtitle: displayInfo.subtitle, amount: displayInfo.amount, type: transaction.type)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 70
    }
}

// MARK: - Transaction Cell
class TransactionCell: UITableViewCell {
    private let containerView = UIView()
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let amountLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .secondarySystemBackground
        containerView.layer.cornerRadius = 12
        contentView.addSubview(containerView)
        
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = .systemBlue
        containerView.addSubview(iconImageView)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = .label
        containerView.addSubview(titleLabel)
        
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.font = .systemFont(ofSize: 14, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        containerView.addSubview(subtitleLabel)
        
        amountLabel.translatesAutoresizingMaskIntoConstraints = false
        amountLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        amountLabel.textAlignment = .right
        containerView.addSubview(amountLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            
            iconImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            iconImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            
            amountLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            amountLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            amountLabel.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 8)
        ])
    }
    
    func configure(title: String, subtitle: String, amount: String, type: TransactionType) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
        amountLabel.text = amount
        
        switch type {
        case .sent:
            iconImageView.image = UIImage(systemName: "arrow.up.circle.fill")
            amountLabel.textColor = .systemRed
        case .received:
            iconImageView.image = UIImage(systemName: "arrow.down.circle.fill")
            amountLabel.textColor = .systemGreen
        case .swap:
            iconImageView.image = UIImage(systemName: "arrow.left.arrow.right.circle.fill")
            amountLabel.textColor = .systemBlue
        }
    }
}