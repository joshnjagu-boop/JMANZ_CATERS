<?php
require 'config.php';

$userId = (int)($_GET['user_id'] ?? 0);
if ($userId <= 0) {
    http_response_code(422);
    echo json_encode(['success' => false, 'message' => 'Missing user']);
    exit;
}

$stmt = $pdo->prepare('SELECT id, event_date, venue, guests, total, status, created_at FROM orders WHERE user_id = ? ORDER BY created_at DESC, id DESC');
$stmt->execute([$userId]);
$orders = $stmt->fetchAll();

if ($orders) {
    $ids = array_column($orders, 'id');
    $in  = implode(',', array_fill(0, count($ids), '?'));
    $q = $pdo->prepare("SELECT oi.order_id, oi.quantity, oi.price, m.name, m.image
                        FROM order_items oi
                        JOIN menu_items m ON m.id = oi.menu_item_id
                        WHERE oi.order_id IN ($in)");
    $q->execute($ids);

    $byOrder = [];
    foreach ($q->fetchAll() as $row) {
        $byOrder[$row['order_id']][] = [
            'name' => $row['name'],
            'quantity' => (int)$row['quantity'],
            'price' => (float)$row['price'],
            'image_url' => base_url() . '/uploads/' . $row['image'],
        ];
    }
    foreach ($orders as &$order) {
        $order['items'] = $byOrder[$order['id']] ?? [];
    }
}

echo json_encode(['success' => true, 'orders' => $orders]);
