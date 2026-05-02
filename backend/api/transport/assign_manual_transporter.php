<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

include_once '../../config/db_connect.php';

// db_connect.php creates a $conn PDO object
$db = $conn;

$data = json_decode(file_get_contents("php://input"));

try {
    if(!empty($data->transaction_id)) {
        
        // Find product to get requester (seller_id)
        $query = "SELECT t.seller_id, t.product_id FROM transactions t WHERE t.id = :transaction_id";
        $stmt = $db->prepare($query);
        $stmt->execute([':transaction_id' => $data->transaction_id]);
        $transaction = $stmt->fetch(PDO::FETCH_ASSOC);
        
        if(!$transaction) {
            http_response_code(404);
            echo json_encode(array("status" => "error", "message" => "Transaction not found."));
            exit;
        }

        $requester_id = $transaction['seller_id'];
        $product_id = $transaction['product_id'];

        $t_phone = $data->transporter_phone ?? '';
        $t_name = $data->transporter_name ?? '';
        $t_plate = $data->transporter_plate ?? '';

        if(empty($t_phone) && empty($t_name) && empty($t_plate)) {
            http_response_code(400);
            echo json_encode(array("status" => "error", "message" => "Provide at least a name, phone, or plate number."));
            exit;
        }

        // Try to find transporter by phone, name, or plate
        $stmt = $db->prepare("SELECT id FROM users WHERE role = 'transporter' AND (phone_number = :phone OR full_name LIKE :name OR car_plate_number = :plate) LIMIT 1");
        $name_param = '%' . $t_name . '%';
        $stmt->execute([
            ':phone' => $t_phone,
            ':name' => $name_param,
            ':plate' => $t_plate
        ]);
        $transporterUser = $stmt->fetch(PDO::FETCH_ASSOC);
        $transporter_id = $transporterUser ? $transporterUser['id'] : null;

        // INSERT into transport_requests
        $query = "INSERT INTO transport_requests 
                  SET requester_id = :requester_id, 
                      transporter_id = :transporter_id,
                      transaction_id = :transaction_id,
                      pickup_location = :pickup_location,
                      dropoff_location = :dropoff_location,
                      product_details = :product_details,
                      status = 'pending'";

        $stmt = $db->prepare($query);
        $pl = 'Manual Assignment';
        $dl = 'Buyer Address';
        $pd = 'Manual Assignment Details: ' . $t_name . ' / ' . $t_plate . ' / ' . $t_phone;
        
        $stmt->bindParam(':requester_id', $requester_id);
        $stmt->bindParam(':transporter_id', $transporter_id);
        $stmt->bindParam(':transaction_id', $data->transaction_id);
        $stmt->bindParam(':pickup_location', $pl);
        $stmt->bindParam(':dropoff_location', $dl);
        $stmt->bindParam(':product_details', $pd);

        if($stmt->execute()) {
            // Update transaction status to processing
            $updateQuery = "UPDATE transactions SET delivery_status = 'processing' WHERE id = :transaction_id";
            $updateStmt = $db->prepare($updateQuery);
            $updateStmt->bindParam(':transaction_id', $data->transaction_id);
            $updateStmt->execute();

            // Mark as paid
            $updatePayment = "UPDATE transactions SET payment_status = 'paid' WHERE id = :transaction_id";
            $payStmt = $db->prepare($updatePayment);
            $payStmt->bindParam(':transaction_id', $data->transaction_id);
            $payStmt->execute();

            http_response_code(201);
            echo json_encode(array(
                "status" => "success", 
                "message" => "Transporter manually assigned.", 
                "transporter_id" => $transporter_id
            ));
        } else {
            http_response_code(500);
            echo json_encode(array("status" => "error", "message" => "Unable to create transport request."));
        }
    } else {
        http_response_code(400);
        echo json_encode(array("status" => "error", "message" => "Incomplete data. Provide transaction_id."));
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(array("status" => "error", "message" => "Server Error: " . $e->getMessage()));
}
?>
