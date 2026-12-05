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
$name     = trim($data['name'] ?? '');
$email    = strtolower(trim($data['email'] ?? ''));
$phone    = trim($data['phone'] ?? '');
$password = $data['password'] ?? '';

if ($name === '' || $email === '' || $phone === '' || $password === '') {
    fail(422, 'All fields are required');
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    fail(422, 'Enter a valid email address');
}
if (!preg_match('/^(\+?254|0)[17]\d{8}$/', $phone)) {
    fail(422, 'Enter a valid Kenyan phone number');
}
if (strlen($password) < 6) {
    fail(422, 'Password must be at least 6 characters');
}

$check = $pdo->prepare('SELECT id FROM users WHERE email = ?');
$check->execute([$email]);
if ($check->fetch()) {
    fail(409, 'An account with this email already exists');
}

$hash = password_hash($password, PASSWORD_DEFAULT);
$stmt = $pdo->prepare('INSERT INTO users (name, email, phone, password_hash) VALUES (?, ?, ?, ?)');
$stmt->execute([$name, $email, $phone, $hash]);

http_response_code(201);
echo json_encode([
    'success' => true,
    'message' => 'Account created successfully',
    'user' => [
        'id' => (int)$pdo->lastInsertId(),
        'name' => $name,
        'email' => $email,
        'phone' => $phone,
        'role' => 'customer'
    ]
]);