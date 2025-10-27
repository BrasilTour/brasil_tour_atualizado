<?php
namespace BrasilPag\Patterns\Strategy;

use BrasilPag\Repositories\DestinoRepository;

/**
 * PADRÃO STRATEGY - Estratégia para Passeios e Lazer
 * 
 * Busca destinos com foco em lazer urbano, shopping, gastronomia, vida noturna,
 * parques temáticos e atrações interativas.
 */
class EstrategiaPasseios implements RecomendacaoStrategyInterface {
    
    private DestinoRepository $destinoRepo;
    
    public function __construct() {
        $this->destinoRepo = new DestinoRepository();
    }
    
    public function buscar(int $idEstado, array $preferencias): array {
        $destinos = $this->destinoRepo->buscarPorEstadoEFiltro(
            $idEstado, 
            'Passeios e Lazer'
        );
        
        // Filtro por orçamento
        if (isset($preferencias['orcamento'])) {
            if ($preferencias['orcamento'] === 'economico') {
                $destinos = array_filter($destinos, fn($d) => $d->getPrecoDiaria() <= 150.00);
            } elseif ($preferencias['orcamento'] === 'premium') {
                $destinos = array_filter($destinos, fn($d) => $d->getPrecoDiaria() >= 180.00);
            }
        }
        
        return array_values($destinos);
    }
    
    public function validarCompatibilidade(array $preferencias): array {
        $textoPreferencias = strtolower($preferencias['preferences'] ?? '');
        
        $palavrasValidas = [
            'shopping', 'restaurante', 'gastronomia', 'comércio', 'parque',
            'lazer', 'diversão', 'atrações', 'vida noturna', 'bar', 'balada',
            'teatro', 'cinema', 'show', 'festival', 'evento', 'interativo',
            'família', 'criança', 'urbano'
        ];
        
        $palavrasIncompativeis = [
            'praia', 'mar', 'cachoeira', 'rio', 'piscina natural',
            'museu histórico', 'colonial', 'arquitetura antiga', 'monumento',
            'ruínas', 'sítio arqueológico'
        ];
        
        foreach ($palavrasIncompativeis as $palavra) {
            if (stripos($textoPreferencias, $palavra) !== false) {
                return [
                    'valido' => false,
                    'mensagem' => "🚨 Detectamos interesse em '{$palavra}'. Sugerimos:\n\n" .
                                "• 🌊 **Águas e Calmaria** - Para praias e cachoeiras\n" .
                                "• 🏛️ **Turismo Histórico** - Para monumentos e história"
                ];
            }
        }
        
        return ['valido' => true, 'mensagem' => ''];
    }
    
    public function getNomeFiltro(): string {
        return 'Passeios e Lazer';
    }
}