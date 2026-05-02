<?php
include_once 'backend/config/db_connect.php';
try {
    $conn->exec("ALTER TABLE transport_requests MODIFY transporter_id INT NULL");
    echo "Migration Successful: transporter_id is now NULLABLE.";
} catch (Exception $e) {
    echo "Migration Error: " . $e->getMessage();
}
?>
