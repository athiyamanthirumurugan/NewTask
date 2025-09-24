# NewsWeatherWalletApp

A comprehensive iOS app that combines news reading, weather checking, and a reward wallet system. Users earn virtual currency for reading news articles and checking weather information.

## Features

### Authentication
- **Login/Signup**: Secure user authentication with Core Data storage
- **Session Management**: Automatic login state management
- **User Validation**: Email validation and password requirements

### News Tab
- **Latest News**: Fetches top headlines from NewsAPI.org
- **Article Reading**: Mark articles as read to earn rewards
- **Read Tracking**: Visual indicators for read/unread articles
- **Safari Integration**: Open full articles in Safari

### Weather Tab
- **City Search**: Search weather by city name
- **Map Integration**: Interactive map with location markers
- **GPS Location**: Use current location for weather data
- **Weather History**: Save weather queries to history

### History Tab
- **Read Articles**: View all previously read news articles
- **Timestamps**: See when articles were read
- **Article Details**: Access full article information

### Wallet Tab
- **Earnings Tracking**: Track earnings from news reading ($1 per article) and weather checking ($1 per query)
- **Currency Conversion**: Convert USD earnings to EUR, GBP, INR, JPY
- **Bitcoin Price**: View earnings equivalent in Bitcoin
- **Logout**: Secure user logout functionality

## Technical Implementation

### Architecture
- **MVC Pattern**: Clean separation of concerns
- **Core Data**: Local data persistence
- **Alamofire**: Network layer for API calls
- **MapKit**: Interactive maps and location services

### Data Models
- **User**: User authentication and profile data
- **NewsArticle**: News article storage with read status
- **WeatherHistory**: Weather query history
- **WalletTransaction**: Earning transactions tracking

### API Integrations
- **NewsAPI.org**: Latest news articles
- **OpenWeatherMap**: Weather data
- **ExchangeRate.host**: Currency conversion rates
- **CoinGecko**: Cryptocurrency prices

## Setup Instructions

### Prerequisites
- Xcode 14.0 or later
- iOS 13.0 or later
- Internet connection for API calls

### API Keys Configuration

1. **News API Key**
   - Sign up at [NewsAPI.org](https://newsapi.org)
   - Replace `YOUR_NEWS_API_KEY` in `NetworkManager.swift`

2. **Weather API Key**
   - Sign up at [OpenWeatherMap](https://openweathermap.org/api)
   - Replace `YOUR_WEATHER_API_KEY` in `NetworkManager.swift`

### Dependencies

The project uses Swift Package Manager for Alamofire:

1. Open the project in Xcode
2. Go to File → Add Package Dependencies
3. Add: `https://github.com/Alamofire/Alamofire.git`
4. Select version 5.8.0 or later

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd NewsWeatherWalletApp
   ```

2. **Open in Xcode**
   ```bash
   open NewsApp.xcodeproj
   ```

3. **Configure API Keys**
   - Edit `NetworkManager.swift`
   - Replace placeholder API keys with your actual keys

4. **Build and Run**
   - Select your target device/simulator
   - Press Cmd+R to build and run

## Usage Guide

### Getting Started

1. **First Launch**
   - App opens to login screen
   - Create new account with Sign Up
   - Or login with existing credentials

2. **Reading News**
   - Navigate to News tab
   - Browse latest headlines
   - Tap article to read details
   - Mark as read to earn $1.00

3. **Checking Weather**
   - Navigate to Weather tab
   - Enter city name or use map
   - Tap location on map for weather
   - Earn $1.00 per weather check

4. **Viewing History**
   - History tab shows all read articles
   - Includes read timestamps
   - Tap articles for details

5. **Managing Wallet**
   - Wallet tab shows earnings summary
   - Convert to different currencies
   - View Bitcoin equivalent
   - Logout when done

## Core Data Schema

### User Entity
- `userId`: UUID (Primary Key)
- `username`: String
- `email`: String
- `password`: String
- `isLoggedIn`: Boolean

### NewsArticle Entity
- `articleId`: UUID (Primary Key)
- `title`: String
- `description`: String (Optional)
- `content`: String (Optional)
- `author`: String (Optional)
- `source`: String (Optional)
- `url`: String (Optional)
- `imageUrl`: String (Optional)
- `publishedAt`: Date (Optional)
- `readAt`: Date (Optional)
- `isRead`: Boolean
- `user`: User (Relationship)

### WeatherHistory Entity
- `historyId`: UUID (Primary Key)
- `city`: String
- `country`: String (Optional)
- `temperature`: Double
- `weatherDescription`: String (Optional)
- `humidity`: Integer
- `latitude`: Double
- `longitude`: Double
- `queriedAt`: Date
- `user`: User (Relationship)

### WalletTransaction Entity
- `transactionId`: UUID (Primary Key)
- `transactionType`: String ("NEWS_READ" or "WEATHER_CHECK")
- `amount`: Double
- `createdAt`: Date
- `user`: User (Relationship)

## Network Layer

### API Endpoints Used

1. **News API**
   - `GET /v2/top-headlines`: Latest news
   - `GET /v2/everything`: Search news

2. **Weather API**
   - `GET /weather`: Current weather by city
   - `GET /weather`: Current weather by coordinates

3. **Exchange Rate API**
   - `GET /convert`: Currency conversion

4. **CoinGecko API**
   - `GET /simple/price`: Bitcoin price

## Security Considerations

- Passwords stored in Core Data (for demo purposes)
- In production, implement proper password hashing
- API keys should be stored securely (e.g., Keychain)
- Network requests use HTTPS
- Location permissions requested appropriately

## Future Enhancements

- Push notifications for breaking news
- Offline reading capability
- Social sharing features
- Advanced weather forecasts
- Multiple cryptocurrency support
- User profile customization
- Article bookmarking
- Weather alerts and notifications

## Troubleshooting

### Common Issues

1. **API Key Errors**
   - Verify API keys are correctly configured
   - Check API usage limits

2. **Location Not Working**
   - Ensure location permissions are granted
   - Test on physical device for GPS

3. **Core Data Errors**
   - Reset simulator if needed
   - Check data model consistency

4. **Build Errors**
   - Clean build folder (Cmd+Shift+K)
   - Update dependencies
   - Restart Xcode

## Contributing

1. Fork the repository
2. Create feature branch
3. Make changes
4. Add tests if applicable
5. Submit pull request

## License

This project is for educational purposes. Please respect API terms of service and usage limits.

## Support

For issues and questions:
- Check troubleshooting section
- Review API documentation
- Submit GitHub issues for bugs

---

**Note**: This app requires active internet connection for full functionality. Some features may be limited in airplane mode or areas with poor connectivity.