<?php
namespace BrasilPag\Controllers;

use BrasilPag\Repositories\ClienteRepository;
use BrasilPag\Repositories\PreferenciasRepository;
use BrasilPag\Repositories\DestinoRepository;
use BrasilPag\Patterns\Factory\RoteiroFactory;
use BrasilPag\Patterns\Observer\EventManager;
use BrasilPag\Patterns\Observer\ValidadorIncompatibilidade;
use BrasilPag\Patterns\Strategy\EstrategiaAguas;
use BrasilPag\Patterns\Strategy\EstrategiaPasseios;
use BrasilPag\Patterns\Strategy\EstrategiaHistorico;
use BrasilPag\Patterns\Strategy\EstrategiaPersonalizada;

class PreferenciasController {
    
    private ClienteRepository $clienteRepo;
    private PreferenciasRepository $prefRepo;
    private DestinoRepository $destinoRepo;
    private EventManager $events;

    public function __construct() {
        // Habilita exibição de erros para debug
        ini_set('display_errors', 1);
        error_reporting(E_ALL);
        
        $this->clienteRepo = new ClienteRepository();
        $this->prefRepo = new PreferenciasRepository();
        $this->destinoRepo = new DestinoRepository();
        $this->events = new EventManager();
        $this->configurarObservers();
    }

    private function configurarObservers(): void {
        $this->events->attach('pref_salva', function($data) {
            $logDir = __DIR__ . '/../logs';
            if (!is_dir($logDir)) {
                mkdir($logDir, 0755, true);
            }
            
            $txt = date('Y-m-d H:i:s') . " - Preferência salva: " . 
                   json_encode($data) . PHP_EOL;
            file_put_contents($logDir . '/prefs.log', $txt, FILE_APPEND);
        });
        
        $validador = new ValidadorIncompatibilidade();
        $this->events->attach('validacao_filtro', [$validador, 'update']);
    }

    public function salvar() {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            header('Location: /');
            exit;
        }

        try {
            // DEBUG: Log dos dados recebidos
            $logDir = __DIR__ . '/../logs';
            if (!is_dir($logDir)) {
                mkdir($logDir, 0755, true);
            }
            file_put_contents($logDir . '/debug.log', 
                date('Y-m-d H:i:s') . " - POST recebido: " . json_encode($_POST) . PHP_EOL, 
                FILE_APPEND
            );
            
            $dados = $this->validarDados($_POST);
            
            // Busca o ID do estado
            $idEstado = $this->buscarIdEstado($dados['estado']);
            
            if (!$idEstado) {
                $mensagem = "⚠️ Estado '{$dados['estado']}' não encontrado no banco de dados.<br><br>" .
                           "Verifique se digitou corretamente. Exemplos válidos:<br>" .
                           "• Piauí ou PI<br>" .
                           "• Minas Gerais ou MG<br>" .
                           "• São Paulo ou SP";
                $this->exibirErro($mensagem);
                return;
            }
            
            // Cria ou busca cliente (temporário para teste)
            $idCliente = $this->clienteRepo->getOrCreate(
                'Cliente Teste',
                'teste@brasiltour.com',
                null
            );
            
            // PATTERN STRATEGY: Escolhe a estratégia
            $strategy = $this->escolherStrategy($dados['filtro_menu_principal']);
            
            // Valida compatibilidade
            $validacao = $strategy->validarCompatibilidade($dados);
            
            // PATTERN OBSERVER: Notifica validação
            $this->events->notify('validacao_filtro', [
                'filtro' => $dados['filtro_menu_principal'],
                'preferencias' => $dados['preferences'] ?? ''
            ]);
            
            if (!$validacao['valido']) {
                $mensagem = $validacao['mensagem'];
                $this->exibirMensagemIncompatibilidade($mensagem);
                return;
            }
            
            // Salva preferências
            $idPref = $this->prefRepo->salvar([
                'id_cliente' => $idCliente,
                'filtro_menu_principal' => $dados['filtro_menu_principal'],
                'preferencia_estado' => $idEstado,
                'duracao_dias' => $dados['duracao_dias'] ?? null,
                'tipo_viagem' => $dados['tipo_viagem'] ?? null,
                'orcamento_estimado' => $this->converterOrcamento($dados['orcamento'] ?? 'moderado'),
                'acompanhantes' => $dados['acompanhantes'] ?? null,
            ]);
            
            // Busca destinos usando a estratégia
            $destinos = $strategy->buscar($idEstado, $dados);
            
            // PATTERN OBSERVER: Notifica que preferência foi salva
            $this->events->notify('pref_salva', [
                'cliente' => $idCliente,
                'pref' => $idPref,
                'filtro' => $dados['filtro_menu_principal'],
                'estado' => $idEstado
            ]);
            
            // DEBUG: Log dos destinos encontrados
            file_put_contents($logDir . '/debug.log', 
                date('Y-m-d H:i:s') . " - Destinos encontrados: " . count($destinos) . PHP_EOL, 
                FILE_APPEND
            );
            
            if (empty($destinos)) {
                $mensagem = "😕 Não encontramos destinos de <strong>'{$strategy->getNomeFiltro()}'</strong> " .
                           "no estado <strong>'{$dados['estado']}'</strong>.<br><br>" .
                           "<strong>Sugestões:</strong><br>" .
                           "• Tente outro estado com mais opções turísticas<br>" .
                           "• Escolha outra categoria de roteiro<br>" .
                           "• Use o <strong>Roteiro Personalizado</strong> para mais flexibilidade";
                $this->exibirErro($mensagem);
                return;
            }
            
            // PATTERN FACTORY: Cria roteiro com decoradores
            $roteiro_detalhe = RoteiroFactory::criarComDecorators(
                $strategy->getNomeFiltro(),
                $destinos,
                $dados
            );
            
            // DEBUG: Confirma que chegou aqui
            file_put_contents($logDir . '/debug.log', 
                date('Y-m-d H:i:s') . " - Roteiro criado com sucesso!" . PHP_EOL, 
                FILE_APPEND
            );
            
            // Exibe resultado
            require __DIR__ . '/../views/resultado.php';
            
        } catch (\Exception $e) {
            // DEBUG: Log do erro
            file_put_contents($logDir . '/debug.log', 
                date('Y-m-d H:i:s') . " - ERRO: " . $e->getMessage() . PHP_EOL . 
                $e->getTraceAsString() . PHP_EOL, 
                FILE_APPEND
            );
            
            $this->exibirErro("❌ Erro ao processar: " . $e->getMessage());
        }
    }

    private function escolherStrategy(string $filtro) {
        return match($filtro) {
            'Aguas e Calmaria' => new EstrategiaAguas(),
            'Passeios e Lazer' => new EstrategiaPasseios(),
            'Turismo Historico' => new EstrategiaHistorico(),
            'Roteiro Personalizado' => new EstrategiaPersonalizada(),
            default => new EstrategiaPersonalizada()
        };
    }
    
    private function validarDados(array $post): array {
        $dados = [];
        
        $dados['estado'] = trim($post['estado'] ?? '');
        $dados['filtro_menu_principal'] = $post['filtro_menu_principal'] ?? '';
        $dados['duracao_dias'] = isset($post['duracao_dias']) ? (int)$post['duracao_dias'] : null;
        $dados['orcamento'] = $post['orcamento'] ?? 'moderado';
        $dados['acompanhantes'] = isset($post['acompanhantes']) ? (int)$post['acompanhantes'] : null;
        $dados['preferences'] = trim($post['preferences'] ?? '');
        $dados['tipo_viagem'] = $post['tipo_viagem'] ?? '';
        
        if (empty($dados['estado'])) {
            throw new \Exception("Estado é obrigatório");
        }
        
        if (empty($dados['filtro_menu_principal'])) {
            throw new \Exception("Filtro é obrigatório");
        }
        
        return $dados;
    }
    
    private function buscarIdEstado(string $nomeOuUf): ?int {
        $pdo = \BrasilPag\Config\DatabaseConnection::getInstance();
        
        // Limpa o texto (remove vírgulas, pontos, etc)
        $busca = preg_replace('/[^a-zA-ZÀ-ú\s]/', '', $nomeOuUf);
        $busca = trim($busca);
        
        $sql = "SELECT id FROM estados WHERE nome LIKE :busca OR uf LIKE :busca LIMIT 1";
        $stmt = $pdo->prepare($sql);
        $stmt->execute(['busca' => "%{$busca}%"]);
        $result = $stmt->fetch();
        
        return $result ? (int)$result['id'] : null;
    }
    
    private function converterOrcamento(string $orcamento): ?float {
        return match($orcamento) {
            'economico' => 1000.00,
            'moderado' => 3000.00,
            'premium' => 8000.00,
            default => null
        };
    }
    
    private function exibirErro(string $mensagem): void {
        require __DIR__ . '/../views/mensagem_erro.php';
    }
    
    private function exibirMensagemIncompatibilidade(string $mensagem): void {
        require __DIR__ . '/../views/mensagem_incompatibilidade.php';
    }
}