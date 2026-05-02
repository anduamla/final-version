<?php
include_once 'backend/config/db_connect.php';
try {
    $conn->exec("ALTER TABLE transport_requests ADD COLUMN transaction_id INT DEFAULT NULL AFTER transporter_id");
    $conn->exec("ALTER TABLE transport_requests ADD COLUMN pickup_lat DECIMAL(10, 8) DEFAULT NULL AFTER pickup_location");
    $conn->exec("ALTER TABLE transport_requests ADD COLUMN pickup_long DECIMAL(11, 8) DEFAULT NULL AFTER pickup_lat");
    echo "Migration Successful: Columns added to transport_requests.";
} catch (Exception $e) {
    echo "Migration Error: " . $e->getMessage();
}
?>
