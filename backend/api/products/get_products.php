<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

require_once '../../config/db_connect.php';

$user_id = $_GET['user_id'] ?? 0;

try {
    // Fetch products along with owner info, using owner's region/zone
    // Also include counts for likes and comments, and whether the current user liked it
    $query = "SELECT p.*, u.full_name as owner_name, u.phone_number as owner_phone, 
                     u.region as owner_region, u.zone as owner_zone,
                     u.bank_name as owner_bank, u.account_number as owner_account,
                     (SELECT COUNT(*) FROM product_likes WHERE product_id = p.id) as likes_count,
                     (SELECT COUNT(*) FROM product_comments WHERE product_id = p.id) as comments_count,
                     (SELECT COUNT(*) FROM product_likes WHERE product_id = p.id AND user_id = :current_user_id) as is_liked
              FROM products p 
              JOIN users u ON p.user_id = u.id 
              WHERE p.status = 'available' 
              ORDER BY p.created_at DESC";
    
    $stmt = $conn->prepare($query);
    $stmt->execute([':current_user_id' => $user_id]);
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
            'bank_name' => $row['owner_bank'],
            'account_number' => $row['owner_account'],
            'role' => 'farmer' 
        ];
        unset($p['owner_name']);
        unset($p['owner_phone']);
        unset($p['owner_region']);
        unset($p['owner_zone']);
        unset($p['owner_bank']);
        unset($p['owner_account']);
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
