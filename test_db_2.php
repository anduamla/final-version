<?php
include_once 'backend/config/db_connect.php';
try {
    $stmt = $conn->query("DESCRIBE transport_requests");
    print_r($stmt->fetchAll(PDO::FETCH_ASSOC));
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
?>
