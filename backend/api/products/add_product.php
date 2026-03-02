<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

require_once '../../config/db_connect.php';

// File upload directory
$upload_dir = "../../uploads/products/";
if (!is_dir($upload_dir)) {
    mkdir($upload_dir, 0777, true);
}

try {
    $user_id = $_POST['user_id'] ?? null;
    $name = $_POST['name'] ?? null;
    $category = $_POST['category'] ?? null;
    $price = $_POST['price'] ?? null;
    $quantity = $_POST['quantity'] ?? null;
    $unit = $_POST['unit'] ?? 'kg';
    $description = $_POST['description'] ?? null;
    $region = $_POST['region'] ?? null;
    $zone = $_POST['zone'] ?? null;

    if (!$user_id || !$name || !$price || !$quantity) {
        throw new Exception("Missing required fields");
    }

    $image_path = null;
    if (isset($_FILES['image'])) {
        $file_name = time() . "_" . $_FILES['image']['name'];
        $target_file = $upload_dir . $file_name;
        if (move_uploaded_file($_FILES['image']['tmp_name'], $target_file)) {
            $image_path = "uploads/products/" . $file_name;
        }
    }

    $query = "INSERT INTO products (user_id, name, category, price, quantity, unit, description, image_path, region, zone) 
              VALUES (:user_id, :name, :category, :price, :quantity, :unit, :description, :image_path, :region, :zone)";
    
    $stmt = $conn->prepare($query);
    $stmt->execute([
        ':user_id' => $user_id,
        ':name' => $name,
        ':category' => $category,
        ':price' => $price,
        ':quantity' => $quantity,
        ':unit' => $unit,
        ':description' => $description,
        ':image_path' => $image_path,
        ':region' => $region,
        ':zone' => $zone
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Product added successfully"
    ]);

} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>
