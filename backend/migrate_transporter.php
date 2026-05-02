<?php
include_once 'config/db_connect.php';

try {
    // 1. Add transporter_id column
    $check_column = "SHOW COLUMNS FROM transactions LIKE 'transporter_id'";
    $stmt = $conn->prepare($check_column);
    $stmt->execute();
    if (!$stmt->fetch()) {
        $conn->exec("ALTER TABLE transactions ADD COLUMN transporter_id INT NULL AFTER seller_id");
        echo "Column 'transporter_id' added successfully.\n";
    }

    // 2. Add product_region, product_zone, seller_phone to the results of queries
    // We already do this by joining in get_unassigned_orders.php

    echo "Migration completed.";

} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
?>
