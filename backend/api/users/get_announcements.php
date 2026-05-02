<?php
// get_announcements.php
require_once '../../config/db_connect.php';
require_once '../common/functions.php';

set_json_headers();

try {
    $user_id = isset($_GET['user_id']) ? intval($_GET['user_id']) : 0;
    
    global $conn;

    // Fetch all announcements and check if they've been seen by this user
    $sql = "SELECT a.*, 
            CASE WHEN s.announcement_id IS NOT NULL THEN 1 ELSE 0 END as is_seen
            FROM announcements a
            LEFT JOIN announcements_seen s ON a.id = s.announcement_id AND s.user_id = ?
            ORDER BY a.created_at DESC";
    
    $stmt = $conn->prepare($sql);
    $stmt->execute([$user_id]);
    $announcements = $stmt->fetchAll();

    send_response(true, "Announcements fetched successfully.", $announcements);
} catch (PDOException $e) {
    send_response(false, "Server Error: " . $e->getMessage());
}
?>
