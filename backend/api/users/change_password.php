<?php
require_once '../common/functions.php';
set_json_headers();

require_once '../../config/db_connect.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Method not allowed");
}

$data = json_decode(file_get_contents("php://input"));

if (!$data) {
    send_response(false, "Invalid JSON data");
}

$user_id = $data->user_id ?? 0;
$current_password = $data->current_password ?? '';
$new_password = $data->new_password ?? '';

if (!$user_id || empty($current_password) || empty($new_password)) {
    send_response(false, "Missing required fields");
}

try {
    global $conn;

    // 1. Fetch current user password hash
    $stmt = $conn->prepare("SELECT password_hash FROM users WHERE id = :id LIMIT 1");
    $stmt->bindParam(':id', $user_id);
    $stmt->execute();
    
    $user = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if (!$user) {
        send_response(false, "User not found");
    }
    
    // 2. Verify current password
    if (!password_verify($current_password, $user['password_hash'])) {
        send_response(false, "Incorrect current password");
    }
    
    // 3. Hash new password and update
    $new_hash = password_hash($new_password, PASSWORD_BCRYPT);
    $update_stmt = $conn->prepare("UPDATE users SET password_hash = :new_pass WHERE id = :id");
    $update_stmt->bindParam(':new_pass', $new_hash);
    $update_stmt->bindParam(':id', $user_id);
    
    if ($update_stmt->execute()) {
        send_response(true, "Password changed successfully");
    } else {
        send_response(false, "Failed to update password");
    }
} catch (PDOException $e) {
    send_response(false, "Database error: " . $e->getMessage());
}
?>
