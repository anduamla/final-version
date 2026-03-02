<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

require_once '../../config/db_connect.php';

try {
    // Fetch products along with owner info, using owner's region/zone
    $query = "SELECT p.*, u.full_name as owner_name, u.phone_number as owner_phone, 
                     u.region as owner_region, u.zone as owner_zone 
              FROM products p 
              JOIN users u ON p.user_id = u.id 
              WHERE p.status = 'available' 
              ORDER BY p.created_at DESC";
    
    $stmt = $conn->prepare($query);
    $stmt->execute();
    $products = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Format products for Flutter (adding owner nested object)
    $formatted_products = [];
    foreach ($products as $row) {
        $p = $row;
        // Override product location with owner location as requested
        $p['region'] = $row['owner_region'];
        $p['zone'] = $row['owner_zone'];
        
        $p['owner'] = [
            'id' => $row['user_id'],
            'full_name' => $row['owner_name'],
            'phone_number' => $row['owner_phone'],
            'role' => 'farmer' 
        ];
        unset($p['owner_name']);
        unset($p['owner_phone']);
        unset($p['owner_region']);
        unset($p['owner_zone']);
        $formatted_products[] = $p;
    }

    echo json_encode([
        "success" => true,
        "data" => $formatted_products
    ]);

} catch (PDOException $e) {
    echo json_encode([
        "success" => false,
        "message" => "Error: " . $e->getMessage()
    ]);
}
?>
