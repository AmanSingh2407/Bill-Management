# Deployment Guide

## Backend Requirements
- Node.js >= 20, MySQL 8.x
- Configure `backend/.env` from `backend/.env.example`:
  - `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`
  - Strong `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`, `OTP_HMAC_SECRET`
  - Storage driver (`STORAGE_DRIVER=local` or configure S3/R2 bucket credentials)

## Database Provisioning
```powershell
cd backend
npm install
npm run migrate
npm run seed
npm test
npm start
```

## Flutter Android / Release Build
```powershell
cd frontend
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release --dart-define=API_BASE_URL=https://api.yourdomain.com/api/v1
```
