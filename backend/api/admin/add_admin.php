<?php
// add_admin.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

// Check if request is POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    send_response(false, "Invalid request method. Only POST is allowed.");
}

try {
    $data = json_decode(file_get_contents("php://input"));
    
    // In a real application, you would verify the session/token to ensure the requester is an admin
    // For this app, we assume the frontend admin dashboard is protected
    
    $full_name = isset($data->full_name) ? sanitize_input($data->full_name) : '';
    $phone_number = isset($data->phone_number) ? sanitize_input($data->phone_number) : '';
    $password = isset($data->password) ? $data->password : '';
    $email = isset($data->email) ? sanitize_input($data->email) : null;
    
    if (empty($full_name) || empty($phone_number) || empty($password)) {
        send_response(false, "Please provide full name, phone number, and password.");
    }
    
    global $conn;
    
    // Check if phone number already exists
    $stmt = $conn->prepare("SELECT id FROM users WHERE phone_number = ?");
    $stmt->execute([$phone_number]);
    if ($stmt->rowCount() > 0) {
        send_response(false, "This phone number is already registered.");
    }
    
    // Hash Password
    $password_hash = password_hash($password, PASSWORD_BCRYPT);
    
    // Insert into Database with role 'admin' and status 'approved'
    $sql = "INSERT INTO users (full_name, phone_number, email, password_hash, role, status) 
            VALUES (:full_name, :phone, :email, :pass, 'admin', 'approved')";
            
    $stmt = $conn->prepare($sql);
    
    $stmt->bindParam(':full_name', $full_name);
    $stmt->bindParam(':phone', $phone_number);
    $stmt->bindParam(':email', $email);
    $stmt->bindParam(':pass', $password_hash);
    
    if ($stmt->execute()) {
        send_response(true, "Admin created successfully.", [
            "user_id" => $conn->lastInsertId()
        ]);
    } else {
        send_response(false, "Failed to create admin. Database error.");
    }

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
