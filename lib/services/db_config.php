<?php
$host = "localhost";
$user = "root";
$pass = ""; // Default WampServer biasanya kosong
$db   = "perpus_digital";

$conn = mysqli_connect($host, $user, $pass, $db);

if (!$conn) {
    die(json_encode(["error" => "Koneksi Database Gagal"]));
}

header('Content-Type: application/json');
?>