<?php
require_once '../common/functions.php';
set_json_headers();

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once '../../config/db_connect.php';

$user_id = $_GET['user_id'] ?? null;
$role = $_GET['role'] ?? 'buyer'; // 'buyer', 'seller', or 'transporter'

if (!$user_id) {
    echo json_encode(["success" => false, "message" => "User ID required"]);
    exit;
}

try {
    if ($role == 'seller') {
        $query = "SELECT t.*, p.name as product_name, p.unit, p.region as product_region, p.zone as product_zone,
                         u_buyer.full_name as buyer_name, u_buyer.phone_number as buyer_phone,
                         u_buyer.region as buyer_region, u_buyer.zone as buyer_zone, u_buyer.wereda as buyer_wereda
                  FROM transactions t
                  LEFT JOIN products p ON t.product_id = p.id
                  LEFT JOIN users u_buyer ON t.buyer_id = u_buyer.id
                  WHERE t.seller_id = :user_id
                  ORDER BY t.is_viewed ASC, t.transaction_date DESC";
    } elseif ($role == 'transporter') {
        $query = "SELECT t.*, p.name as product_name, p.unit, p.region as product_region, p.zone as product_zone,
                         u_seller.full_name as seller_name, u_seller.phone_number as seller_phone,
                         u_buyer.full_name as buyer_name, u_buyer.phone_number as buyer_phone,
                         u_buyer.region as buyer_region, u_buyer.zone as buyer_zone, u_buyer.wereda as buyer_wereda
                  FROM transactions t
                  LEFT JOIN products p ON t.product_id = p.id
                  LEFT JOIN users u_seller ON t.seller_id = u_seller.id
                  LEFT JOIN users u_buyer ON t.buyer_id = u_buyer.id
                  WHERE t.transporter_id = :user_id
                  ORDER BY t.transaction_date DESC";
    } elseif ($role == 'both') {
        $query = "SELECT t.*, p.name as product_name, p.unit, p.region as product_region, p.zone as product_zone,
                         u_seller.full_name as seller_name, u_seller.phone_number as seller_phone,
                         u_buyer.full_name as buyer_name, u_buyer.phone_number as buyer_phone,
                         u_buyer.region as buyer_region, u_buyer.zone as buyer_zone, u_buyer.wereda as buyer_wereda
                  FROM transactions t
                  LEFT JOIN products p ON t.product_id = p.id
                  LEFT JOIN users u_seller ON t.seller_id = u_seller.id
                  LEFT JOIN users u_buyer ON t.buyer_id = u_buyer.id
                  WHERE (t.buyer_id = :user_id OR t.seller_id = :user_id OR t.transporter_id = :user_id)
                  ORDER BY t.is_viewed ASC, t.transaction_date DESC";
    } else { // buyer
        $query = "SELECT t.*, p.name as product_name, p.unit, p.region as product_region, p.zone as product_zone,
                         u_seller.full_name as seller_name, u_seller.phone_number as seller_phone
                  FROM transactions t
                  LEFT JOIN products p ON t.product_id = p.id
                  LEFT JOIN users u_seller ON t.seller_id = u_seller.id
                  WHERE t.buyer_id = :user_id
                  ORDER BY t.is_viewed ASC, t.transaction_date DESC";
    }

    $stmt = $conn->prepare($query);
    $stmt->execute([':user_id' => $user_id]);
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
