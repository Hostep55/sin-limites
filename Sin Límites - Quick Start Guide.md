# Sin Límites - Quick Start Guide

## What You Have

✅ **Flutter Mobile App (Complete)**
- QR scanning for table entry
- Drink preferences selection
- Menu browsing and ordering
- Private messaging between tables
- Staff dashboard with PIN protection
- Material 3 dark theme

✅ **PocketBase Backend (Complete)**
- Self-hosted SQLite database
- 6 collections: venues, tables, sessions, contact_attempts, chats, menu_items
- Real-time subscriptions
- Privacy rules (staff cannot see private messages)
- 10 tables with unique QR codes

✅ **Scripts & Tools**
- QR code generator (Python)
- Database seed script (Node.js)
- All 10 table QR codes pre-generated

✅ **Documentation**
- README.md: Project overview
- SETUP.md: Detailed setup guide
- app/README.md: Flutter app docs
- backend/README.md: Backend docs

## Quick Start (5 Minutes)

### 1. Download PocketBase

```bash
cd backend
wget https://github.com/pocketbase/pocketbase/releases/download/v0.23.6/pocketbase_0.23.6_linux_amd64.zip
unzip pocketbase_0.23.6_linux_amd64.zip
chmod +x pocketbase
```

### 2. Start Backend

```bash
./pocketbase serve
```

Open `http://127.0.0.1:8090/_/` in browser and create admin account.

### 3. Import Schema

In PocketBase Admin UI:
- Settings → Import collections → Select `pb_schema.json`

### 4. Seed Data

```bash
cd backend
node seed.js
```

### 5. Configure App

Edit: `app/lib/services/pocketbase_service.dart`

Change:
```dart
_baseUrl = 'http://192.168.1.100:8090'  // Your LAN IP
```

### 6. Run App

```bash
cd app
flutter pub get
flutter run
```

## Testing Flow

**Phone 1 (Table 12):**
1. Scan table_12.png
2. Set preferences (e.g., "ron", "dulce")
3. See Table 21 in list
4. Send drink order

**Phone 2 (Table 21):**
1. Scan table_21.png
2. Skip preferences
3. Receive order notification

**Phone 3 (Staff):**
1. Tap "Modo Personal"
2. Enter PIN: 1234
3. See pending order
4. Mark as delivered

**Phone 1 (After 10 min):**
1. Send second order with message
2. Message visible only to Table 21

**Phone 2:**
1. See message (staff cannot)
2. Accept chat invitation
3. Start chatting

## Directory Structure

```
sin-limites-full/
├── app/                    # Flutter app (ready to build)
│   ├── lib/               # Source code
│   ├── android/           # Android config
│   ├── ios/               # iOS config
│   └── pubspec.yaml       # Dependencies
├── backend/               # PocketBase backend
│   ├── pb_schema.json     # Database schema
│   ├── seed_data.json     # Initial data
│   ├── generate_qr.py     # QR generator
│   ├── qr_codes/          # Generated QR codes
│   └── seed.js            # Seed script
├── README.md              # Main docs
├── SETUP.md               # Detailed setup
└── .gitignore             # Git config
```

## Customization

**Change Staff PIN:**
- PocketBase Admin UI → venues collection → edit staff_pin

**Change App Colors:**
- app/lib/utils/theme.dart → modify primaryColor, secondaryColor

**Add Menu Items:**
- PocketBase Admin UI → menu_items collection → add items

**Adjust Contact Timing:**
- app/lib/services/session_service.dart → Duration(minutes: 10)

## Deployment Options

**Local Network (Recommended):**
- Run PocketBase on laptop in bar
- Phones connect via Wi-Fi
- Cost: Free

**Cloud (Optional):**
- Google Cloud: Free tier (12 months)
- Oracle Cloud: Always free
- Linode: $5/month
- See SETUP.md for details

## Build for Production

**Android APK:**
```bash
cd app
flutter build apk --release
# Output: build/app/outputs/flutter-app.apk
```

**iOS App:**
```bash
cd app
flutter build ios --release
# Requires Apple Developer account
```

## Documentation

Start here:
1. README.md - Project overview
2. SETUP.md - Detailed setup guide
3. app/README.md - Flutter app docs
4. backend/README.md - Backend docs

## Troubleshooting

**App can't connect to backend:**
- Check PocketBase is running
- Verify LAN IP in pocketbase_service.dart
- Ensure phones on same Wi-Fi

**QR scanner not working:**
- Grant camera permissions
- Test with printed QR codes

**Port 8090 in use:**
```bash
./pocketbase serve --http=:8091
# Update app to use port 8091
```

See SETUP.md for more troubleshooting tips.

---

Built by Manus AI | Open Source | Privacy-First | Zero Cloud Costs
