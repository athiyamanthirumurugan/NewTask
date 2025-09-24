//
//  SignUpViewController.swift
//  NewsApp
//
//  Created by Gowtham on 12/09/25.
//

import UIKit

class SignUpViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var signUpButton: UIButton!
    @IBOutlet weak var backToLoginButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var errorLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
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
        
        titleLabel?.text = "Create Account"
        titleLabel?.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel?.textAlignment = .center
        
        usernameTextField?.placeholder = "Username"
        usernameTextField?.borderStyle = .roundedRect
        usernameTextField?.autocapitalizationType = .none
        
        emailTextField?.placeholder = "Email"
        emailTextField?.borderStyle = .roundedRect
        emailTextField?.keyboardType = .emailAddress
        emailTextField?.autocapitalizationType = .none
        
        passwordTextField?.placeholder = "Password"
        passwordTextField?.borderStyle = .roundedRect
        passwordTextField?.isSecureTextEntry = true
        
        confirmPasswordTextField?.placeholder = "Confirm Password"
        confirmPasswordTextField?.borderStyle = .roundedRect
        confirmPasswordTextField?.isSecureTextEntry = true
        
        signUpButton?.setTitle("Sign Up", for: .normal)
        signUpButton?.backgroundColor = .systemGreen
        signUpButton?.setTitleColor(.white, for: .normal)
        signUpButton?.layer.cornerRadius = 8
        
        backToLoginButton?.setTitle("Back to Login", for: .normal)
        backToLoginButton?.backgroundColor = .systemGray
        backToLoginButton?.setTitleColor(.white, for: .normal)
        backToLoginButton?.layer.cornerRadius = 8
        
        errorLabel?.textColor = .red
        errorLabel?.textAlignment = .center
        errorLabel?.numberOfLines = 0
        errorLabel?.isHidden = true
        
        // Add target actions
        signUpButton?.addTarget(self, action: #selector(signUpButtonTapped), for: .touchUpInside)
        backToLoginButton?.addTarget(self, action: #selector(backToLoginButtonTapped), for: .touchUpInside)
    }
    
    private func createUIElementsProgrammatically() {
        // Create title label
        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(title)
        
        // Create username text field
        let username = UITextField()
        username.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(username)
        
        // Create email text field
        let email = UITextField()
        email.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(email)
        
        // Create password text field
        let password = UITextField()
        password.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(password)
        
        // Create confirm password text field
        let confirmPassword = UITextField()
        confirmPassword.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(confirmPassword)
        
        // Create signup button
        let signup = UIButton(type: .system)
        signup.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(signup)
        
        // Create back to login button
        let backToLogin = UIButton(type: .system)
        backToLogin.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backToLogin)
        
        // Create error label
        let error = UILabel()
        error.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(error)
        
        // Set up constraints
        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 80),
            title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            title.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            username.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 60),
            username.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            username.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            username.heightAnchor.constraint(equalToConstant: 44),
            
            email.topAnchor.constraint(equalTo: username.bottomAnchor, constant: 20),
            email.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            email.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            email.heightAnchor.constraint(equalToConstant: 44),
            
            password.topAnchor.constraint(equalTo: email.bottomAnchor, constant: 20),
            password.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            password.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            password.heightAnchor.constraint(equalToConstant: 44),
            
            confirmPassword.topAnchor.constraint(equalTo: password.bottomAnchor, constant: 20),
            confirmPassword.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            confirmPassword.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            confirmPassword.heightAnchor.constraint(equalToConstant: 44),
            
            signup.topAnchor.constraint(equalTo: confirmPassword.bottomAnchor, constant: 40),
            signup.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            signup.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            signup.heightAnchor.constraint(equalToConstant: 50),
            
            backToLogin.topAnchor.constraint(equalTo: signup.bottomAnchor, constant: 20),
            backToLogin.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            backToLogin.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            backToLogin.heightAnchor.constraint(equalToConstant: 50),
            
            error.topAnchor.constraint(equalTo: backToLogin.bottomAnchor, constant: 20),
            error.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            error.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
        
        // Assign to IBOutlet properties
        titleLabel = title
        usernameTextField = username
        emailTextField = email
        passwordTextField = password
        confirmPasswordTextField = confirmPassword
        signUpButton = signup
        backToLoginButton = backToLogin
        errorLabel = error
    }
    
    private func clearFields() {
        usernameTextField?.text = ""
        emailTextField?.text = ""
        passwordTextField?.text = ""
        confirmPasswordTextField?.text = ""
    }
    
    private func showError(_ message: String) {
        errorLabel?.text = message
        errorLabel?.isHidden = false
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.errorLabel?.isHidden = true
        }
    }
    
    private func showSuccess(_ message: String) {
        errorLabel?.textColor = .green
        errorLabel?.text = message
        errorLabel?.isHidden = false
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.errorLabel?.isHidden = true
            self.errorLabel?.textColor = .red
            self.backToLoginButtonTapped()
        }
    }
    
    @objc private func signUpButtonTapped() {
        guard let username = usernameTextField?.text, !username.isEmpty,
              let email = emailTextField?.text, !email.isEmpty,
              let password = passwordTextField?.text, !password.isEmpty,
              let confirmPassword = confirmPasswordTextField?.text, !confirmPassword.isEmpty else {
            showError("Please fill in all fields")
            return
        }
        
        // Validate email format
        if !isValidEmail(email) {
            showError("Please enter a valid email address")
            return
        }
        
        // Validate password length
        if password.count < 6 {
            showError("Password must be at least 6 characters long")
            return
        }
        
        // Check if passwords match
        if password != confirmPassword {
            showError("Passwords do not match")
            return
        }
        
        // Check if user already exists
        if CoreDataManager.shared.getUserByEmail(email) != nil {
            showError("User with this email already exists")
            return
        }
        
        // Create new user
        if let newUser = CoreDataManager.shared.createUser(username: username, email: email, password: password) {
            print("User created successfully: \(newUser.username ?? "")")
            showSuccess("Account created successfully! Please login.")
        } else {
            showError("Failed to create account. Please try again.")
        }
    }
    
    @objc private func backToLoginButtonTapped() {
        navigationController?.popViewController(animated: true)
        dismiss(animated: true, completion: nil)
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
}
