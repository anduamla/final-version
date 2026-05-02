<?php
// config.php
// Centralized configuration for the project

// Set to true for production (InfinityFree)
define('IS_PRODUCTION', false);

if (IS_PRODUCTION) {
    // InfinityFree Credentials (Update these after creating DB in Control Panel)
    define('DB_HOST', 'sqlxxx.epizy.com'); 
    define('DB_NAME', 'epiz_xxx_agrimarket');
    define('DB_USER', 'epiz_xxx');
    define('DB_PASS', 'your_password');
} else {
    // Local XAMPP Credentials
    define('DB_HOST', 'localhost');
    define('DB_NAME', 'an_agrimarket_db');
    define('DB_USER', 'root');
    define('DB_PASS', '');
}

// Global path settings
define('UPLOADS_DIR', __DIR__ . '/../uploads/');
?>
