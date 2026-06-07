<?php
include 'db_config.php';

// Mengambil data buku beserta nama kategorinya
$query = "SELECT b.id, b.title, b.author, c.name as category, b.image_url as imageUrl, b.description 
          FROM books b 
          JOIN categories c ON b.category_id = c.id";

$result = mysqli_query($conn, $query);
$books = [];

while ($row = mysqli_fetch_assoc($result)) {
    $books[] = $row;
}

echo json_encode($books);
mysqli_close($conn);
?>