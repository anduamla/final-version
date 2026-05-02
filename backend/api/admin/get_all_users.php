<?php
// get_all_users.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    send_response(false, "Invalid request method.");
}

try {
    global $conn;

    $stmt = $conn->prepare("SELECT id, full_name, phone_number, email, role, region, zone, car_plate_number, digital_id_path, license_path, status, rejection_reason, created_at FROM users ORDER BY created_at DESC");
    $stmt->execute();
    $users = $stmt->fetchAll();

    send_response(true, "All users fetched successfully.", $users);

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
