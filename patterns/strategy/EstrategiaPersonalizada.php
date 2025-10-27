<?php
namespace BrasilPag\Patterns\Strategy;

use BrasilPag\Repositories\DestinoRepository;

/**
 * PADRÃO STRATEGY - Estratégia para Roteiro Personalizado
 * 
 * Busca destinos usando TAGS personalizadas. Combina diferentes tipos
 * de experiências baseado nas palavras-chave mencionadas pelo usuário.
 */
class EstrategiaPersonalizada implements RecomendacaoStrategyInterface {
    
    private DestinoRepository $destinoRepo;
    
    public function __construct() {
        $this->destinoRepo = new DestinoRepository();
    }
    
    public function buscar(int $idEstado, array $preferencias): array {
        // Busca TODOS os destinos do estado (não filtra por tipo específico)
        $destinos = $this->destinoRepo->buscarPorEstado($idEstado);
        
        // Extrai palavras-chave das preferências
        $textoPreferencias = strtolower($preferencias['preferences'] ?? '');
        
        // Sistema de pontuação por relevância
        $destinosComScore = [];
        
        foreach ($destinos as $destino) {
            $score = 0;
            $descricao = strtolower($destino->getDescricao());
            
            // Pontos por palavras-chave encontradas
            $palavrasChave = [
                'praia' => 3, 'cachoeira' => 3, 'histórico' => 3,
                'gastronomia' => 2, 'shopping' => 2, 'aventura' => 3,
                'cultura' => 2, 'lazer' => 2, 'natureza' => 2,
                'família' => 2, 'relaxamento' => 2
            ];
            
            foreach ($palavrasChave as $palavra => $pontos) {
                if (stripos($textoPreferencias, $palavra) !== false && 
                    stripos($descricao, $palavra) !== false) {
                    $score += $pontos;
                }
            }
            
            // Filtro de orçamento
            if (isset($preferencias['orcamento'])) {
                if ($preferencias['orcamento'] === 'economico' && $destino->getPrecoDiaria() <= 180) {
                    $score += 2;
                } elseif ($preferencias['orcamento'] === 'premium' && $destino->getPrecoDiaria() >= 200) {
                    $score += 2;
                }
            }
            
            if ($score > 0) {
                $destinosComScore[] = ['destino' => $destino, 'score' => $score];
            }
        }
        
        // Ordena por relevância (maior score primeiro)
        usort($destinosComScore, fn($a, $b) => $b['score'] - $a['score']);
        
        // Retorna apenas os destinos (sem o score)
        return array_map(fn($item) => $item['destino'], $destinosComScore);
    }
    
    public function validarCompatibilidade(array $preferencias): array {
        // Roteiro personalizado aceita QUALQUER combinação
        // É a opção "livre" para o usuário
        return ['valido' => true, 'mensagem' => ''];
    }
    
    public function getNomeFiltro(): string {
        return 'Roteiro Personalizado';
    }
}