<?php
namespace BrasilPag\Controllers;

use BrasilPag\Repositories\DestinoRepository;
use BrasilPag\Models\Roteiro;

class RoteiroController {
    public function gerarRoteiroPorFiltro(string $filtro, ?int $id_estado = null) {
        $repo = new DestinoRepository();
        if ($id_estado) {
            $destinos = $repo->buscarPorEstado($id_estado, $filtro);
        } else {
            $destinos = $repo->buscarPorFiltro($filtro);
        }

        // Se nenhum destino compatível for encontrado
        if (empty($destinos)) {
            echo "<h2>Nenhum destino encontrado para este filtro. 😔</h2>";
            echo "<p>Tente escolher outro tipo de roteiro!</p>";
            return;
        }


        // Cria um objeto da classe Roteiro (que possui os getters esperados pela view)
    $roteiro_detalhe = new Roteiro(
    "Roteiro de $filtro",
    "Roteiro gerado com base no filtro $filtro.",
    $destinos
);

        // Disponibiliza o objeto para a view
        require_once __DIR__ . '/../views/resultado.php';
    }
}
