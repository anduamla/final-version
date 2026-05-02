<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

require_once '../../config/db_connect.php';

$product_id = $_GET['product_id'] ?? null;

if (!$product_id) {
    echo json_encode(["success" => false, "message" => "Product ID required."]);
    exit();
}

try {
    $stmt = $conn->prepare("SELECT pc.*, u.full_name as user_name 
                           FROM product_comments pc 
                           JOIN users u ON pc.user_id = u.id 
                           WHERE pc.product_id = ? 
                           ORDER BY pc.created_at DESC");
    $stmt->execute([$product_id]);
    $comments = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode(["success" => true, "data" => $comments]);
} catch (PDOException $e) {
    echo json_encode(["success" => false, "message" => $e->getMessage()]);
}
?>
