---
description: how to deploy the full project
---

To deploy the Ethiopian Market Place project, follow these steps:

1.  **Export Local Database**: 
    -   Export your local `an_agrimarket_db` from phpMyAdmin to a `.sql` file.

2.  **Upload Backend to Server**: 
    -   Upload the `backend/` folder to your production web server's `public_html` (or equivalent).
    -   Ensure `backend/uploads/` has write permissions (CHMOD 775).

3.  **Update Database Connection**: 
    -   Edit `backend/config/db_connect.php` on the server with your production database credentials.

4.  **Configure Frontend URL**: 
    -   In `lib/services/api_service.dart`, update the `_baseUrl` getter to point to your new production domain:
        ```dart
        static String get _baseUrl => 'https://your-domain.com/backend/api';
        ```

5.  **Build and Deploy Web**: 
    -   Run `flutter build web --release`.
    -   Upload the `build/web/` folder to your server's root.

6.  **Build Mobile APK**: 
    -   Run `flutter build apk --release`.
    -   The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.
