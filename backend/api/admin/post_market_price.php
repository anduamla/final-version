<?php
// post_market_price.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

// Check if request is POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method. Only POST is allowed.");
}

try {
    $data = json_decode(file_get_contents("php://input"));
    
    // Expecting an array of price objects
    if (!is_array($data)) {
        send_response(false, "Invalid data format. Expected an array of prices.");
    }

    global $conn;

    // Start transaction for batch insert
    $conn->beginTransaction();

    $sql = "INSERT INTO market_prices (name_en, name_am, region_en, region_am, zone_en, zone_am, price_en, price_am) 
            VALUES (:name_en, :name_am, :region_en, :region_am, :zone_en, :zone_am, :price_en, :price_am)";
    
    $stmt = $conn->prepare($sql);

    foreach ($data as $item) {
        $stmt->execute([
            ':name_en' => sanitize_input($item->name_en),
            ':name_am' => sanitize_input($item->name_am),
            ':region_en' => sanitize_input($item->region_en),
            ':region_am' => sanitize_input($item->region_am),
            ':zone_en' => sanitize_input($item->zone_en),
            ':zone_am' => sanitize_input($item->zone_am),
            ':price_en' => sanitize_input($item->price_en),
            ':price_am' => sanitize_input($item->price_am)
        ]);
    }

    $conn->commit();
    send_response(true, "Market prices posted successfully.");

} catch (PDOException $e) {
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }
    send_response(false, "Server Error: " . $e->getMessage());
} catch (Exception $e) {
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }
    send_response(false, "Error: " . $e->getMessage());
}
?>
