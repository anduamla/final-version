<?php
// backend/api/chat/migrate_chat_images.php
header("Content-Type: application/json");
require_once '../../config/db_connect.php';

try {
    $conn->exec("ALTER TABLE messages ADD COLUMN image_url VARCHAR(255) DEFAULT NULL AFTER message");
    
    // Create uploads directory if it doesn't exist
    $chat_upload_dir = '../../uploads/chat';
    if (!file_exists($chat_upload_dir)) {
        mkdir($chat_upload_dir, 0777, true);
    }
    
    echo json_encode(["success" => true, "message" => "Migration successful: image_url added and uploads/chat directory created."]);
} catch (PDOException $e) {
    echo json_encode(["success" => false, "message" => "Migration failed or already applied: " . $e->getMessage()]);
}
?>
