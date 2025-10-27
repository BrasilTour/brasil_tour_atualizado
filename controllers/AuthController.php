<?php
// controllers/AuthController.php
require_once __DIR__ . '/../repositories/UsuarioRepository.php';

class AuthController {
    private $usuarioRepo;
    public function __construct() {
        $this->usuarioRepo = new UsuarioRepository();
    }

    public function login() {
        session_start();
        $usuario = $_POST['usuario'] ?? null;
        $senha = $_POST['senha'] ?? null;
        if (!$usuario || !$senha) {
            $error = "Preencha usuário e senha.";
            include __DIR__ . '/../views/login.php';
            return;
        }

        $row = $this->usuarioRepo->findByUsuario($usuario);
        if (!$row || !password_verify($senha, $row['senha_hash'])) {
            $error = "Usuário ou senha inválidos.";
            include __DIR__ . '/../views/login.php';
            return;
        }

        // sucesso
        $_SESSION['usuario'] = $row['usuario'];
        $_SESSION['tipo_perfil'] = $row['tipo_perfil'];
        header("Location: /"); // ou dashboard
        exit;
    }

    public function register() {
        $usuario = $_POST['usuario'] ?? null;
        $senha = $_POST['senha'] ?? null;
        if (!$usuario || !$senha) {
            $error = "Preencha usuário e senha.";
            include __DIR__ . '/../views/register.php';
            return;
        }

        $hash = password_hash($senha, PASSWORD_DEFAULT);
        $this->usuarioRepo->create($usuario, $hash);
        header("Location: /login");
        exit;
    }

    public function logout() {
        session_start();
        session_unset();
        session_destroy();
        header("Location: /");
        exit;
    }
}
