<?php
// register.php
require_once '../common/functions.php';
set_json_headers();

require_once '../../config/db_connect.php';

// Check if request is POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method. Only POST is allowed.");
}

// Ensure the uploads directory exists
$upload_dir = '../../uploads/';
if (!file_exists($upload_dir)) {
    mkdir($upload_dir, 0777, true);
}

try {
    // 1. Gather text inputs
    $full_name = isset($_POST['full_name']) ? sanitize_input($_POST['full_name']) : '';
    $phone_number = isset($_POST['phone_number']) ? sanitize_input($_POST['phone_number']) : '';
    $email = isset($_POST['email']) ? sanitize_input($_POST['email']) : null;
    $password = isset($_POST['password']) ? $_POST['password'] : '';
    $role = isset($_POST['role']) ? strtolower(sanitize_input($_POST['role'])) : '';
    $region = isset($_POST['region']) ? sanitize_input($_POST['region']) : '';
    $zone = isset($_POST['zone']) ? sanitize_input($_POST['zone']) : '';
    $wereda = isset($_POST['wereda']) ? sanitize_input($_POST['wereda']) : '';
    $car_plate_number = isset($_POST['car_plate_number']) ? sanitize_input($_POST['car_plate_number']) : null;
    $bank_name = isset($_POST['bank_name']) ? sanitize_input($_POST['bank_name']) : null;
    $account_number = isset($_POST['account_number']) ? sanitize_input($_POST['account_number']) : null;

    // Basic Validation
    if(empty($full_name) || empty($phone_number) || empty($password) || empty($role) || empty($region) || empty($zone) || empty($wereda)) {
        send_response(false, "Please fill in all required fields.");
    }

    // Role specific validation
    if ($role === 'transporter' && empty($car_plate_number)) {
        send_response(false, "Car plate number is required for transporters.");
    }

    // Connect to database
    global $conn;

    // Check if phone number already exists
    $stmt = $conn->prepare("SELECT id FROM users WHERE phone_number = ?");
    $stmt->execute([$phone_number]);
    if ($stmt->rowCount() > 0) {
        send_response(false, "This phone number is already registered.");
    }

    // 2. Handle File Uploads
    $digital_id_path = "";
    $license_path = null;

    // Process Digital ID
    if(isset($_FILES['digital_id']) && $_FILES['digital_id']['error'] === UPLOAD_ERR_OK) {
        $file_extension = pathinfo($_FILES["digital_id"]["name"], PATHINFO_EXTENSION);
        $new_filename = uniqid('id_') . '.' . $file_extension;
        $target_file = $upload_dir . $new_filename;

        if (move_uploaded_file($_FILES["digital_id"]["tmp_name"], $target_file)) {
            $digital_id_path = 'uploads/' . $new_filename;
        } else {
            send_response(false, "Failed to upload Digital ID.");
        }
    } else {
        send_response(false, "Digital ID is required.");
    }

    // Process License (Farmer/Trader only)
    if ($role === 'farmer' || $role === 'trader') {
        if(isset($_FILES['license']) && $_FILES['license']['error'] === UPLOAD_ERR_OK) {
            $file_extension = pathinfo($_FILES["license"]["name"], PATHINFO_EXTENSION);
            $new_filename = uniqid('license_') . '.' . $file_extension;
            $target_file = $upload_dir . $new_filename;

            if (move_uploaded_file($_FILES["license"]["tmp_name"], $target_file)) {
                $license_path = 'uploads/' . $new_filename;
            } else {
                send_response(false, "Failed to upload License.");
            }
        } else {
            send_response(false, "License document is required for your role.");
        }
    }

    // 3. Hash Password
    $password_hash = password_hash($password, PASSWORD_BCRYPT);

    // 4. Insert into Database
    $sql = "INSERT INTO users (full_name, phone_number, email, password_hash, role, region, zone, wereda, bank_name, account_number, car_plate_number, digital_id_path, license_path, status) 
            VALUES (:full_name, :phone, :email, :pass, :role, :region, :zone, :wereda, :bank_name, :acc_num, :car_plate, :digital_id, :license, 'pending')";
    
    $stmt = $conn->prepare($sql);
    
    // Bind parameters
    $stmt->bindParam(':full_name', $full_name);
    $stmt->bindParam(':phone', $phone_number);
    $stmt->bindParam(':email', $email);
    $stmt->bindParam(':pass', $password_hash);
    $stmt->bindParam(':role', $role);
    $stmt->bindParam(':region', $region);
    $stmt->bindParam(':zone', $zone);
    $stmt->bindParam(':wereda', $wereda);
    $stmt->bindParam(':bank_name', $bank_name);
    $stmt->bindParam(':acc_num', $account_number);
    $stmt->bindParam(':car_plate', $car_plate_number);
    $stmt->bindParam(':digital_id', $digital_id_path);
    $stmt->bindParam(':license', $license_path);

    if ($stmt->execute()) {
        send_response(true, "Registration successful. Please wait for admin approval.", [
            "user_id" => $conn->lastInsertId(),
            "role" => $role,
            "status" => "pending"
        ]);
    } else {
        send_response(false, "Failed to register user. Database error.");
    }

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
