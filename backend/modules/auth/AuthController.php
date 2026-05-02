<?php
// modules/auth/AuthController.php
require_once __DIR__ . '/../../core/Controller.php';
require_once __DIR__ . '/../../core/Database.php';

class AuthController extends Controller {
    private $db;

    public function __construct() {
        $this->db = Database::getInstance();
    }

    public function login() {
        $data = $this->getPostData();
        $phone = $data['phone_number'] ?? '';
        $pass = $data['password'] ?? '';

        if (empty($phone) || empty($pass)) {
            $this->jsonResponse(false, "Phone and password required");
        }

        $stmt = $this->db->prepare("SELECT * FROM users WHERE phone_number = ? LIMIT 1");
        $stmt->execute([$phone]);
        $user = $stmt->fetch();

        if ($user && password_verify($pass, $user['password_hash'])) {
            if ($user['status'] !== 'approved') {
                $this->jsonResponse(false, "Account " . $user['status'], ['status' => $user['status']]);
            }

            unset($user['password_hash']);
            $this->jsonResponse(true, "Login successful", ['user' => $user, 'token' => bin2hex(random_bytes(16))]);
        } else {
            $this->jsonResponse(false, "Invalid credentials");
        }
    }

    public function register() {
        // Logic from register.php will go here
        $this->jsonResponse(true, "Register endpoint ready (Modular)");
    }
}
?>
