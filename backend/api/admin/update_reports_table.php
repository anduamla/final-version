<?php
// update_reports_table.php
require_once '../../config/db_connect.php';

try {
    $sql = "ALTER TABLE reports ADD COLUMN is_read TINYINT(1) DEFAULT 0 AFTER message;";

    $conn->exec($sql);
    echo "Column 'is_read' added successfully to 'reports' table.";
} catch (PDOException $e) {
    echo "Error updating table: " . $e->getMessage();
}
?>
