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

// db_connect.php defines $conn
$db = $conn;

$data = json_decode(file_get_contents("php://input"));

try {
    if(!empty($data->product_id) && !empty($data->pickup_location) && !empty($data->dropoff_location)) {
        
        // In a real scenario, we'd get the requester_id from a session/token
        // For now we'll assume it's passed or mapped from the product owner
        $query = "SELECT user_id FROM products WHERE id = :product_id";
        $stmt = $db->prepare($query);
        $stmt->bindParam(':product_id', $data->product_id);
        $stmt->execute();
        $product = $stmt->fetch(PDO::FETCH_ASSOC);
        
        if(!$product) {
            http_response_code(404);
            echo json_encode(array("status" => "error", "message" => "Product not found."));
            exit;
        }

        $requester_id = $product['user_id'];
        $transaction_id = !empty($data->transaction_id) ? $data->transaction_id : null;
        $transporter_id = !empty($data->transporter_id) ? $data->transporter_id : null;

        $query = "INSERT INTO transport_requests 
                  SET requester_id = :requester_id, 
                      transporter_id = :transporter_id,
                      transaction_id = :transaction_id,
                      pickup_location = :pickup_location,
                      pickup_lat = :pickup_lat,
                      pickup_long = :pickup_long,
                      dropoff_location = :dropoff_location,
                      product_details = :product_details,
                      estimated_weight = :estimated_weight,
                      status = 'pending'";

        $stmt = $db->prepare($query);

        // Safely map optional values
        $plat = $data->pickup_lat ?? 0.0;
        $plong = $data->pickup_long ?? 0.0;
        $pd = $data->product_details ?? '';
        $offered_price = $data->offered_price ?? '';
        $ew = $data->estimated_weight ?? 0.0;

        if (!empty($offered_price)) {
            $pd = "Offered Price: " . $offered_price . " ETB | " . $pd;
        }

        $stmt->bindParam(':requester_id', $requester_id);
        $stmt->bindParam(':transporter_id', $transporter_id);
        $stmt->bindParam(':transaction_id', $transaction_id);
        $stmt->bindParam(':pickup_location', $data->pickup_location);
        $stmt->bindParam(':pickup_lat', $plat);
        $stmt->bindParam(':pickup_long', $plong);
        $stmt->bindParam(':dropoff_location', $data->dropoff_location);
        $stmt->bindParam(':product_details', $pd);
        $stmt->bindParam(':estimated_weight', $ew);

        if($stmt->execute()) {
            // Update transaction delivery_status to 'processing' if transaction_id provided
            if ($transaction_id) {
                $updateQuery = "UPDATE transactions SET delivery_status = 'processing' WHERE id = :transaction_id";
                $updateStmt = $db->prepare($updateQuery);
                $updateStmt->bindParam(':transaction_id', $transaction_id);
                $updateStmt->execute();
            }

            http_response_code(201);
            echo json_encode(array("status" => "success", "message" => "Transport request created.", "id" => $db->lastInsertId()));
        } else {
            http_response_code(500);
            echo json_encode(array("status" => "error", "message" => "Unable to create transport request."));
        }
    } else {
        http_response_code(400);
        echo json_encode(array("status" => "error", "message" => "Incomplete data."));
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(array("status" => "error", "message" => "Server Error: " . $e->getMessage()));
}
?>
