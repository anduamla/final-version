<?php
require_once 'c:\xampp\htdocs\Final_project\mobile_app\backend\config\db_connect.php';

global $conn;

try {
    $conn->exec("ALTER TABLE users ADD COLUMN wereda VARCHAR(100) DEFAULT NULL;");
    echo "Successfully added wereda column";
} catch (PDOException $e) {
    echo "Error: " . $e->getMessage();
}
?>
