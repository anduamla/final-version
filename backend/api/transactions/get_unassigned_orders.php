<?php
require_once '../common/functions.php';
set_json_headers();

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once '../../config/db_connect.php';

try {
    // Select all transactions where delivery_status is 'pending'
    // Ensure we join with products and users properly to get seller details
    $query = "SELECT t.*, p.name as product_name, p.unit, p.region as product_region, p.zone as product_zone, p.description as product_desc,
                     u_seller.full_name as seller_name, u_seller.phone_number as seller_phone, u_seller.zone as seller_zone,
                     u_buyer.full_name as buyer_name, u_buyer.phone_number as buyer_phone, u_buyer.zone as buyer_zone
              FROM transactions t
              JOIN products p ON t.product_id = p.id
              JOIN users u_seller ON t.seller_id = u_seller.id
              JOIN users u_buyer ON t.buyer_id = u_buyer.id
              WHERE t.delivery_status = 'pending'
              ORDER BY t.transaction_date DESC"; 

    $stmt = $conn->prepare($query);
    $stmt->execute();
    $orders = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "data" => $orders
    ]);

} catch (PDOException $e) {
    echo json_encode([
        "success" => false,
        "message" => "Database error: " . $e->getMessage()
    ]);
}
?>
