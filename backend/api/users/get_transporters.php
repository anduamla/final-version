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
    $search_zone = $_GET['zone'] ?? null;
    $user_wereda = $_GET['user_wereda'] ?? '';
    $user_zone = $_GET['user_zone'] ?? '';
    $user_region = $_GET['user_region'] ?? '';

    $query = "SELECT id, full_name, phone_number, email, region, zone, wereda, car_plate_number 
              FROM users 
              WHERE role = 'transporter' AND status = 'approved'";
    
    $params = [];
    if ($region) {
        $query .= " AND region = :region";
        $params[':region'] = $region;
    }
    if ($search_zone) {
        $query .= " AND zone LIKE :search_zone";
        $params[':search_zone'] = "%$search_zone%";
    }

    $query .= " ORDER BY 
                (CASE WHEN wereda = :user_wereda AND wereda != '' THEN 3 ELSE 0 END +
                 CASE WHEN zone = :user_zone AND zone != '' THEN 2 ELSE 0 END +
                 CASE WHEN region = :user_region AND region != '' THEN 1 ELSE 0 END) DESC,
                full_name ASC";
                
    $params[':user_wereda'] = $user_wereda;
    $params[':user_zone'] = $user_zone;
    $params[':user_region'] = $user_region;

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
