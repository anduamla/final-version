<?php
// core/Controller.php

class Controller {
    protected function jsonResponse($success, $message, $data = null) {
        header('Content-Type: application/json');
        echo json_encode([
            'success' => $success,
            'message' => $message,
            'data' => $data
        ]);
        exit;
    }

    protected function getPostData() {
        $json = file_get_contents('php://input');
        return json_decode($json, true) ?? $_POST;
    }
}
?>
