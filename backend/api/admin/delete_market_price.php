<?php
// delete_market_price.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

// Check if request is POST or DELETE (using POST for simplicity as per existing pattern)
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method. Only POST is allowed.");
}

try {
    $data = json_decode(file_get_contents("php://input"));
    
    if (!isset($data->id)) {
        send_response(false, "Missing price ID.");
    }

    global $conn;

    $stmt = $conn->prepare("DELETE FROM market_prices WHERE id = :id");
    $stmt->execute([':id' => $data->id]);

    if ($stmt->rowCount() > 0) {
        send_response(true, "Market price deleted successfully.");
    } else {
        send_response(false, "Market price not found or already deleted.");
    }

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
