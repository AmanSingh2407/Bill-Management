# Known Issues & External Credential Dependencies

The following external integrations require production merchant/cloud credentials in deployment environments and are intentionally not mocked as live external transactions:

1. **Online Payment Gateways (Razorpay / Cashfree Subscription & Invoice Links)**:
   - Backend currently supports `INTERNAL_SANDBOX` / `FREE_TIER` verification records in `saas_subscription_payments` and `saas_webhook_events` schema.
   - Live payment collection requires configuring live Razorpay/Cashfree API keys and webhook HMAC secrets before enabling `GATEWAY_VERIFIED` status.
2. **Government GST e-Invoice (IRN) & e-Way Bill**:
   - Tax engine computes exact CGST/SGST/IGST/HSN summaries and clearly marks PDFs as generated billing documents (not government-signed IRN e-invoices). Authorized GSP/IRP API credentials are needed for live IRN generation.
3. **Firebase Cloud Messaging (FCM) Remote Push & Object Storage (Cloudflare R2 / AWS S3)**:
   - Notifications API currently computes live in-app low-stock and overdue alerts plus DB notifications cleanly. Remote background push and CDN asset storage require live Firebase service-account credentials and R2/S3 bucket keys (`STORAGE_DRIVER=s3`).
4. **Device Microphone / Camera Permissions**:
   - Barcode scanning (`mobile_scanner`) and Voice product entry (`speech_to_text`) require physical device microphone/camera hardware permissions when tested outside emulators without virtual camera/mic streams.
