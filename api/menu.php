<?php
require 'config.php';

$stmt = $pdo->query("SELECT id, name, description, price, category, image, is_featured
                     FROM menu_items WHERE is_available = 1 ORDER BY category, name");
$items = $stmt->fetchAll();

foreach ($items as &$item) {
    $item['image_url'] = base_url() . '/uploads/' . $item['image'];
}

echo json_encode(['success' => true, 'items' => $items]);