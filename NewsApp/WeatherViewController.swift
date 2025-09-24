//
//  WeatherViewController.swift
//  NewsApp
//
//  Created by Gowtham on 12/09/25.
//

import UIKit
import MapKit
import CoreLocation

class WeatherViewController: UIViewController {
    
    @IBOutlet weak var cityTextField: UITextField!
    @IBOutlet weak var searchButton: UIButton!
    @IBOutlet weak var mapLocationButton: UIButton!
    @IBOutlet weak var mapContainerView: UIView!
    
    private var mapView: MKMapView!
    private var locationManager: CLLocationManager!
    private var currentUser: User?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupMapView()
        setupLocationManager()
        getCurrentUser()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getCurrentUser()
    }
    
    private func setupUI() {
        title = "Weather"
        
        cityTextField.placeholder = "Enter city name"
        cityTextField.borderStyle = .roundedRect
        
        searchButton.setTitle("Search Weather", for: .normal)
        searchButton.backgroundColor = .systemBlue
        searchButton.setTitleColor(.white, for: .normal)
        searchButton.layer.cornerRadius = 8
        searchButton.addTarget(self, action: #selector(searchWeatherTapped), for: .touchUpInside)
        
        mapLocationButton.setTitle("Use Map Location", for: .normal)
        mapLocationButton.backgroundColor = .systemGreen
        mapLocationButton.setTitleColor(.white, for: .normal)
        mapLocationButton.layer.cornerRadius = 8
        mapLocationButton.addTarget(self, action: #selector(useMapLocationTapped), for: .touchUpInside)
    }
    
    private func setupMapView() {
        mapView = MKMapView()
        mapView.delegate = self
        mapView.translatesAutoresizingMaskIntoConstraints = false
        mapContainerView.addSubview(mapView)
        
        NSLayoutConstraint.activate([
            mapView.topAnchor.constraint(equalTo: mapContainerView.topAnchor),
            mapView.leadingAnchor.constraint(equalTo: mapContainerView.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: mapContainerView.trailingAnchor),
            mapView.bottomAnchor.constraint(equalTo: mapContainerView.bottomAnchor)
        ])
        
        // Add tap gesture to map
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(mapTapped(_:)))
        mapView.addGestureRecognizer(tapGesture)
        
        // Set default location (New York)
        let defaultLocation = CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060)
        let region = MKCoordinateRegion(center: defaultLocation, latitudinalMeters: 100000, longitudinalMeters: 100000)
        mapView.setRegion(region, animated: true)
    }
    
    private func setupLocationManager() {
        locationManager = CLLocationManager()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    private func getCurrentUser() {
        currentUser = CoreDataManager.shared.getCurrentLoggedInUser()
        if currentUser == nil {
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
    
    @objc private func searchWeatherTapped() {
        guard let cityName = cityTextField.text, !cityName.isEmpty else {
            showAlert(title: "Error", message: "Please enter a city name")
            return
        }
        
        fetchWeatherForCity(cityName)
    }
    
    @objc private func useMapLocationTapped() {
        checkLocationPermission()
    }
    
    @objc private func mapTapped(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: mapView)
        let coordinate = mapView.convert(location, toCoordinateFrom: mapView)
        
        // Add marker
        addMarkerAtCoordinate(coordinate)
        
        // Fetch weather for coordinate
        fetchWeatherForCoordinate(coordinate)
    }
    
    private func checkLocationPermission() {
        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        case .denied, .restricted:
            showAlert(title: "Location Access Denied", message: "Please enable location access in Settings to use this feature")
        @unknown default:
            break
        }
    }
    
    private func fetchWeatherForCity(_ city: String) {
        NetworkManager.shared.fetchWeather(for: city) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let weatherResponse):
                    self?.handleWeatherResponse(weatherResponse, city: city)
                case .failure(let error):
                    print("Error fetching weather: \(error)")
                    self?.showAlert(title: "Error", message: "Failed to fetch weather data. Please try again.")
                }
            }
        }
    }
    
    private func fetchWeatherForCoordinate(_ coordinate: CLLocationCoordinate2D) {
        NetworkManager.shared.fetchWeatherByCoordinate(lat: coordinate.latitude, lon: coordinate.longitude) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let weatherResponse):
                    self?.handleWeatherResponse(weatherResponse, coordinate: coordinate)
                case .failure(let error):
                    print("Error fetching weather: \(error)")
                    self?.showAlert(title: "Error", message: "Failed to fetch weather data. Please try again.")
                }
            }
        }
    }
    
    private func handleWeatherResponse(_ response: WeatherResponse, city: String? = nil, coordinate: CLLocationCoordinate2D? = nil) {
        guard let user = currentUser else { return }
        
        // Save to Core Data
        let _ = CoreDataManager.shared.saveWeatherHistory(
            city: response.name,
            country: response.sys?.country,
            temperature: response.main.temp,
            weatherDescription: response.weather.first?.description,
            humidity: Int32(response.main.humidity),
            latitude: coordinate?.latitude ?? response.coord?.lat,
            longitude: coordinate?.longitude ?? response.coord?.lon,
            user: user
        )
        
        // Show weather info
        let weatherInfo = """
        City: \(response.name)
        Temperature: \(String(format: "%.1f", response.main.temp))°C
        Description: \(response.weather.first?.description.capitalized ?? "N/A")
        Humidity: \(response.main.humidity)%
        """
        
        let alert = UIAlertController(title: "Weather Information", message: weatherInfo, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
        
        // Add marker to map if coordinate is available
        if let coord = coordinate {
            addMarkerAtCoordinate(coord, title: response.name)
            centerMapOnCoordinate(coord)
        } else if let lat = response.coord?.lat, let lon = response.coord?.lon {
            let coord = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            addMarkerAtCoordinate(coord, title: response.name)
            centerMapOnCoordinate(coord)
        }
        
        // Clear text field
        cityTextField.text = ""
        
        // Show earnings message
        showAlert(title: "Weather Checked!", message: "You earned $1.00 for checking the weather!")
    }
    
    private func addMarkerAtCoordinate(_ coordinate: CLLocationCoordinate2D, title: String = "Weather Location") {
        // Remove existing annotations
        mapView.removeAnnotations(mapView.annotations)
        
        let annotation = MKPointAnnotation()
        annotation.coordinate = coordinate
        annotation.title = title
        mapView.addAnnotation(annotation)
    }
    
    private func centerMapOnCoordinate(_ coordinate: CLLocationCoordinate2D) {
        let region = MKCoordinateRegion(center: coordinate, latitudinalMeters: 50000, longitudinalMeters: 50000)
        mapView.setRegion(region, animated: true)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - MKMapViewDelegate
extension WeatherViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        let identifier = "WeatherPin"
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
        
        if annotationView == nil {
            annotationView = MKPinAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            annotationView?.canShowCallout = true
        } else {
            annotationView?.annotation = annotation
        }
        
        return annotationView
    }
}

// MARK: - CLLocationManagerDelegate
extension WeatherViewController: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        
        locationManager.stopUpdatingLocation()
        
        let coordinate = location.coordinate
        centerMapOnCoordinate(coordinate)
        addMarkerAtCoordinate(coordinate, title: "Current Location")
        
        // Fetch weather for current location
        fetchWeatherForCoordinate(coordinate)
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        showAlert(title: "Location Error", message: "Failed to get current location")
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        case .denied, .restricted:
            showAlert(title: "Location Access Denied", message: "Please enable location access in Settings")
        default:
            break
        }
    }
}
