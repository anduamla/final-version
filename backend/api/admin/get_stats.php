<?php
// get_stats.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

try {
    global $conn;

    // Total Users
    $stmt = $conn->query("SELECT COUNT(*) as total FROM users");
    $total_users = $stmt->fetchColumn();

    // Pending Approval
    $stmt = $conn->query("SELECT COUNT(*) as total FROM users WHERE status = 'pending'");
    $pending_approval = $stmt->fetchColumn();

    // Active Traders
    $stmt = $conn->query("SELECT COUNT(*) as total FROM users WHERE role = 'trader' AND status = 'approved'");
    $active_trades = $stmt->fetchColumn();

    send_response(true, "Admin stats fetched successfully.", [
        "total_users" => (int)$total_users,
        "pending_approval" => (int)$pending_approval,
        "active_trades" => (int)$active_trades
    ]);

} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
