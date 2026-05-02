<?php
// get_reports.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

try {
    global $conn;

    $sql = "SELECT r.*, u.full_name as user_name, u.role as user_role 
            FROM reports r 
            JOIN users u ON r.user_id = u.id 
            ORDER BY r.created_at ASC";
    
    $stmt = $conn->query($sql);
    $reports = $stmt->fetchAll();

    send_response(true, "Reports fetched successfully.", $reports);
} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
