<?php

use BrasilTour\Models\Destino;
use BrasilTour\Repositories\DestinoRepository;
// Incluir aqui CidadeRepository e EstadoRepository se o formulário for complexo

$destinoRepo = new DestinoRepository();
$destinos = [];
$destino_editar = null; 

// Lógica de cadastro, edição e exclusão (via POST ou GET)
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $dados = $_POST;
    
    // NOTA IMPORTANTE: O formulário Admin deve enviar o ID da Cidade (id_cidade), não o nome.
    $id_cidade = (int)$dados['id_cidade']; // Assume que o formulário envia o ID
    
    // Cria o objeto Destino com o Model correto
    $destino = new Destino(
        isset($dados['id']) ? (int)$dados['id'] : null,
        $dados['nome'],
        $dados['descricao'] ?? null, // Novo campo
        (float)$dados['preco_diaria'],
        $dados['filtro_recomendacao'] ?? null, // Novo campo
        $id_cidade // Usa a FK
    );

    // O Repositório já lida com INSERT (salvar) e UPDATE (atualizar) no método save()
    $destinoRepo->save($destino);
    
    header('Location: ../views/admin_destinos.php');
    exit;
} elseif ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if (isset($_GET['action'])) {
        if ($_GET['action'] === 'excluir' && isset($_GET['id'])) {
            // Funcionalidade 6: Exclusão de Destinos
            $destinoRepo->delete((int)$_GET['id']);
            header('Location: ../views/admin_destinos.php');
            exit;
        } elseif ($_GET['action'] === 'editar' && isset($_GET['id'])) {
            // Busca o destino para preencher o formulário
            $destino_editar = $destinoRepo->findById((int)$_GET['id']);
        }
    }
}

// Funcionalidade 4: Listagem de Destinos (retorna a lista para a View)
$destinos = $destinoRepo->findAll();