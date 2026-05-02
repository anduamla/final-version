<?php
// create_announcements_table.php
require_once '../../config/db_connect.php';

try {
    // 1. Create announcements table
    $sql1 = "CREATE TABLE IF NOT EXISTS announcements (
        id INT AUTO_INCREMENT PRIMARY KEY,
        message TEXT NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8;";

    $conn->exec($sql1);
    echo "Table 'announcements' created successfully.<br>";

    // 2. Create announcements_seen table
    $sql2 = "CREATE TABLE IF NOT EXISTS announcements_seen (
        user_id INT NOT NULL,
        announcement_id INT NOT NULL,
        seen_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (user_id, announcement_id),
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (announcement_id) REFERENCES announcements(id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8;";

    $conn->exec($sql2);
    echo "Table 'announcements_seen' created successfully.";
} catch (PDOException $e) {
    echo "Error creating tables: " . $e->getMessage();
}
?>
