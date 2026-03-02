<?php
// get_prices.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

// Check if request is GET
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    send_response(false, "Invalid request method. Only GET is allowed.");
}

try {
    global $conn;

    // Fetch latest market prices
    // In a real app, you might want to filter by date or region
    $stmt = $conn->prepare("SELECT * FROM market_prices ORDER BY updated_at DESC");
    $stmt->execute();

    $prices = $stmt->fetchAll();

    send_response(true, "Market prices fetched successfully.", $prices);

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
