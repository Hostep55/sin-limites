# Sin Límites - Complete Setup & Deployment Guide

This guide covers all aspects of setting up, configuring, and deploying the Sin Límites bar event app.

---

## Table of Contents

1. [Local Network Setup (Recommended)](#local-network-setup)
2. [Cloud Deployment](#cloud-deployment)
3. [Flutter App Configuration](#flutter-app-configuration)
4. [Testing & Validation](#testing--validation)
5. [Troubleshooting](#troubleshooting)
6. [Production Checklist](#production-checklist)

---

## Local Network Setup

This is the recommended approach for bar events. The backend runs on a laptop in the bar, and phones connect via Wi-Fi.

### Step 1: Download PocketBase

The PocketBase executable is not included in the repository (too large). Download it:

```bash
cd backend

# macOS (Intel)
wget https://github.com/pocketbase/pocketbase/releases/download/v0.23.6/pocketbase_0.23.6_darwin_amd64.zip
unzip pocketbase_0.23.6_darwin_amd64.zip

# macOS (Apple Silicon)
wget https://github.com/pocketbase/pocketbase/releases/download/v0.23.6/pocketbase_0.23.6_darwin_arm64.zip
unzip pocketbase_0.23.6_darwin_arm64.zip

# Linux (x86_64)
wget https://github.com/pocketbase/pocketbase/releases/download/v0.23.6/pocketbase_0.23.6_linux_amd64.zip
unzip pocketbase_0.23.6_linux_amd64.zip

# Windows (x86_64)
# Download from: https://github.com/pocketbase/pocketbase/releases/download/v0.23.6/pocketbase_0.23.6_windows_amd64.zip
# Extract to backend/ folder

chmod +x pocketbase  # macOS/Linux only
```

### Step 2: Start PocketBase

```bash
cd backend
./pocketbase serve
```

Output:
```
 ┌─────────────────────────────────────────────────────────┐
 │ PocketBase 0.23.6 started successfully ✓                │
 │                                                         │
 │ ➜ API:   http://127.0.0.1:8090                         │
 │ ➜ Admin: http://127.0.0.1:8090/_/                      │
 └─────────────────────────────────────────────────────────┘
```

**Keep this terminal open.** PocketBase must be running for the app to work.

### Step 3: Create Admin Account

1. Open `http://127.0.0.1:8090/_/` in your browser
2. You'll see a setup screen
3. Create an admin account (email + password)
4. Click "Create admin"

### Step 4: Import Database Schema

1. In the Admin UI, click **Settings** (gear icon)
2. Select **Import collections**
3. Click **Select file** and choose `backend/pb_schema.json`
4. Review the collections to be imported:
   - `venues` - Bar/venue information
   - `tables` - Physical tables with secrets
   - `sessions` - Active table sessions
   - `contact_attempts` - Drink orders
   - `chats` - Group chat rooms
   - `menu_items` - Drink menu
5. Click **Import**

The schema includes all field definitions, validation rules, and access permissions.

### Step 5: Seed Initial Data

```bash
cd backend
node seed.js
```

This creates:
- 1 venue (Sin Límites Bar)
- 10 tables (with unique secrets)
- 20 menu items (drinks)
- Default staff PIN: `1234`

**Output:**
```
Seed data generated successfully!
- 1 venue created
- 10 tables created
- 20 menu items created
- Staff PIN: 1234
```

### Step 6: Generate QR Codes

```bash
cd backend
pip install "qrcode[pil]"
python3 generate_qr.py
```

This generates PNG files in `backend/qr_codes/`:
```
table_01.png
table_02.png
...
table_10.png
```

**Print these QR codes** and place them on the corresponding tables.

### Step 7: Find Your LAN IP Address

The Flutter app needs to know the IP address of the computer running PocketBase.

**macOS/Linux:**
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
# Output: inet 192.168.1.100 netmask 0xffffff00 broadcast 192.168.1.255
```

**Windows:**
```cmd
ipconfig
# Look for "IPv4 Address" under your Wi-Fi connection
```

**Note:** Use the IP address that starts with `192.168.x.x` or `10.x.x.x`, not `127.0.0.1`.

### Step 8: Configure Flutter App

Edit `app/lib/services/pocketbase_service.dart`:

```dart
// Find this line (around line 15):
_baseUrl = 'http://127.0.0.1:8090';

// Replace with your LAN IP:
_baseUrl = 'http://192.168.1.100:8090';
```

### Step 9: Setup Flutter Environment

```bash
# Install Flutter SDK from https://flutter.dev/docs/get-started/install

# Verify installation
flutter --version
flutter doctor

# Fix any issues reported by flutter doctor
```

### Step 10: Build and Run the App

```bash
cd app
flutter pub get
flutter run
```

**First build takes 2-3 minutes.** Subsequent builds are faster.

### Step 11: Test on Multiple Devices

For a realistic test, run the app on 2+ phones:

```bash
# Terminal 1: Connect Phone 1
flutter run -d <phone1_id>

# Terminal 2: Connect Phone 2
flutter run -d <phone2_id>

# Find device IDs:
flutter devices
```

---

## Cloud Deployment

For permanent deployment or remote access, use a cloud VM.

### Option A: Google Cloud (Free Tier)

**Cost:** Free for 12 months (e1-micro VM)

1. **Create VM Instance**
   ```bash
   gcloud compute instances create sin-limites \
     --image-family=debian-12 \
     --image-project=debian-cloud \
     --machine-type=e1-micro \
     --zone=us-central1-a
   ```

2. **SSH into VM**
   ```bash
   gcloud compute ssh sin-limites --zone=us-central1-a
   ```

3. **Install Dependencies**
   ```bash
   sudo apt update
   sudo apt install -y wget unzip
   ```

4. **Download and Run PocketBase**
   ```bash
   cd /opt
   sudo wget https://github.com/pocketbase/pocketbase/releases/download/v0.23.6/pocketbase_0.23.6_linux_amd64.zip
   sudo unzip pocketbase_0.23.6_linux_amd64.zip
   sudo chmod +x pocketbase
   
   # Run as background service
   sudo ./pocketbase serve &
   ```

5. **Configure Firewall**
   ```bash
   gcloud compute firewall-rules create allow-pocketbase \
     --allow=tcp:8090 \
     --source-ranges=0.0.0.0/0
   ```

6. **Get VM Public IP**
   ```bash
   gcloud compute instances describe sin-limites --zone=us-central1-a | grep natIP
   ```

7. **Update Flutter App**
   - Edit `app/lib/services/pocketbase_service.dart`
   - Replace IP with your VM's public IP
   - Rebuild app

### Option B: Oracle Cloud (Always Free)

**Cost:** Free tier (2x ARM instances, 4GB RAM)

1. **Create Compute Instance**
   - Image: Ubuntu 22.04
   - Shape: Ampere (ARM) - Always Free eligible
   - Storage: 50GB (Always Free)

2. **SSH into Instance**
   ```bash
   ssh ubuntu@<instance_public_ip>
   ```

3. **Install PocketBase**
   ```bash
   cd /opt
   sudo wget https://github.com/pocketbase/pocketbase/releases/download/v0.23.6/pocketbase_0.23.6_linux_arm64.zip
   sudo unzip pocketbase_0.23.6_linux_arm64.zip
   sudo chmod +x pocketbase
   sudo ./pocketbase serve &
   ```

4. **Configure Security List**
   - In Oracle Cloud Console, go to Networking > Virtual Cloud Networks
   - Add ingress rule for port 8090 from 0.0.0.0/0

### Option C: Linode ($5/month)

**Cost:** $5/month (1GB RAM, 25GB SSD)

1. **Create Linode**
   - Image: Ubuntu 22.04 LTS
   - Region: Closest to your location
   - Plan: Nanode 1GB

2. **SSH into Linode**
   ```bash
   ssh root@<linode_ip>
   ```

3. **Install PocketBase**
   ```bash
   cd /opt
   wget https://github.com/pocketbase/pocketbase/releases/download/v0.23.6/pocketbase_0.23.6_linux_amd64.zip
   unzip pocketbase_0.23.6_linux_amd64.zip
   chmod +x pocketbase
   ./pocketbase serve &
   ```

---

## Flutter App Configuration

### Backend URL Configuration

The app connects to PocketBase via the URL configured in `pocketbase_service.dart`.

**For Local Network:**
```dart
_baseUrl = 'http://192.168.1.100:8090';  // Your LAN IP
```

**For Cloud:**
```dart
_baseUrl = 'http://35.192.123.45:8090';  // Your VM's public IP
```

After changing the URL, rebuild the app:
```bash
flutter clean
flutter pub get
flutter run
```

### Customizing the App

#### Change App Name
- Edit `app/pubspec.yaml` → `name: sin_limites`
- Edit `app/android/app/src/main/AndroidManifest.xml` → `android:label="Sin Límites"`

#### Change App Icon
- Replace `app/android/app/src/main/res/mipmap-*/ic_launcher.png`
- Replace `app/ios/Runner/Assets.xcassets/AppIcon.appiconset/*`

#### Change Theme Colors
- Edit `app/lib/utils/theme.dart`
- Modify `primaryColor`, `secondaryColor`, etc.

#### Change Staff PIN
- In PocketBase Admin UI, edit the `venues` collection
- Change the `staff_pin` field

---

## Testing & Validation

### Pre-Launch Checklist

- [ ] PocketBase running and accessible
- [ ] Database schema imported
- [ ] Seed data loaded
- [ ] QR codes generated and printed
- [ ] Flutter app built and installed
- [ ] Backend URL configured correctly
- [ ] App can connect to backend (check logs)
- [ ] QR scanning works
- [ ] Preferences can be set
- [ ] Tables list loads
- [ ] Can send drink orders
- [ ] Staff mode accessible with correct PIN
- [ ] Orders appear in staff dashboard
- [ ] Chat works after second contact

### Test Scenario: Full Flow

**Setup:**
- 2 phones (Table 12 and Table 21)
- 1 device for staff mode
- QR codes printed

**Steps:**

1. **Table 12 Joins**
   - Scan `table_12.png`
   - Select preferences: "ron", "dulce"
   - Tap "Guardar y Continuar"

2. **Table 21 Joins**
   - Scan `table_21.png`
   - Tap "Omitir"

3. **Table 12 Sends First Order**
   - Tap "Mesa 21"
   - Add Mojito to cart
   - Tap "Enviar Pedido"
   - **Expected:** Order sent, app shows "Pedido enviado"

4. **Staff Delivers**
   - Enter staff mode (PIN: 1234)
   - See pending order from Table 12 → 21
   - Tap "Marcar como Entregado"
   - **Expected:** Order marked delivered

5. **Wait 10 Minutes**
   - Table 12 app shows prompt for second contact
   - Select another drink
   - Add message: "Hola, me gustaría conocerte"
   - Tap "Enviar Pedido"

6. **Table 21 Sees Message**
   - Table 21 receives notification
   - Message visible in app (staff cannot see it)
   - After staff delivers: "Mesa 12 quiere abrir un chat. ¿Aceptar?"

7. **Accept Chat**
   - Table 21 taps "Aceptar"
   - Both tables can now chat
   - Messages appear in real-time

### Monitoring

**PocketBase Logs:**
```bash
# Check for errors in the terminal running PocketBase
# Look for: "Error", "invalid", "permission denied"
```

**Flutter Logs:**
```bash
# In the terminal running flutter run
# Look for: errors, connection issues, permission warnings
```

**Database:**
- In PocketBase Admin UI, browse collections to verify data

---

## Troubleshooting

### PocketBase Issues

**Port 8090 already in use:**
```bash
./pocketbase serve --http=:8091
# Update Flutter app to use port 8091
```

**Permission denied:**
```bash
chmod +x pocketbase
./pocketbase serve
```

**Can't connect from phone:**
1. Verify LAN IP is correct: `ifconfig | grep "inet "`
2. Ping from phone: Open browser and go to `http://<lan_ip>:8090/api/health`
3. Check firewall: Ensure port 8090 is not blocked
4. Restart PocketBase: `Ctrl+C` then `./pocketbase serve`

**Database schema import fails:**
1. Verify `pb_schema.json` is valid JSON
2. Check that collections don't already exist (delete them first)
3. Try importing one collection at a time

### Flutter App Issues

**App can't connect to backend:**
1. Verify PocketBase is running: `curl http://127.0.0.1:8090/api/health`
2. Check Flutter app logs for connection errors
3. Verify LAN IP in `pocketbase_service.dart`
4. Rebuild app: `flutter clean && flutter pub get && flutter run`

**QR scanner not working:**
1. Grant camera permissions in app settings
2. Ensure good lighting
3. Test with printed QR codes (not phone screenshots)
4. Check Flutter logs for camera errors

**Build fails:**
```bash
flutter clean
flutter pub get
flutter pub upgrade
flutter run
```

**App crashes on startup:**
1. Check Flutter logs: `flutter run -v`
2. Verify backend URL is correct
3. Ensure PocketBase is running
4. Check for permission errors

### Database Issues

**Can't import seed data:**
1. Ensure schema is imported first
2. Verify `seed_data.json` is valid JSON
3. Try importing via Node script: `node seed.js`

**Data not appearing in app:**
1. Refresh app (pull down to refresh)
2. Check PocketBase Admin UI to verify data exists
3. Verify realtime subscriptions are working (check logs)

---

## Production Checklist

Before launching at a real event:

### Security
- [ ] Change default staff PIN from `1234`
- [ ] Use HTTPS if deployed to cloud (SSL certificate)
- [ ] Restrict database access (firewall rules)
- [ ] Test that staff cannot see private messages
- [ ] Verify session secrets are unique per table

### Performance
- [ ] Test with expected number of concurrent users
- [ ] Monitor PocketBase CPU/memory usage
- [ ] Check database size and performance
- [ ] Test on slower Wi-Fi networks
- [ ] Verify realtime subscriptions work smoothly

### User Experience
- [ ] Test QR scanning in bar lighting
- [ ] Verify app works offline (graceful degradation)
- [ ] Test chat with multiple messages
- [ ] Verify notifications work
- [ ] Test staff dashboard responsiveness

### Backup & Recovery
- [ ] Backup database before event: `cp -r backend/pb_data backend/pb_data.backup`
- [ ] Have rollback plan if issues occur
- [ ] Document how to reset event mid-way
- [ ] Have staff PIN written down in case of app issues

### Documentation
- [ ] Print setup guide for staff
- [ ] Create quick reference card for common issues
- [ ] Have contact info for technical support
- [ ] Document any customizations made

---

## Post-Event

### Data Export

Export data for analysis:

```bash
# In PocketBase Admin UI:
# 1. Go to each collection
# 2. Select all records
# 3. Click "Export" to download CSV
```

### Database Cleanup

Reset for next event:

```bash
# In PocketBase Admin UI:
# 1. Go to staff mode in app
# 2. Click "Resetear Evento"
# 3. Confirm deletion
# All sessions, orders, and chats are cleared
# Venue, tables, and menu remain intact
```

### Backup Database

```bash
cp -r backend/pb_data backend/pb_data.backup.$(date +%Y%m%d)
```

---

## Support

For issues or questions:

1. Check this guide's troubleshooting section
2. Review app/README.md and backend/README.md
3. Check PocketBase documentation: https://pocketbase.io/docs/
4. Open an issue on GitHub

---

**Last Updated: January 29, 2026**
