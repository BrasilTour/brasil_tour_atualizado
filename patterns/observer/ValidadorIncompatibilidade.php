<?php
namespace BrasilPag\Patterns\Observer;

/**
 * PADRÃO OBSERVER - Validador de Incompatibilidades
 * 
 * Observer concreto que valida se as preferências do usuário
 * são compatíveis com o filtro escolhido. Se não forem,
 * registra um log e pode enviar alertas.
 */
class ValidadorIncompatibilidade implements Observer {
    
    private array $alertas = [];
    
    /**
     * Atualiza quando uma preferência é salva
     * Valida compatibilidade e registra alertas se necessário
     */
    public function update(string $eventName, $data): void {
        if ($eventName === 'validacao_filtro') {
            $this->validarCompatibilidade($data);
        }
    }
    
    /**
     * Valida se as preferências são compatíveis com o filtro
     */
    private function validarCompatibilidade(array $data): void {
        $filtro = $data['filtro'] ?? '';
        $preferencias = $data['preferencias'] ?? '';
        
        $incompatibilidade = $this->detectarIncompatibilidade($filtro, $preferencias);
        
        if ($incompatibilidade) {
            $alerta = [
                'timestamp' => date('Y-m-d H:i:s'),
                'filtro' => $filtro,
                'mensagem' => $incompatibilidade,
                'preferencias' => $preferencias
            ];
            
            $this->alertas[] = $alerta;
            $this->registrarLog($alerta);
        }
    }
    
    /**
     * Detecta incompatibilidades entre filtro e preferências
     */
    private function detectarIncompatibilidade(string $filtro, string $preferencias): ?string {
        $texto = strtolower($preferencias);
        
        // Mapa de incompatibilidades
        $incompatibilidades = [
            'Aguas e Calmaria' => [
                'palavras' => ['museu', 'histórico', 'shopping', 'balada', 'vida noturna'],
                'sugestao' => 'Turismo Histórico ou Passeios e Lazer'
            ],
            'Passeios e Lazer' => [
                'palavras' => ['praia', 'cachoeira', 'rio', 'mergulho', 'ruínas históricas'],
                'sugestao' => 'Águas e Calmaria ou Turismo Histórico'
            ],
            'Turismo Historico' => [
                'palavras' => ['praia', 'cachoeira', 'parque aquático', 'shopping', 'balada'],
                'sugestao' => 'Águas e Calmaria ou Passeios e Lazer'
            ]
        ];
        
        if (isset($incompatibilidades[$filtro])) {
            foreach ($incompatibilidades[$filtro]['palavras'] as $palavra) {
                if (stripos($texto, $palavra) !== false) {
                    return "Palavra '{$palavra}' incompatível com {$filtro}. " .
                           "Sugestão: {$incompatibilidades[$filtro]['sugestao']}";
                }
            }
        }
        
        return null;
    }
    
    /**
     * Registra o alerta em um arquivo de log
     */
    private function registrarLog(array $alerta): void {
        $logDir = __DIR__ . '/../../logs';
        if (!is_dir($logDir)) {
            mkdir($logDir, 0755, true);
        }
        
        $logFile = $logDir . '/incompatibilidades.log';
        $linha = sprintf(
            "[%s] INCOMPATIBILIDADE: %s | Preferências: %s\n",
            $alerta['timestamp'],
            $alerta['mensagem'],
            substr($alerta['preferencias'], 0, 100)
        );
        
        file_put_contents($logFile, $linha, FILE_APPEND);
    }
    
    /**
     * Retorna todos os alertas registrados
     */
    public function getAlertas(): array {
        return $this->alertas;
    }
    
    /**
     * Limpa os alertas
     */
    public function limparAlertas(): void {
        $this->alertas = [];
    }
}