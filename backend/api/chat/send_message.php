<?php
// backend/api/chat/send_message.php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

require_once '../../config/db_connect.php';

$sender_id = $_POST['sender_id'] ?? null;
$receiver_id = $_POST['receiver_id'] ?? null;
$message = $_POST['message'] ?? "";
$image_url = null;

if (!$sender_id || !$receiver_id) {
    echo json_encode(["success" => false, "message" => "Sender and receiver IDs are required"]);
    exit();
}

// Handle Image Upload
if (isset($_FILES['image']) && $_FILES['image']['error'] === UPLOAD_ERR_OK) {
    $upload_dir = '../../uploads/chat/';
    if (!file_exists($upload_dir)) {
        mkdir($upload_dir, 0777, true);
    }

    $file_extension = pathinfo($_FILES['image']['name'], PATHINFO_EXTENSION);
    $file_name = uniqid('chat_') . '.' . $file_extension;
    $target_file = $upload_dir . $file_name;

    if (move_uploaded_file($_FILES['image']['tmp_path'] ?? $_FILES['image']['tmp_name'], $target_file)) {
        $image_url = 'uploads/chat/' . $file_name;
    }
}

try {
    $stmt = $conn->prepare("INSERT INTO messages (sender_id, receiver_id, message, image_url) VALUES (?, ?, ?, ?)");
    $stmt->execute([$sender_id, $receiver_id, $message, $image_url]);

    echo json_encode([
        "success" => true,
        "message" => "Message sent",
        "data" => [
            "id" => $conn->lastInsertId(),
            "image_url" => $image_url
        ]
    ]);
} catch (PDOException $e) {
    echo json_encode(["success" => false, "message" => $e->getMessage()]);
}
?>
