<?php
// fix_admin_login.php
// Run this once to ensure all admins are approved and can login.
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

try {
    global $conn;
    $stmt = $conn->prepare("UPDATE users SET status = 'approved' WHERE role = 'admin'");
    $stmt->execute();
    
    send_response(true, "All admin accounts have been set to 'approved' status.");
} catch (PDOException $e) {
    send_response(false, "Error: " . $e->getMessage());
}
?>
