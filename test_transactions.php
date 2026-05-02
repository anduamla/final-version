<?php
include_once 'backend/config/db_connect.php';
try {
    $stmt = $conn->query("DESCRIBE transactions");
    $result = $stmt->fetchAll(PDO::FETCH_ASSOC);
    print_r($result);
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
?>
