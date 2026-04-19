<?php
require_once '../common/functions.php';
set_json_headers();

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once '../../config/db_connect.php';

$sender_id = $_POST['sender_id'] ?? null;
$message_id = $_POST['message_id'] ?? null;
$new_message = $_POST['new_message'] ?? null;

if (!$sender_id || !$message_id || !$new_message) {
    echo json_encode(["success" => false, "message" => "Sender ID, message ID, and new message are required"]);
    exit;
}

try {
    // Check if the message belongs to the sender
    $check_stmt = $conn->prepare("SELECT id FROM messages WHERE id = :message_id AND sender_id = :sender_id");
    $check_stmt->execute([':message_id' => $message_id, ':sender_id' => $sender_id]);
    
    if ($check_stmt->rowCount() === 0) {
        echo json_encode(["success" => false, "message" => "Message not found or unauthorized to edit"]);
        exit;
    }

    $stmt = $conn->prepare("UPDATE messages SET message = :message WHERE id = :message_id");
    if ($stmt->execute([
        ':message' => $new_message,
        ':message_id' => $message_id
    ])) {
        echo json_encode(["success" => true, "message" => "Message updated successfully"]);
    } else {
        echo json_encode(["success" => false, "message" => "Failed to update message"]);
    }
} catch(PDOException $e) {
    echo json_encode(["success" => false, "message" => "Database error: " . $e->getMessage()]);
}
?>
