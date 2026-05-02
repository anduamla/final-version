<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require_once '../../config/db_connect.php';

$data = json_decode(file_get_contents("php://input"));

if (!isset($data->user_id) || !isset($data->product_id) || !isset($data->comment)) {
    echo json_encode(["success" => false, "message" => "Incomplete data."]);
    exit();
}

try {
    $stmt = $conn->prepare("INSERT INTO product_comments (user_id, product_id, comment) VALUES (?, ?, ?)");
    $stmt->execute([$data->user_id, $data->product_id, $data->comment]);

    echo json_encode(["success" => true, "message" => "Comment added."]);
} catch (PDOException $e) {
    echo json_encode(["success" => false, "message" => $e->getMessage()]);
}
?>
