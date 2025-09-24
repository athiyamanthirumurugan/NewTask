# Storyboard Setup Instructions for STOK Wallet Integration

## ✅ **Files Updated**

The following files have been updated to integrate the crypto wallet functionality:

1. **ViewController.swift** - Main home screen with crypto wallet navigation
2. **WalletViewController.swift** (EarningsViewController) - Added crypto wallet button
3. **SceneDelegate.swift** - Fixed to work with existing storyboard system
4. **LoginViewController.swift** - Fixed to use existing navigation

## 📱 **Required Storyboard Updates**

To complete the integration, you need to connect the following outlets in the **Main.storyboard**:

### For ViewController (Home Screen):
```
@IBOutlet weak var welcomeLabel: UILabel!
@IBOutlet weak var userNameLabel: UILabel!
@IBOutlet weak var cryptoWalletButton: UIButton!
@IBOutlet weak var quickStatsView: UIView!
@IBOutlet weak var totalEarningsLabel: UILabel!
@IBOutlet weak var todayEarningsLabel: UILabel!
```

### For WalletViewController (Earnings Screen):
```
@IBOutlet weak var cryptoWalletButton: UIButton!
```

## 🎯 **App Flow**

The app now follows this flow:
1. **Login Screen** → User authentication
2. **Tab Bar Controller** → Main navigation (existing structure)
3. **Home Tab** (ViewController) → Shows welcome + animated crypto wallet button
4. **Wallet Tab** (WalletViewController/EarningsViewController) → Shows earnings + crypto wallet button
5. **Crypto Wallet** → Full STOK wallet experience

## 🚀 **Crypto Wallet Features**

Both the Home and Wallet tabs now have animated buttons that lead to:
- **If wallet exists**: Direct access to crypto dashboard
- **If no wallet**: Wallet setup flow → Gaming loader → Dashboard

### Animated Features:
- ✅ **Pulsing glow effect** on wallet buttons
- ✅ **Floating animation** (gentle up/down movement)
- ✅ **Haptic feedback** when tapped
- ✅ **Scale animation** on tap

## 🔧 **What Works Without Storyboard Changes**

Even without updating the storyboard, the core crypto wallet functionality will work:
- Navigation from any view controller using the `navigateToCryptoWallet()` method
- Complete STOK wallet with setup, loader, dashboard, send/receive
- All animations and interactions

## 📝 **To Complete Setup**

1. Open **Main.storyboard** in Xcode
2. Find the **ViewController** scene (Home tab)
3. Add UI elements (Labels, Button, View) 
4. Connect them to the @IBOutlet properties
5. Do the same for **WalletViewController** scene
6. Run the app!

The crypto wallet is fully functional and ready to use! 🎉