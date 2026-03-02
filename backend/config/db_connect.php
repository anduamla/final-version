<?php
// db_connect.php
// Database configuration
$host = "localhost";
$db_name = "an_agrimarket_db";
$username = "root"; // Default XAMPP username
$password = "";     // Default XAMPP password is empty

try {
    // Create a PDO instance
    $conn = new PDO("mysql:host=$host;dbname=$db_name;charset=utf8", $username, $password);
    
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
