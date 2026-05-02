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
$full_name = isset($data->full_name) ? sanitize_input($data->full_name) : '';
$region = isset($data->region) ? sanitize_input($data->region) : '';
$zone = isset($data->zone) ? sanitize_input($data->zone) : '';
$wereda = isset($data->wereda) ? sanitize_input($data->wereda) : '';
$bank_name = isset($data->bank_name) ? sanitize_input($data->bank_name) : '';
$account_number = isset($data->account_number) ? sanitize_input($data->account_number) : '';

if (!$user_id || empty($full_name)) {
    send_response(false, "User ID and Full Name are required");
}

try {
    global $conn;

    // Update user profile
    $sql = "UPDATE users SET full_name = :full_name, region = :region, zone = :zone, wereda = :wereda, bank_name = :bank_name, account_number = :account_number WHERE id = :id";
    $stmt = $conn->prepare($sql);
    $stmt->bindParam(':full_name', $full_name);
    $stmt->bindParam(':region', $region);
    $stmt->bindParam(':zone', $zone);
    $stmt->bindParam(':wereda', $wereda);
    $stmt->bindParam(':bank_name', $bank_name);
    $stmt->bindParam(':account_number', $account_number);
    $stmt->bindParam(':id', $user_id);
    
    if ($stmt->execute()) {
        // Fetch updated user data to return to app
        $fetch_sql = "SELECT id, full_name, phone_number, email, role, status, region, zone, wereda, bank_name, account_number, car_plate_number, digital_id_path, license_path, rejection_reason 
                      FROM users WHERE id = :id LIMIT 1";
        $fetch_stmt = $conn->prepare($fetch_sql);
        $fetch_stmt->bindParam(':id', $user_id);
        $fetch_stmt->execute();
        
        $user_data = $fetch_stmt->fetch(PDO::FETCH_ASSOC);
        
        if ($user_data) {
            send_response(true, "Profile updated successfully", $user_data);
        } else {
            send_response(true, "Profile updated, but failed to refresh user data");
        }
    } else {
        send_response(false, "Failed to update profile");
    }
} catch (PDOException $e) {
    send_response(false, "Database error: " . $e->getMessage());
}
?>
