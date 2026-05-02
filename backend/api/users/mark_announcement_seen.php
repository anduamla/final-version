<?php
// mark_announcement_seen.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method.");
}

try {
    $data = json_decode(file_get_contents("php://input"));
    $user_id = isset($data->user_id) ? intval($data->user_id) : 0;
    $announcement_id = isset($data->announcement_id) ? intval($data->announcement_id) : 0;

    if ($user_id <= 0 || $announcement_id <= 0) {
        send_response(false, "Invalid parameters.");
    }

    global $conn;

    // Use INSERT IGNORE or check for existence first to avoid duplicate errors
    $stmt = $conn->prepare("INSERT IGNORE INTO announcements_seen (user_id, announcement_id) VALUES (?, ?)");
    $success = $stmt->execute([$user_id, $announcement_id]);

    if ($success) {
        send_response(true, "Announcement marked as seen.");
    } else {
        send_response(false, "Failed to mark as seen.");
    }

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
