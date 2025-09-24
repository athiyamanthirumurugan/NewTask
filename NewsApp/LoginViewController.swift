//
//  LoginViewController.swift
//  NewsApp
//
//  Created by Gowtham on 12/09/25.
//

import UIKit

class LoginViewController: UIViewController {
    
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet weak var signUpButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var errorLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        checkIfUserAlreadyLoggedIn()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        clearFields()
        errorLabel?.isHidden = true
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // If IBOutlets are nil (programmatic creation), create UI programmatically
        if titleLabel == nil {
            createUIElementsProgrammatically()
        }
        
        // Configure existing or newly created elements
        titleLabel?.text = "News Weather Wallet"
        titleLabel?.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel?.textAlignment = .center
        
        emailTextField?.placeholder = "Email"
        emailTextField?.borderStyle = .roundedRect
        emailTextField?.keyboardType = .emailAddress
        emailTextField?.autocapitalizationType = .none
        
        passwordTextField?.placeholder = "Password"
        passwordTextField?.borderStyle = .roundedRect
        passwordTextField?.isSecureTextEntry = true
        
        loginButton?.setTitle("Login", for: .normal)
        loginButton?.backgroundColor = .systemBlue
        loginButton?.setTitleColor(.white, for: .normal)
        loginButton?.layer.cornerRadius = 8
        
        signUpButton?.setTitle("Sign Up", for: .normal)
        signUpButton?.backgroundColor = .systemGreen
        signUpButton?.setTitleColor(.white, for: .normal)
        signUpButton?.layer.cornerRadius = 8
        
        errorLabel?.textColor = .red
        errorLabel?.textAlignment = .center
        errorLabel?.numberOfLines = 0
        errorLabel?.isHidden = true
        
        // Add target actions
        loginButton?.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
        signUpButton?.addTarget(self, action: #selector(signUpButtonTapped), for: .touchUpInside)
    }
    
    private func createUIElementsProgrammatically() {
        // Create title label
        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(title)
        
        // Create email text field
        let email = UITextField()
        email.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(email)
        
        // Create password text field
        let password = UITextField()
        password.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(password)
        
        // Create login button
        let login = UIButton(type: .system)
        login.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(login)
        
        // Create signup button
        let signup = UIButton(type: .system)
        signup.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(signup)
        
        // Create error label
        let error = UILabel()
        error.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(error)
        
        // Set up constraints
        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 80),
            title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            title.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            email.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 60),
            email.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            email.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            email.heightAnchor.constraint(equalToConstant: 44),
            
            password.topAnchor.constraint(equalTo: email.bottomAnchor, constant: 20),
            password.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            password.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            password.heightAnchor.constraint(equalToConstant: 44),
            
            login.topAnchor.constraint(equalTo: password.bottomAnchor, constant: 40),
            login.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            login.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            login.heightAnchor.constraint(equalToConstant: 50),
            
            signup.topAnchor.constraint(equalTo: login.bottomAnchor, constant: 20),
            signup.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            signup.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            signup.heightAnchor.constraint(equalToConstant: 50),
            
            error.topAnchor.constraint(equalTo: signup.bottomAnchor, constant: 20),
            error.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            error.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
        
        // Assign to IBOutlet properties
        titleLabel = title
        emailTextField = email
        passwordTextField = password
        loginButton = login
        signUpButton = signup
        errorLabel = error
    }
    
    private func checkIfUserAlreadyLoggedIn() {
        if let _ = CoreDataManager.shared.getCurrentLoggedInUser() {
            navigateToHome()
        }
    }
    
    private func clearFields() {
        emailTextField?.text = ""
        passwordTextField?.text = ""
    }
    
    private func showError(_ message: String) {
        errorLabel?.text = message
        errorLabel?.isHidden = false
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.errorLabel?.isHidden = true
        }
    }
    
    @objc private func loginButtonTapped() {
        guard let email = emailTextField?.text, !email.isEmpty,
              let password = passwordTextField?.text, !password.isEmpty else {
            showError("Please enter both email and password")
            return
        }
        
        if isValidEmail(email) {
            if let user = CoreDataManager.shared.loginUser(email: email, password: password) {
                print("Login successful for user: \(user.username ?? "")")
                navigateToHome()
            } else {
                showError("Invalid email or password")
            }
        } else {
            showError("Please enter a valid email address")
        }
    }
    
    @objc private func signUpButtonTapped() {
        // Try storyboard segue first, fallback to programmatic presentation
        if let _ = storyboard {
            performSegue(withIdentifier: "showSignUp", sender: nil)
        } else {
            // Programmatic signup presentation
            let signUpVC = SignUpViewController()
            let navController = UINavigationController(rootViewController: signUpVC)
            present(navController, animated: true)
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
    
    private func navigateToHome() {
        DispatchQueue.main.async {
            // Create tab bar programmatically for reliability
            self.createAndPresentTabBar()
        }
    }
    
    private func createAndPresentTabBar() {
        let tabBarController = UITabBarController()
        
        // Create Home tab
        let homeVC = ViewController()
        homeVC.title = "Home"
        homeVC.tabBarItem = UITabBarItem(title: "Home", image: UIImage(systemName: "house"), tag: 0)
        let homeNav = UINavigationController(rootViewController: homeVC)
        
        // Create Wallet tab (main earnings screen)
        let walletVC = EarningsViewController()
        walletVC.title = "Wallet"
        walletVC.tabBarItem = UITabBarItem(title: "Wallet", image: UIImage(systemName: "wallet.pass"), tag: 1)
        let walletNav = UINavigationController(rootViewController: walletVC)
        
        // Try to create other tabs safely
        var viewControllers: [UINavigationController] = [homeNav, walletNav]
        
        // Add News tab if available
        if let newsVC = createViewControllerSafely(NewsViewController.self) {
            newsVC.title = "News"
            newsVC.tabBarItem = UITabBarItem(title: "News", image: UIImage(systemName: "newspaper"), tag: 2)
            let newsNav = UINavigationController(rootViewController: newsVC)
            viewControllers.append(newsNav)
        }
        
        // Add Weather tab if available
        if let weatherVC = createViewControllerSafely(WeatherViewController.self) {
            weatherVC.title = "Weather"
            weatherVC.tabBarItem = UITabBarItem(title: "Weather", image: UIImage(systemName: "cloud.sun"), tag: 3)
            let weatherNav = UINavigationController(rootViewController: weatherVC)
            viewControllers.append(weatherNav)
        }
        
        tabBarController.viewControllers = viewControllers
        tabBarController.modalPresentationStyle = .fullScreen
        present(tabBarController, animated: true, completion: nil)
    }
    
    private func createViewControllerSafely<T: UIViewController>(_ type: T.Type) -> T? {
        return T.init()
    }
}
