<?php
require_once '../common/functions.php';
set_json_headers();

require_once '../../config/db_connect.php';

// File upload directory
$upload_dir = "../../uploads/payments/";
if (!is_dir($upload_dir)) {
    mkdir($upload_dir, 0777, true);
}

try {
    $buyer_id = $_POST['buyer_id'] ?? null;
    $seller_id = $_POST['seller_id'] ?? null;
    $product_id = $_POST['product_id'] ?? null;
    $quantity = $_POST['quantity'] ?? null;
    $total_price = $_POST['total_price'] ?? null;

    if (!$buyer_id || !$seller_id || !$product_id || !$quantity || !$total_price) {
        throw new Exception("Incomplete or invalid data for transaction");
    }

    if ($buyer_id == $seller_id) {
        throw new Exception("Buyer and seller cannot be the same user");
    }

    $image_path = null;
    if (isset($_FILES['screenshot'])) {
        $file_name = time() . "_" . $_FILES['screenshot']['name'];
        $target_file = $upload_dir . $file_name;
        if (move_uploaded_file($_FILES['screenshot']['tmp_name'], $target_file)) {
            $image_path = "uploads/payments/" . $file_name;
        }
    }

    // Start Transaction
    $conn->beginTransaction();

    // 1. Check product availability and amount
    $check_query = "SELECT quantity, status FROM products WHERE id = :id FOR UPDATE";
    $stmt = $conn->prepare($check_query);
    $stmt->execute([':id' => $product_id]);
    $product = $stmt->fetch();

    if (!$product || $product['status'] !== 'available' || $product['quantity'] < $quantity) {
        throw new Exception("Insufficient stock available or product no longer available");
    }

    // 2. Insert into transactions
    $insert_query = "INSERT INTO transactions (buyer_id, seller_id, product_id, quantity, total_price, payment_status, payment_screenshot) 
                     VALUES (:buyer, :seller, :product, :qty, :total, 'pending', :screenshot)";
    $stmt = $conn->prepare($insert_query);
    $stmt->execute([
        ':buyer' => $buyer_id,
        ':seller' => $seller_id,
        ':product' => $product_id,
        ':qty' => $quantity,
        ':total' => $total_price,
        ':screenshot' => $image_path
    ]);

    // 3. Update product inventory
    $update_query = "UPDATE products SET quantity = quantity - :qty 
                     WHERE id = :id";
    $stmt = $conn->prepare($update_query);
    $stmt->execute([
        ':qty' => $quantity,
        ':id' => $product_id
    ]);

    // 4. Update status if sold out
    $check_new_qty = "SELECT quantity FROM products WHERE id = :id";
    $stmt = $conn->prepare($check_new_qty);
    $stmt->execute([':id' => $product_id]);
    $new_qty = $stmt->fetchColumn();

    if ($new_qty <= 0) {
        $status_query = "UPDATE products SET status = 'sold_out' WHERE id = :id";
        $stmt = $conn->prepare($status_query);
        $stmt->execute([':id' => $product_id]);
    }

    // Commit Transaction
    $conn->commit();

    echo json_encode([
        "success" => true,
        "message" => "Order placed successfully. Payment screenshot saved.",
        "image_path" => $image_path
    ]);

} catch (Exception $e) {
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>
