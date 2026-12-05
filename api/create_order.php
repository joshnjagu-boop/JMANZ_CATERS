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

$data      = json_decode(file_get_contents('php://input'), true) ?? [];
$userId    = (int)($data['user_id'] ?? 0);
$eventDate = trim($data['event_date'] ?? '');
$venue     = trim($data['venue'] ?? '');
$guests    = (int)($data['guests'] ?? 0);
$items     = $data['items'] ?? [];

if ($userId <= 0) {
    fail(422, 'Missing user');
}

$date = DateTime::createFromFormat('Y-m-d', $eventDate);
if (!$date || $date->format('Y-m-d') !== $eventDate) {
    fail(422, 'Choose a valid event date');
}
if ($date <= new DateTime('today')) {
    fail(422, 'Event date must be at least tomorrow');
}
if (strlen($venue) < 3) {
    fail(422, 'Enter the event venue');
}
if ($guests < 1 || $guests > 5000) {
    fail(422, 'Guests must be between 1 and 5000');
}
if (!is_array($items) || count($items) === 0) {
    fail(422, 'Your cart is empty');
}

$check = $pdo->prepare('SELECT id FROM users WHERE id = ?');
$check->execute([$userId]);
if (!$check->fetch()) {
    fail(404, 'User not found');
}

// Merge quantities per dish.
$quantities = [];
foreach ($items as $item) {
    $id  = (int)($item['menu_item_id'] ?? 0);
    $qty = (int)($item['quantity'] ?? 0);
    if ($id <= 0 || $qty < 1 || $qty > 1000) {
        fail(422, 'Invalid item in cart');
    }
    $quantities[$id] = ($quantities[$id] ?? 0) + $qty;
}

// Real prices come from the database, never from the app.
$ids = array_keys($quantities);
$in  = implode(',', array_fill(0, count($ids), '?'));
$stmt = $pdo->prepare("SELECT id, price FROM menu_items WHERE is_available = 1 AND id IN ($in)");
$stmt->execute($ids);
$prices = [];
foreach ($stmt->fetchAll() as $row) {
    $prices[(int)$row['id']] = (float)$row['price'];
}
if (count($prices) !== count($ids)) {
    fail(422, 'One or more dishes are no longer available');
}

$total = 0;
foreach ($quantities as $id => $qty) {
    $total += $prices[$id] * $qty;
}

try {
    $pdo->beginTransaction();

    $insert = $pdo->prepare('INSERT INTO orders (user_id, event_date, venue, guests, total) VALUES (?, ?, ?, ?, ?)');
    $insert->execute([$userId, $eventDate, $venue, $guests, $total]);
    $orderId = (int)$pdo->lastInsertId();

    $line = $pdo->prepare('INSERT INTO order_items (order_id, menu_item_id, quantity, price) VALUES (?, ?, ?, ?)');
    foreach ($quantities as $id => $qty) {
        $line->execute([$orderId, $id, $qty, $prices[$id]]);
    }

    $pdo->commit();
} catch (Exception $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    fail(500, 'Could not save the order');
}

http_response_code(201);
echo json_encode([
    'success' => true,
    'message' => 'Order placed',
    'order' => [
        'id' => $orderId,
        'total' => $total,
        'status' => 'pending',
        'event_date' => $eventDate,
        'venue' => $venue,
        'guests' => $guests,
    ],
]);
