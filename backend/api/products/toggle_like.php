<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require_once '../../config/db_connect.php';

$data = json_decode(file_get_contents("php://input"));

if (!isset($data->user_id) || !isset($data->product_id)) {
    echo json_encode(["success" => false, "message" => "Incomplete data."]);
    exit();
}

try {
    // Check if already liked
    $stmt = $conn->prepare("SELECT id FROM product_likes WHERE user_id = ? AND product_id = ?");
    $stmt->execute([$data->user_id, $data->product_id]);
    $like = $stmt->fetch();

    if ($like) {
        // Unlike
        $stmt = $conn->prepare("DELETE FROM product_likes WHERE id = ?");
        $stmt->execute([$like['id']]);
        $status = "unliked";
    } else {
        // Like
        $stmt = $conn->prepare("INSERT INTO product_likes (user_id, product_id) VALUES (?, ?)");
        $stmt->execute([$data->user_id, $data->product_id]);
        $status = "liked";
    }

    echo json_encode(["success" => true, "status" => $status]);
} catch (PDOException $e) {
    echo json_encode(["success" => false, "message" => $e->getMessage()]);
}
?>
