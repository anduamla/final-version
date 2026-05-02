<?php
// mark_reports_read.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method.");
}

try {
    $data = json_decode(file_get_contents("php://input"));
    $user_id = isset($data->user_id) ? intval($data->user_id) : 0;

    if ($user_id <= 0) {
        send_response(false, "Invalid user ID.");
    }

    global $conn;

    $stmt = $conn->prepare("UPDATE reports SET is_read = 1 WHERE user_id = ?");
    $success = $stmt->execute([$user_id]);

    if ($success) {
        send_response(true, "Reports marked as read.");
    } else {
        send_response(false, "Failed to update reports.");
    }

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
