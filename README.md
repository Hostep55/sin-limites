# Sin Límites - Bar Event App

**Sin Límites** is a production-ready MVP of a social event app for bars, designed to facilitate anonymous interactions between tables during singles nights and social events. Guests scan a QR code at their table, set drink preferences, and send drink orders to other tables to break the ice.

This is a **complete monorepo** containing the Flutter mobile app, PocketBase backend, database schema, seed data, QR code generator, and comprehensive documentation.

**Built by Manus AI** | Open Source | Privacy-First | Zero Cloud Costs

---

## 🎯 Project Overview

### Key Features

- **Anonymous Table Sessions**: No user accounts. Join by scanning a QR code.
- **QR Code Onboarding**: Fast, frictionless entry for guests.
- **Drink Preferences**: Set tags (e.g., "ron", "dulce", "refrescante") to guide others.
- **Two-Step Contact**: Send a drink first, then after 10 minutes send a private message.
- **Private Chat**: After a second successful order, tables can opt-in to a group chat.
- **Staff Mode**: PIN-protected dashboard for bar staff to manage orders.
- **Event Management**: Reset events, clear sessions, and manage the venue.
- **Local-First Deployment**: Runs on a local network (LAN) within the bar.

### Tech Stack

| Component | Technology | Purpose |
|-----------|-----------|---------|
| **Frontend** | Flutter 3.x | Cross-platform mobile app (Android/iOS) |
| **Backend** | PocketBase v0.23.6 | Self-hosted BaaS with SQLite |
| **Database** | SQLite | Lightweight, zero-config data storage |
| **QR Generation** | Python + qrcode | Generate table QR codes |
| **State Management** | Provider | Flutter state management |
| **UI Framework** | Material 3 | Modern, accessible design |

---

## 📁 Project Structure

```
sin-limites/
├── app/                          # Flutter mobile application
│   ├── lib/
│   │   ├── main.dart            # App entry point
│   │   ├── models/              # Data models (Session, ContactAttempt, etc.)
│   │   ├── screens/             # UI screens (Home, QR Scanner, Menu, etc.)
│   │   ├── services/            # PocketBase client, session management
│   │   ├── utils/               # Theme, helpers
│   │   └── components/          # Reusable widgets
│   ├── android/                 # Android-specific configuration
│   ├── ios/                     # iOS-specific configuration
│   ├── pubspec.yaml             # Flutter dependencies
│   └── README.md                # App-specific setup guide
│
├── backend/                      # PocketBase backend
│   ├── pocketbase               # PocketBase executable (auto-downloaded)
│   ├── pb_schema.json           # Database schema (collections, fields, rules)
│   ├── seed_data.json           # Initial data (venue, tables, menu)
│   ├── seed.js                  # Script to generate seed_data.json
│   ├── generate_qr.py           # Python script to generate QR codes
│   ├── qr_codes/                # Generated QR code images (output)
│   └── README.md                # Backend setup guide
│
├── .gitignore                   # Git ignore rules
├── README.md                    # This file
└── SETUP.md                     # Detailed setup and deployment guide
```

---

## 🚀 Quick Start

### Prerequisites

- **macOS/Linux/Windows** with bash or PowerShell
- **Node.js** (for seed script)
- **Python 3** (for QR code generation)
- **Flutter SDK** (for building the mobile app)
- **Android Studio** or Xcode (for emulator/device)

### 1. Clone or Download the Repository

```bash
git clone https://github.com/yourusername/sin-limites-full.git
cd sin-limites
```

### 2. Start PocketBase Backend

```bash
cd backend
./pocketbase serve
```

The backend will be available at `http://127.0.0.1:8090`. Open this URL in your browser to access the admin dashboard.

### 3. Import Database Schema

1. In the PocketBase Admin UI (`http://127.0.0.1:8090/_/`), go to **Settings > Import collections**
2. Select `pb_schema.json` from the `backend` folder
3. Click **Import**

### 4. Seed Initial Data

```bash
cd backend
node seed.js
```

This creates the venue, 10 tables, menu items, and sets the default staff PIN to `1234`.

### 5. Generate QR Codes

```bash
cd backend
pip install "qrcode[pil]"
python3 generate_qr.py
```

QR codes will be saved in `backend/qr_codes/`. Print and place them on physical tables.

### 6. Setup Flutter App

```bash
cd app
flutter pub get
```

**Configure Backend URL**: Edit `app/lib/services/pocketbase_service.dart` and update the `_baseUrl` with your LAN IP:

```dart
_baseUrl = 'http://192.168.1.100:8090'; // Replace with your LAN IP
```

### 7. Run the App

```bash
flutter run
```

---

## 📖 Detailed Documentation

- **[SETUP.md](./SETUP.md)** - Comprehensive setup and deployment guide
- **[app/README.md](./app/README.md)** - Flutter app architecture and development
- **[backend/README.md](./backend/README.md)** - PocketBase backend configuration

---

## 🧪 Testing the Full Flow

Follow these steps to verify all features work end-to-end:

### Test Scenario: Table 12 → Table 21

1. **Table 12 Onboarding**
   - Open the app on Phone 1
   - Tap "Escanear Mesa" and scan `table_12.png`
   - Select preferences (e.g., "ron", "dulce")
   - Tap "Guardar y Continuar"

2. **Table 21 Onboarding**
   - On Phone 2, scan `table_21.png`
   - Tap "Omitir" (skip preferences)

3. **Table 12 Sends First Order**
   - On Phone 1, tap "Mesa 21" from the tables list
   - Add a drink to cart (e.g., Mojito)
   - Tap "Enviar Pedido"

4. **Staff Delivers Order**
   - On a third device, go to "Modo Personal" and enter PIN `1234`
   - View the pending order from Table 12 to Table 21
   - Tap "Marcar como Entregado"

5. **Table 12 Sends Second Order (After 10 Minutes)**
   - On Phone 1, the app will show a prompt for a second contact
   - Select another drink and **add a private message**
   - Tap "Enviar Pedido"

6. **Table 21 Reads Message & Accepts Chat**
   - On Phone 2, receive a notification about the message
   - Read the private message
   - After staff delivers the second order, a chat prompt appears
   - Tap "Aceptar" to open the group chat

7. **Test Chat Decline**
   - Reset the event and repeat
   - Have Table 21 tap "Rechazar" instead
   - Verify Table 12 can no longer send to Table 21

8. **Reset Event**
   - In staff mode, use the menu to "Resetear Evento"
   - Confirm the action
   - All sessions, orders, and chats are cleared

---

## 🏗️ Architecture Overview

### Data Flow

```
Flutter App (Phone)
    ↓
    ├─→ QR Scanner → Table Session Secret
    ├─→ Preferences Selection
    ├─→ Browse Tables (via PocketBase realtime)
    ├─→ Send Contact Attempts (orders + messages)
    └─→ Chat Messages (realtime subscriptions)
    ↓
PocketBase Backend (LAN Server)
    ├─→ Validate session secrets
    ├─→ Store contact attempts
    ├─→ Manage chat rooms
    ├─→ Enforce privacy rules (messages hidden from staff)
    └─→ Broadcast realtime updates
    ↓
SQLite Database
    ├─→ venues
    ├─→ tables (with secrets)
    ├─→ sessions
    ├─→ contact_attempts
    ├─→ chats
    └─→ menu_items
```

### Privacy Model

- **Anonymous**: No user accounts. Tables identified only by number and session secret.
- **Private Messages**: Staff cannot see messages sent between tables (database rules enforce this).
- **Opt-in Chat**: Tables must accept a chat invitation before messages are visible.
- **Local Storage**: All data stays on the LAN. No cloud sync.

---

## 🔧 Configuration

### Change Staff PIN

1. Open PocketBase Admin UI
2. Go to the `venues` collection
3. Edit the venue record
4. Change the `staff_pin` field (default: `1234`)
5. Save

### Customize Menu

1. In PocketBase Admin UI, go to `menu_items` collection
2. Add or edit items
3. Changes appear in the app immediately (via realtime subscriptions)

### Adjust Contact Timing

The 10-minute delay before sending a second contact is hardcoded in the app. To change:

1. Edit `app/lib/services/session_service.dart`
2. Find the `_checkSecondContactEligibility()` method
3. Modify the duration (default: `Duration(minutes: 10)`)

---

## 🚢 Deployment Options

### Option 1: Local Network (Recommended for Events)

- **Cost**: Free
- **Setup**: Run PocketBase on a laptop in the bar
- **Access**: Phones connect via Wi-Fi
- **Privacy**: All data stays local
- **Limitations**: Only works within the bar's Wi-Fi range

```bash
cd backend
./pocketbase serve
# Phones connect to: http://<your-lan-ip>:8090
```

### Option 2: Cloud Deployment (Optional)

For permanent deployment or remote access:

- **Google Cloud**: Free tier available (e1-micro VM)
- **Oracle Cloud**: Always-free tier (2x ARM instances)
- **Linode**: $5/month for 1GB RAM

See [SETUP.md](./SETUP.md) for detailed cloud deployment instructions.

---

## 📱 Building for Production

### Android APK

```bash
cd app
flutter build apk --release
# Output: build/app/outputs/flutter-app.apk
```

Install on any Android device (minSdk 24+):

```bash
adb install build/app/outputs/flutter-app.apk
```

### iOS App

```bash
cd app
flutter build ios --release
# Output: build/ios/iphoneos/Runner.app
```

Requires Apple Developer account for distribution via App Store.

---

## 🐛 Troubleshooting

### PocketBase Won't Start

```bash
# Port 8090 already in use?
./pocketbase serve --http=:8091

# Permission denied?
chmod +x pocketbase
./pocketbase serve
```

### Flutter App Can't Connect to Backend

1. Verify PocketBase is running: `curl http://127.0.0.1:8090/api/health`
2. Check your LAN IP: `ifconfig | grep 'inet '` (macOS/Linux)
3. Update `pocketbase_service.dart` with correct IP
4. Ensure phone and computer are on the same Wi-Fi network
5. Check firewall settings (port 8090 must be accessible)

### QR Scanner Not Working

- Grant camera permissions in app settings
- Ensure good lighting when scanning
- Test with generated QR codes first (not phone screenshots)

### Database Schema Import Fails

- Ensure `pb_schema.json` is valid JSON
- Check that collections don't already exist
- Try importing collections one at a time

---

## 📝 License

This project is open source. Feel free to use, modify, and distribute it.

---

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📧 Support

For issues, questions, or suggestions:

1. Check [SETUP.md](./SETUP.md) for detailed troubleshooting
2. Review the [app/README.md](./app/README.md) and [backend/README.md](./backend/README.md)
3. Open an issue on GitHub

---

## 🎓 Learning Resources

- **Flutter**: https://flutter.dev/docs
- **PocketBase**: https://pocketbase.io/docs/
- **SQLite**: https://www.sqlite.org/docs.html
- **Material 3**: https://m3.material.io/

---

**Built with ❤️ by Manus AI**

*Last Updated: January 29, 2026*
