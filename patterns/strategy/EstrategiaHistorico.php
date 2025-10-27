<?php
namespace BrasilPag\Patterns\Strategy;

use BrasilPag\Repositories\DestinoRepository;

/**
 * PADRÃO STRATEGY - Estratégia para Turismo Histórico
 * 
 * Busca destinos focados em história, cultura, arquitetura antiga,
 * museus, monumentos e patrimônios históricos.
 */
class EstrategiaHistorico implements RecomendacaoStrategyInterface {
    
    private DestinoRepository $destinoRepo;
    
    public function __construct() {
        $this->destinoRepo = new DestinoRepository();
    }
    
    public function buscar(int $idEstado, array $preferencias): array {
        $destinos = $this->destinoRepo->buscarPorEstadoEFiltro(
            $idEstado, 
            'Turismo Historico'
        );
        
        // Filtro por orçamento
        if (isset($preferencias['orcamento'])) {
            if ($preferencias['orcamento'] === 'economico') {
                $destinos = array_filter($destinos, fn($d) => $d->getPrecoDiaria() <= 180.00);
            } elseif ($preferencias['orcamento'] === 'premium') {
                $destinos = array_filter($destinos, fn($d) => $d->getPrecoDiaria() >= 200.00);
            }
        }
        
        return array_values($destinos);
    }
    
    public function validarCompatibilidade(array $preferencias): array {
        $textoPreferencias = strtolower($preferencias['preferences'] ?? '');
        
        $palavrasValidas = [
            'histórico', 'história', 'museu', 'colonial', 'arquitetura',
            'monumento', 'patrimônio', 'cultura', 'tradição', 'antiga',
            'ruínas', 'sítio arqueológico', 'igreja', 'catedral', 'centro histórico',
            'memorial', 'cultural'
        ];
        
        $palavrasIncompativeis = [
            'praia', 'mar', 'cachoeira', 'kitesurf', 'mergulho',
            'shopping', 'balada', 'vida noturna', 'bar moderno',
            'parque temático', 'parque aquático'
        ];
        
        foreach ($palavrasIncompativeis as $palavra) {
            if (stripos($textoPreferencias, $palavra) !== false) {
                return [
                    'valido' => false,
                    'mensagem' => "🚨 Detectamos interesse em '{$palavra}'. Recomendamos:\n\n" .
                                "• 🌊 **Águas e Calmaria** - Para experiências aquáticas\n" .
                                "• 🎢 **Passeios e Lazer** - Para lazer urbano e entretenimento"
                ];
            }
        }
        
        return ['valido' => true, 'mensagem' => ''];
    }
    
    public function getNomeFiltro(): string {
        return 'Turismo Histórico';
    }
}