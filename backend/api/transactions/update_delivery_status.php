<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

include_once '../../config/db_connect.php';

$db = $conn;
$data = json_decode(file_get_contents("php://input"));

try {
    if(!empty($data->transaction_id) && !empty($data->status)) {
        $transporter_id = $data->transporter_id ?? null;
        
        $query = "UPDATE transactions SET delivery_status = :status";
        if ($transporter_id !== null) {
            $query .= ", transporter_id = :transporter_id";
        }
        $query .= " WHERE id = :id";
        
        $stmt = $db->prepare($query);
        $stmt->bindParam(':status', $data->status);
        $stmt->bindParam(':id', $data->transaction_id);
        if ($transporter_id !== null) {
            $stmt->bindParam(':transporter_id', $transporter_id);
        }

        if($stmt->execute()) {
            http_response_code(200);
            echo json_encode(array("success" => true, "message" => "Order status updated to " . $data->status));
        } else {
            http_response_code(500);
            echo json_encode(array("success" => false, "message" => "Unable to update order status."));
        }
    } else {
        http_response_code(400);
        echo json_encode(array("success" => false, "message" => "Incomplete data. Provide transaction_id and status."));
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(array("success" => false, "message" => "Server Error: " . $e->getMessage()));
}
?>
