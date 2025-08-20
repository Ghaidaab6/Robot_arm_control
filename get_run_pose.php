<?php
// server/get_run_pose.php
// Returns JSON with the run flag and the pose to execute when run=1.
header('Content-Type: application/json');

$host = 'localhost';
$db   = 'robot_arm';
$user = '';
$pass = '';
$dsn  = "mysql:host=$host;dbname=$db;charset=utf8mb4";

try {
    $pdo = new PDO($dsn, $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);

    // Always 1 row in controller_status
    $st = $pdo->query('SELECT run, pose_id FROM controller_status WHERE id = 1 LIMIT 1');
    $status = $st->fetch();

    if (!$status) {
        echo json_encode(['run' => 0, 'pose' => null, 'error' => 'no status row']);
        exit;
    }

    if ((int)$status['run'] !== 1) {
        echo json_encode(['run' => 0, 'pose' => null]);
   