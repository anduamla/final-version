<?php
// send_report.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method.");
}

try {
    $data = json_decode(file_get_contents("php://input"));
    
    $user_id = isset($data->user_id) ? intval($data->user_id) : 0;
    $message = isset($data->message) ? sanitize_input($data->message) : '';

    if ($user_id <= 0 || empty($message)) {
        send_response(false, "Invalid parameters.");
    }

    global $conn;

    $stmt = $conn->prepare("INSERT INTO reports (user_id, message) VALUES (?, ?)");
    $success = $stmt->execute([$user_id, $message]);

    if ($success) {
        send_response(true, "Report sent successfully.");
    } else {
        send_response(false, "Failed to send report.");
    }

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
