<?php
require_once '../common/functions.php';
set_json_headers();

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once '../../config/db_connect.php';

$data = json_decode(file_get_contents("php://input"));

try {
    // Improved validation: ensure all required fields are present and valid
    if (!isset($data->buyer_id) || !isset($data->seller_id) || !isset($data->product_id) || 
        !isset($data->quantity) || !isset($data->total_price) || 
        $data->quantity <= 0) {
        throw new Exception("Incomplete or invalid data for transaction");
    }

    if ($data->buyer_id == $data->seller_id) {
        throw new Exception("Buyer and seller cannot be the same user");
    }

    // Start Transaction
    $conn->beginTransaction();

    // 1. Check product availability and amount
    $check_query = "SELECT quantity, status FROM products WHERE id = :id FOR UPDATE";
    $stmt = $conn->prepare($check_query);
    $stmt->execute([':id' => $data->product_id]);
    $product = $stmt->fetch();

    if (!$product || $product['status'] !== 'available' || $product['quantity'] < $data->quantity) {
        throw new Exception("Insufficient stock available or product no longer available");
    }

    // 2. Insert into transactions
    $insert_query = "INSERT INTO transactions (buyer_id, seller_id, product_id, quantity, total_price, payment_status) 
                     VALUES (:buyer, :seller, :product, :qty, :total, 'pending')";
    $stmt = $conn->prepare($insert_query);
    $stmt->execute([
        ':buyer' => $data->buyer_id,
        ':seller' => $data->seller_id,
        ':product' => $data->product_id,
        ':qty' => $data->quantity,
        ':total' => $data->total_price
    ]);

    // 3. Update product inventory
    $update_query = "UPDATE products SET quantity = quantity - :qty 
                     WHERE id = :id";
    $stmt = $conn->prepare($update_query);
    $stmt->execute([
        ':qty' => $data->quantity,
        ':id' => $data->product_id
    ]);

    // 4. Update status if sold out
    $check_new_qty = "SELECT quantity FROM products WHERE id = :id";
    $stmt = $conn->prepare($check_new_qty);
    $stmt->execute([':id' => $data->product_id]);
    $new_qty = $stmt->fetchColumn();

    if ($new_qty <= 0) {
        $status_query = "UPDATE products SET status = 'sold_out' WHERE id = :id";
        $stmt = $conn->prepare($status_query);
        $stmt->execute([':id' => $data->product_id]);
    }

    // Commit Transaction
    $conn->commit();

    echo json_encode([
        "success" => true,
        "message" => "Order placed successfully. Inventory updated."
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
