<?php
// server/update_status.php
// Sets controller_status.run back to 0. Call this after a move is completed
// (from the app or from the microcontroller).
header('Content-Type: application/json');

$host = 'localhost';
$db   = 'robot_arm';
$user = '';
$pass = '';
$dsn  = "mysql:host=$host;dbname=$db;charset=utf8mb4";

try {
    $pdo = new PDO($dsn, $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    ]);

    $stmt = $pdo->prepare('UPDATE controller_status SET run = 0 WHERE id = 1');
    $stmt->execute();

    echo json_encode(['ok' => true]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(['ok' => false, 'error' => $e->getMessage()]);
}
