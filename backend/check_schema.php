<?php
include_once 'config/db_connect.php';

try {
    $stmt = $conn->query("DESCRIBE transactions");
    $columns = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    foreach ($columns as $column) {
        echo $column['Field'] . " - " . $column['Type'] . "\n";
    }

    echo "\n\nFirst transaction:\n";
    $stmt2 = $conn->query("SELECT * FROM transactions LIMIT 1");
    print_r($stmt2->fetch(PDO::FETCH_ASSOC));

} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
}
?>
