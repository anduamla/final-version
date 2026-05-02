<?php
// send_announcement.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method.");
}

try {
    $data = json_decode(file_get_contents("php://input"));
    $message = isset($data->message) ? sanitize_input($data->message) : '';

    if (empty($message)) {
        send_response(false, "Announcement message cannot be empty.");
    }

    global $conn;

    $stmt = $conn->prepare("INSERT INTO announcements (message) VALUES (?)");
    $success = $stmt->execute([$message]);

    if ($success) {
        send_response(true, "Announcement sent successfully.", [
            "id" => $conn->lastInsertId(),
            "message" => $message
        ]);
    } else {
        send_response(false, "Failed to send announcement.");
    }

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
