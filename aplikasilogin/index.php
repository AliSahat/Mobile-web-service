<?php
declare(strict_types=1);

if (PHP_SAPI === 'cli-server') {
    $rawPath = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH);
    $path = is_string($rawPath) ? $rawPath : '/';

    if ($path === '/aplikasilogin' || $path === '/aplikasilogin/') {
        $path = '/';
    } elseif (str_starts_with($path, '/aplikasilogin/')) {
        $path = substr($path, strlen('/aplikasilogin'));
    }

    if ($path !== '/' && $path !== '/index.php') {
        $relative = ltrim($path, '/');
        $baseDir = realpath(__DIR__);
        $candidate = realpath(__DIR__ . DIRECTORY_SEPARATOR . $relative);

        if (
            $baseDir !== false &&
            $candidate !== false &&
            str_starts_with($candidate, $baseDir . DIRECTORY_SEPARATOR) &&
            is_file($candidate)
        ) {
            $baseName = basename($candidate);
            if ($baseName !== 'index.php' && !str_starts_with($baseName, '.')) {
                $ext = strtolower(pathinfo($candidate, PATHINFO_EXTENSION));
                if ($ext === 'php') {
                    require $candidate;
                    return true;
                }
                if ($ext === 'sql') {
                    header('Content-Type: text/plain; charset=utf-8');
                    readfile($candidate);
                    return true;
                }
                return false;
            }
        }

        http_response_code(404);
        echo '404 Not Found';
        return true;
    }
}

$entries = scandir(__DIR__);
$files = array();
if (is_array($entries)) {
    foreach ($entries as $entry) {
        if ($entry === '.' || $entry === '..' || $entry === 'index.php' || str_starts_with($entry, '.')) {
            continue;
        }
        $fullPath = __DIR__ . DIRECTORY_SEPARATOR . $entry;
        if (is_file($fullPath)) {
            $files[] = $entry;
        }
    }
}
sort($files, SORT_NATURAL | SORT_FLAG_CASE);

$serverSoftware = $_SERVER['SERVER_SOFTWARE'] ?? ('PHP/' . PHP_VERSION);
$serverName = $_SERVER['SERVER_NAME'] ?? 'localhost';
$serverPort = $_SERVER['SERVER_PORT'] ?? '8000';
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Index of /aplikasilogin</title>
  <style>
    body {
      font-family: "Times New Roman", Times, serif;
      background: #ffffff;
      color: #000000;
      margin: 24px 32px;
    }
    h1 {
      font-size: 32px;
      margin: 0 0 18px 0;
    }
    table {
      border-collapse: collapse;
      min-width: 520px;
    }
    th, td {
      padding: 4px 18px 4px 4px;
      text-align: left;
      font-size: 16px;
    }
    th {
      border-bottom: 1px solid #999999;
    }
    td.size {
      text-align: right;
    }
    tr.divider td {
      border-top: 1px solid #999999;
      padding-top: 8px;
    }
    address {
      margin-top: 10px;
      font-style: italic;
      font-size: 15px;
    }
  </style>
</head>
<body>
  <h1>Index of /aplikasilogin</h1>
  <table>
    <thead>
      <tr>
        <th></th>
        <th>Name</th>
        <th>Last modified</th>
        <th class="size">Size</th>
        <th>Description</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>&#8617;</td>
        <td><a href="/">Parent Directory</a></td>
        <td>&nbsp;</td>
        <td class="size">-</td>
        <td>&nbsp;</td>
      </tr>
      <?php foreach ($files as $file):
          $fullPath = __DIR__ . DIRECTORY_SEPARATOR . $file;
          $mtime = filemtime($fullPath);
          $modified = $mtime !== false ? date('Y-m-d H:i', $mtime) : '-';
          $size = filesize($fullPath);
          $sizeText = $size !== false ? (string) $size : '-';
          $ext = strtolower(pathinfo($file, PATHINFO_EXTENSION));
          $icon = $ext === 'php' ? '&#128196;' : '&#128462;';
      ?>
      <tr>
        <td><?= $icon ?></td>
        <td><a href="<?= htmlspecialchars(rawurlencode($file), ENT_QUOTES, 'UTF-8') ?>"><?= htmlspecialchars($file, ENT_QUOTES, 'UTF-8') ?></a></td>
        <td><?= htmlspecialchars($modified, ENT_QUOTES, 'UTF-8') ?></td>
        <td class="size"><?= htmlspecialchars($sizeText, ENT_QUOTES, 'UTF-8') ?></td>
        <td>&nbsp;</td>
      </tr>
      <?php endforeach; ?>
      <tr class="divider">
        <td colspan="5"></td>
      </tr>
    </tbody>
  </table>
  <address><?= htmlspecialchars($serverSoftware, ENT_QUOTES, 'UTF-8') ?> Server at <?= htmlspecialchars($serverName, ENT_QUOTES, 'UTF-8') ?> Port <?= htmlspecialchars((string) $serverPort, ENT_QUOTES, 'UTF-8') ?></address>
</body>
</html>
