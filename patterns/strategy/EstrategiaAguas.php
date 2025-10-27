<?php
namespace BrasilPag\Patterns\Strategy;

use BrasilPag\Repositories\DestinoRepository;

/**
 * PADRÃO STRATEGY - Estratégia para Águas e Calmaria
 * 
 */
class EstrategiaAguas implements RecomendacaoStrategyInterface {
    
    private DestinoRepository $destinoRepo;
    
    public function __construct() {
        $this->destinoRepo = new DestinoRepository();
    }
    
    /**
     * Busca destinos do tipo "Aguas e Calmaria" no estado escolhido
     */
    public function buscar(int $idEstado, array $preferencias): array {
        // Busca destinos com o filtro "Aguas e Calmaria"
        $destinos = $this->destinoRepo->buscarPorEstadoEFiltro(
            $idEstado, 
            'Aguas e Calmaria'
        );
        
        // Aplica filtros adicionais baseado no orçamento
        if (isset($preferencias['orcamento']) && $preferencias['orcamento'] === 'economico') {
            $destinos = array_filter($destinos, function($d) {
                return $d->getPrecoDiaria() <= 200.00;
            });
        } elseif (isset($preferencias['orcamento']) && $preferencias['orcamento'] === 'premium') {
            $destinos = array_filter($destinos, function($d) {
                return $d->getPrecoDiaria() >= 200.00;
            });
        }
        
        return array_values($destinos); // Reindexar array
    }
    
    /**
     * Valida se as preferências são compatíveis com Águas e Calmaria
     * 
     * Palavras-chave válidas: praia, mar, cachoeira, rio, água, piscina natural, etc.
     */
    public function validarCompatibilidade(array $preferencias): array {
        $textoPreferencias = strtolower($preferencias['preferences'] ?? '');
        $tipoViagem = strtolower($preferencias['tipo_viagem'] ?? '');
        
        // Palavras-chave que indicam interesse em águas
        $palavrasValidas = [
            'praia', 'mar', 'cachoeira', 'rio', 'água', 'aguas', 
            'piscina natural', 'lagoa', 'costa', 'litoral', 'mergulho',
            'surf', 'kitesurf', 'relaxamento', 'calmaria', 'tranquilidade'
        ];
        
        // Palavras-chave INCOMPATÍVEIS (indicam outros filtros)
        $palavrasIncompativeis = [
            'museu', 'histórico', 'história', 'colonial', 'arquitetura antiga',
            'igreja', 'catedral', 'monumento', 'shopping', 'comércio', 
            'gastronomia urbana', 'vida noturna', 'balada', 'bar'
        ];
        
        // Verifica incompatibilidades
        foreach ($palavrasIncompativeis as $palavra) {
            if (stripos($textoPreferencias, $palavra) !== false) {
                return [
                    'valido' => false,
                    'mensagem' => "🚨 Detectamos que você mencionou '{$palavra}'. Para esse tipo de experiência, recomendamos escolher outra página:\n\n" .
                                "• 🏛️ **Turismo Histórico** - Para museus, monumentos e história\n" .
                                "• 🎢 **Passeios e Lazer** - Para shopping, gastronomia e vida urbana\n" .
                                "• ⭐ **Roteiro Personalizado** - Para experiências mistas"
                ];
            }
        }
        
        // Verifica se tem palavras válidas
        $temPalavraValida = false;
        foreach ($palavrasValidas as $palavra) {
            if (stripos($textoPreferencias, $palavra) !== false) {
                $temPalavraValida = true;
                break;
            }
        }
        
        if (!$temPalavraValida && !empty($textoPreferencias)) {
            return [
                'valido' => false,
                'mensagem' => "⚠️ Não identificamos palavras-chave relacionadas a Águas e Calmaria em suas preferências.\n\n" .
                            "Se você busca praias, cachoeiras ou rios, por favor reformule sua busca.\n" .
                            "Caso busque outro tipo de experiência, escolha outra página!"
            ];
        }
        
        return ['valido' => true, 'mensagem' => ''];
    }
    
    public function getNomeFiltro(): string {
        return 'Águas e Calmaria';
    }
}