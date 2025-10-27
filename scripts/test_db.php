<?php
require_once __DIR__ . '/../public/index.php'; 
use BrasilPag\Config\DatabaseConnection;

try {
    $pdo = DatabaseConnection::getInstance();
    $stmt = $pdo->query("SELECT COUNT(*) as total FROM estados");
    $row = $stmt->fetch();
    echo "Conexão OK — estados: " . ($row['total'] ?? 0);
} catch (Exception $e) {
    echo "Erro: " . $e->getMessage();
}
