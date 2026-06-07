<?php
include 'db_config.php';

$username = $_POST['username'] ?? '';
$password = $_POST['password'] ?? '';

// Enkripsi password sesuai dengan format di SQL (SHA256)
$hashed_password = hash('sha256', $password);

$query = "SELECT id, username, email, name, avatar, role FROM users 
          WHERE username = '$username' AND password = '$hashed_password' AND is_active = 1";

$result = mysqli_query($conn, $query);

if (mysqli_num_rows($result) > 0) {
    $user = mysqli_fetch_assoc($result);
    echo json_encode($user);
} else {
    http_response_code(401);
    echo json_encode(["message" => "Username atau password salah"]);
}

mysqli_close($conn);
?>