<?php
require_once __DIR__ . '/../config/DatabaseConnection.php';

class UsuarioRepository {
    private $conn;
    public function __construct() {
        $this->conn = DatabaseConnection::getInstance();
    }

    public function findByUsuario($usuario) {
        $stmt = $this->conn->prepare("SELECT * FROM usuarios WHERE usuario = :usuario");
        $stmt->execute(['usuario' => $usuario]);
        return $stmt->fetch();
    }

    public function create($usuario, $senhaHash, $tipoPerfil='usuario_comum') {
        $stmt = $this->conn->prepare("INSERT INTO usuarios (usuario, senha_hash, tipo_perfil) VALUES (:usuario, :senha_hash, :tipo_perfil)");
        $stmt->execute(['usuario'=>$usuario, 'senha_hash'=>$senhaHash, 'tipo_perfil'=>$tipoPerfil]);
        return $this->conn->lastInsertId();
    }
}
