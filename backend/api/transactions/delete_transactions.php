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
    if (!isset($data->user_id) || !isset($data->role) || !isset($data->date)) {
        throw new Exception("Incomplete data: user_id, role, and date are required.");
    }

    $user_id = $data->user_id;
    $role = $data->role;
    $date = $data->date; // Expected format: YYYY-MM-DD

    if ($role === 'seller') {
        $query = "DELETE FROM transactions 
                  WHERE seller_id = :user_id 
                  AND DATE(transaction_date) = :date";
    } else {
        $query = "DELETE FROM transactions 
                  WHERE buyer_id = :user_id 
                  AND DATE(transaction_date) = :date";
    }

    $stmt = $conn->prepare($query);
    $stmt->execute([
        ':user_id' => $user_id,
        ':date' => $date
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Transactions for $date deleted successfully."
    ]);

} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
?>
