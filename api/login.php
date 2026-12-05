<?php
require 'config.php';

function fail($code, $message) {
    http_response_code($code);
    echo json_encode(['success' => false, 'message' => $message]);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    fail(405, 'Use POST');
}

$data     = json_decode(file_get_contents('php://input'), true) ?? [];
$email    = strtolower(trim($data['email'] ?? ''));
$password = $data['password'] ?? '';

if ($email === '' || $password === '') {
    fail(422, 'Email and password are required');
}

$stmt = $pdo->prepare('SELECT id, name, email, phone, role, password_hash FROM users WHERE email = ?');
$stmt->execute([$email]);
$user = $stmt->fetch();

if (!$user || !password_verify($password, $user['password_hash'])) {
    fail(401, 'Incorrect email or password');
}

unset($user['password_hash']);
echo json_encode(['success' => true, 'message' => 'Login successful', 'user' => $user]);