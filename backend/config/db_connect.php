<?php
// db_connect.php
// Database configuration
require_once 'config.php';

try {
    // Create a PDO instance using constants from config.php
    $conn = new PDO("mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=utf8", DB_USER, DB_PASS);
    
    // Set the PDO error mode to exception
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $conn->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);

} catch(PDOException $e) {
    // If there is an error with the connection, stop the script and display the error
    error_log("Connection failed: " . $e->getMessage());
    echo json_encode(array(
        "success" => false, 
        "message" => "Database Connection Failed"
    ));
    exit();
}
?>
