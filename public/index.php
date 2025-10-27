<?php

use BrasilPag\Controllers\RoteiroController;
use BrasilPag\Controllers\PreferenciasController;

// ----------------------------------------------------
// 1. AUTOLOAD (PSR-4 SIMPLIFICADO)
// ----------------------------------------------------
spl_autoload_register(function ($className) {
    $prefix = 'BrasilPag\\';
    // A pasta raiz do projeto está 1 nível ACIMA de public/
    $baseDir = __DIR__ . '/../';

    $len = strlen($prefix);
    if (strncmp($prefix, $className, $len) !== 0) {
        return;
    }

    $relativeClass = substr($className, $len);
    $file = $baseDir . str_replace('\\', '/', $relativeClass) . '.php';

    if (file_exists($file)) {
        require $file;
    }
});

// ----------------------------------------------------
// 2. SISTEMA BÁSICO DE ROTAS
// ----------------------------------------------------
session_start();

$route = $_GET['route'] ?? '';

switch ($route) {

    // ----------------------------------------------------
    // ROTA NOVA: Salvar preferências e gerar roteiro
    // ----------------------------------------------------
    case 'preferencias/salvar':
        $controller = new PreferenciasController();
        $controller->salvar();
        break;

    case 'roteiro/gerar':
        $controller = new RoteiroController();
        $filtro = $_GET['filtro'] ?? 'Passeios e Lazer';
        $estado = isset($_GET['estado']) ? (int)$_GET['estado'] : null;
        $controller->gerarRoteiroPorFiltro($filtro, $estado);
        break;

    // ----------------------------------------------------
    // ROTAS DE NAVEGAÇÃO
    // ----------------------------------------------------
    
    case '':
    case 'home':
        require_once __DIR__ . '/../views/home.php';
        break;

    case 'promocoes':
        require_once __DIR__ . '/../views/paginas/promocoes.php'; 
        break;
    
    case 'contato':
        require_once __DIR__ . '/../views/paginas/contato2.php'; 
        break;

    case 'roteiro/detalhe':
        require_once __DIR__ . '/../views/roteiro_detalhe.php';
        break;

    // ----------------------------------------------------
    // ROTAS DE CONTEÚDO (Páginas com Formulário)
    // ----------------------------------------------------
    case 'passeios':
        require_once __DIR__ . '/../views/paginas/passeios-lazer.php';
        break;
        
    case 'calmaria':
        require_once __DIR__ . '/../views/paginas/aguas-calmaria.php';
        break;
        
    case 'historico':
        require_once __DIR__ . '/../views/paginas/turismo-historico.php';
        break;
        
    case 'roteiros':
        require_once __DIR__ . '/../views/paginas/roteiros-personalizados.php';
        break;

    // ----------------------------------------------------
    // ROTAS ADMINISTRATIVAS
    // ----------------------------------------------------
    case 'admin/login':
        require_once __DIR__ . '/../views/cadastros/login.php';
        break;
        
    case 'esquecersenha':
        require_once __DIR__ . '/../views/cadastros/esquecer-senha.php';
        break;
        
    case 'cadastro':
        require_once __DIR__ . '/../views/cadastros/cadastro-conta.php';
        break;

    case 'admin/destinos':
        require_once __DIR__ . '/../controllers/DestinoController.php';
        break;
        
    // ----------------------------------------------------
    // ERRO 404
    // ----------------------------------------------------
    default:
        http_response_code(404);
        echo "<h1>404 - Página não encontrada</h1>";
        echo "<p>A rota '{$route}' não existe.</p>";
        echo "<a href='/'>Voltar para home</a>";
        break;
}