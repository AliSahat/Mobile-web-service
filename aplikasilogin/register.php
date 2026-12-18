<?php
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept');
header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

include 'koneksi.php';

$email = trim((string) ($_POST['email'] ?? ''));
$username = trim((string) ($_POST['username'] ?? ''));
$password = (string) ($_POST['password'] ?? '');
$role = strtolower(trim((string) ($_POST['role'] ?? 'user')));

if ($email === '' && $username === '' && $password === '') {
    $rawInput = file_get_contents('php://input');
    if ($rawInput !== false && $rawInput !== '') {
        $jsonBody = json_decode($rawInput, true);
        if (is_array($jsonBody)) {
            $email = trim((string) ($jsonBody['email'] ?? ''));
            $username = trim((string) ($jsonBody['username'] ?? ''));
            $password = (string) ($jsonBody['password'] ?? '');
            $role = strtolower(trim((string) ($jsonBody['role'] ?? 'user')));
        }
    }
}

if (!in_array($role, array('user', 'admin'), true)) {
    $role = 'user';
}

function respondJson(bool $status, string $message, array $result = array()): void
{
    echo json_encode(array(
        'status' => $status,
        'message' => $message,
        'result' => $result,
    ));
    exit;
}

if ($email === '' || $username === '' || $password === '') {
    respondJson(false, 'Email, username, dan password wajib diisi.');
}

if (filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
    respondJson(false, 'Format email tidak valid.');
}

if (strlen($email) > 30) {
    respondJson(false, 'Email maksimal 30 karakter.');
}

if (strlen($username) > 35) {
    respondJson(false, 'Username maksimal 35 karakter.');
}

if (!isset($con) || !($con instanceof mysqli)) {
    respondJson(false, 'Koneksi database gagal.');
}

$checkStmt = mysqli_prepare(
    $con,
    'SELECT id_login FROM tb_login WHERE username = ? OR email = ? LIMIT 1'
);
if ($checkStmt === false) {
    respondJson(false, 'Gagal memeriksa data pengguna.');
}

mysqli_stmt_bind_param($checkStmt, 'ss', $username, $email);
mysqli_stmt_execute($checkStmt);
$checkResult = mysqli_stmt_get_result($checkStmt);
$exists = $checkResult !== false && mysqli_fetch_assoc($checkResult) !== null;
if ($checkResult !== false) {
    mysqli_free_result($checkResult);
}
mysqli_stmt_close($checkStmt);

if ($exists) {
    respondJson(false, 'Username atau email sudah terdaftar.');
}

$insertStmt = mysqli_prepare(
    $con,
    'INSERT INTO tb_login (email, username, password, role) VALUES (?, ?, MD5(?), ?)'
);
if ($insertStmt === false) {
    respondJson(false, 'Gagal menyiapkan query registrasi.');
}

mysqli_stmt_bind_param($insertStmt, 'ssss', $email, $username, $password, $role);
$ok = mysqli_stmt_execute($insertStmt);
$newId = mysqli_insert_id($con);
mysqli_stmt_close($insertStmt);

if (!$ok || $newId <= 0) {
    respondJson(false, 'Gagal menyimpan akun ke database.');
}

$result = array();
$fetchStmt = mysqli_prepare(
    $con,
    'SELECT id_login, email, username, password, role FROM tb_login WHERE id_login = ? LIMIT 1'
);
if ($fetchStmt !== false) {
    mysqli_stmt_bind_param($fetchStmt, 'i', $newId);
    mysqli_stmt_execute($fetchStmt);
    $fetchResult = mysqli_stmt_get_result($fetchStmt);
    if ($fetchResult !== false) {
        while ($row = mysqli_fetch_assoc($fetchResult)) {
            $result[] = $row;
        }
        mysqli_free_result($fetchResult);
    }
    mysqli_stmt_close($fetchStmt);
}

respondJson(true, 'Registrasi berhasil.', $result);
?>
