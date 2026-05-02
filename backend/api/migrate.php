<?php
require_once 'c:/xampp/htdocs/Antigravity_project/mobile_app/backend/config/db_connect.php';

try {
    $conn->exec("ALTER TABLE transactions ADD COLUMN is_viewed BOOLEAN DEFAULT FALSE");
    echo "Migration successful: is_viewed column added to transactions table.";
} catch (PDOException $e) {
    if (strpos($e->getMessage(), "Duplicate column name") !== false) {
        echo "Column already exists.";
    } else {
        echo "Migration failed: " . $e->getMessage();
    }
}
?>
