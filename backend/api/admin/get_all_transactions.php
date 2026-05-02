<?php
// get_all_transactions.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

try {
    global $conn;

    $sql = "SELECT 
                t.*, 
                p.name as product_name,
                b.full_name as buyer_name,
                s.full_name as seller_name
            FROM transactions t
            LEFT JOIN products p ON t.product_id = p.id
            LEFT JOIN users b ON t.buyer_id = b.id
            LEFT JOIN users s ON t.seller_id = s.id
            ORDER BY t.transaction_date DESC";

    $stmt = $conn->prepare($sql);
    $stmt->execute();
    $transactions = $stmt->fetchAll();

    send_response(true, "All transactions fetched successfully.", $transactions);

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>

