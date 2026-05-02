<?php
// backend/api/transactions/mark_as_viewed.php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require_once '../../config/db_connect.php';

$data = json_decode(file_get_contents("php://input"));

if (!isset($data->user_id) || !isset($data->role)) {
    echo json_encode(["success" => false, "message" => "Incomplete data."]);
    exit();
}

try {
    if ($data->role == 'seller') {
        $stmt = $conn->prepare("UPDATE transactions SET is_viewed = 1 WHERE seller_id = ? AND is_viewed = 0");
    } else {
        $stmt = $conn->prepare("UPDATE transactions SET is_viewed = 1 WHERE buyer_id = ? AND is_viewed = 0");
    }
    $stmt->execute([$data->user_id]);

    echo json_encode(["success" => true, "message" => "Orders marked as viewed."]);
} catch (PDOException $e) {
    echo json_encode(["success" => false, "message" => $e->getMessage()]);
}
?>
