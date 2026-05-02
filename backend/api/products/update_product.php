<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require_once '../../config/db_connect.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $productId = $_POST['product_id'] ?? null;
    $userId = $_POST['user_id'] ?? null;
    $name = $_POST['name'] ?? null;
    $category = $_POST['category'] ?? null;
    $price = $_POST['price'] ?? null;
    $quantity = $_POST['quantity'] ?? null;
    $unit = $_POST['unit'] ?? null;
    $description = $_POST['description'] ?? null;

    if (!$productId || !$userId) {
        echo json_encode(['success' => false, 'message' => 'Missing required fields.']);
        exit;
    }

    try {
        // Build query dynamically
        $updates = [];
        $params = [];

        if ($name) { $updates[] = "name = ?"; $params[] = $name; }
        if ($category) { $updates[] = "category = ?"; $params[] = $category; }
        if ($price) { $updates[] = "price = ?"; $params[] = $price; }
        if ($quantity) { $updates[] = "quantity = ?"; $params[] = $quantity; }
        if ($unit) { $updates[] = "unit = ?"; $params[] = $unit; }
        if ($description !== null) { $updates[] = "description = ?"; $params[] = $description; }

        // Handle Image Update
        if (isset($_FILES['image']) && $_FILES['image']['error'] === 0) {
            $targetDir = "../../uploads/products/";
            if (!is_dir($targetDir)) mkdir($targetDir, 0777, true);
            
            $fileExtension = pathinfo($_FILES['image']['name'], PATHINFO_EXTENSION);
            $fileName = "product_" . time() . "_" . $productId . "." . $fileExtension;
            $targetPath = $targetDir . $fileName;

            if (move_uploaded_file($_FILES['image']['tmp_name'], $targetPath)) {
                $updates[] = "image_path = ?";
                $params[] = "uploads/products/" . $fileName;
            }
        }

        if (empty($updates)) {
            echo json_encode(['success' => false, 'message' => 'No fields to update.']);
            exit;
        }

        $sql = "UPDATE products SET " . implode(", ", $updates) . " WHERE id = ? AND user_id = ?";
        $params[] = $productId;
        $params[] = $userId;

        $stmt = $conn->prepare($sql);
        $stmt->execute($params);

        if ($stmt->rowCount() > 0) {
            echo json_encode(['success' => true, 'message' => 'Product updated successfully.']);
        } else {
            echo json_encode(['success' => false, 'message' => 'No changes made or product not found/unauthorized.']);
        }

    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => 'Database error: ' . $e->getMessage()]);
    }
} else {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
}
?>
