<?php
// get_pending_users.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

// Check if request is GET
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    send_response(false, "Invalid request method. Only GET is allowed.");
}

try {
    global $conn;

    // Fetch users who are pending approval
    $stmt = $conn->prepare("SELECT id, full_name, phone_number, email, role, region, zone, car_plate_number, digital_id_path, license_path, status, created_at FROM users WHERE status = 'pending' ORDER BY created_at DESC");
    $stmt->execute();

    $users = $stmt->fetchAll();

    send_response(true, "Pending users fetched successfully.", $users);

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
