<?php
// approve_user.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

// Check if request is POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method. Only POST is allowed.");
}

try {
    $data = json_decode(file_get_contents("php://input"));
    
    $user_id = isset($data->user_id) ? intval($data->user_id) : 0;
    $status = isset($data->status) ? sanitize_input($data->status) : ''; // 'approved' or 'rejected'

    if ($user_id <= 0 || !in_array($status, ['approved', 'rejected'])) {
        send_response(false, "Invalid parameters provided.");
    }

    global $conn;

    $stmt = $conn->prepare("UPDATE users SET status = ? WHERE id = ?");
    if ($stmt->execute([$status, $user_id])) {
        send_response(true, "User status updated to $status successfully.");
    } else {
        send_response(false, "Failed to update user status.");
    }

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
