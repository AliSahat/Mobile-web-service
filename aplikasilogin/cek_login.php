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

$result = array();

$username = $_POST['username'] ?? '';
$password = $_POST['password'] ?? '';

if ($username === '' && $password === '') {
    $rawInput = file_get_contents('php://input');
    if ($rawInput !== false && $rawInput !== '') {
        $jsonBody = json_decode($rawInput, true);
        if (is_array($jsonBody)) {
            $username = (string) ($jsonBody['username'] ?? '');
            $password = (string) ($jsonBody['password'] ?? '');
        }
    }
}

if (isset($con) && $con instanceof mysqli) {
    $stmt = mysqli_prepare(
        $con,
        "SELECT id_login, email, username, password, role FROM tb_login WHERE username = ? AND password = MD5(?)"
    );
    if ($stmt !== false) {
        mysqli_stmt_bind_param($stmt, 'ss', $username, $password);
        mysqli_stmt_execute($stmt);
        $query = mysqli_stmt_get_result($stmt);
        if ($query !== false) {
            while ($row = mysqli_fetch_assoc($query)) {
                $result[] = $row;
            }
            mysqli_free_result($query);
        }
        mysqli_stmt_close($stmt);
    }
}

echo json_encode(array('result' => $result));
?>
