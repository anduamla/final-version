<?php
// login.php
require_once '../common/functions.php';
set_json_headers();

require_once '../../config/db_connect.php';

// Check if request is POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method. Only POST is allowed.");
}

try {
    // 1. Get raw JSON input or form-data
    $data = json_decode(file_get_contents("php://input"));
    
    // Support both raw JSON and normal POST parameters
    $phone_number = '';
    $password = '';

    if (!empty($data->phone_number) && !empty($data->password)) {
        $phone_number = sanitize_input($data->phone_number);
        $password = $data->password;
    } elseif (!empty($_POST['phone_number']) && !empty($_POST['password'])) {
        $phone_number = sanitize_input($_POST['phone_number']);
        $password = $_POST['password'];
    } else {
        send_response(false, "Please provide phone number and password.");
    }

    global $conn;

    // 2. Fetch User from Database
    $stmt = $conn->prepare("SELECT id, full_name, phone_number, password_hash, role, status, car_plate_number, region, zone, wereda, bank_name, account_number, rejection_reason FROM users WHERE phone_number = ? LIMIT 1");
    $stmt->execute([$phone_number]);

    if ($stmt->rowCount() > 0) {
        $user = $stmt->fetch();

        // 3. Verify Password
        if (password_verify($password, $user['password_hash'])) {
            
            // 4. Check Account Status
            if ($user['status'] !== 'approved') {
                $status_msg = "Your account is not active.";
                if ($user['status'] === 'pending') {
                    $status_msg = "Your account is pending admin approval.";
                } elseif ($user['status'] === 'rejected') {
                    $status_msg = "Your account registration was rejected.";
                } elseif ($user['status'] === 'blocked') {
                    $status_msg = "Your account has been blocked by the administrator.";
                }
                
                $extra_data = ["status" => $user['status']];
                if (!empty($user['rejection_reason'])) {
                    $extra_data['rejection_reason'] = $user['rejection_reason'];
                    $status_msg .= " Reason: " . $user['rejection_reason'];
                }
                send_response(false, $status_msg, $extra_data);
            }

            // Generate a simple API token (In production, use JWT)
            $token = bin2hex(random_bytes(16)); 

            // Return user data (excluding password)
            send_response(true, "Login successful.", [
                "token" => $token, // Mock token for now
                "user" => [
                    "id" => $user['id'],
                    "full_name" => $user['full_name'],
                    "phone_number" => $user['phone_number'],
                    "role" => $user['role'],
                    "status" => $user['status'],
                    "car_plate_number" => $user['car_plate_number'],
                    "region" => $user['region'],
                    "zone" => $user['zone'],
                    "wereda" => $user['wereda'],
                    "bank_name" => $user['bank_name'],
                    "account_number" => $user['account_number'],
                    "rejection_reason" => $user['rejection_reason']
                ]
            ]);

        } else {
            send_response(false, "Invalid credentials.");
        }
    } else {
        send_response(false, "User not found.");
    }

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
