<?php
include 'condb.php';

header('Content-Type: application/json');

$id = $_POST['id'];
$name = $_POST['name'];
$address = $_POST['address'];
$description = $_POST['description'];
$old_image = $_POST['old_image'];

////////////////////////////////////////////////////////////
// ✅ รับรูปภาพใหม่ (ถ้ามี)
////////////////////////////////////////////////////////////

$imageName = $old_image; // ใช้รูปเดิมถ้าไม่เปลี่ยน

if (isset($_FILES['image'])) {
    $targetDir = "images/";
    $imageName = time() . "_" . basename($_FILES["image"]["name"]);
    $targetFile = $targetDir . $imageName;

    if (!move_uploaded_file($_FILES["image"]["tmp_name"], $targetFile)) {
        echo json_encode([
            "success" => false,
            "error" => "Upload image failed"
        ]);
        exit;
    }

    // ลบรูปเดิมถ้ามี
    if (!empty($old_image) && file_exists($targetDir . $old_image)) {
        unlink($targetDir . $old_image);
    }
}

////////////////////////////////////////////////////////////
// ✅ Update DB
////////////////////////////////////////////////////////////

try {
    $stmt = $conn->prepare("
        UPDATE places 
        SET name = :name, address = :address, description = :description, image = :image
        WHERE id = :id
    ");

    $stmt->bindParam(":id", $id);
    $stmt->bindParam(":name", $name);
    $stmt->bindParam(":address", $address);
    $stmt->bindParam(":description", $description);
    $stmt->bindParam(":image", $imageName);

    if ($stmt->execute()) {
        echo json_encode(["success" => true]);
    } else {
        echo json_encode(["success" => false, "error" => "Update failed"]);
    }

} catch (PDOException $e) {
    echo json_encode([
        "success" => false,
        "error" => $e->getMessage()
    ]);
}
?>