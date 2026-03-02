<?php
require_once '../common/functions.php';
set_json_headers();

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once '../../config/db_connect.php';

try {
    $region = $_GET['region'] ?? null;
    $zone = $_GET['zone'] ?? null;

    $query = "SELECT id, full_name, phone_number, email, region, zone, car_plate_number 
              FROM users 
              WHERE role = 'transporter' AND status = 'approved'";
    
    $params = [];
    if ($region) {
        $query .= " AND region = :region";
        $params[':region'] = $region;
    }
    if ($zone) {
        $query .= " AND zone LIKE :zone";
        $params[':zone'] = "%$zone%";
    }

    $query .= " ORDER BY full_name ASC";

    $stmt = $conn->prepare($query);
    $stmt->execute($params);
    $transporters = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "data" => $transporters
    ]);

} catch (PDOException $e) {
    echo json_encode([
        "success" => false,
        "message" => "Database error: " . $e->getMessage()
    ]);
}
?>
