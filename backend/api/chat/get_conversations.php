<?php
// backend/api/chat/get_conversations.php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

require_once '../../config/db_connect.php';

if (!isset($_GET['user_id'])) {
    echo json_encode(["success" => false, "message" => "Missing user_id"]);
    exit();
}

$user_id = $_GET['user_id'];

try {
    // Get unique other users the current user has chatted with
    $stmt = $conn->prepare("
        SELECT DISTINCT 
            u.id, 
            u.full_name, 
            u.role,
            (SELECT message FROM messages m2 
             WHERE (m2.sender_id = u.id AND m2.receiver_id = ?) 
                OR (m2.sender_id = ? AND m2.receiver_id = u.id) 
             ORDER BY m2.sent_at DESC LIMIT 1) as last_message,
             (SELECT sent_at FROM messages m3 
             WHERE (m3.sender_id = u.id AND m3.receiver_id = ?) 
                OR (m3.sender_id = ? AND m3.receiver_id = u.id) 
             ORDER BY m3.sent_at DESC LIMIT 1) as last_message_time,
             (SELECT COUNT(*) FROM messages m4 
              WHERE m4.sender_id = u.id AND m4.receiver_id = ? AND m4.is_read = 0) as unread_count
        FROM users u
        JOIN messages m ON (u.id = m.sender_id OR u.id = m.receiver_id)
        WHERE (m.sender_id = ? OR m.receiver_id = ?) AND u.id != ?
        ORDER BY last_message_time DESC
    ");
    
    $stmt->execute([$user_id, $user_id, $user_id, $user_id, $user_id, $user_id, $user_id, $user_id]);
    $conversations = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "data" => $conversations
    ]);
} catch (PDOException $e) {
    echo json_encode(["success" => false, "message" => $e->getMessage()]);
}
?>
