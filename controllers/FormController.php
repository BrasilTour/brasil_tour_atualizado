<?php
// controllers/FormController.php
require_once __DIR__ . '/../repositories/ClienteRepository.php';
require_once __DIR__ . '/../repositories/PreferenciasRepository.php';
require_once __DIR__ . '/../repositories/DestinoRepository.php';

class FormController {
    public function salvarPreferencia() {
        session_start();
        $dados = $_POST;

        // validações básicas
        if (empty($dados['nome']) || empty($dados['email']) || empty($dados['preferencia_estado'])) {
            $mensagem = "Por favor, preencha nome, e-mail e estado.";
            include __DIR__ . '/../views/mensagem_erro.php';
            return;
        }

        $clienteRepo = new ClienteRepository();
        $prefRepo = new PreferenciasRepository();
        $destRepo = new DestinoRepository();

        $clienteId = $clienteRepo->getOrCreate($dados['nome'], $dados['email'], $dados['telefone'] ?? null);

        $idPref = $prefRepo->salvarPreferencia([
            'id_cliente' => $clienteId,
            'filtro_menu_principal' => $dados['filtro_menu_principal'],
            'preferencia_estado' => $dados['preferencia_estado'],
            'duracao_dias' => $dados['duracao_dias'] ?? null,
            'tipo_viagem' => $dados['tipo_viagem'] ?? null,
            'orcamento_estimado' => $dados['orcamento_estimado'] ?? null,
            'acompanhantes' => $dados['acompanhantes'] ?? null
        ]);

        // busca destinos
        $destinos = $destRepo->buscarPorFiltro(
            $dados['filtro_menu_principal'],
            $dados['preferencia_estado'],
            $dados['tipo_viagem'] ?? null
        );

        if (empty($destinos)) {
            // Sugestão de página alternativa (ex.: se filtro foi 'Aguas e Calmaria' sugere 'Turismo Historico')
            $sugestao = $this->sugerirPaginaAlternativa($dados['filtro_menu_principal']);
            $mensagem = "Não encontramos destinos que batam com suas respostas. Recomendamos tentar: $sugestao.";
            include __DIR__ . '/../views/mensagem_erro.php';
            return;
        }

        // caso ok, cria um roteirinho simples (pode salvar em banco se quiser)
        include __DIR__ . '/../views/roteiro_recomendado.php';
    }

    private function sugerirPaginaAlternativa($filtro) {
        // Regra simples: mapa de sugestões (você pode sofisticar)
        $map = [
            'Aguas e Calmaria' => 'Turismo Historico',
            'Turismo Historico' => 'Roteiro Personalizado',
            'Passeios e Lazer' => 'Roteiro Personalizado',
            'Roteiro Personalizado' => 'Passeios e Lazer'
        ];
        return $map[$filtro] ?? 'Passeios e Lazer';
    }
}
