<?php
// backend/api/chat/get_messages.php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

require_once '../../config/db_connect.php';

if (!isset($_GET['user_id']) || !isset($_GET['other_user_id'])) {
    echo json_encode(["success" => false, "message" => "Missing parameters"]);
    exit();
}

$sender_id = $_GET['user_id'];
$other_user_id = $_GET['other_user_id'];

try {
    $stmt = $conn->prepare("
        SELECT * FROM messages 
        WHERE (sender_id = ? AND receiver_id = ?) 
           OR (sender_id = ? AND receiver_id = ?) 
        ORDER BY sent_at ASC
    ");
    $stmt->execute([$sender_id, $other_user_id, $other_user_id, $sender_id]);
    $messages = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "data" => $messages
    ]);
} catch (PDOException $e) {
    echo json_encode(["success" => false, "message" => $e->getMessage()]);
}
?>
