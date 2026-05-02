<?php
require_once '../common/functions.php';

header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(["success" => false, "message" => "Method not allowed"]);
    exit;
}

$user_id = $_POST['user_id'] ?? 0;

if (!$user_id) {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "Missing user ID"]);
    exit;
}

if (!isset($_FILES['profile_image']) || $_FILES['profile_image']['error'] !== UPLOAD_ERR_OK) {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "No image uploaded or upload error"]);
    exit;
}

// Ensure uploads directory exists
$upload_dir = '../../uploads/';
if (!is_dir($upload_dir)) {
    mkdir($upload_dir, 0755, true);
}

// Generate unique filename
$file_ext = strtolower(pathinfo($_FILES['profile_image']['name'], PATHINFO_EXTENSION));
$allowed_exts = ['jpg', 'jpeg', 'png', 'gif'];

if (!in_array($file_ext, $allowed_exts)) {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "Invalid file format"]);
    exit;
}

$filename = uniqid('profile_') . '.' . $file_ext;
$target_path = $upload_dir . $filename;

if (!move_uploaded_file($_FILES['profile_image']['tmp_name'], $target_path)) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Failed to save uploaded file"]);
    exit;
}

// Relative path for database
$db_path = 'uploads/' . $filename;

$conn = get_db_connection();

try {
    // We are replacing digital_id_path as requested since it acts as the profile picture
    $stmt = $conn->prepare("UPDATE users SET digital_id_path = ? WHERE id = ?");
    $stmt->bind_param("si", $db_path, $user_id);
    
    if ($stmt->execute()) {
        echo json_encode([
            "success" => true, 
            "message" => "Profile image updated successfully",
            "image_path" => $db_path
        ]);
    } else {
        http_response_code(500);
        echo json_encode(["success" => false, "message" => "Failed to update database"]);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Database error: " . $e->getMessage()]);
}

$conn->close();
?>
