<?php
// add_rejection_reason_column.php
require_once __DIR__ . '/../../config/db_connect.php';
require_once __DIR__ . '/../common/functions.php';

set_json_headers();

try {
    global $conn;
    
    // Check if column exists first
    $check = $conn->query("SHOW COLUMNS FROM users LIKE 'rejection_reason'");
    if ($check->rowCount() == 0) {
        $conn->exec("ALTER TABLE users ADD COLUMN rejection_reason TEXT DEFAULT NULL");
        send_response(true, "Column 'rejection_reason' added successfully to 'users' table.");
    } else {
        send_response(true, "Column 'rejection_reason' already exists.");
    }

} catch (PDOException $e) {
    send_response(false, "Migration Failed: " . $e->getMessage());
}
?>
