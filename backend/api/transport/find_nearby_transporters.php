<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../../config/db_connect.php';

try {
    $db = $conn;
    $data = json_decode(file_get_contents("php://input"));

    if(!empty($data->requester_id)) {
        $requester_id = $data->requester_id;

        // Get requester's region and zone
        $reqQuery = "SELECT region, zone FROM users WHERE id = :requester_id";
        $reqStmt = $db->prepare($reqQuery);
        $reqStmt->execute(['requester_id' => $requester_id]);
        $requester = $reqStmt->fetch(PDO::FETCH_ASSOC);

        if (!$requester) {
            http_response_code(404);
            echo json_encode(array("status" => "error", "message" => "Requester not found."));
            exit;
        }

        $region = $requester['region'];
        $zone = $requester['zone'];

        // Find transporters in the same region and zone
        $query = "SELECT id, full_name, phone_number, region, zone, car_plate_number
                  FROM users 
                  WHERE role = 'transporter' AND status = 'approved' 
                  AND region = :region AND zone = :zone";

        $stmt = $db->prepare($query);
        $stmt->execute(['region' => $region, 'zone' => $zone]);

        $transporters = array();
        while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
            $transporters[] = $row;
        }
        
        echo json_encode(array("status" => "success", "data" => $transporters));
    } else {
        http_response_code(400);
        echo json_encode(array("status" => "error", "message" => "Requester ID is required."));
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(array("status" => "error", "message" => "Server Error: " . $e->getMessage()));
}
?>
