<?php
// migrate_bank_details.php
require_once 'config/db_connect.php';

try {
    // 1. Add bank details to users table
    $sql1 = "ALTER TABLE users 
             ADD COLUMN bank_name VARCHAR(255) DEFAULT NULL,
             ADD COLUMN account_number VARCHAR(255) DEFAULT NULL";
    
    // 2. Add payment screenshot to transactions table
    $sql2 = "ALTER TABLE transactions 
             ADD COLUMN payment_screenshot VARCHAR(255) DEFAULT NULL";

    $conn->exec($sql1);
    echo "Users table updated with bank details.\n";
    
    $conn->exec($sql2);
    echo "Transactions table updated with payment screenshot.\n";

} catch (PDOException $e) {
    echo "Migration failed: " . $e->getMessage() . "\n";
}
?>
